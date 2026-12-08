#!/bin/sh
set -e

# Installs to $HOME/go/bin, already on PATH via system/exports.symlink
/usr/local/go/bin/go install github.com/rakyll/hey@latest
