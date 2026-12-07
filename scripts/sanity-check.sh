#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

RELEASE="v1.0.0-rv64.1"

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <netwatch-binary>" >&2
    exit 2
fi

echo "======================================================="
echo "NetWatch RISC-V64 Sanity Check $RELEASE by GROTAXE"
echo "======================================================="

"$SCRIPT_DIR/verify.sh" "$1"

BIN="$(realpath -- "$1")"

echo "========== SYSTEM COMPATIBILITY =========="

test "$(uname -s)" = "Linux"
test "$(uname -m)" = "riscv64"
test -x "$BIN"

echo "[PASS] Linux RISC-V64"
echo "[PASS] Executable permissions"

echo "========== VERSION CHECK =========="

VERSION="$("$BIN" --version)"

test "$VERSION" = "netwatch 1.0.0"

echo "[PASS] $VERSION"

echo "========== DOCTOR =========="

"$BIN" doctor

echo
echo "[PASS] Doctor command completed."
echo "Live packet capture test: NOT PERFORMED"
echo "eBPF attachment test: NOT PERFORMED"
echo "NETWATCH SANITY CHECK: PASS"
