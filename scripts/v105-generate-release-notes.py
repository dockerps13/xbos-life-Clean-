#!/usr/bin/env python3
"""Render truthful stable release notes from independently approved evidence.

This tool never changes evidence state. The guarded release workflow checks
signature/approver and evidence requirements before calling it.
"""
import json
import sys
from pathlib import Path

if len(sys.argv) != 2:
    raise SystemExit("usage: v105-generate-release-notes.py RELEASE_EVIDENCE.json")
p = Path(sys.argv[1])
d = json.loads(p.read_text(encoding="utf-8"))
required = ("license_review", "two_node_24h_live_soak",
            "staging_systemd_fault_rollback", "nat_lxc_compatibility")
if d.get("license_review", {}).get("status") != "PASS":
    raise SystemExit("license review must be PASS")
for key in required:
    status = d.get(key, {}).get("status")
    if status not in ("PASS", "WAIVED"):
        raise SystemExit(f"unapproved release gate {key}: {status}")
    if key != "license_review" and status == "WAIVED":
        gate = d[key]
        if not all(gate.get(x) for x in ("approved_by", "decision_url", "limitation")):
            raise SystemExit(f"undocumented waiver: {key}")

print("# Node-Stable v1.0.5")
print()
print("Linux AMD64/ARM64 binaries built from the approved Node-Stable source")
print("using an owner-retained, pinned modified sing-box snapshot.")
print("The matching corresponding source archive, installer, license notices,")
print("build provenance and SHA256SUMS are included.")
print()
print("## Final acceptance and scope")
if d.get("license_review", {}).get("review_type") == "owner_self_attestation":
    print("License release decision: project owner self-attestation, not an independent legal opinion.")
    print("Upstream copyright notices, licenses and corresponding source are provided; review them before redistribution.")
for key in required:
    g = d[key]
    status = g["status"]
    if status == "PASS":
        print(f"- {key}: PASS — {g.get('evidence_url', 'see RELEASE_EVIDENCE.json')}")
    else:
        print(f"- {key}: NOT VERIFIED IN ALL ENVIRONMENTS (explicitly accepted by {g['approved_by']})")
        print(f"  Limitation: {g['limitation']}")
        print(f"  Decision: {g['decision_url']}")
print()
print("Read RELEASE_EVIDENCE.json and THIRD_PARTY_NOTICES.md before deploying.")
print("NAT public port mappings and LXC host privileges are provider-controlled.")
print("No automatic upgrade is performed on existing nodes.")
