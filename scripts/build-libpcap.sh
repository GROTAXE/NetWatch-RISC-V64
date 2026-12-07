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

WORK="${1:-$REPO/build}"
WORK="$(realpath -m -- "$WORK")"

JOBS="${NETWATCH_JOBS:-2}"

if [[ ! "$JOBS" =~ ^[1-9][0-9]*$ ]]; then
    echo "Invalid NETWATCH_JOBS value" >&2
    exit 2
fi

for cmd in python3 curl tar make sha256sum realpath; do
    command -v "$cmd" >/dev/null
done

CONFIG="$(python3 - "$REPO/build-lock.toml" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as f:
    config = tomllib.load(f)

print(config["libpcap"]["version"])
print(config["libpcap"]["source"])
print(config["libpcap"]["source_sha256"])
print(config["toolchain"]["zig"])
PY
)"

mapfile -t VALUES <<< "$CONFIG"

test "${#VALUES[@]}" -eq 4

VERSION="${VALUES[0]}"
URL="${VALUES[1]}"
EXPECTED_SHA="${VALUES[2]}"
ZIG_VERSION="${VALUES[3]}"

[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
[[ "$EXPECTED_SHA" =~ ^[a-f0-9]{64}$ ]]
[[ "$URL" == https://* ]]

NETWATCH_ZIG="$(command -v "${NETWATCH_ZIG:-zig}")"
NETWATCH_ZIG="$(realpath -- "$NETWATCH_ZIG")"

export NETWATCH_ZIG

test "$("$NETWATCH_ZIG" version)" = "$ZIG_VERSION"

ROOT="$WORK/libpcap"
PREFIX="$ROOT/install/$VERSION"
ARCHIVE="$ROOT/downloads/libpcap-$VERSION.tar.gz"

for wrapper in \
    riscv64-linux-musl-gcc \
    riscv64-linux-musl-ar \
    riscv64-linux-musl-ranlib
do
    test -x "$TOOLS/$wrapper"
done

verify_archive() {
    printf '%s  %s\n' "$EXPECTED_SHA" "$1" | sha256sum -c -
}

echo "========== LIBPCAP BUILD CONFIGURATION =========="
echo "libpcap: $VERSION"
echo "Zig: $ZIG_VERSION"
echo "Target: riscv64-linux-musl"
echo "Jobs: $JOBS"
echo "Linking: static"

if [[ -n "${NETWATCH_LIBPCAP_ARCHIVE:-}" ]]; then
    INPUT="$(realpath -- "$NETWATCH_LIBPCAP_ARCHIVE")"
    verify_archive "$INPUT"
fi

if (( CHECK_ONLY )); then
    echo "Configuration check: PASS"
    echo "Compilation: NO"
    exit 0
fi

if [[ -e "$PREFIX" ]]; then
    echo "Installation prefix already exists." >&2
    echo "Use a fresh build directory." >&2
    exit 1
fi

mkdir -p "$ROOT/downloads" "$ROOT/install"

if [[ -f "$ARCHIVE" ]]; then
    verify_archive "$ARCHIVE"
elif [[ -n "${NETWATCH_LIBPCAP_ARCHIVE:-}" ]]; then
    cp -- "$INPUT" "$ARCHIVE"
    verify_archive "$ARCHIVE"
else
    DOWNLOAD="$(mktemp "$ROOT/downloads/.libpcap.XXXXXXXX")"

    curl --fail --location --retry 3 \
        "$URL" -o "$DOWNLOAD"

    verify_archive "$DOWNLOAD"

    mv -- "$DOWNLOAD" "$ARCHIVE"
fi

SOURCE="$(mktemp -d "$ROOT/source.XXXXXXXX")"

tar -xzf "$ARCHIVE" -C "$SOURCE"

cd "$SOURCE/libpcap-$VERSION"

echo "========== CONFIGURE =========="

CC="$TOOLS/riscv64-linux-musl-gcc" \
AR="$TOOLS/riscv64-linux-musl-ar" \
RANLIB="$TOOLS/riscv64-linux-musl-ranlib" \
CFLAGS="-O2" \
LDFLAGS="-static" \
./configure \
    --host=riscv64-linux-musl \
    --prefix="$PREFIX" \
    --libdir="$PREFIX/lib" \
    --with-pcap=linux \
    --disable-shared \
    --disable-dbus \
    --disable-bluetooth \
    --disable-rdma \
    --disable-usb \
    --disable-remote \
    --without-libnl

echo "========== COMPILE =========="

make -j"$JOBS"

echo "========== INSTALL =========="

make install

test -s "$PREFIX/lib/libpcap.a"
test -s "$PREFIX/lib/pkgconfig/libpcap.pc"
test -f "$PREFIX/include/pcap/pcap.h"

echo "========== RESULT =========="

sha256sum "$PREFIX/lib/libpcap.a"

echo "Installation prefix: $PREFIX"
echo "STATIC LIBPCAP BUILD: COMPLETE"
