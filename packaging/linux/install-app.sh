#!/usr/bin/env bash
# Install a previously built MSI Control (Linux).
#
#   ./packaging/linux/build.sh
#   sudo ./packaging/linux/install-app.sh
#
# Environment:
#   BUILD_DIR   build directory (default: ./build)
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
BUILD_DIR=${BUILD_DIR:-"$ROOT/build"}
SRC="$ROOT/msi-control-src"

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: run this script with sudo" >&2
    exit 1
fi

if [[ ! -x "$BUILD_DIR/msi-control" || ! -x "$BUILD_DIR/helper/msi-control-helper" ]]; then
    echo "ERROR: $BUILD_DIR does not contain a built app." >&2
    echo "Run ./packaging/linux/build.sh first." >&2
    exit 1
fi

echo "==> Installing MSI Control"
install -Dm755 "$BUILD_DIR/msi-control" /usr/bin/msi-control
install -Dm755 "$BUILD_DIR/helper/msi-control-helper" /usr/libexec/msi-control-helper

install -Dm644 "$SRC/resources/msi-control.desktop" \
    /usr/share/applications/msi-control.desktop
install -Dm644 "$SRC/resources/msi-control.svg" \
    /usr/share/icons/hicolor/scalable/apps/msi-control.svg

install -Dm644 "$SRC/src/helper/mcontrolcenter-helper.conf" \
    /usr/share/dbus-1/system.d/mcontrolcenter-helper.conf
install -Dm644 "$SRC/src/helper/mcontrolcenter.helper.service" \
    /usr/share/dbus-1/system-services/mcontrolcenter.helper.service

# Refresh desktop/app menus and make D-Bus pick up the new policy.
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database -q /usr/share/applications 2>/dev/null || true
fi
if command -v dbus-send >/dev/null 2>&1; then
    dbus-send --system --type=signal / org.freedesktop.DBus.ReloadConfig \
        >/dev/null 2>&1 || true
fi

# Remove an old per-user shortcut left by earlier installers.
if [[ -n ${SUDO_USER:-} ]]; then
    rm -f "/home/$SUDO_USER/.local/share/applications/msi-control.desktop" \
          "/home/$SUDO_USER/.local/share/applications/mcontrolcenter.desktop"
fi

echo "==> Installed. Launch 'MSI Control' from your app menu"
echo "    or run: msi-control"
