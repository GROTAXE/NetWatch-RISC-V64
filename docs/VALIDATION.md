# Release Validation

Distribution: v1.0.0-rv64.1.

Validation dates: 2026-12-07 to 2026-12-08.

## Functional validation

| Test | Result |
|---|---|
| Native RISC-V64 execution | PASS |
| Static ELF inspection | PASS |
| Native and container smoke tests | 3/3 PASS |
| Network interface open/close | 4/4 PASS |
| Full and Lite demo TUI | PASS |
| Live TUI | PASS |
| Daemon execution | PASS |
| Prometheus metrics endpoint | PASS |
| Controlled TCP echo transactions | 80/80 PASS |
| Controlled UDP echo transactions | 80/80 PASS |
| Graceful daemon shutdown | PASS |
| Socket polling fallback in live TUI | CONFIRMED |

## Controlled traffic test

The live traffic test used an isolated Linux network
namespace and synthetic loopback traffic.

| Phase | Received counter delta | Decoded counter delta | Reported drops |
|---|---:|---:|---:|
| TCP | 1600 | 800 | 0 |
| UDP | 320 | 160 | 0 |
| Total | 1920 | 960 | 0 |

These are application-reported aggregate counters.
The difference between received and decoded counters
is not a measured packet-loss percentage.

No maximum-throughput or long-duration stress test
is claimed.

## Security validation

The RustSec binary audit completed successfully
on 2026-12-07 with no reported vulnerabilities
and one maintenance warning.

See SECURITY.md for scope and limitations.

## Outstanding validation

- Successful eBPF attachment on a compatible kernel.
- Accuracy of per-process attribution.
- Separate confirmation of the fallback in daemon mode.
- Independent build reproducibility.
