# Changelog

This changelog summarizes public source changes. Consult the [releases page](https://github.com/dockerps13/xbos-life-Clean-/releases) for the exact source revision, supported assets and checksums. Historical release notes are descriptive and do not imply that every deployment scenario has been validated.

## v1.0.5

- Consolidated node runtime and control-plane changes for the v1.0.5 source line.
- Includes protocol, device-admission, reporting, certificate and platform compatibility work.
- Review the corresponding release notes and test evidence before deployment. A CI build is not a substitute for live production acceptance.

## v1.0.4

- Updated online-device reporting and stale-state cleanup behavior.
- Improved report recovery and TLS certificate diagnostics.
- Panel-side changes remain separate from the node distribution.

## v1.0.3

- Added optional same-port TCP connection probes for Hysteria2 and TUIC in panel-managed machine mode.
- Added QUIC, TCP probe lifecycle and configuration regression tests.
- Clarified that TCP connect RTT is not authenticated QUIC or proxy latency.

## v1.0.2

- Added opt-in TCP connection checks for Hysteria2 and TUIC.
- Improved device snapshot reporting, traffic-counter association and report journaling.
- Added lifecycle, installer and rollback regression coverage.

## v1.0.1 and v1.0.0

See the corresponding versioned source and release notes for the initial implementation and compatibility changes.
