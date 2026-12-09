#!/bin/sh
set -e
. "$(dirname "$0")/../script/env.sh"

# SEL domain only
if [ -n "$IS_SEL" ]; then
  sudo apt install remmina remmina-plugin-rdp -y
fi
