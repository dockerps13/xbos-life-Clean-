#!/usr/bin/env bash
# Bundle the exact build workspace, including locally resolved sing-box source.
# For candidate acceptance only; this does NOT grant any license rights.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
test -s third_party/sing-box/LICENSE
test -s third_party/sing-box/OWNED_SOURCE_PROVENANCE.txt
test -s go.mod
grep -Fq 'replace github.com/sagernet/sing-box => ./third_party/sing-box' go.mod
commit="$(git rev-parse HEAD)"
source_version="${SOURCE_VERSION:-v1.0.5-rc}"
case "$source_version" in v1.0.5|v1.0.5-rc) ;; *) echo 'Unsupported source build version' >&2; exit 2;; esac
test -n "$commit"
mkdir -p dist
cat > dist/BUILD_FROM_SOURCE.txt <<EOF
Node-Stable $source_version corresponding source
Node source commit: $commit
Bundled sing-box source: third_party/sing-box (upstream revision in OWNED_SOURCE_PROVENANCE.txt)
Go version: $(go version)
Source tarball includes Go module manifest, lockfile, local replacement sources,
tests, install scripts, workflows, and all tracked license/notice files.
Extract the tarball in a clean directory, install compatible Go toolchain,
then: make build-linux build-linux-arm64 VERSION=$source_version
No original upstream sing-box checkout is needed to build with the local
replacement already recorded in the bundled go.mod. Other third-party
transitive modules may still require Go module downloads unless separately
cached or vendored. This is NOT a fully offline reproducibility guarantee.
Publication status: this file alone does not authorize production deployment.
Verify the matching official release, SHA256SUMS, license notices, and
operator approval before any production upgrade.
EOF
# Do not include generated binaries, metadata, repository object database,
# credentials or potentially untracked operator secrets.
archive="$(mktemp -d)"
trap 'rm -rf "$archive"' EXIT
mkdir -p "$archive/source"
# git ls-files --cached --others --exclude-standard excludes typical ignored files,
# but only admit tracked source plus the specific generated owner-retained folder.
git ls-files -z | tar --null -T - -cf - | tar -xf - -C "$archive/source"
mkdir -p "$archive/source/third_party/sing-box"
cp -a third_party/sing-box/. "$archive/source/third_party/sing-box/"
# The tracked go.mod has an upstream replacement. The build workspace has
# already changed that replacement to the locally retained copy.
cp go.mod "$archive/source/go.mod"
cp go.sum "$archive/source/go.sum"
test -s "$archive/source/third_party/sing-box/go.mod"
test -s "$archive/source/third_party/xray-core/LICENSE"
test -s "$archive/source/third_party/sing-anytls/LICENSE"
test -s "$archive/source/third_party/sing-quic/LICENSE"
grep -Fq '=> ./third_party/sing-box' "$archive/source/go.mod"
tar -C "$archive/source" -czf dist/node-stable-v105-corresponding-source.tar.gz .
tar -tzf dist/node-stable-v105-corresponding-source.tar.gz > "$archive/file-list.txt"
grep -Fxq './third_party/sing-box/go.mod' "$archive/file-list.txt"
grep -Fxq './go.mod' "$archive/file-list.txt"
echo "PASS: source archive generated from commit $commit"
echo 'NOTE: Go transitive module caches are not embedded; not an offline build guarantee'
