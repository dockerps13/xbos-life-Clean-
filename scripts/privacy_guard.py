#!/usr/bin/env python3
"""Fail CI if tracked first-party files contain known private infrastructure
identifiers, committed runtime secrets, or recognizable credential formats.

This checks the current checkout, not past commits or GitHub Release assets.
"""
import hashlib
import pathlib
import re
import subprocess
import sys

PRIVATE_IDENTIFIER_SHA256 = {
    "3e3fd5023a67ae74403ef4dd95ecb98597162852cb95af50a4cffd05bcfb96bd",
    "830deb8df9608e11fdb9fb576e45861cc56db71ee22a7cc2520a36816e2514db",
    "9dbae916d70ce025cdc61f6557ec8c4109fd38b4355902824d9f8a68482d043a",
    "49fc57bff0a76c3a76712fd2600060a7ab5e04b9d4833ed055639fb8d5da98e2",
    "87ce1e33bcdc5323e9b71ab1574116c008ff27733b964b145ece4c17ee4cf716",
}
SENSITIVE_FILENAMES = re.compile(
    r"(^|/)(?:\.env(?:\.[^/]*)?|credentials\.env|id_rsa|id_ed25519|"
    r"device-recovery-[^/]*\.json|[^/]*\.p12|[^/]*\.pfx|key\.pem)$",
    re.I,
)
SECRET_MARKERS = [
    re.compile(rb"-----BEGIN (?:RSA |EC |OPENSSH |ENCRYPTED )?PRIVATE KEY-----"),
    re.compile(rb"\bghp_[A-Za-z0-9]{20,}\b"),
    re.compile(rb"\bgithub_pat_[A-Za-z0-9_]{20,}\b"),
    re.compile(rb"\bAKIA[A-Z0-9]{16}\b"),
    re.compile(rb"\bsk-[A-Za-z0-9_-]{24,}\b"),
]
IDENTIFIERS = re.compile(
    r"(?<![\w.-])(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}(?![\w.-])|"
    r"(?<![0-9])(?:[0-9]{1,3}\.){3}[0-9]{1,3}(?![0-9])"
)

def main():
    paths = subprocess.check_output(["git", "ls-files", "-z"]).split(b"\0")
    violations = []
    for entry in paths:
        if not entry:
            continue
        name = entry.decode("utf-8", "replace")
        if name.startswith("third_party/"):
            continue
        if SENSITIVE_FILENAMES.search(name):
            violations.append((name, "sensitive runtime/credential filename"))
        p = pathlib.Path(name)
        if not p.is_file():
            continue
        data = p.read_bytes()
        if any(pattern.search(data) for pattern in SECRET_MARKERS):
            violations.append((name, "credential/private-key marker"))
        if b"\0" in data[:4096]:
            continue
        value = data.decode("utf-8", "replace")
        if any(
            hashlib.sha256(token.group(0).lower().encode()).hexdigest()
            in PRIVATE_IDENTIFIER_SHA256
            for token in IDENTIFIERS.finditer(value)
        ):
            violations.append((name, "private infrastructure identifier"))
    if violations:
        for path, reason in sorted(set(violations)):
            print(f"BLOCKED: {path}: {reason}", file=sys.stderr)
        return 1
    print("PASS: no matching tracked private identifiers or known credential markers")
    return 0

if __name__ == "__main__":
    sys.exit(main())
