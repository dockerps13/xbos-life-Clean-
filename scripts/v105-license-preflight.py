#!/usr/bin/env python3
"""Mechanical source/license evidence preflight; NOT a legal compliance opinion."""
from pathlib import Path
import json
import re
import sys

root = Path(__file__).resolve().parents[1]
def read(p):
    f = root / p
    return f.read_text(encoding="utf-8", errors="replace") if f.is_file() else ""
checks = []
def check(key, ok, detail):
    checks.append({"check":key, "status":"PASS" if ok else "FAIL", "detail":detail})
go = read("go.mod")
notice = read("THIRD_PARTY_NOTICES.md")
parts = [
    ("third_party/sing-anytls/LICENSE","GNU General Public License"),
    ("third_party/sing-quic/LICENSE","GNU General Public License"),
    ("third_party/xray-core/LICENSE","Mozilla Public License Version 2.0"),
]
for path, phrase in parts:
    check(path, phrase in read(path), "Expected license notice exists and identifies its license")
    check("attribution:"+path, path in notice, "Third-party notice mentions this source")
check("sing-box-source-provenance", "Pinned source SHA:" in read("third_party/sing-box/OWNED_SOURCE_PROVENANCE.txt"), "Upstream pinned revision recorded in vendored-source provenance")
check("sing-box-build-helper", "third_party/sing-box/go.mod" in read("scripts/prepare-owned-singbox.sh"), "Uses bundled local source without a deleted repository")
check("go-module-local-replaces", all(x in go for x in ("replace github.com/anytls/sing-anytls => ./third_party/sing-anytls", "replace github.com/xtls/xray-core => ./third_party/xray-core", "replace github.com/sagernet/sing-quic => ./third_party/sing-quic")), "Local fork replacements present")
check("third-party-notices", bool(notice), "Notices are tracked")
check("corresponding-source-packaging", "third_party/sing-box" in read("scripts/v105-package-corresponding-source.sh") and "go.sum" in read("scripts/v105-package-corresponding-source.sh"), "Source script includes own fork and module lock")
check("root-license-text", read("LICENSE").startswith("Mozilla Public License Version 2.0"), "Full MPL 2.0 text present for project material; independent third-party licenses remain applicable")
check("upstream-project-license-evidence", "ce297cf53c05214bb2495e0b031d92b475229be3" in read("UPSTREAM_SOURCE_COMMIT") and "MPL-2.0" in read("docs/v105-licensing-release-review.md"), "Original imported upstream source SHA and documented README project-license statement")
unresolved = [
    "Review boundaries of upstream MPL-2.0 project grant against independently licensed third-party components",
    "GPLv3-or-later/modified sing-box additional name clause and static combined-binary compatibility review",
    "Complete transitive Go module license inventory and corresponding-source obligations",
    "Human approval of distribution rights and publication evidence",
]
result = {"scope":"mechanical license preflight only; not legal approval", "checks":checks, "unresolved_human_review":unresolved, "license_review_approved":False}
out = Path(sys.argv[1]) if len(sys.argv)>1 else root / "license-preflight-report.json"
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
for item in checks:
    print(f'{item["status"]}: {item["check"]}')
print("LICENSE REVIEW: NOT APPROVED; consult report for unresolved steps")
# Fail for all missing mechanical prerequisites. This does not approve distribution.
if any(x["status"]=="FAIL" for x in checks):
    sys.exit(1)
