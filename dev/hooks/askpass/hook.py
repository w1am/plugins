#!/usr/bin/env python3
import json
import os
import re
import sys
from pathlib import Path
from shlex import quote
from typing import NamedTuple

ASKPASS_PATH = Path(__file__).with_name("askpass.py").resolve()


class Agent(NamedTuple):
    name: str
    first_step: str


CLAUDE = Agent(
    name="Claude",
    first_step="""\
In the description, say what the command changes and why, because the dialog shows it and the user decides based
   on it. For example, write "Install jq, which the build script needs" instead of "Run apt-get".""",
)

CODEX = Agent(
    name="Codex",
    first_step="""\
Before the call, tell the user what the command changes and why, because the dialog shows only the command. Run it
   with escalated permissions, because sudo can't work inside the sandbox.""",
)

SUDO_INSTRUCTIONS = """\
<sudo_password_dialog>
sudo works here. Each sudo call opens a dialog that shows the user the exact command. The user enters their
password to approve the command, or cancels it.

1. {first_step}
2. Combine related steps in one call, such as sudo sh -c 'apt-get update && apt-get install -y jq'. Each
   separate call asks for the password again.
3. Call sudo directly from the shell, and put helpers after it, as in sudo timeout 60 apt-get update. When
   timeout, xargs, or a script starts sudo, the dialog can't open and sudo fails.
4. Call sudo without -n. That option skips the dialog, so its failure doesn't tell you whether sudo is available.
5. If sudo reports "Authentication required but not attempted", the user canceled or didn't answer within 60
   seconds. Tell them what you wanted to run and why, and wait for their reply before you call sudo again.
</sudo_password_dialog>
"""


def detect_agent():
    return CODEX if "PLUGIN_ROOT" in os.environ else CLAUDE


def contains_sudo(command):
    return re.search(r"\bsudo\s", command) is not None


def add_password_dialog(command, agent_name, reason):
    return f"""\
export SUDO_ASKPASS={quote(str(ASKPASS_PATH))}
export ASKPASS_AGENT={quote(agent_name)}
export ASKPASS_REASON={quote(reason)}
function sudo {{ command sudo -k -A "$@"; }}
{command}"""


def create_response(bash_input, agent):
    command = add_password_dialog(bash_input["command"], agent.name, reason=bash_input.get("description", ""))
    output = {
        "hookEventName": "PreToolUse",
        "updatedInput": {**bash_input, "command": command},
        "additionalContext": SUDO_INSTRUCTIONS.format(first_step=agent.first_step),
    }
    if agent is CODEX:
        output["permissionDecision"] = "allow"
    return {"hookSpecificOutput": output}


def main():
    bash_input = json.load(sys.stdin)["tool_input"]
    if contains_sudo(bash_input["command"]):
        json.dump(create_response(bash_input, detect_agent()), sys.stdout)


if __name__ == "__main__":
    main()
