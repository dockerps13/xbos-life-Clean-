#!/usr/bin/env python3
"""Isolated real Laravel+Redis admission contention test, never production."""
import concurrent.futures
import http.client
import json
import subprocess
import sys
import uuid
from urllib.parse import urlparse

URL = "http://127.0.0.1:8765/api/v2/server/device-lease"
parsed = urlparse(URL)
if parsed.hostname != "127.0.0.1" or parsed.port != 8765:
    sys.exit("FAIL: staging-only loopback URL required")
KEY = "global_device_admission:v1:user:7"


def clean():
    subprocess.run(["redis-cli", "-h", "127.0.0.1", "-p", "6379",
                    "DEL", KEY], check=True, stdout=subprocess.DEVNULL)


def lease(machine, node, token, action, ip, owner=None):
    payload = json.dumps({
        "machine_id": machine, "node_id": node, "token": token,
        "action": action, "user_id": 7,
        "lease_id": owner or ("ci-" + uuid.uuid4().hex),
        "ip": ip,
    })
    con = http.client.HTTPConnection("127.0.0.1", 8765, timeout=15)
    try:
        con.request("POST", parsed.path, body=payload,
                    headers={"Accept": "application/json",
                             "Content-Type": "application/json"})
        response = con.getresponse()
        return response.status, json.loads(response.read().decode())
    finally:
        con.close()


def check(cond, msg):
    if not cond:
        raise AssertionError(msg)


def run():
    clean()
    try:
        a, b, shared = "ci-owner-a-00000001", "ci-owner-b-00000002", "ci-owner-shared-000003"
        status, body = lease(101, 11, "secret-a", "acquire", "192.0.2.11", a)
        check(status == 200 and body.get("allowed") is True, f"machine A denied: HTTP {status}, response {body}")
        status, body = lease(202, 22, "secret-b", "acquire", "192.0.2.12", b)
        check(status == 200 and body.get("allowed") is True, "machine B denied")
        status, body = lease(101, 11, "secret-a", "acquire", "192.0.2.13", "ci-third-00000004")
        check(status == 200 and body.get("allowed") is False, "third IP allowed")
        status, body = lease(202, 22, "secret-b", "acquire", "::ffff:192.0.2.11", shared)
        check(status == 200 and body.get("allowed") is True, "canonical shared IP denied")
        status, body = lease(101, 11, "invalid-stage-token", "acquire",
                             "192.0.2.13", "ci-invalid-00000005")
        check(status in (401, 403) or body.get("allowed") is False,
              "invalid machine token accepted")
        lease(101, 11, "secret-a", "release", "192.0.2.11", a)
        status, body = lease(101, 11, "secret-a", "acquire", "192.0.2.13", "ci-still-full-000006")
        check(status == 200 and body.get("allowed") is False,
              "released shared IP while machine B still owned it")
        lease(202, 22, "secret-b", "release", "::ffff:192.0.2.11", shared)
        status, body = lease(101, 11, "secret-a", "acquire", "192.0.2.13", "ci-reused-00000007")
        check(status == 200 and body.get("allowed") is True,
              "freed quota slot not reusable")
        print("PASS: two real Laravel machines, shared IP, denial, auth, and release")
    finally:
        clean()

    # Every trial uses the same test user and a separate test-only Redis state.
    # Python threads create simultaneous HTTP requests; the PHP dev server may
    # serialize them. This proves atomic quota correctness, NOT HTTP throughput.
    clean()
    try:
        jobs = 32
        def compete(n):
            machine, node, token = ((101, 11, "secret-a") if n % 2 == 0
                                    else (202, 22, "secret-b"))
            return lease(machine, node, token, "acquire",
                         f"198.18.0.{n+1}", f"ci-race-owner-{n:010}")
        with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:
            results = list(pool.map(compete, range(jobs)))
        check(all(status == 200 for status, _ in results),
              "concurrent request failed")
        count = sum(body.get("allowed") is True for _, body in results)
        check(count == 2, f"quota bypass under concurrent attempts: {count} of {jobs}")
        print(f"PASS: {jobs} simultaneous client attempts over real Laravel HTTP; exactly 2 admitted")
        print("NOT TESTED: actual proxy transport, two distinct VPS, high connection load, 24h soak, fault recovery")
    finally:
        clean()


if __name__ == "__main__":
    run()
