import json
import sys

import gi

gi.require_version("Adw", "1")
from gi.repository import Adw, Gdk, GLib, Gtk, Pango

TIMEOUT_SECONDS = 60
CONTENT_WIDTH = 520
MAXIMUM_COMMAND_HEIGHT = 320
SPACING = 12
CANCELED = 10


def create_text(text, **properties):
    return Gtk.Label(label=text, wrap=True, wrap_mode=Pango.WrapMode.WORD_CHAR, xalign=0, **properties)


def create_caption(text):
    return create_text(text, css_classes=["caption", "dim-label"])


def create_command_block(command):
    text = create_text(
        command,
        css_classes=["monospace"],
        selectable=True,
        focusable=False,
        valign=Gtk.Align.CENTER,
        margin_top=SPACING,
        margin_bottom=SPACING,
        margin_start=SPACING,
        margin_end=SPACING,
    )
    return Gtk.ScrolledWindow(
        child=text,
        css_classes=["card"],
        hscrollbar_policy=Gtk.PolicyType.NEVER,
        overlay_scrolling=False,
        propagate_natural_height=True,
        max_content_height=MAXIMUM_COMMAND_HEIGHT,
    )


class PasswordDialog(Adw.AlertDialog):
    def __init__(self, agent, reason, command, folder, host):
        super().__init__(
            heading=f"Allow {agent} to use sudo on {host}?",
            body=f"{agent}'s reason: {reason}" if reason else "",
            prefer_wide_layout=True,
        )
        self.password = None
        self.add_content(command, folder)
        self.add_buttons()
        self.start_countdown()

    def add_content(self, command, folder):
        self.password_row = Adw.PasswordEntryRow(title="Password", activates_default=True)
        self.password_row.connect("changed", self.on_password_changed)
        password_group = Adw.PreferencesGroup()
        password_group.add(self.password_row)
        self.countdown = create_caption("")

        content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=SPACING, width_request=CONTENT_WIDTH)
        content.append(create_command_block(command))
        content.append(create_caption(f"Folder: {folder}"))
        content.append(password_group)
        content.append(self.countdown)
        self.set_extra_child(content)
        self.set_focus(self.password_row)

    def add_buttons(self):
        self.add_response("cancel", "Cancel")
        self.add_response("allow", "Allow")
        self.set_response_appearance("allow", Adw.ResponseAppearance.SUGGESTED)
        self.set_response_enabled("allow", False)
        self.set_default_response("allow")
        self.set_close_response("cancel")
        self.connect("response::allow", self.on_allowed)

    def start_countdown(self):
        self.remaining_seconds = TIMEOUT_SECONDS
        self.update_countdown()
        GLib.timeout_add_seconds(1, self.on_second_passed)

    def update_countdown(self):
        self.countdown.set_label(f"Cancels in {self.remaining_seconds} seconds")

    def on_password_changed(self, row):
        self.set_response_enabled("allow", bool(row.get_text()))

    def on_allowed(self, _dialog, _response):
        self.password = self.password_row.get_text()

    def on_second_passed(self):
        self.remaining_seconds -= 1
        self.update_countdown()
        if self.remaining_seconds > 0:
            return GLib.SOURCE_CONTINUE
        self.close()
        return GLib.SOURCE_REMOVE


def ask_for_password(request):
    loop = GLib.MainLoop()
    dialog = PasswordDialog(**request)
    dialog.connect("response", lambda *_: loop.quit())
    dialog.present()
    loop.run()
    return dialog.password


def main():
    if Gdk.Display.get_default() is None:
        sys.exit("This machine has no screen for the password window.")
    Adw.init()
    password = ask_for_password(json.load(sys.stdin))
    if password is None:
        sys.exit(CANCELED)
    print(password)


if __name__ == "__main__":
    main()
