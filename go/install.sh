#!/bin/sh
# requires: system
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd curl system

sudo rm -rf /usr/local/go
cd /var/tmp
curl -L https://dl.google.com/go/go1.22.12.linux-amd64.tar.gz -o go.tar.gz
sudo tar -xvf go.tar.gz -C /usr/local
