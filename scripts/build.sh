#!/usr/bin/env bash

set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TOOLS="$REPO/scripts/toolchain"

CHECK_ONLY=0

if [[ "${1:-}" == "--check" ]]; then
    CHECK_ONLY=1
    shift
fi

if (( $# > 1 )); then
    echo "Usage: $0 [--check] [build-directory]" >&2
    exit 2
fi

WORK="$(realpath -m -- "${1:-$REPO/build}")"
JOBS="${NETWATCH_JOBS:-2}"

[[ "$JOBS" =~ ^[1-9][0-9]*$ ]] || {
    echo "Invalid NETWATCH_JOBS value" >&2
    exit 2
}

for cmd in \
    python3 git rustup cargo-auditable \
    curl tar make pkg-config sha256sum realpath readelf file
do
    command -v "$cmd" >/dev/null || {
        echo "Missing required tool: $cmd" >&2
        exit 1
    }
done

CONFIG="$(python3 - "$REPO/build-lock.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as f:
    c = tomllib.load(f)

for value in (
    c["upstream"]["repository"],
    c["upstream"]["commit"],
    c["toolchain"]["rust"],
    c["toolchain"]["zig"],
    c["toolchain"]["cargo_auditable"],
    c["toolchain"]["target"],
    c["libpcap"]["version"],
    c["dependencies"]["lockfile_sha256"],
    c["ebpf"]["object_sha256"],
    c["ebpf"]["sdk_version"]
):
    print(value)
PY
)"

mapfile -t VALUES <<< "$CONFIG"

test "${#VALUES[@]}" -eq 10

UPSTREAM="${VALUES[0]}"
COMMIT="${VALUES[1]}"
RUST="${VALUES[2]}"
ZIG_VERSION="${VALUES[3]}"
AUDITABLE="${VALUES[4]}"
TARGET="${VALUES[5]}"
PCAP_VERSION="${VALUES[6]}"
LOCK_SHA="${VALUES[7]}"
BPF_SHA="${VALUES[8]}"
SDK_VERSION="${VALUES[9]}"

test "$TARGET" = "riscv64gc-unknown-linux-musl"

NETWATCH_ZIG="$(command -v "${NETWATCH_ZIG:-zig}")"
NETWATCH_ZIG="$(realpath -- "$NETWATCH_ZIG")"

export NETWATCH_ZIG
export NETWATCH_JOBS="$JOBS"

test "$("$NETWATCH_ZIG" version)" = "$ZIG_VERSION"

rustup run "$RUST" rustc --version

rustup target list --installed --toolchain "$RUST" \
    | grep -Fx "$TARGET"

AUDITABLE_BIN="$(command -v cargo-auditable)"
AUDITABLE_ROOT="$(dirname "$(dirname "$AUDITABLE_BIN")")"

rustup run "$RUST" cargo install --list \
    --root "$AUDITABLE_ROOT" \
    | grep -Fx "cargo-auditable v$AUDITABLE:"

printf '%s  %s\n' "$LOCK_SHA" "$REPO/Cargo.lock" \
    | sha256sum -c -

for wrapper in \
    riscv64-linux-musl-gcc \
    riscv64-musl-cargo-cc \
    riscv64-linux-musl-ar \
    riscv64-linux-musl-ranlib
do
    test -x "$TOOLS/$wrapper"
done

for path in "$REPO" "$WORK" "$HOME"; do
    if [[ "$path" =~ [[:space:]] ]]; then
        echo "Whitespace in build paths is not supported." >&2
        exit 1
    fi
done

echo "========== NETWATCH RISC-V64 BUILD =========="
echo "Upstream commit: $COMMIT"
echo "Target: $TARGET"
echo "Rust: $RUST"
echo "Zig: $ZIG_VERSION"
echo "cargo-auditable: $AUDITABLE"
echo "libpcap: $PCAP_VERSION"
echo "Jobs: $JOBS"

"$REPO/scripts/build-libpcap.sh" --check "$WORK"

if (( CHECK_ONLY )); then
    echo "BUILD PREFLIGHT: PASS"
    echo "Compilation: NO"
    exit 0
fi

# Build execution

if [[ -n "${NETWATCH_LIBPCAP_ARCHIVE:-}" ]]; then
    NETWATCH_LIBPCAP_ARCHIVE="$(realpath -- "$NETWATCH_LIBPCAP_ARCHIVE")"
    export NETWATCH_LIBPCAP_ARCHIVE
fi

mkdir -p "$WORK"

RUN="$(mktemp -d "$WORK/run.XXXXXXXX")"

SOURCE="$RUN/source"
PREFIX="$RUN/libpcap/install/$PCAP_VERSION"

export CARGO_HOME="$RUN/cargo-home"
export CARGO_TARGET_DIR="$RUN/target"
export TMPDIR="$RUN/tmp"

export ZIG_GLOBAL_CACHE_DIR="$RUN/zig-global-cache"
export ZIG_LOCAL_CACHE_DIR="$RUN/zig-local-cache"

mkdir -p "$TMPDIR" "$CARGO_HOME"

export GIT_TERMINAL_PROMPT=0
export GIT_PAGER=cat

echo "========== UPSTREAM SOURCE =========="

git init "$SOURCE"

git -C "$SOURCE" fetch \
    --depth=1 --no-tags "$UPSTREAM" "$COMMIT"

git -C "$SOURCE" checkout --detach FETCH_HEAD

test "$(git -C "$SOURCE" rev-parse HEAD)" = "$COMMIT"

cp -- "$REPO/Cargo.lock" "$SOURCE/Cargo.lock"

cd "$SOURCE"

echo "========== STATIC LIBPCAP =========="

"$REPO/scripts/build-libpcap.sh" "$RUN"

test -s "$PREFIX/lib/libpcap.a"

echo "========== BUILD ENVIRONMENT =========="

export CARGO_TARGET_RISCV64GC_UNKNOWN_LINUX_MUSL_LINKER="$TOOLS/riscv64-linux-musl-gcc"

export CC_riscv64gc_unknown_linux_musl="$TOOLS/riscv64-musl-cargo-cc"

export AR_riscv64gc_unknown_linux_musl="$TOOLS/riscv64-linux-musl-ar"

export LIBPCAP_LIBDIR="$PREFIX/lib"
export LIBPCAP_VER="$PCAP_VERSION"

export PKG_CONFIG_PATH="$PREFIX/lib/pkgconfig"
export PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig"
export PKG_CONFIG_ALL_STATIC=1
export PKG_CONFIG_ALLOW_CROSS=1

export CARGO_PROFILE_RELEASE_DEBUG=0
export CARGO_PROFILE_RELEASE_STRIP=symbols

unset RUSTFLAGS CARGO_ENCODED_RUSTFLAGS
unset RUSTC_WRAPPER RUSTC_WORKSPACE_WRAPPER

export CARGO_TARGET_RISCV64GC_UNKNOWN_LINUX_MUSL_RUSTFLAGS="-C target-feature=+crt-static -C link-self-contained=no --remap-path-prefix=$WORK=/build/netwatch-riscv64 --remap-path-prefix=$HOME=/build/user"

export CFLAGS_riscv64gc_unknown_linux_musl="-g0 -ffile-prefix-map=$WORK=/build/netwatch-riscv64 -fdebug-prefix-map=$WORK=/build/netwatch-riscv64 -fmacro-prefix-map=$WORK=/build/netwatch-riscv64 -ffile-prefix-map=$HOME=/build/user"

echo "========== DEPENDENCY PREPARATION =========="

rustup run "$RUST" cargo metadata \
    --locked \
    --no-default-features \
    --features ebpf \
    --filter-platform "$TARGET" \
    --format-version 1 > "$RUN/metadata.json"

BPF_OBJECT="$(python3 - "$RUN/metadata.json" "$SDK_VERSION" <<'PY'
import sys
import json
from pathlib import Path

metadata = json.loads(Path(sys.argv[1]).read_text())

sdk = next(
    p for p in metadata["packages"]
    if p["name"] == "netwatch-sdk"
    and p["version"] == sys.argv[2]
)

print(
    Path(sdk["manifest_path"]).parent
    / "pre-built/netwatch_sdk_ebpf.o"
)
PY
)"

printf '%s  %s\n' "$BPF_SHA" "$BPF_OBJECT" \
    | sha256sum -c -

echo "========== COMPILE NETWATCH =========="

time nice -n 10 rustup run "$RUST" cargo auditable build \
    --release \
    --locked \
    --target "$TARGET" \
    --no-default-features \
    --features ebpf \
    --bin netwatch \
    --jobs "$JOBS"

BIN="$CARGO_TARGET_DIR/$TARGET/release/netwatch"

test -s "$BIN"

printf '%s  %s\n' "$LOCK_SHA" "$SOURCE/Cargo.lock" \
    | sha256sum -c -

echo "========== ELF VALIDATION =========="

file "$BIN"
readelf -h "$BIN"

if readelf -lW "$BIN" | grep 'INTERP' >/dev/null; then
    echo "FAIL: dynamic interpreter detected" >&2
    exit 1
fi

if readelf -d "$BIN" | grep '(NEEDED)' >/dev/null; then
    echo "FAIL: dynamic dependency detected" >&2
    exit 1
fi

python3 - "$BIN" "$BPF_OBJECT" <<'PY'
import sys
import struct
from pathlib import Path

binary = Path(sys.argv[1]).read_bytes()
bpf = Path(sys.argv[2]).read_bytes()

assert binary[:6] == b"\x7fELF\x02\x01"
assert struct.unpack_from("<H", binary, 18)[0] == 243
assert bpf in binary

print("RISC-V ELF: PASS")
print("Embedded eBPF: PASS")
PY

readelf -SW "$BIN" | grep -F '.dep-v0'

mkdir "$RUN/dist"

install -m 0755 "$BIN" "$RUN/dist/netwatch"

(
    cd "$RUN/dist"
    sha256sum netwatch > SHA256SUMS
    sha256sum -c SHA256SUMS
)

echo "========== BUILD RESULT =========="
echo "Output: $RUN/dist/netwatch"
echo "Installation: NO"
echo "NETWATCH BUILD: COMPLETE"
