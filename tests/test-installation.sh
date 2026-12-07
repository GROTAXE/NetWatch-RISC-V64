#!/usr/bin/env bash

set -euo pipefail

REPO="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPTS="$REPO/scripts"

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <release-binary>" >&2
    exit 2
fi

BIN="$(realpath -- "$1")"
ORIGINAL_SHA="$(sha256sum < "$BIN")"

TEMP="$(mktemp -d)"
trap 'rm -rf -- "$TEMP"' EXIT

reject() {
    if "$@"; then
        echo "[FAIL] Unexpected command success" >&2
        exit 1
    fi
}

"$SCRIPTS/verify.sh" "$BIN"

echo "[PASS] Valid release verification"

cp "$BIN" "$TEMP/modified"

python3 - "$TEMP/modified" <<'PY'
import sys

with open(sys.argv[1], "r+b") as f:
    f.seek(1000)
    value = f.read(1)
    f.seek(1000)
    f.write(bytes([value[0] ^ 1]))
PY

reject "$SCRIPTS/verify.sh" "$TEMP/modified"

echo "[PASS] Modified binary rejection"

if [[ "$(uname -s)" != Linux || "$(uname -m)" != riscv64 ]]; then
    echo "[SKIP] Native installation requires Linux RISC-V64"
    exit 0
fi

if (( EUID == 0 )); then
    echo "[SKIP] Installation tests require a non-root user"
    exit 0
fi

DEST="$TEMP/bin"

export XDG_CONFIG_HOME="$TEMP/config"
export XDG_CACHE_HOME="$TEMP/cache"
export XDG_DATA_HOME="$TEMP/data"
export XDG_STATE_HOME="$TEMP/state"

"$SCRIPTS/install.sh" "$BIN" --bin-dir "$DEST" --yes

cmp "$BIN" "$DEST/netwatch"

echo "[PASS] Isolated installation"

reject "$SCRIPTS/install.sh" "$BIN" --bin-dir "$DEST" --yes

echo "[PASS] Overwrite protection"

"$SCRIPTS/sanity-check.sh" "$DEST/netwatch"

echo "[PASS] Native sanity check"

mkdir "$TEMP/foreign"
cp "$BIN" "$TEMP/foreign/netwatch"

reject "$SCRIPTS/uninstall.sh" --bin-dir "$TEMP/foreign" --yes

cmp "$BIN" "$TEMP/foreign/netwatch"

echo "[PASS] Foreign binary protection"

cp "$TEMP/modified" "$DEST/netwatch"

reject "$SCRIPTS/uninstall.sh" --bin-dir "$DEST" --yes

test -f "$DEST/netwatch"
test -f "$DEST/.netwatch-grotaxe-install"

echo "[PASS] Modified installation protection"

cp "$BIN" "$DEST/netwatch"

printf 'n\n' | "$SCRIPTS/uninstall.sh" --bin-dir "$DEST"

cmp "$BIN" "$DEST/netwatch"

echo "[PASS] Removal cancellation"

touch "$DEST/unrelated-file"

"$SCRIPTS/uninstall.sh" --bin-dir "$DEST" --yes

test ! -e "$DEST/netwatch"
test ! -e "$DEST/.netwatch-grotaxe-install"
test -f "$DEST/unrelated-file"

echo "[PASS] Safe uninstallation"
echo "[PASS] Unrelated file preservation"

test "$(sha256sum < "$BIN")" = "$ORIGINAL_SHA"

echo "[PASS] Original release unchanged"
echo "INSTALLATION TEST SUITE: PASS"
