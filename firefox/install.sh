#!/bin/sh
set -e

is_installed() {
  dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"
}

# Remove vendor browsers and their apt repos
for pkg in google-chrome-stable microsoft-edge-stable; do
  if is_installed "$pkg"; then
    sudo apt purge -y "$pkg"
  fi
done
sudo rm -f /etc/apt/sources.list.d/google-chrome.list \
  /etc/apt/sources.list.d/google-chrome.sources \
  /etc/apt/sources.list.d/microsoft-edge.list \
  /etc/apt/sources.list.d/microsoft-edge.sources

if ! snap list firefox >/dev/null 2>&1; then
  sudo snap install firefox
fi

# SEL domain only
if [ -n "${SEL_AD_DOMAIN:-}" ] && grep -qE "^search .*$SEL_AD_DOMAIN" /etc/resolv.conf; then
  if ! snap list chromium >/dev/null 2>&1; then
    sudo snap install chromium
  fi

  # Chromium proxy PAC as a managed policy, so every launch path (incl. PWAs) gets it.
  # Snap Chromium reads managed policies from $SNAP_DATA/policies.
  POLICY_DIR=/var/snap/chromium/current/policies/managed
  sudo mkdir -p "$POLICY_DIR"
  sudo tee "$POLICY_DIR/proxy.json" >/dev/null <<EOF
{
  "ProxySettings": {
    "ProxyMode": "pac_script",
    "ProxyPacUrl": "$SEL_PAC_URL"
  }
}
EOF
  sudo chmod 644 "$POLICY_DIR/proxy.json"
  # Replaced by the policy above
  rm -f "$HOME/.local/share/applications/chromium_chromium.desktop"

  # The corporate proxy authenticates each site by redirecting through its auth origin.
  # Firefox's Total Cookie Protection partitions that cookie per site, so cross-site assets
  # (e.g. github.githubassets.com) never authenticate. Allow its cookies unpartitioned,
  # merging into the IT-provisioned policies.json.
  # shellcheck disable=SC2086 # split the origin list into arguments
  sudo python3 - $SEL_PROXY_AUTH_ORIGINS <<'EOF'
import json, pathlib, sys
path = pathlib.Path("/etc/firefox/policies/policies.json")
data = json.loads(path.read_text()) if path.exists() else {}
allow = data.setdefault("policies", {}).setdefault("Cookies", {}).setdefault("Allow", [])
for origin in sys.argv[1:]:
    if origin not in allow:
        allow.append(origin)
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(json.dumps(data, indent=2) + "\n")
EOF
fi
