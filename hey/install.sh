#!/bin/sh
# requires: go
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd go go

# Installs to $HOME/go/bin.
go install github.com/rakyll/hey@latest
