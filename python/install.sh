#!/bin/sh
set -e
. "$(dirname "$0")/../script/env.sh"

sudo apt install curl -y
curl -LsSf https://astral.sh/uv/install.sh | sh

# SEL domain: use the Artifactory PyPI mirror
if [ -n "$IS_SEL" ]; then
  PYPI_MIRROR="$SEL_PYPI_MIRROR"

  mkdir -p "$HOME/.config/pip"
  cat > "$HOME/.config/pip/pip.conf" <<EOF
[global]
index-url = $PYPI_MIRROR
index = $PYPI_MIRROR
EOF

  mkdir -p "$HOME/.config/uv"
  cat > "$HOME/.config/uv/uv.toml" <<EOF
[[index]]
url = "$PYPI_MIRROR"
default = true
EOF
fi
