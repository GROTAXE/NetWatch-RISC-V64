# Compatibility

## Architecture

Linux RISC-V64, RV64GC instruction-set baseline,
LP64D ABI, little-endian ELF64.

The executable is statically linked using musl
and includes libpcap 1.11.1.

## Validated environments

| Environment | Architecture | Result |
|---|---|---|
| Ubuntu 24.04.5 LTS | riscv64 | Native execution and capture passed |
| Debian 13.8 | riscv64 | Container smoke test passed |
| Alpine 3.23.8 | riscv64 | Container smoke test passed |

Container validation covered version reporting and
the doctor command using the host kernel. It does
not constitute independent kernel validation.

## Hardware

Physical validation was performed on Orange Pi RV2,
with a Ky X1 processor and 8 GB of installed RAM.

Other RV64GC systems may be compatible but have
not yet been individually validated.

## Kernel limitations

The tested Linux kernel was 6.6.63-ky.

The tested kernel does not expose the required
kprobe event source for eBPF attachment.

Automatic fallback to socket polling was confirmed
during a live TUI session.

Successful eBPF attachment on another RISC-V kernel
and per-process attribution accuracy have not been
validated.

Landlock ABI 3 cannot provide the network restrictions
required by strict sandbox mode.

## Optional system utilities

Utilities such as ss, ip and ping may improve
the availability of certain diagnostic functions.

When ss is absent, NetWatch reports its available
/proc/net-based fallback.

Static linking does not imply that every optional
runtime function is independent of system utilities.
