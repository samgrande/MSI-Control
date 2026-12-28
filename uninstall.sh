#!/usr/bin/env bash
# Remove the installed MSI Control application and/or its msi-ec DKMS module.
#
#   sudo ./uninstall.sh                 # remove app and driver
#   sudo ./uninstall.sh --app-only      # remove only MSI Control
#   sudo ./uninstall.sh --driver-only   # remove only the msi-ec driver
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

usage() {
    cat <<'EOF'
Usage: sudo ./uninstall.sh [--app-only | --driver-only]

Without options, removes both the MSI Control application and the msi-ec
DKMS driver.
EOF
}

MODE='all'
case "${1:-}" in
    '')
        ;;
    --app-only)
        MODE='app'
        ;;
    --driver-only)
        MODE='driver'
        ;;
    -h|--help)
        usage
        exit 0
        ;;
    *)
        echo "ERROR: unknown option: $1" >&2
        usage >&2
        exit 1
        ;;
esac
if [[ $# -gt 1 ]]; then
    echo "ERROR: too many arguments" >&2
    usage >&2
    exit 1
fi

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: run this script with sudo" >&2
    exit 1
fi

case "$MODE" in
    all)
        "$ROOT/packaging/linux/uninstall-app.sh"
        if [[ -f "$ROOT/msi-ec/Makefile" ]] && command -v dkms >/dev/null 2>&1; then
            echo "==> Uninstalling the msi-ec DKMS module"
            ( cd "$ROOT/msi-ec" && make dkms-uninstall ) || true
            modprobe -r msi-ec 2>/dev/null || true
            depmod -a 2>/dev/null || true
        fi
        ;;
    app)
        "$ROOT/packaging/linux/uninstall-app.sh"
        ;;
    driver)
        if [[ -f "$ROOT/msi-ec/Makefile" ]] && command -v dkms >/dev/null 2>&1; then
            echo "==> Uninstalling the msi-ec DKMS module"
            ( cd "$ROOT/msi-ec" && make dkms-uninstall ) || true
            modprobe -r msi-ec 2>/dev/null || true
            depmod -a 2>/dev/null || true
        else
            echo "WARNING: msi-ec DKMS entry not removed (missing dkms or driver source)" >&2
        fi
        ;;
esac
