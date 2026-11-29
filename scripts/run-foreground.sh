#!/usr/bin/env bash
# Non-systemd LXC/NAT VPS runner. No service installation or sysctl/firewall edits.
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bash run-foreground.sh --binary /absolute/path/xboard-node --config /absolute/path/config.yml

Execute an already verified Node-Stable Linux binary in the foreground.
No systemd, root, TUN or network-management privilege is assumed.
For NAT VPS, configure your panel's external forwarded port and your
node's internal listen port separately. This script cannot change NAT.
Put this script under an existing container supervisor (OpenRC/runit/s6).
Use a dedicated unprivileged service account wherever possible.
EOF
}
binary=""
config=""
while (($#)); do
  case "$1" in
    --binary|--config)
      (($# >= 2)) || { usage >&2; exit 2; }
      if [[ "$1" == --binary ]]; then binary="$2"; else config="$2"; fi
      shift 2;;
    --help|-h) usage; exit 0;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2;;
  esac
done
[[ -n "$binary" && -n "$config" ]] || { usage >&2; exit 2; }
[[ "$binary" == /* && "$config" == /* ]] || {
  echo 'FAIL: use absolute binary and config paths' >&2; exit 2;
}
[[ -x "$binary" && -f "$binary" ]] || {
  echo "FAIL: binary missing or not executable: $binary" >&2; exit 2;
}
[[ -f "$config" && -r "$config" ]] || {
  echo "FAIL: configuration missing or unreadable: $config" >&2; exit 2;
}
# Avoid echoing YAML, credentials, environment variables or panel tokens.
exec "$binary" -c "$config"
