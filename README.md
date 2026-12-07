# NetWatch RISC-V64

**Native Build by GROTAXE**

A static Linux RISC-V64 distribution of NetWatch,
a terminal-based network monitoring and diagnostics
application originally developed by Matt Hartley
and contributors.

This independent distribution focuses on native
RISC-V execution, portable static linking, dependency
security, transparent build procedures and compatibility
with RISC-V single-board computers.

## Release

- Distribution version: v1.0.0-rv64.1
- Upstream NetWatch version: 1.0.0
- Architecture: RV64GC / LP64D
- Target: riscv64gc-unknown-linux-musl
- Binary size: approximately 12.67 MiB
- Distribution format: single static executable

Release: v1.0.0-rv64.1.

## Features

- Native Linux RISC-V64 execution.
- Terminal-based network monitoring and diagnostics.
- Full, Lite and Dense interface modes.
- Live packet capture through embedded libpcap.
- Headless daemon mode.
- Prometheus metrics.
- eBPF-enabled build with socket polling fallback.
- Embedded auditable Rust dependency metadata.
- No dynamic GLIBC or libpcap dependency.

## Compatibility

| Environment | Validation |
|---|---|
| Orange Pi RV2 / Ubuntu 24.04.5 LTS | Native execution and live capture |
| Debian 13.8 | Native-architecture container smoke test |
| Alpine Linux 3.23.8 | Native-architecture container smoke test |

See [Compatibility](docs/COMPATIBILITY.md) for limitations.

## Performance

Measured on an Orange Pi RV2 with a Ky X1 processor
running at 1.6 GHz and 8 GB of installed RAM.

| Metric | Result |
|---|---:|
| Binary size | 12.67 MiB |
| Median version command latency | 6.31 ms |
| Median doctor command latency | 18.23 ms |
| Full TUI median peak RSS | 15.82 MiB |
| Lite TUI median peak RSS | 15.68 MiB |

See [Benchmarks](docs/BENCHMARKS.md) for methodology
and interpretation.

## Installation

The distribution provides a user-level installer,
uninstaller and release verification tools.

- SHA256 verification before installation.
- Interactive confirmation.
- Custom installation directory support.
- Protection against overwriting existing executables.
- No automatic root or system configuration changes.

See the [Installation Guide](docs/INSTALL.md)
for download, verification, installation and removal.

## Quick start

After obtaining and verifying the release executable:

~~sh
chmod +x netwatch
./netwatch --version
./netwatch doctor
./netwatch --demo
./netwatch --demo --lite
~~

Live packet capture requires appropriate operating-system
permissions. Review the upstream documentation before
granting elevated privileges.

## Documentation

- [Compatibility](docs/COMPATIBILITY.md)
- [Benchmarks](docs/BENCHMARKS.md)
- [Validation](docs/VALIDATION.md)
- [Security](SECURITY.md)
- [Installation guide](docs/INSTALL.md)
- [Building from source](docs/BUILD.md)
- [Build configuration](build-lock.toml)
- [Contributing](CONTRIBUTING.md)

## Upstream

Original project:
https://github.com/matthart1983/netwatch

Original application development:
Matt Hartley and contributors.

RISC-V64 build engineering, validation, packaging
and distribution: GROTAXE.

This is an independent distribution and is not
an official upstream release.

## License

Original GROTAXE contributions are licensed under MIT.

NetWatch and NetWatch SDK retain their original
copyright and license notices.

Third-party components remain subject to their
respective licenses.

See LICENSE, NOTICE, THIRD-PARTY-NOTICES.md,
SOURCE-CODE-NOTICE.md and LICENSES/.
