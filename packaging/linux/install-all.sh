#!/usr/bin/env bash
# One-click installer for MSI Control: verifies the laptop vendor and EC
# firmware as root, installs the bundled msi-ec driver through DKMS, and
# installs the privileged D-Bus helper and its system service files.
#
# Usage:
#   ./install-all.sh [--app-only | --driver-only] [--firmware <version>]
#
# Progress protocol on stdout (consumed by the Qt app):
#   STEP: <description>
#   DONE
#   FAIL: <message>
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
# packaging/linux inside a source checkout; harmless elsewhere.
ROOT=$(cd "$SCRIPT_DIR/../.." 2>/dev/null && pwd || true)
# In an extracted tarball the payload lives under usr/share/msi-control.
STAGE_DIR=$(cd "$SCRIPT_DIR/../../.." 2>/dev/null && pwd || true)

MODE='all'
MANUAL_FIRMWARE=''
FAILED_REPORTED=0

usage() {
    cat <<'USAGE'
Usage: sudo ./install-all.sh [--app-only | --driver-only] [--firmware <version>]

Without options, verifies the device/firmware and installs both the bundled
msi-ec kernel driver and the MSI Control helper service files.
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
        --firmware)
            shift
            if [[ $# -eq 0 ]]; then
                echo "FAIL: --firmware needs a value"
                exit 1
            fi
            MANUAL_FIRMWARE="$1"
            ;;
        --firmware=*)
            MANUAL_FIRMWARE="${1#*=}"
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
        echo "FAIL: Install failed (exit $code near line ${BASH_LINENO[0]:-unknown})"
    fi
}
trap on_exit EXIT

step() {
    echo "STEP: $*"
}

first_file() {
    local candidate
    for candidate in "$@"; do
        if [[ -n "$candidate" && -f "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

first_dir() {
    local candidate
    for candidate in "$@"; do
        if [[ -n "$candidate" && -d "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

clean_firmware() {
    # Keep the first NUL/newline-delimited field and trim it.
    tr '\0' '\n' | head -n 1 | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'
}

read_firmware_file() {
    local path="$1"
    [[ -r "$path" ]] || return 0
    head -c 12 "$path" 2>/dev/null | clean_firmware || true
}

read_firmware_raw_ec() {
    local path="$1"
    [[ -r "$path" ]] || return 0
    dd if="$path" bs=1 skip=160 count=12 status=none 2>/dev/null | clean_firmware || true
}

# Resolve payload files. In the AppImage they live together under
# usr/share/msi-control; in the tarball they are split across app/ and
# driver/msi-ec; in a source checkout they come from the repository.
PAYLOAD_DIR="$SCRIPT_DIR"
if [[ ! -f "$SCRIPT_DIR/msi-control-helper" && -f "$SCRIPT_DIR/app/msi-control-helper" ]]; then
    PAYLOAD_DIR="$SCRIPT_DIR/app"
fi

HELPER_SRC=$(first_file \
    "$SCRIPT_DIR/msi-control-helper" \
    "$SCRIPT_DIR/app/msi-control-helper" \
    ${STAGE_DIR:+"$STAGE_DIR/app/msi-control-helper"} \
    ${ROOT:+"$ROOT/build/helper/msi-control-helper"} \
    "" || true)
DBUS_CONF_SRC=$(first_file \
    "$SCRIPT_DIR/mcontrolcenter-helper.conf" \
    "$SCRIPT_DIR/app/mcontrolcenter-helper.conf" \
    ${ROOT:+"$ROOT/msi-control-src/src/helper/mcontrolcenter-helper.conf"} \
    "" || true)
DBUS_SERVICE_SRC=$(first_file \
    "$SCRIPT_DIR/mcontrolcenter.helper.service" \
    "$SCRIPT_DIR/app/mcontrolcenter.helper.service" \
    ${ROOT:+"$ROOT/msi-control-src/src/helper/mcontrolcenter.helper.service"} \
    "" || true)
POLICY_SRC=$(first_file \
    "$SCRIPT_DIR/io.github.samgrande.MSIControl.policy" \
    ${ROOT:+"$ROOT/packaging/linux/io.github.samgrande.MSIControl.policy"} \
    "" || true)
ALLOWED_FILE=$(first_file \
    "$SCRIPT_DIR/allowed-firmware.txt" \
    ${ROOT:+"$ROOT/msi-control-src/resources/allowed-firmware.txt"} \
    "" || true)
DRIVER_DIR=$(first_dir \
    "$SCRIPT_DIR/driver/msi-ec" \
    ${ROOT:+"$ROOT/msi-ec"} \
    "" || true)
APP_BIN_SRC=$(first_file \
    "$SCRIPT_DIR/msi-control" \
    "$SCRIPT_DIR/app/msi-control" \
    ${STAGE_DIR:+"$STAGE_DIR/app/msi-control"} \
    ${ROOT:+"$ROOT/build/msi-control"} \
    "" || true)
DESKTOP_SRC=$(first_file \
    "$SCRIPT_DIR/msi-control.desktop" \
    "$SCRIPT_DIR/app/msi-control.desktop" \
    ${STAGE_DIR:+"$STAGE_DIR/app/msi-control.desktop"} \
    ${ROOT:+"$ROOT/msi-control-src/resources/msi-control.desktop"} \
    "" || true)
ICON_SRC=$(first_file \
    "$SCRIPT_DIR/msi-control.svg" \
    "$SCRIPT_DIR/app/msi-control.svg" \
    ${STAGE_DIR:+"$STAGE_DIR/app/msi-control.svg"} \
    ${ROOT:+"$ROOT/msi-control-src/resources/msi-control.svg"} \
    "" || true)

if [[ $EUID -ne 0 ]]; then
    fail "Run this installer with administrator rights (pkexec or sudo)."
fi

step "Checking laptop vendor"
SYS_VENDOR=''
if [[ -r /sys/class/dmi/id/sys_vendor ]]; then
    SYS_VENDOR=$(tr -d '\0' < /sys/class/dmi/id/sys_vendor | tr -d '\r\n' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
fi
if [[ "$MODE" != "app" ]]; then
    VENDOR_LC="${SYS_VENDOR,,}"
    if [[ "$VENDOR_LC" != *"micro-star"* && ! "$VENDOR_LC" =~ (^|[^a-z0-9])msi([^a-z0-9]|$) ]]; then
        fail "This device is not an MSI laptop (vendor: ${SYS_VENDOR:-unknown})."
    fi

    step "Reading EC firmware"
    FIRMWARE=''
    if [[ -r /sys/devices/platform/msi-ec/fw_version ]]; then
        FIRMWARE=$(read_firmware_file /sys/devices/platform/msi-ec/fw_version)
    fi
    if [[ -z "$FIRMWARE" && -r /dev/ec ]]; then
        FIRMWARE=$(read_firmware_raw_ec /dev/ec)
    fi
    if [[ -z "$FIRMWARE" && ! -r /sys/kernel/debug/ec/ec0/io ]]; then
        mount -t debugfs none /sys/kernel/debug 2>/dev/null || true
        modprobe ec_sys write_support=1 >/dev/null 2>&1 || true
    fi
    if [[ -z "$FIRMWARE" && -r /sys/kernel/debug/ec/ec0/io ]]; then
        FIRMWARE=$(read_firmware_raw_ec /sys/kernel/debug/ec/ec0/io)
    fi
    if [[ -z "$FIRMWARE" && -n "$MANUAL_FIRMWARE" ]]; then
        FIRMWARE=$(printf '%s' "$MANUAL_FIRMWARE" | clean_firmware)
    fi
    if [[ -z "$FIRMWARE" ]]; then
        fail "Could not read the EC firmware version. Enter it from BIOS in the app and try again."
    fi
    FW_KEY="${FIRMWARE:0:10}"
    step "Checking EC firmware $FW_KEY against the bundled allowlist"
    if [[ -z "$ALLOWED_FILE" ]]; then
        fail "The bundled allowed-firmware.txt file is missing."
    fi
    if ! awk -F'\t' -v key="$FW_KEY" '!/^#/ && $1 == key { found=1 } END { exit !found }' "$ALLOWED_FILE"; then
        fail "EC firmware $FW_KEY is not supported by the bundled msi-ec driver."
    fi
fi

if [[ "$MODE" != "app" ]]; then
    if [[ -z "$DRIVER_DIR" || ! -f "$DRIVER_DIR/dkms.conf" || ! -f "$DRIVER_DIR/Makefile" ]]; then
        fail "The bundled msi-ec driver source is missing."
    fi

    KVER=$(uname -r)
    install_deps() {
        if command -v apt-get >/dev/null 2>&1; then
            apt-get update -qq
            DEBIAN_FRONTEND=noninteractive apt-get install -y \
                dkms build-essential "linux-headers-$KVER" \
            || DEBIAN_FRONTEND=noninteractive apt-get install -y \
                dkms build-essential linux-headers-amd64
        elif command -v dnf >/dev/null 2>&1; then
            dnf install -y dkms gcc make "kernel-devel-$KVER" \
            || dnf install -y dkms gcc make kernel-devel
        elif command -v pacman >/dev/null 2>&1; then
            pacman -S --needed --noconfirm dkms base-devel linux-headers
        else
            fail "Unknown package manager; install dkms, make and kernel headers for $KVER manually."
        fi
    }

    if [[ ! -d "/lib/modules/$KVER/build" ]] || ! command -v dkms >/dev/null 2>&1; then
        step "Installing DKMS and kernel headers"
        install_deps
    fi

    if [[ -f /var/lib/dkms/mok.key && -f /var/lib/dkms/mok.pub ]]; then
        step "Configuring DKMS module signing"
        install -d /etc/dkms/framework.conf.d
        cat > /etc/dkms/framework.conf.d/zz-msi-ec-sign.conf <<'SIGN'
try_sign_modules=true
mok_signing_key=/var/lib/dkms/mok.key
mok_certificate=/var/lib/dkms/mok.pub
SIGN
    fi

    step "Building and installing msi-ec with DKMS"
    (
        cd "$DRIVER_DIR"
        # Make retries and upgrades idempotent.
        make dkms-uninstall >/dev/null 2>&1 || true
        make dkms-install
    )

    step "Loading the msi-ec module"
    modprobe -r msi-ec 2>/dev/null || modprobe -r msi_ec 2>/dev/null || true
    modprobe msi-ec || fail "modprobe msi-ec failed. Check 'dmesg | grep -i msi-ec' and Secure Boot."

    step "Verifying /sys/devices/platform/msi-ec"
    for _ in 1 2 3 4 5; do
        [[ -e /sys/devices/platform/msi-ec/fw_version ]] && break
        sleep 1
    done
    if [[ ! -e /sys/devices/platform/msi-ec/fw_version ]]; then
        fail "msi-ec did not create /sys/devices/platform/msi-ec/fw_version. On Secure Boot systems, enroll the DKMS MOK key or disable Secure Boot."
    fi
fi

if [[ "$MODE" != "driver" ]]; then
    step "Installing helper and system policy"
    if [[ -z "$HELPER_SRC" ]]; then
        fail "The MSI Control privileged helper binary is missing from the bundle."
    fi
    if [[ -z "$DBUS_CONF_SRC" || -z "$DBUS_SERVICE_SRC" ]]; then
        fail "The D-Bus helper configuration files are missing from the bundle."
    fi

    install -Dm755 "$HELPER_SRC" /usr/libexec/msi-control-helper
    install -Dm644 "$DBUS_CONF_SRC" /usr/share/dbus-1/system.d/mcontrolcenter-helper.conf
    install -Dm644 "$DBUS_SERVICE_SRC" /usr/share/dbus-1/system-services/mcontrolcenter.helper.service

    if [[ -n "$POLICY_SRC" ]]; then
        install -Dm644 "$POLICY_SRC" /usr/share/polkit-1/actions/io.github.samgrande.MSIControl.policy
    fi
    if [[ -n "$ALLOWED_FILE" ]]; then
        install -Dm644 "$ALLOWED_FILE" /usr/share/msi-control/allowed-firmware.txt
    fi

    if [[ -n "$APP_BIN_SRC" && -z "${APPDIR:-}" ]]; then
        install -Dm755 "$APP_BIN_SRC" /usr/bin/msi-control
        if [[ -n "$DESKTOP_SRC" ]]; then
            install -Dm644 "$DESKTOP_SRC" /usr/share/applications/msi-control.desktop
        fi
        if [[ -n "$ICON_SRC" ]]; then
            install -Dm644 "$ICON_SRC" /usr/share/icons/hicolor/scalable/apps/msi-control.svg
        fi
        if command -v update-desktop-database >/dev/null 2>&1; then
            update-desktop-database -q /usr/share/applications 2>/dev/null || true
        fi
    fi

    if [[ -n ${SUDO_USER:-} ]]; then
        rm -f "/home/$SUDO_USER/.local/share/applications/msi-control.desktop" \
              "/home/$SUDO_USER/.local/share/applications/mcontrolcenter.desktop"
    fi

    step "Reloading D-Bus configuration"
    if command -v dbus-send >/dev/null 2>&1; then
        dbus-send --system --type=signal / org.freedesktop.DBus.ReloadConfig \
            >/dev/null 2>&1 || true
    fi
fi

echo "DONE"
