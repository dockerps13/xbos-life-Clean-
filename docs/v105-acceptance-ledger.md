# v1.0.5 acceptance ledger (evidence and coverage)

Updated 2026-11-29. This document separates **completed evidence**, **limits of coverage**, and **actual release blockers**. Do not restart work already performed merely because the evidence is stored in a different test suite. A CI PASS is valid for the specific scenario it exercised; it must not be generalized to an untested deployment or legal conclusion.

## Evidence already supplied

| Area | Evidence available | Result | Scope |
| --- | --- | --- | --- |
| Running production-style single-node stability | User-supplied 2026-11-27/28 24h collector report: 86,400s duration, 1,438 samples, 0 failed samples; peak RSS 90,156 KiB and FD 165; sample/context checksums verified | **PASS** | Single-running-node read-only monitoring, not a dual-node real-traffic load test |
| Laravel + Redis cross-machine admission | Previously completed isolated CI for real Laravel HTTP, Redis, two machine identities, 32 concurrent HTTP attempts, invalid auth and expiry/recovery; legacy commit `9bde35ca617c32f5c26eace60cea6ee000e06036` had 12/12 workflow successes | **PASS (covered cases)** | Auth/lease logic in isolation; not 24h live two-node traffic |
| Xray MUX/XUDP, TUIC/HY2 and protocol compatibility | Previously successful isolated GitHub CI for Xray UDP/MUX/XUDP, TUIC/HY2 compatibility and protocol integration | **PASS (covered cases)** | CI fixtures and isolated transport; not a claim of every provider/NAT environment |
| Offline upgrade/rollback and disposable systemd | Previously successful isolated package rollback and systemd service rehearsal CI | **PASS (covered cases)** | Offline/disposable simulation; not a panel-authenticated live-production rollback |
| Modified sing-box source preservation | Owner branch `deps/cedar-sing-box-2e665cb7e295`, pinned owner commit `7e946e5b1bfd630ec5a8c6cf1f888d5836211dfe`; verified owner `go.mod`, LICENSE and upstream workflow archive available | **PASS** | Owner-controlled source retention, not complete offline transitive dependency vendoring |
| AMD64/ARM64 release-candidate build | Operator GitHub Actions screenshot: `v1.0.5 owner-source AMD64 ARM64 candidate build #16`, commit `555aa57`, duration 4m41s; previous #15, #14, #13 also successful | **PASS for the reported commit** | Candidate executable build, no formal Release published; source changes since that commit require their own validation |
| Linux/NAT/LXC read-only and foreground preflight | Screenshot: `v1.0.5 lightweight Linux NAT LXC safety checks #3`, commit `8370ac0`, 9s, success; prior #2 also successful | **PASS for preflight** | Static/host preflight and foreground entrypoint, not live NAT mapping or LXC production traffic |
| Corresponding source archive build | Operator screenshot: candidate builds #14–#16 and independent-source source-archive acceptance runs green | **PASS for executed artifact workflows** | Verifies archive creation/extraction and checksums inside workflows; download and external rehash not independently certified here |
| Existing 11 deployed protocols | Operator confirms active node currently handles all 11 configured types without observed fault | **OPERATIONAL REPORT** | Not a synthetic stress benchmark or release-binary deployment |

## No duplicate testing

The single-node 24-hour test is **already complete** and must not be repeated for the same purpose. Prior CI cross-machine and rollback checks also stand as evidence for their actual scenarios. Different scopes can remain untested without invalidating a prior result.

## Publication blockers and decisions

- **Licensing:** `THIRD_PARTY_NOTICES.md` now identifies upstream sources/license locations; project root license grant and full dependency/combined-binary compatibility have not been verified. This is a **hard public distribution blocker**; do not fabricate approval.
- **Live two-node soak:** no complete 24h panel-authenticated dual-node live protocol soak artifact has been linked. This is **additional coverage**, not an excuse to rerun the already-PASS single-node monitor. Its disposition (run, documented waiver, or limited initial rollout) requires an explicit owner release decision and truthful documentation; the current workflow insists on PASS.
- **Live staging rollback / NAT/LXC:** isolated rollback and container smoke tests are successful in scope; no verified live staging systemd fault injection and no verified external NAT mapping/LXC deployment evidence have been linked. Must either provide evidence or explicitly approve a narrowed support claim with publication policy change, never mark NOT RUN as PASS.
- **Current build:** after the owner-source #16 screenshot, release policy, source notices and archive changes were committed. These source changes must be checked in one final release-candidate build. No need to rerun earlier unrelated stress tests.
- **Panel PR:** companion `dockerps13/Xboard` PR #1 remains Draft, and actual rollout must be coordinated separately; do not silently activate panel changes by publishing the node.
- **Release workflow:** `.github/workflows/release-stable.yml` on the feature branch is manual-only and fail-closed; v1.0.5 Release must not be created until its exact source/evidence policy is satisfied.

## Immediate finalization sequence

1. Freeze candidate after the remaining distribution metadata corrections.
2. Validate only the changed build/release packaging on the frozen commit and rehash the exported archive.
3. Finish documented root/third-party licensing and an explicit go/no-go for any outstanding environment-specific coverage.
4. Approve and merge the node PR (panel integration has a separate rollout), add a truthful evidence file and create **one** v1.0.5 Release from the exact approved source commit. Do not label candidate artifacts production stable.
