# Building NetWatch for Linux RISC-V64

Distribution: v1.0.0-rv64.1.

## Overview

The build system prepares a statically linked Linux
RISC-V64 executable using the pinned upstream source,
Rust dependency lockfile, Zig toolchain and libpcap.

Build parameters are defined in build-lock.toml.

The build scripts do not install system packages,
modify kernel settings or require root privileges.

## Requirements

- Linux build environment.
- Bash.
- Python 3.11 or newer.
- Git.
- Rustup.
- GNU Make and standard build utilities.
- pkg-config.
- curl and tar.
- GNU coreutils.
- binutils, including readelf.
- file.
- A suitable host C toolchain for installing Rust tools.

Additional source-generation tools such as flex and
bison may be required by the libpcap build environment.

## Toolchain versions

| Component | Version |
|---|---|
| Rust | 1.95.0 |
| Zig | 0.15.2 |
| cargo-auditable | 0.7.7 |
| libpcap | 1.11.1 |
| Target | riscv64gc-unknown-linux-musl |
| ABI | LP64D |

## Rust toolchain preparation

~~sh
rustup toolchain install 1.95.0
rustup target add \
    --toolchain 1.95.0 \
    riscv64gc-unknown-linux-musl

rustup run 1.95.0 cargo install \
    cargo-auditable \
    --version '=0.7.7' \
    --locked
~~

Install Zig 0.15.2 for your build host using the
official distribution and verify its published
checksum.

https://ziglang.org/download/

Ensure zig and cargo-auditable are available on PATH.

## Build preflight

Run from the root of this repository:

~~sh
./scripts/build.sh --check
~~

The preflight checks required tools, pinned versions,
compiler wrappers and the dependency lockfile.

It does not compile NetWatch or libpcap.

## Native build

~~sh
NETWATCH_JOBS=4 ./scripts/build.sh
~~

A separate working directory is created for each build.

The build script fetches the pinned upstream revision,
applies the supplied Cargo.lock, builds static libpcap
and compiles NetWatch with auditable dependency metadata.

Network access is required to obtain source code and
dependencies that are not supplied locally.

The resulting executable and its SHA256 checksum are
placed in the build run's dist directory.

No automatic system installation is performed.

## Configuration

| Variable | Purpose |
|---|---|
| NETWATCH_JOBS | Parallel compilation jobs; default: 2 |
| NETWATCH_ZIG | Zig executable; default: zig on PATH |
| NETWATCH_LIBPCAP_ARCHIVE | Optional local libpcap source archive |

A custom build directory may be supplied as an argument
to scripts/build.sh.

Whitespace in build paths is not currently supported.
Each build uses a separate Cargo cache and target
directory.

## Static linking

The build uses Zig compiler wrappers, musl and static
libpcap integration.

The wrappers normalize target arguments passed by
Rust dependencies and preserve the RV64GC baseline.

Optional libpcap backends such as Bluetooth, USB,
RDMA and remote capture are disabled.

The resulting ELF is checked for dynamic dependencies,
the embedded eBPF object and auditable metadata.

## Validation

The original distribution was compiled natively on
an Orange Pi RV2 with a Ky X1 processor.

See COMPATIBILITY.md and VALIDATION.md for the tested
environments and runtime limitations.

A successful build does not replace functional tests,
dependency security auditing or license compliance review.

## Reproducibility

The build configuration pins the upstream revision,
Rust dependencies, toolchain versions and libpcap
source checksum.

Build paths are remapped to reduce disclosure of
local filesystem information.

The supplied public build scripts have passed syntax,
compiler-wrapper regression and native preflight tests.

Independent end-to-end execution of these scripts,
cross-compilation validation and byte-for-byte
reproducibility have not yet been established.
