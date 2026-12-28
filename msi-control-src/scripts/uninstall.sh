#!/usr/bin/env bash
# Uninstall a bundled MSI Control release: application and/or msi-ec driver.
#
#   sudo ./uninstall.sh                 # remove app and driver
#   sudo ./uninstall.sh --app-only      # remove only MSI Control
#   sudo ./uninstall.sh --driver-only   # remove only the msi-ec driver
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
DRIVER_DIR="$SCRIPT_DIR/driver/msi-ec"

SHORTCUT='msi-control.desktop'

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

uninstall_app() {
    echo "==> Removing MSI Control"
    pkill -x msi-control 2>/dev/null || true
    pkill -x mcontrolcenter 2>/dev/null || true

    rm -fv /usr/bin/msi-control
    rm -fv /usr/bin/mcontrolcenter
    rm -fv /usr/libexec/msi-control-helper
    rm -fv /usr/libexec/mcontrolcenter-helper
    rm -fv "/usr/share/applications/$SHORTCUT"
    rm -fv /usr/share/applications/mcontrolcenter.desktop
    rm -fv /usr/share/icons/hicolor/scalable/apps/msi-control.svg
    rm -fv /usr/share/icons/hicolor/scalable/apps/mcontrolcenter.svg
    rm -fv /usr/share/dbus-1/system.d/mcontrolcenter-helper.conf
    rm -fv /etc/dbus-1/system.d/mcontrolcenter-helper.conf
    rm -fv /usr/share/dbus-1/system-services/mcontrolcenter.helper.service

    if [[ -n ${SUDO_USER:-} ]]; then
        rm -fv "/home/$SUDO_USER/.local/share/applications/$SHORTCUT"
        rm -fv "/home/$SUDO_USER/.local/share/applications/mcontrolcenter.desktop"
    fi
}

uninstall_driver() {
    if [[ ! -d "$DRIVER_DIR" ]]; then
        echo "WARNING: bundled msi-ec driver not found in $DRIVER_DIR; skipping" >&2
        return
    fi
    if ! command -v dkms >/dev/null 2>&1; then
        echo "WARNING: dkms is not installed; skipping msi-ec DKMS removal" >&2
        return
    fi

    echo "==> Removing msi-ec kernel driver"
    (
        cd "$DRIVER_DIR"
        make dkms-uninstall || true
    )
    modprobe -r msi-ec 2>/dev/null || true
    depmod -a 2>/dev/null || true
}

case "$MODE" in
    all)
        uninstall_app
        uninstall_driver
        ;;
    app)
        uninstall_app
        ;;
    driver)
        uninstall_driver
        ;;
esac

echo "Uninstall was successful."
