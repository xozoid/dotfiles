#!/bin/sh
set -e

# Install developer tools

sudo apt install \
  asciidoctor \
  clang-format \
  fd-find \
  fzf \
  jq \
  luarocks \
  -y

sudo luarocks install luacheck
