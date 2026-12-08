#!/bin/sh
set -e

# SEL domain only: force-install the Teams PWA into Chromium (installed by firefox/install.sh)
if [ -n "${SEL_AD_DOMAIN:-}" ] && grep -qE "^search .*$SEL_AD_DOMAIN" /etc/resolv.conf; then
  # Snap Chromium reads managed policies from $SNAP_DATA/policies
  POLICY_DIR=/var/snap/chromium/current/policies/managed
  sudo mkdir -p "$POLICY_DIR"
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
