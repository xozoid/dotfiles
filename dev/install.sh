#!/bin/sh
set -e

# Install developer tools

sudo apt install clang-format luarocks fd-find fzf jq -y

sudo luarocks install luacheck
