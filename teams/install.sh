#!/bin/sh
set -e

# SEL domain only: Chromium hosts the Teams PWA
if [ -n "${SEL_AD_DOMAIN:-}" ] && grep -qE "^search .*$SEL_AD_DOMAIN" /etc/resolv.conf; then
  if ! snap list chromium >/dev/null 2>&1; then
    sudo snap install chromium
  fi

  # Snap Chromium reads managed policies from $SNAP_DATA/policies
  POLICY_DIR=/var/snap/chromium/current/policies/managed
  sudo mkdir -p "$POLICY_DIR"

  # Proxy PAC as a managed policy, so every launch path (run-or-raise, PWA, .desktop) gets it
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

  sudo tee "$POLICY_DIR/teams.json" >/dev/null <<'EOF'
{
  "WebAppInstallForceList": [
    {
      "url": "https://teams.cloud.microsoft/",
      "default_launch_container": "window",
      "create_desktop_shortcut": true
    }
  ]
}
EOF
  sudo chmod 644 "$POLICY_DIR/teams.json"
fi
