#!/usr/bin/env bash
# Read-only preflight for Linux VM, NAT VPS, LXC and container deployments.
# No root requirement. Never edits network rules, services or configurations.
set -euo pipefail
arch="$(uname -m)"
case "$arch" in x86_64|amd64) artifact=amd64;; aarch64|arm64) artifact=arm64;; *) artifact=unsupported;; esac
os=unknown
version=unknown
if [[ -r /etc/os-release ]]; then
  # /etc/os-release is host-maintained, not user input.
  . /etc/os-release
  os="${ID:-unknown}"
  version="${VERSION_ID:-unknown}"
fi
virt=vm_or_baremetal
if command -v systemd-detect-virt >/dev/null 2>&1; then
  detected="$(systemd-detect-virt --container 2>/dev/null || true)"
  [[ -z "$detected" || "$detected" == none ]] || virt="$detected"
elif [[ -f /run/systemd/container ]]; then
  virt="$(cat /run/systemd/container)"
fi
init=foreground
if command -v systemctl >/dev/null 2>&1 && [[ -d /run/systemd/system ]]; then init=systemd; fi
if [[ "$init" == foreground ]] && command -v rc-service >/dev/null 2>&1; then init=openrc; fi
if [[ "$init" == foreground ]] && command -v sv >/dev/null 2>&1; then init=runit; fi
privileged=no
[[ "$(id -u)" == 0 ]] && privileged=yes
tun=no
[[ -c /dev/net/tun ]] && tun=yes
ipv4=unknown
if command -v ip >/dev/null 2>&1; then
  # In unprivileged LXC, netlink enumeration may be forbidden even when
  # the ip binary exists. The preflight must still report safely.
  ipv4="$(ip -4 -o addr show scope global 2>/dev/null | awk '{print $4}' | paste -sd, -)" || ipv4=restricted
  [[ -n "$ipv4" ]] || ipv4=none
fi
printf 'os=%s\nos_version=%s\narch=%s\nrelease_arch=%s\nvirtualization=%s\ninit=%s\nroot=%s\ntun_device=%s\nglobal_ipv4_interfaces=%s\n'  "$os" "$version" "$arch" "$artifact" "$virt" "$init" "$privileged" "$tun" "$ipv4"
if [[ "$artifact" == unsupported ]]; then
  echo 'BLOCKED: published binaries are Linux amd64/arm64 only' >&2
  exit 2
fi
if [[ "$init" != systemd ]]; then
  echo 'NOTE: install.sh requires systemd. Use a verified release binary in foreground with your own init supervisor; do not run install.sh.' >&2
fi
if [[ "$virt" == lxc || "$virt" == lxc-libvirt ]]; then
  echo 'NOTE: LXC needs host-granted socket, device and capability permissions. TUN, firewall, privileged ports and kernel sysctls may be unavailable.' >&2
fi
echo 'NOTE: NAT external IP and public TCP/UDP forwarded-port mapping CANNOT be inferred reliably from inside the guest. Set corresponding node advertised address/ports in panel and verify externally.' >&2
echo 'PASS: read-only host preflight complete (not a protocol/connectivity certification)'
