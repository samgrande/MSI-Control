#!/usr/bin/env bash
# Install a bundled MSI Control release: application + msi-ec DKMS driver.
#
#   sudo ./install.sh                 # install app and driver
#   sudo ./install.sh --app-only      # install only MSI Control
#   sudo ./install.sh --driver-only   # install only the msi-ec driver
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
APP_DIR="$SCRIPT_DIR/app"
DRIVER_DIR="$SCRIPT_DIR/driver/msi-ec"
DRIVER_INSTALLER="$SCRIPT_DIR/install-driver.sh"

BIN_PATH='/usr/bin/'
LIB_EXEC_PATH='/usr/libexec/'
SCALABLE_ICONS_PATH='/usr/share/icons/hicolor/scalable/apps/'
SHORTCUTS_PATH='/usr/share/applications/'
DBUS_SYSTEM_PATH='/usr/share/dbus-1/system.d/'
DBUS_SERVICES_PATH='/usr/share/dbus-1/system-services/'

APP_BIN='msi-control'
SVG_ICON='msi-control.svg'
SHORTCUT='msi-control.desktop'
HELPER_BIN='msi-control-helper'
DBUS_CONF='mcontrolcenter-helper.conf'
DBUS_SERVICE='mcontrolcenter.helper.service'

usage() {
    cat <<'EOF'
Usage: sudo ./install.sh [--app-only | --driver-only]

Without options, installs both the MSI Control application (including the
privileged D-Bus helper) and the bundled msi-ec kernel driver through DKMS.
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

install_app() {
    if [[ ! -x "$APP_DIR/$APP_BIN" || ! -x "$APP_DIR/$HELPER_BIN" ]]; then
        echo "ERROR: bundle is missing built application files in $APP_DIR" >&2
        exit 1
    fi

    echo "==> Installing MSI Control"
    install -vDm755 "$APP_DIR/$APP_BIN" "$BIN_PATH$APP_BIN"
    install -vDm755 "$APP_DIR/$HELPER_BIN" "$LIB_EXEC_PATH$HELPER_BIN"

    if [[ -n ${SUDO_USER:-} ]]; then
        rm -fv "/home/$SUDO_USER/.local/share/applications/$SHORTCUT"
    fi
    install -vDm644 "$APP_DIR/$SHORTCUT" "$SHORTCUTS_PATH$SHORTCUT"
    install -vDm644 "$APP_DIR/$SVG_ICON" "$SCALABLE_ICONS_PATH$SVG_ICON"
    install -vDm644 "$APP_DIR/$DBUS_CONF" "$DBUS_SYSTEM_PATH$DBUS_CONF"
    install -vDm644 "$APP_DIR/$DBUS_SERVICE" "$DBUS_SERVICES_PATH$DBUS_SERVICE"

    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database -q "$SHORTCUTS_PATH" 2>/dev/null || true
    fi
    if command -v dbus-send >/dev/null 2>&1; then
        dbus-send --system --type=signal / org.freedesktop.DBus.ReloadConfig \
            >/dev/null 2>&1 || true
    fi
}

install_driver() {
    if [[ ! -d "$DRIVER_DIR" || ! -f "$DRIVER_INSTALLER" ]]; then
        echo "ERROR: bundle is missing the msi-ec driver under $DRIVER_DIR" >&2
        exit 1
    fi

    echo "==> Installing msi-ec kernel driver"
    bash "$DRIVER_INSTALLER"
}

case "$MODE" in
    all)
        install_app
        install_driver
        ;;
    app)
        install_app
        ;;
    driver)
        install_driver
        ;;
esac

echo
echo "Installation was successful."
if [[ "$MODE" != 'driver' ]]; then
    echo "Launch 'MSI Control' from your application menu, or run: msi-control"
fi
