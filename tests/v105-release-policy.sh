#!/usr/bin/env bash
# Lightweight fail-closed release policy guard. No network access or deployment.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
workflow=.github/workflows/release-stable.yml
test -s "$workflow"
python3 - <<'PY'
from pathlib import Path
import json
w = Path(".github/workflows/release-stable.yml").read_text()
trigger=w.split("on:",1)[1].split("permissions:",1)[0]
assert "workflow_dispatch:" in trigger, "release needs explicit manual dispatch"
for forbidden in ("push:", "pull_request:", "schedule:", "release:"):
    assert forbidden not in trigger, f"automatic release trigger detected: {forbidden}"
assert "v1.0.4" not in w, "old v1.0.4 release target retained"
assert "RELEASE-v1.0.5-AFTER-GATES" in w
assert 'docs/v105-final-release-evidence.json' in w
assert 'git merge-base --is-ancestor' in w
assert 'git diff --name-only' in w
assert 'git checkout --detach "$RELEASE_SHA"' in w
assert 'v105-corresponding-source' in w
assert 'sha256sum -c SHA256SUMS' in w
assert "gh release create v1.0.5" in w
assert "refs/heads/main" in w
example=json.loads(Path("docs/v105-final-release-evidence.example.json").read_text())
assert not Path("docs/v105-final-release-evidence.json").exists(), (
    "real release evidence unexpectedly present: review manually before changing this test"
)
for name in ("license_review","two_node_24h_live_soak","staging_systemd_fault_rollback","nat_lxc_compatibility"):
    assert example[name]["status"] == "NOT_RUN", f"sample gate {name} must be NOT_RUN"
print("PASS: v1.0.5 release cannot auto-trigger and remains gated until actual independent evidence is approved")
PY

# Smoke-test the release-note renderer with synthetic fixtures; these are NOT
# real release evidence and are kept outside the repository.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
python3 - "$tmp" <<'PY'
import json,sys,pathlib
out=pathlib.Path(sys.argv[1]); p=pathlib.Path("docs/v105-final-release-evidence.example.json")
d=json.loads(p.read_text())
for key in ("license_review","two_node_24h_live_soak","staging_systemd_fault_rollback","nat_lxc_compatibility"):
    d[key]["status"]="PASS"
    d[key]["approved_by"]="synthetic-test-only"
    d[key]["evidence_url"]="https://example.invalid/synthetic-do-not-use"
(out/"pass.json").write_text(json.dumps(d))
d["two_node_24h_live_soak"]["status"]="WAIVED"
d["two_node_24h_live_soak"]["decision_url"]="https://example.invalid/test-only"
d["two_node_24h_live_soak"]["limitation"]="no live two-node soak, example fixture only"
(out/"waived.json").write_text(json.dumps(d))
d["license_review"]["status"]="WAIVED"
(out/"invalid.json").write_text(json.dumps(d))
PY
python3 scripts/v105-generate-release-notes.py "$tmp/pass.json" > "$tmp/pass.md"
python3 scripts/v105-generate-release-notes.py "$tmp/waived.json" > "$tmp/waived.md"
grep -Fq 'NOT VERIFIED IN ALL ENVIRONMENTS' "$tmp/waived.md"
if python3 scripts/v105-generate-release-notes.py "$tmp/invalid.json" > /dev/null 2>&1; then
  echo 'FAIL: rendered invalid waiver of licensing approval' >&2
  exit 1
fi
echo 'PASS: release note renderer truthfully distinguishes PASS, explicit waiver and forbidden license waiver'
