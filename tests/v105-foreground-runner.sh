#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RUNNER="$ROOT/scripts/run-foreground.sh"
bash -n "$RUNNER"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cat > "$tmp/xboard-node" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" > "$OUT_FILE"
EOF
chmod 755 "$tmp/xboard-node"
printf 'mode: node\n' > "$tmp/config.yml"
if bash "$RUNNER" --binary "$tmp/xboard-node" --config "$tmp/missing.yml" >/dev/null 2>&1; then
  echo 'FAIL: missing config accepted'; exit 1
fi
if bash "$RUNNER" --binary "$tmp/missing" --config "$tmp/config.yml" >/dev/null 2>&1; then
  echo 'FAIL: missing binary accepted'; exit 1
fi
if bash "$RUNNER" --binary ./fake --config "$tmp/config.yml" >/dev/null 2>&1; then
  echo 'FAIL: relative binary path accepted'; exit 1
fi
OUT_FILE="$tmp/result" bash "$RUNNER" --binary "$tmp/xboard-node" --config "$tmp/config.yml"
test "$(cat "$tmp/result")" = "-c $tmp/config.yml"
bash "$RUNNER" --help | grep -Fq 'No systemd'
echo 'PASS: safe LXC/NAT non-systemd foreground runner validation'
