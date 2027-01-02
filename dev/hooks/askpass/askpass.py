#!/usr/bin/python3 -I
import json
import os
import re
import socket
import subprocess
import sys
import textwrap
from pathlib import Path
from shlex import quote

MAXIMUM_REASON_LENGTH = 300
WINDOW_CANCELED = 10

WINDOW_SOURCE = Path(__file__).with_name("window.py").read_text()
WINDOW_COMMAND = f"""\
env $(systemctl --user show-environment | grep -E '^(DISPLAY|WAYLAND_DISPLAY|XAUTHORITY)=') \
/usr/bin/python3 -I -c {quote(WINDOW_SOURCE)}"""

LOCAL_SHELL = ["sh", "-c"]


def quote_argument(argument):
    if "'" in argument and not set(argument) & set('"$`\\!'):
        return f'"{argument}"'
    return quote(argument)


def read_sudo_command():
    command_line = Path(f"/proc/{os.getppid()}/cmdline").read_bytes().decode(errors="backslashreplace")
    arguments = command_line.removesuffix("\0").split("\0")
    if arguments[:3] == ["sudo", "-k", "-A"]:
        del arguments[1:3]
    return " ".join(map(quote_argument, arguments))


def abbreviate_home(folder):
    return re.sub(rf"^{re.escape(str(Path.home()))}(?=/|$)", "~", folder)


def escape_nonprintable_characters(text):
    return "".join(
        character if character.isprintable() or character == "\n" else character.encode("unicode_escape").decode()
        for character in text
    )


def create_request():
    request = {
        "agent": os.environ["ASKPASS_AGENT"],
        "reason": textwrap.shorten(os.environ["ASKPASS_REASON"], MAXIMUM_REASON_LENGTH, placeholder="…"),
        "command": read_sudo_command(),
        "folder": abbreviate_home(os.getcwd()),
        "host": socket.gethostname(),
    }
    return {name: escape_nonprintable_characters(value) for name, value in request.items()}


def list_tmux_clients():
    if "TMUX" not in os.environ:
        return []
    result = subprocess.run(
        ["tmux", "list-clients", "-F", "#{client_activity} #{client_pid}"], stdout=subprocess.PIPE, text=True
    )
    return [tuple(map(int, line.split())) for line in result.stdout.splitlines()]


def read_terminal_environment():
    tmux_clients = list_tmux_clients()
    if not tmux_clients:
        return os.environ
    _, process_id = max(tmux_clients)
    variables = Path(f"/proc/{process_id}/environ").read_text(errors="replace").split("\0")
    return dict(variable.split("=", 1) for variable in variables if "=" in variable)


def find_host_name(address):
    try:
        return socket.gethostbyaddr(address)[0].split(".")[0]
    except OSError:
        return address


def list_shells_with_screen():
    connection = read_terminal_environment().get("SSH_CONNECTION")
    if not connection:
        return [LOCAL_SHELL]
    client_address = connection.split()[0]
    client_shell = ["ssh", "-o", "BatchMode=yes", "-o", "ConnectTimeout=5", find_host_name(client_address)]
    return [client_shell, LOCAL_SHELL]


def main():
    request = json.dumps(create_request())
    for shell in list_shells_with_screen():
        status = subprocess.run([*shell, WINDOW_COMMAND], input=request, text=True).returncode
        if status in (0, WINDOW_CANCELED):
            sys.exit(status)
    sys.exit("The password window couldn't open on any screen.")


if __name__ == "__main__":
    main()
