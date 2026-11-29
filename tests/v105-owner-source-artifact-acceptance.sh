#!/usr/bin/env bash
# Run inside CI after owner-preserved sing-box source and both architectures build.
# Fails closed: only validates candidate artifacts, never publishes a release.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
test -s third_party/sing-box/OWNED_SOURCE_PROVENANCE.txt
grep -Fq 'SOURCE_COMMIT="bundled source in third_party/sing-box"' scripts/prepare-owned-singbox.sh
grep -Fxq 'Pinned source SHA: 2e665cb7e295949ba7c5536f9b7754f94ab78cee' third_party/sing-box/OWNED_SOURCE_PROVENANCE.txt
grep -Fxq 'module github.com/sagernet/sing-box' <(head -n 1 third_party/sing-box/go.mod)
test -s third_party/sing-box/LICENSE
test -s third_party/sing-anytls/LICENSE
test -s third_party/sing-quic/LICENSE
test -s third_party/xray-core/LICENSE
grep -Fq 'replace github.com/sagernet/sing-box => ./third_party/sing-box' go.mod
for name in xboard-node-linux-amd64 xboard-node-linux-arm64 xbctl-linux-amd64 xbctl-linux-arm64; do
  test -s "$name" && test -x "$name" || { echo "FAIL: missing or nonexecuting binary: $name" >&2; exit 1; }
done
for target in amd64 arm64; do
  kind="xboard-node-linux-$target"
  info="$(file -b "$kind")"
  case "$target:$info" in
    amd64:*x86-64*|arm64:*aarch64*|arm64:*ARM*aarch64*) ;;
    *) echo "FAIL: unexpected architecture $target: $info" >&2; exit 1;;
  esac
  gobuild="$(go version -m "$kind")"
  grep -Fq 'github.com/sagernet/sing-box' <<< "$gobuild" || { echo "FAIL: sing-box dependency absent from Go metadata" >&2; exit 1; }
  grep -Fq './third_party/sing-box' <<< "$gobuild" || { echo "FAIL: binary does not identify local owner-retained sing-box source" >&2; exit 1; }
done
bash -n install.sh
echo 'PASS: four candidate executables, two architectures, owner-retained sing-box module, bundled license sources and installer syntax'
echo 'NOTE: this is not a legal-compliance, installation-on-real-LXC, or live-traffic acceptance'
