# Linux platform, NAT VPS and LXC deployment support

**v1.0.5 candidate documentation.** The current release binaries are Linux amd64/arm64, built with `CGO_ENABLED=0`. OS family and CPU architecture are different compatibility axes. **Not all Linux kernels, containers or protocols are guaranteed to work**; the distribution's systemd installer requires a running systemd PID 1.

## Supported packaging levels

| Environment | Binary | install.sh | Notes |
| --- | --- | --- | --- |
| Debian 11/12/13, Ubuntu LTS (amd64/arm64) VM | candidate | systemd-only | Verify kernel and certificate access |
| RHEL / Rocky / AlmaLinux / CentOS Stream / Fedora (amd64/arm64) VM | candidate | systemd-only | RPM command may be dnf or yum; SELinux/firewalld may require site policy |
| Older CentOS 7 (amd64) | **not certified** | **not certified** | EOL distribution; static Go does not guarantee old kernel, DNS, TLS or cryptographic behavior |
| Alpine (amd64/arm64) | candidate | **no, unless systemd really runs** | Binary is CGO-disabled; OpenRC/other supervisor is operator-managed |
| NAT VPS / shared IPv4 | candidate | if systemd | Public forwarded port and private internal listening port are distinct; requires provider mapping |
| LXC with systemd and allowed sockets | candidate | conditional | Host admin controls capabilities; no TUN/NET_ADMIN requirement for ordinary proxy listeners, unless enabled features require them |
| LXC without systemd / OpenRC / runit | candidate | **no** | Use reviewed standalone binary and configured process supervisor; installer must fail early |
| OpenVZ-like/other managed containers | unverified | conditional | Kernel and socket restrictions vary by host |
| Windows/macOS | not this release | no | Node Linux release only; no native packages |
| Linux 386/armv7/loong64 | not built | no | Must add supported Go/cross build + real tests before claiming support |

`candidate` means intended platform, **not** a tested certification. Add CI or staging PASS evidence per platform.

## Read-only host inspection

```bash
bash scripts/host-compat-preflight.sh
```

Records OS, CPU arch, virtualization type, init availability, TUN and local IPv4. Does not download, modify configuration, reload firewall, or stop nodes. Internet-facing IP, NAT mapping and port-forwarding rules are not knowable from the guest alone.

## NAT VPS setup example (provider values only)

Example: provider grants public IPv4 `203.0.113.9` port `30543` TCP and UDP mapped to guest `10.0.0.7:15443` TCP and UDP.

1. Configure inbound **listen** at `0.0.0.0:15443` (or guest accessible interface) on the node.
2. Configure subscription/panel **advertised server address** to `203.0.113.9` (or a hostname resolving to it) and **advertised public port** to `30543`; ensure your panel supports external/internal port separation. Merely changing DNS never rewrites ports.
3. Confirm provider NAT rules independently for TCP and UDP. Hysteria2/TUIC require UDP forwarding, and any TCP ping probe needs TCP forwarding too.
4. Ensure the TLS SNI/certificate hostname matches the actual client hostname; never assume the NAT host can complete HTTP-01 ACME challenges when public 80/443 are unavailable. Use pre-provisioned certificates or supported DNS-01 where appropriate.
5. Test a real client **from outside** the guest/provider private network. A local `ss` listener or TCP port check cannot confirm external NAT forwarding.
6. Avoid `--network=host` assumptions and reserved public port 443 if the NAT provider assigned high ports.

The public example addresses above are RFC 5737 documentation-only, not usable endpoints. A single public IPv4 with multiple private guests needs distinct external mappings.

## LXC setup

- Check the distro and init with the preflight. For systemd LXC, first confirm `systemctl is-system-running` and that the container is allowed to create TCP/UDP sockets and write its private config directory. The systemd installer currently installs under `/etc/xboard-node`, `/usr/local/bin` and `/etc/systemd/system`; root inside the container may still lack host capabilities.
- For non-systemd LXC, **do not** run `install.sh`: it deliberately exits. Instead obtain verified `xboard-node-linux-amd64` or `-arm64` and matching `SHA256SUMS` from one owner-controlled Release, prepare the same reviewed config/credentials as a supported systemd machine, and execute it as `xboard-node -c /path/to/config.yml` under your chosen supervisor. Keep configuration readable only by the service account.
- In unprivileged LXC, avoid assuming `/dev/net/tun`, `CAP_NET_ADMIN`, `iptables`, `nftables`, sysctl writes, privileged binds or system-wide network changes work. Ordinary user-space proxy listeners on high ports may work without these capabilities.
- Verify file descriptor limit, UDP receive buffers and container memory quota, particularly for QUIC and large concurrency. The host may refuse sysctl changes; do not disable container security to work around them.
- For low-memory machines, configure Go memory ceilings carefully and reduce protocol concurrency until tested; a swap-free 2 GB VPS should not start at 4,000 concurrent clients.


## Non-systemd LXC/NAT foreground launcher (v1.0.5 candidate)

The candidate bundle now includes `run-foreground.sh` alongside the node executables, and its arguments are tested in `tests/v105-foreground-runner.sh`. This is an **alternative to**, not a replacement for, the systemd installer. It neither installs a service nor creates panel credentials.

1. Download the correct Linux executable, runner and `SHA256SUMS` from the **same approved distribution**; verify hashes before execution. The candidate Actions artifact is not a production Release.
2. Provision the node YAML and credential environment using the deployment's documented secure method (0600 permissions; never paste secrets into logs or put them in shell command arguments). Ensure the config refers to **internal listening ports** available in the container.
3. Execute as an appropriate non-root user with a suitable supervisor:

```bash
bash ./run-foreground.sh --binary /opt/xboard-node/xboard-node-linux-amd64 --config /etc/xboard-node/config.yml
```

Replace the binary path with `xboard-node-linux-arm64` on ARM64. Do not run this on a host already serving production listeners with the same ports. Provide secrets using the service account's secured environment, following the relevant node config format. The foreground script uses `exec`, allowing your OpenRC/runit/s6 supervisor to own the process and deliver exit and stop signals.

This runner **does not** validate forwarded public ports, LXC device capabilities, or live authenticated protocol traffic. Test those from an external client before advertising compatibility.

## Release requirements before claiming universal support

- Build and checksum `linux/amd64` and `linux/arm64` with `CGO_ENABLED=0` in CI.
- Exercise read-only host detection in container-like and systemd-like scenarios; verify installer rejects non-systemd safely.
- Real smoke tests on Debian/Ubuntu, an RPM-family VM, and both LXC init variants when claiming those variants.
- NAT: real client test via mapped external TCP and UDP ports, and certificate renewal path.
- Freeze source with owner-controlled dependencies and compliant licenses; preserve the SHA256 manifest and release commit.

The distribution cannot override NAT provider mappings or LXC host restrictions. No installer can make those universally compatible without host cooperation.
