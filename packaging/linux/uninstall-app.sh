#!/usr/bin/env bash
# Remove the installed MControlCenter application (Linux).
#
#   sudo ./packaging/linux/uninstall-app.sh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: run this script with sudo" >&2
    exit 1
fi

pkill -x mcontrolcenter 2>/dev/null || true

rm -fv /usr/bin/mcontrolcenter
rm -fv /usr/libexec/mcontrolcenter-helper
rm -fv /usr/share/applications/mcontrolcenter.desktop
rm -fv /usr/share/icons/hicolor/scalable/apps/mcontrolcenter.svg
rm -fv /usr/share/dbus-1/system.d/mcontrolcenter-helper.conf
rm -fv /etc/dbus-1/system.d/mcontrolcenter-helper.conf
rm -fv /usr/share/dbus-1/system-services/mcontrolcenter.helper.service

if [[ -n ${SUDO_USER:-} ]]; then
    rm -f "/home/$SUDO_USER/.local/share/applications/mcontrolcenter.desktop"
fi

echo "MControlCenter was uninstalled."
