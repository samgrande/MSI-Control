#!/usr/bin/env bash
# Remove the installed MControlCenter application and its msi-ec DKMS module.
#
#   sudo ./uninstall.sh
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: run this script with sudo" >&2
    exit 1
fi

"$ROOT/packaging/linux/uninstall-app.sh"

if [[ -f "$ROOT/msi-ec/Makefile" ]] && command -v dkms >/dev/null 2>&1; then
    echo "==> Uninstalling the msi-ec DKMS module"
    ( cd "$ROOT/msi-ec" && make dkms-uninstall ) || true
    modprobe -r msi_ec 2>/dev/null || true
    depmod -a
fi
