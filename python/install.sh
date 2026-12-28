#!/bin/sh
# requires: system
set -e
. "$(dirname "$0")/../script/env.sh"

require_cmd curl system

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

# Global argcomplete hook so every argcomplete-enabled script completes without per-tool registration
export PATH="$HOME/.local/bin:$PATH"
uv tool install --upgrade argcomplete
activate-global-python-argcomplete --yes
