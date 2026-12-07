#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

RELEASE="v1.0.0-rv64.1"
EXPECTED_SHA="d831fe57b57d5723b79566a5472ded5b59a33954bc4ef7e76c94d0c45cf8179a"

DEST="$HOME/.local/bin"
ASSUME_YES=0

usage() {
    echo "Usage: $0 [--bin-dir DIR] [--yes]"
}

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
        --help)
            usage
            exit 0
            ;;
        *)
            usage
            exit 2
            ;;
    esac
done

echo "======================================================="
echo "NetWatch RISC-V64 Uninstaller $RELEASE by GROTAXE"
echo "======================================================="

if (( EUID == 0 )); then
    echo "[FAIL] Run without sudo." >&2
    exit 1
fi

DEST="$(realpath -m -- "$DEST")"

TARGET="$DEST/netwatch"
RECEIPT="$DEST/.netwatch-grotaxe-install"

validate_installation() {
    if [[ ! -f "$RECEIPT" || -L "$RECEIPT" || ! -O "$RECEIPT" ]]; then
        echo "[BLOCKED] Valid installation record not found." >&2
        exit 1
    fi

    if [[ ! -f "$TARGET" || -L "$TARGET" || ! -O "$TARGET" ]]; then
        echo "[BLOCKED] Invalid installed executable." >&2
        exit 1
    fi

    if ! cmp -s "$RECEIPT" <(
        printf 'release=%s\nsha256=%s\n' \
            "$RELEASE" "$EXPECTED_SHA"
    ); then
        echo "[BLOCKED] Installation record mismatch." >&2
        exit 1
    fi

    "$SCRIPT_DIR/verify.sh" "$TARGET"
}

validate_installation

echo "[PASS] Installation record verified."
echo
echo "Executable to remove: $TARGET"
echo "Configuration removal: NO"
echo "User data removal: NO"
echo "System changes: NO"

if (( ! ASSUME_YES )); then
    read -r -p "Proceed with removal? [y/N]: " ANSWER
    case "$ANSWER" in
        y|Y|yes|YES) ;;
        *)
            echo "Removal cancelled."
            exit 0
            ;;
    esac
fi

validate_installation

rm -- "$TARGET"
rm -- "$RECEIPT"

echo
echo "[PASS] NetWatch executable removed."
echo "[PASS] Installation record removed."
echo "[PASS] Uninstallation complete."
echo "User data preserved: YES"
