#!/usr/bin/env bash
# Verify the emitted source bundle can be used without reaching cedar2025/sing-box.
# Source verification is non-destructive; no production deployment.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
archive="dist/node-stable-v105-corresponding-source.tar.gz"
test -s "$archive"
test -s dist/BUILD_FROM_SOURCE.txt
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tar -xzf "$archive" -C "$tmp"
for file in go.mod go.sum Makefile scripts/prepare-owned-singbox.sh   third_party/sing-box/go.mod third_party/sing-box/LICENSE   third_party/sing-box/OWNED_SOURCE_PROVENANCE.txt   third_party/xray-core/LICENSE third_party/sing-anytls/LICENSE   third_party/sing-quic/LICENSE; do
  test -s "$tmp/$file" || { echo "FAIL: missing source bundle member $file" >&2; exit 1; }
done
grep -Fxq 'Pinned source SHA: 2e665cb7e295949ba7c5536f9b7754f94ab78cee' "$tmp/third_party/sing-box/OWNED_SOURCE_PROVENANCE.txt"
grep -Fq 'replace github.com/sagernet/sing-box => ./third_party/sing-box' "$tmp/go.mod"
grep -Fq 'build-linux-arm64' "$tmp/Makefile"
# Compare the exact source tree's original Go manifest as copied into the tarball.
cmp go.mod "$tmp/go.mod"
# Build reproducibility is qualified: other public Go dependencies still require download.
echo 'PASS: source tarball extracts and contains complete local replacement source, license files, build metadata and manifests'
echo 'NOTE: does not establish full offline build or third-party license compatibility'
