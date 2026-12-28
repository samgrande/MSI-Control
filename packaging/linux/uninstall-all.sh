#!/usr/bin/env bash
# Remove the MSI Control driver, helper and system integration installed by
# install-all.sh. The AppImage itself is not touched: delete the AppImage file
# to remove the application.
#
# Usage:
#   sudo ./uninstall-all.sh [--app-only | --driver-only]
#
# Progress protocol on stdout (consumed by the Qt app):
#   STEP: <description>
#   DONE
#   FAIL: <message>
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd "$SCRIPT_DIR/../.." 2>/dev/null && pwd || true)
STAGE_DIR=$(cd "$SCRIPT_DIR/../../.." 2>/dev/null && pwd || true)
MODE='all'
FAILED_REPORTED=0

usage() {
    cat <<'USAGE'
Usage: sudo ./uninstall-all.sh [--app-only | --driver-only]

Without options, removes the bundled msi-ec DKMS module, the privileged
helper service, D-Bus configuration and the bundled allowlist. Delete the
AppImage file separately to remove the AppImage application.
USAGE
}

while [[ $# -gt 0 ]]; do
    case "$1" in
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
            echo "FAIL: unknown option: $1"
            usage >&2
            exit 1
            ;;
    esac
    shift
done

fail() {
    FAILED_REPORTED=1
    echo "FAIL: $*"
    exit 1
}

on_exit() {
    local code=$?
    if [[ $code -ne 0 && $FAILED_REPORTED -eq 0 ]]; then
        echo "FAIL: Removal failed (exit $code near line ${BASH_LINENO[0]:-unknown})"
    fi
}
trap on_exit EXIT

step() {
    echo "STEP: $*"
}

if [[ $EUID -ne 0 ]]; then
    fail "Run this uninstaller with administrator rights (pkexec or sudo)."
fi

# Remove the legacy AppImage files and old application paths as well as the
# helper. Never kill the running MSI Control process: it launched this script
# through pkexec and must stay alive to show the result/log.
if [[ "$MODE" != 'driver' ]]; then
    step "Stopping helper service"
    pkill -f '/usr/libexec/msi-control-helper' 2>/dev/null || true
    pkill -f '/usr/libexec/mcontrolcenter-helper' 2>/dev/null || true
    sleep 0.2 || true

    step "Removing helper and system integration"
    rm -fv /usr/bin/msi-control
    rm -fv /usr/bin/mcontrolcenter
    rm -fv /usr/libexec/msi-control-helper
    rm -fv /usr/libexec/mcontrolcenter-helper
    rm -fv /usr/share/applications/msi-control.desktop
    rm -fv /usr/share/applications/mcontrolcenter.desktop
    rm -fv /usr/share/icons/hicolor/scalable/apps/msi-control.svg
    rm -fv /usr/share/icons/hicolor/scalable/apps/mcontrolcenter.svg
    rm -fv /usr/share/dbus-1/system.d/mcontrolcenter-helper.conf
    rm -fv /etc/dbus-1/system.d/mcontrolcenter-helper.conf
    rm -fv /usr/share/dbus-1/system-services/mcontrolcenter.helper.service
    rm -fv /usr/share/polkit-1/actions/io.github.samgrande.MSIControl.policy
    rm -rf /usr/share/msi-control

    if [[ -n ${SUDO_USER:-} ]]; then
        rm -f "/home/$SUDO_USER/.local/share/applications/msi-control.desktop" \
              "/home/$SUDO_USER/.local/share/applications/mcontrolcenter.desktop"
    fi
fi

if [[ "$MODE" != 'app' ]]; then
    step "Removing msi-ec kernel driver"
    DRIVER_DIR=''
    for candidate in \
        "$SCRIPT_DIR/driver/msi-ec" \
        "$SCRIPT_DIR/usr/share/msi-control/driver/msi-ec" \
        ${STAGE_DIR:+"$STAGE_DIR/usr/share/msi-control/driver/msi-ec"} \
        ${ROOT:+"$ROOT/msi-ec"}; do
        if [[ -n "$candidate" && -f "$candidate/Makefile" && -f "$candidate/Makefile.vars" ]]; then
            DRIVER_DIR="$candidate"
            break
        fi
    done

    if [[ -n "$DRIVER_DIR" && -f "$DRIVER_DIR/Makefile" ]]; then
        (
            cd "$DRIVER_DIR"
            make dkms-uninstall
        ) || true
    fi

    # Fallback for an already removed source tree or a partial old install.
    if command -v dkms >/dev/null 2>&1; then
        while IFS= read -r line; do
            [[ -n "$line" ]] || continue
            module_info=$(printf '%s\n' "$line" | cut -d',' -f1 | tr -d '[:space:]')
            module_name=${module_info%%/*}
            module_version=${module_info#*/}
            if [[ -n "$module_name" && -n "$module_version" && "$module_name" != "$module_version" ]]; then
                dkms remove "$module_name/$module_version" --all >/dev/null 2>&1 || true
            fi
        done < <(dkms status 2>/dev/null | grep -Ei 'msi[-_]ec' || true)
    fi

    rm -rf /usr/src/msi_ec-* /usr/src/msi-ec-* 2>/dev/null || true
    rm -f /etc/modules-load.d/msi-ec.conf
    rm -f /etc/modules-load.d/msi_ec.conf
    rm -f /etc/dkms/framework.conf.d/zz-msi-ec-sign.conf
    modprobe -r msi-ec 2>/dev/null || modprobe -r msi_ec 2>/dev/null || true
    depmod -a 2>/dev/null || true
fi

step "Reloading D-Bus configuration"
if command -v dbus-send >/dev/null 2>&1; then
    dbus-send --system --type=signal / org.freedesktop.DBus.ReloadConfig \
        >/dev/null 2>&1 || true
fi

echo "DONE"
