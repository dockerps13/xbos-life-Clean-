#!/usr/bin/env python3
"""Inventory resolved Go modules and license evidence; does not make legal judgments."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "dist" / "go-module-license-inventory.json"
try:
    proc = subprocess.run(["go", "list", "-m", "-json", "all"], cwd=ROOT, check=True,
                          capture_output=True, text=True)
except subprocess.CalledProcessError as exc:
    sys.stderr.write(exc.stderr or str(exc))
    sys.exit(2)
decoder = json.JSONDecoder()
raw, index, modules = proc.stdout, 0, []
while index < len(raw):
    while index < len(raw) and raw[index].isspace():
        index += 1
    if index == len(raw):
        break
    obj, consumed = decoder.raw_decode(raw[index:])
    modules.append(obj)
    index += consumed
if not modules:
    raise SystemExit("No resolved modules found")
inventory = []
for module in modules:
    if module.get("Main"):
        continue
    replacement = module.get("Replace") or {}
    resolved = replacement or module
    directory = resolved.get("Dir") or module.get("Dir")
    found = []
    if directory:
        root = Path(directory)
        if root.is_dir():
            for file in sorted(root.iterdir()):
                if not file.is_file():
                    continue
                n = file.name.lower()
                if n in ("license", "licence", "copying", "notice") or n.startswith(("license.", "licence.", "copying.", "notice.")) or n.startswith(("license-", "licence-")):
                    found.append({"file":file.name, "sha256":hashlib.sha256(file.read_bytes()).hexdigest()})
    inventory.append({
        "module":module["Path"],
        "requested_version":module.get("Version", ""),
        "resolved_module":replacement.get("Path", module["Path"]),
        "resolved_version":replacement.get("Version",module.get("Version","")),
        "local_replacement":bool(replacement and not replacement.get("Version")),
        "license_files":found,
        "evidence_status":"FOUND" if found else "REQUIRES_REVIEW",
    })
inventory.sort(key=lambda x:x["module"])
missing=[x["module"] for x in inventory if not x["license_files"]]
result={
    "notice":"Mechanical inventory only. File presence does not classify licenses or authorize binary redistribution.",
    "source_commit":subprocess.check_output(["git","rev-parse","HEAD"],cwd=ROOT,text=True).strip(),
    "modules_count":len(inventory),
    "modules_without_root_license_evidence":missing,
    "requires_human_approval":True,
    "modules":inventory,
}
OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
print(f"Inventory: {len(inventory)} modules; {len(missing)} require separate license evidence investigation")
print(f"Report: {OUT}")
