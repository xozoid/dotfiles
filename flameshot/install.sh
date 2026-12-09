#!/bin/sh
set -e

sudo apt install flatpak -y
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install -y flathub org.flameshot.Flameshot

case ":${XDG_CURRENT_DESKTOP:-}:" in
  *:GNOME:*) ;;
  *) exit 0 ;;
esac

/usr/bin/python3 - <<'PY'
from gi.repository import Gio, GLib

media = Gio.Settings.new("org.gnome.settings-daemon.plugins.media-keys")
shell = Gio.Settings.new("org.gnome.shell.keybindings")
path = "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/flameshot/"
shortcut = Gio.Settings.new_with_path(media.props.schema_id + ".custom-keybinding", path)

def write(settings, key, value):
    """Raise an installer error if GNOME locks a setting."""
    if not settings.set_value(key, value):
        raise SystemExit(f"Could not write {settings.props.schema_id} {key}")

for key, value in (("name", "Flameshot"), ("command", "flatpak run org.flameshot.Flameshot gui"), ("binding", "Print")):
    write(shortcut, key, GLib.Variant("s", value))
paths = media.get_strv("custom-keybindings")
if path not in paths:
    write(media, "custom-keybindings", GLib.Variant("as", paths + [path]))
keys = shell.get_strv("show-screenshot-ui")
if "Print" in keys:
    write(shell, "show-screenshot-ui", GLib.Variant("as", [key for key in keys if key != "Print"]))
Gio.Settings.sync()
PY
