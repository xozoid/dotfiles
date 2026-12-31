#!/bin/sh
set -e
. "$(dirname "$0")/../script/env.sh"

is_installed() {
  dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q "install ok installed"
}

# ~/.exports sets LC_ALL=en_US.UTF-8; minimal images (e.g. WSL) only ship C.utf8
if ! locale -a | grep -qix 'en_US.utf8'; then
  sudo locale-gen en_US.UTF-8
fi

# curl is shared by the fnm, fonts, go, python, rust and vim installers.
sudo apt install -y curl dnsutils btop

# btop uses ROCm SMI for AMD and performance counters for Intel GPUs.
# Detect DRM devices instead of the CPU vendor, including on hybrid systems.
if [ -z "$IS_WSL" ]; then
  for vendor_file in /sys/class/drm/card[0-9]*/device/vendor; do
    [ -r "$vendor_file" ] || continue
    case $(cat "$vendor_file") in
      0x1002) has_amd_gpu=1 ;;
      0x8086) has_intel_gpu=1 ;;
    esac
  done

  if [ -n "${has_amd_gpu:-}" ]; then
    if apt-cache show rocm-smi >/dev/null 2>&1 && apt-cache show librocm-smi-dev >/dev/null 2>&1; then
      # The development package supplies the unversioned library btop loads.
      sudo apt install -y rocm-smi librocm-smi-dev
    else
      echo "btop AMD monitoring needs ROCm SMI; no rocm-smi package is available in the configured apt repositories." >&2
    fi
  fi

  if [ -n "${has_intel_gpu:-}" ]; then
    sudo apt install -y libcap2-bin
    # Match upstream's make setcap; package upgrades may remove these capabilities.
    btop_bin=$(readlink -f "$(command -v btop)")
    sudo setcap 'cap_perfmon,cap_dac_read_search=ep' "$btop_bin"
  fi
fi

# Serial port access without sudo (takes effect at next login). On WSL this
# covers USB devices attached with usbipd.
if ! id -nG "$USER" | tr ' ' '\n' | grep -qx dialout; then
  sudo usermod -aG dialout "$USER"
fi

# WSL inherits the time zone from Windows and has no lab NIC
if [ -n "$IS_WSL" ]; then
  exit 0
fi

sudo timedatectl set-timezone America/Los_Angeles

# SEL domain only
if [ -n "$IS_SEL" ]; then
  # When SSSD starts PAC in its monitor, do not also launch the socket responder.
  if systemctl is-active --quiet sssd.service; then
    sssd_main_pid=$(systemctl show --property=MainPID --value sssd.service)
    if pgrep -x -P "$sssd_main_pid" sssd_pac >/dev/null; then
      sudo systemctl mask --now sssd-pac.socket
      sudo systemctl reset-failed sssd-pac.service sssd-pac.socket
    fi
  fi

  # System services don't read /etc/environment, so fwupd-refresh times out
  # reaching LVFS without the corporate proxy.
  fwupd_dropin=/etc/systemd/system/fwupd-refresh.service.d/proxy.conf
  if [ ! -f "$fwupd_dropin" ]; then
    sudo mkdir -p "$(dirname "$fwupd_dropin")"
    printf '[Service]\nEnvironmentFile=-/etc/environment\n' | sudo tee "$fwupd_dropin" >/dev/null
    sudo systemctl daemon-reload
    sudo systemctl reset-failed fwupd-refresh.service
  fi

  if ! is_installed code; then
    # The .deb also registers Microsoft's apt repo for future updates
    tmp=$(mktemp --suffix=.deb)
    curl -fsSL -o "$tmp" "https://update.code.visualstudio.com/latest/linux-deb-x64/stable"
    sudo apt install -y "$tmp"
    rm -f "$tmp"
  fi

  # Static IP on the ethernet NIC that isn't on the corporate network
  corp_nic=$(resolvectl domain 2>/dev/null | sed -nE "s/^Link [0-9]+ \\(([^)]+)\\):.*$SEL_AD_DOMAIN.*/\\1/p" | head -n1)
  lab_nic=$(nmcli -t -f DEVICE,TYPE device | awk -F: -v corp="$corp_nic" '$2 == "ethernet" && $1 != corp {print $1}')
  if [ -n "$corp_nic" ] && [ "$(echo "$lab_nic" | grep -c .)" -eq 1 ]; then
    nm_yaml=/etc/netplan/01-network-manager-all.yaml
    if [ -f "$nm_yaml" ]; then
      sudo chmod 600 "$nm_yaml"
    fi
    con=$(nmcli -t -f NAME con show | while read -r name; do
      [ "$(nmcli -g connection.interface-name con show "$name")" = "$lab_nic" ] && echo "$name"
    done | head -n1)
    if [ -z "$con" ]; then
      con="static-$lab_nic"
      sudo nmcli con add type ethernet ifname "$lab_nic" con-name "$con"
    fi
    sudo nmcli con mod "$con" ipv4.method manual ipv4.addresses "$SEL_LAB_IP" \
      ipv4.gateway "" ipv4.never-default yes ipv6.method disabled
    # A Netplan profile can inherit dhcp4 from an earlier YAML file.
    if [ "$con" = "netplan-$lab_nic" ]; then
      sudo netplan set --origin-hint 99-dotfiles-lab "ethernets.$lab_nic.dhcp4=false"
      sudo netplan generate
      sudo nmcli con reload
    fi
    if [ "$(nmcli -g ipv4.method con show "$con")" != manual ]; then
      printf 'Lab profile %s did not retain its static IPv4 configuration\n' "$con" >&2
      exit 1
    fi
    if [ "$(nmcli -g WIRED-PROPERTIES.CARRIER device show "$lab_nic")" = on ]; then
      sudo nmcli con up "$con" ifname "$lab_nic"
    fi
  fi
fi
