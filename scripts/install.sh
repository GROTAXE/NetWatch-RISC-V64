#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

RELEASE="v1.0.0-rv64.1"
DEST="$HOME/.local/bin"
ASSUME_YES=0

usage() {
    echo "Usage: $0 <netwatch-binary> [--bin-dir DIR] [--yes]"
}

if [[ $# -eq 0 ]]; then
    usage
    exit 2
fi

if [[ "$1" == "--help" ]]; then
    usage
    exit 0
fi

BIN="$1"
shift

while (( $# )); do
    case "$1" in
        --bin-dir)
            (( $# >= 2 )) || exit 2
            DEST="$2"
            shift 2
            ;;
        --yes)
            ASSUME_YES=1
            shift
            ;;
        *)
            usage
            exit 2
            ;;
    esac
done

echo "====================================================="
echo "NetWatch RISC-V64 Installer $RELEASE by GROTAXE"
echo "====================================================="

if [[ "$(uname -s)" != "Linux" || "$(uname -m)" != "riscv64" ]]; then
    echo "[FAIL] Linux RISC-V64 is required." >&2
    exit 1
fi

if (( EUID == 0 )); then
    echo "[FAIL] Run this installer without sudo." >&2
    exit 1
fi

"$SCRIPT_DIR/verify.sh" "$BIN"

DEST="$(realpath -m -- "$DEST")"

TARGET="$DEST/netwatch"
RECEIPT="$DEST/.netwatch-grotaxe-install"

if [[ -e "$TARGET" || -L "$TARGET" ]]; then
    echo "[BLOCKED] An existing netwatch file was found." >&2
    echo "Existing installation will not be overwritten."
    exit 1
fi

if [[ -e "$RECEIPT" || -L "$RECEIPT" ]]; then
    echo "[BLOCKED] An existing installation record was found." >&2
    exit 1
fi

echo
echo "Installation target: $TARGET"
echo "System configuration changes: NO"
echo "Automatic privilege changes: NO"

if (( ! ASSUME_YES )); then
    read -r -p "Proceed with installation? [y/N]: " ANSWER
    case "$ANSWER" in
        y|Y|yes|YES) ;;
        *)
            echo "Installation cancelled."
            exit 0
            ;;
    esac
fi

umask 077

mkdir -p -- "$DEST"

TEMP="$(mktemp -d "$DEST/.netwatch-install.XXXXXXXX")"

cleanup() {
    rm -rf -- "$TEMP"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

install -m 0755 -- "$BIN" "$TEMP/netwatch"

"$SCRIPT_DIR/verify.sh" "$TEMP/netwatch"

DIGEST="$(sha256sum < "$TEMP/netwatch")"
DIGEST="${DIGEST%% *}"

printf 'release=%s\nsha256=%s\n' \
    "$RELEASE" "$DIGEST" > "$TEMP/receipt"

ln -T -- "$TEMP/receipt" "$RECEIPT"

if ! ln -T -- "$TEMP/netwatch" "$TARGET"; then
    if [[ "$RECEIPT" -ef "$TEMP/receipt" ]]; then
        rm -- "$RECEIPT"
    fi

    echo "[FAIL] Installation could not be completed." >&2
    exit 1
fi

echo
echo "[PASS] Installation complete."
echo "Installed executable: $TARGET"
echo "Installation record: $RECEIPT"
echo
echo "Run: $TARGET --version"
echo "Run: $TARGET doctor"
echo "Run: $TARGET --demo"

case ":$PATH:" in
    *":$DEST:"*) ;;
    *)
        echo
        echo "[INFO] Installation directory is not on PATH."
        echo "Add it manually if desired."
        ;;
esac
