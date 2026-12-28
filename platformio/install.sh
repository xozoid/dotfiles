#!/bin/sh
# requires: python
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd uv python

sudo apt-get install python3-venv python3-pip -y
curl -fsSL -o /tmp/get-platformio.py https://raw.githubusercontent.com/platformio/platformio-core-installer/master/get-platformio.py
python3 /tmp/get-platformio.py

sudo ln -fs $HOME/.platformio/penv/bin/platformio /usr/local/bin/platformio
