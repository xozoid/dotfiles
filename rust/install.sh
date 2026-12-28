#!/bin/sh
# requires: system
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd curl system

curl https://sh.rustup.rs -sSf | sh -s -- -y
