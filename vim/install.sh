#!/bin/sh
# requires: system
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd curl system

# Build and install neovim from source
# ripgrep for searching in vim
sudo apt install ninja-build gettext cmake unzip build-essential ripgrep -y
cd /var/tmp
rm -rf neovim-stable
curl -L https://github.com/neovim/neovim/archive/refs/tags/stable.tar.gz -o neovim.tar.gz
tar -xzvf neovim.tar.gz
cd neovim-stable && make CMAKE_BUILD_TYPE=RelWithDebInfo
cd build && cpack -G DEB && sudo dpkg -i nvim-linux*

# Neovim's WSL clipboard provider (see lua/config/options.lua)
if [ -n "$IS_WSL" ] && ! command -v win32yank.exe >/dev/null 2>&1; then
  curl -fsSL https://github.com/equalsraf/win32yank/releases/latest/download/win32yank-x64.zip -o /var/tmp/win32yank.zip
  unzip -o /var/tmp/win32yank.zip win32yank.exe -d /var/tmp
  sudo install -m 755 /var/tmp/win32yank.exe /usr/local/bin/win32yank.exe
  rm -f /var/tmp/win32yank.zip /var/tmp/win32yank.exe
fi
