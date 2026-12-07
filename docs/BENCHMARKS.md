# Performance Benchmarks

Distribution: v1.0.0-rv64.1

Measurement date: 2026-12-08.

## Test environment

| Parameter | Value |
|---|---|
| Hardware | Orange Pi RV2 |
| Processor | Ky X1, eight RISC-V cores |
| CPU frequency | Fixed at 1.6 GHz |
| Installed RAM | 8 GB |
| Operating system | Ubuntu 24.04.5 LTS |
| Kernel | Linux 6.6.63-ky |
| Binary size | 13,282,816 bytes |
| Terminal geometry | 140 x 45 |
| System load | Other services remained active |

## CLI latency

Seven measured executions per command, following
an excluded warm-up execution.

| Command | Median latency |
|---|---:|
| netwatch --version | 6.31 ms |
| netwatch doctor | 18.23 ms |

## Terminal interface

Three 20-second demo sessions per interface mode.
All six sessions completed successfully without
forced termination.

| Metric | Full | Lite |
|---|---:|---:|
| Median CPU usage | 22.654% | 23.071% |
| Median peak RSS | 15.816 MiB | 15.684 MiB |
| Maximum peak RSS | 16.105 MiB | 15.766 MiB |
| Successful runs | 3/3 | 3/3 |

CPU percentages are relative to one logical CPU,
with 100% representing one fully occupied core.

Peak RSS is maximum resident memory, not average
memory consumption or uniquely allocated memory.

The benchmark measures demo-mode rendering and
application overhead. It does not measure maximum
packet capture throughput or live network load.

The CLI version command latency is not equivalent
to full TUI startup latency.
