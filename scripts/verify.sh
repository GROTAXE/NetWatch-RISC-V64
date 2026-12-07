#!/usr/bin/env bash

set -euo pipefail

EXPECTED_SHA="d831fe57b57d5723b79566a5472ded5b59a33954bc4ef7e76c94d0c45cf8179a"
EXPECTED_SIZE=13282816
RELEASE="v1.0.0-rv64.1"

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <netwatch-binary>" >&2
    exit 2
fi

BIN="$1"

echo "========================================"
echo "  GROTAXE | NetWatch RISC-V64"
echo "  Release Verification"
echo "========================================"
echo "Release: $RELEASE"

if [[ ! -f "$BIN" || -L "$BIN" ]]; then
    echo "[FAIL] Expected a regular binary file." >&2
    exit 1
fi

ACTUAL_SIZE="$(stat -c '%s' -- "$BIN")"

if [[ "$ACTUAL_SIZE" != "$EXPECTED_SIZE" ]]; then
    echo "[FAIL] Binary size mismatch." >&2
    exit 1
fi

echo "[PASS] Binary size: $ACTUAL_SIZE bytes"

ACTUAL_SHA="$(sha256sum < "$BIN")"
ACTUAL_SHA="${ACTUAL_SHA%% *}"

if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then
    echo "[FAIL] SHA256 checksum mismatch." >&2
    exit 1
fi

echo "[PASS] SHA256 checksum"
echo "SHA256: $ACTUAL_SHA"
echo "[PASS] Release integrity verified."
echo "Binary execution: NO"
