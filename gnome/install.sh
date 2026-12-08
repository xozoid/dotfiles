#!/bin/sh
set -e

sudo apt install gnome-browser-connector -y

# Extensions from extensions.gnome.org: install and load immediately (no logout) after a confirmation dialog
for ext in run-or-raise@edvard.cz tactile@lundal.io; do
  if ! gnome-extensions list | grep -qx "$ext"; then
    gdbus call --session --dest org.gnome.Shell.Extensions \
      --object-path /org/gnome/Shell/Extensions \
      --method org.gnome.Shell.Extensions.InstallRemoteExtension "$ext" || true
  fi
done

# Tactile: 3 columns weighted 1:2:1, 2 equal rows; tile keys are the Colemak-DH letters
# at the positions of Tactile's QWERTY defaults (q w e r t y u / a s d f g h j / z x c v b n m)
TACTILE_SCHEMAS="$HOME/.local/share/gnome-shell/extensions/tactile@lundal.io/schemas"
if [ -d "$TACTILE_SCHEMAS" ]; then
  tactile() { gsettings --schemadir "$TACTILE_SCHEMAS" set org.gnome.shell.extensions.tactile "$@"; }

  i=0
  for w in 1 2 1 0 0 0 0; do tactile "col-$i" "$w"; i=$((i + 1)); done
  i=0
  for w in 1 1 0 0 0; do tactile "row-$i" "$w"; i=$((i + 1)); done

  col=0
  for keys in "q a z" "w r x" "f s c" "p t d" "b g v" "j m k" "l n h"; do
    row=0
    for k in $keys; do tactile "tile-$col-$row" "['$k']"; row=$((row + 1)); done
    col=$((col + 1))
  done
fi

# Appearance: dark style, magenta accent (what Settings > Appearance sets on Ubuntu 24.04)
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
gsettings set org.gnome.shell.ubuntu color-scheme 'prefer-dark'
gsettings set org.gnome.desktop.interface gtk-theme 'Yaru-magenta-dark'
gsettings set org.gnome.desktop.interface icon-theme 'Yaru-magenta'

# Don't raise windows that were tiled together when one of them is focused
gsettings set org.gnome.shell.extensions.tiling-assistant enable-raise-tile-group false
