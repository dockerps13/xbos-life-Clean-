# xbos-life Clean

Independent, owner-maintained XBoard node service for Linux, integrating sing-box and Xray.

[Releases](https://github.com/dockerps13/xbos-life-Clean-/releases) · [Changelog](CHANGELOG.md) · [Deployment guide](docs/deployment.md) · [Maintenance guide](docs/maintenance.md)

## Project scope

- Protocol implementations include VLESS, VMess, Trojan, Shadowsocks, Hysteria2, TUIC, SOCKS5, HTTP/HTTPS, AnyTLS, Mieru and Naive, subject to the selected kernel and transport.
- Supports panel-managed nodes, multiple instances and standalone operation.
- Provides REST/WebSocket synchronization, certificate management, traffic reporting, a CLI and systemd integration.

This repository contains source code and release artifacts. A published build is not, by itself, a guarantee that every protocol, client, NAT/LXC environment or production deployment has been validated. Review the release notes and compatibility documentation before upgrading.

## Install or upgrade

1. Select the intended version from the [releases page](https://github.com/dockerps13/xbos-life-Clean-/releases).
2. Read that release's notes and verify its `SHA256SUMS`.
3. Review the installer and back up the existing installation before upgrading.
4. Keep panel URLs, machine identifiers, API tokens, database credentials, private keys and production endpoints in protected runtime configuration. Do not commit real values to this repository.

The installer does not automatically migrate a panel, database or existing credentials. Follow the [deployment guide](docs/deployment.md) and use a maintenance window.

## Operating checks

```bash
xboard-node -v
systemctl is-active xboard-node
ss -lntup
journalctl -u xboard-node -n 60 --no-pager
```

## Technical documentation

- [Deployment, backups and rollback](docs/deployment.md)
- [Maintenance](docs/maintenance.md)
- [Hysteria2/TUIC latency and TCP probe](docs/quic-latency-v103.md)
- [ACME certificate recovery and rate limits](docs/acme-rate-limit-recovery.md)
- [DNS provider configuration](docs-dns-providers.md)
- [Custom routes](docs-custom-routes.md) · [Custom outbounds](docs-custom-outbounds.md) · [Auto-kernel notes](docs-autokernel.md)
- Optional panel integration examples: [device snapshots](integrations/xboard-device-snapshots/README.md), [idempotent billing](integrations/xboard-idempotent/README.md), [panel compatibility](integrations/xboard-panel-compat/README.md)

## Development

```bash
go test -tags "with_quic with_utls with_wireguard with_acme with_clash_api" ./...
make build-linux build-linux-arm64
bash tests/installer-safety.sh
```

A successful build or unit test does not establish production compatibility. Consult the release notes for the exact commit and platforms tested.

## Licensing and attribution

Retain the root project license and all applicable third-party license, copyright and attribution notices. See [LICENSE](LICENSE) and [third-party notices](THIRD_PARTY_NOTICES.md). The presence of a license file is not a legal determination that every combined binary or redistribution scenario is permitted; review the relevant component licenses before redistributing binaries.
