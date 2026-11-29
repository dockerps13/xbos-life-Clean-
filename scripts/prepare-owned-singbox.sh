#!/usr/bin/env bash
# The pinned modified sing-box source is bundled in this repository.
# Original owned-source snapshot: bundled source in third_party/sing-box
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test -s "$ROOT/third_party/sing-box/go.mod"
test -s "$ROOT/third_party/sing-box/LICENSE"
grep -Fq 'replace github.com/sagernet/sing-box => ./third_party/sing-box' "$ROOT/go.mod"
echo "PASS: retained local sing-box source and license present"
