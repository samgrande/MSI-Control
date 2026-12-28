#!/usr/bin/env bash
# Build and install the bundled msi-ec kernel driver through DKMS.
#
#   sudo ./packaging/linux/install-driver.sh
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(cd "$SCRIPT_DIR/../.." && pwd)
if [[ -n ${MSI_EC_DIR:-} ]]; then
    DRIVER_DIR="$MSI_EC_DIR"
elif [[ -d "$SCRIPT_DIR/driver/msi-ec" ]]; then
    DRIVER_DIR="$SCRIPT_DIR/driver/msi-ec"
elif [[ -d "$SCRIPT_DIR/msi-ec" ]]; then
    DRIVER_DIR="$SCRIPT_DIR/msi-ec"
elif [[ -d "$ROOT/msi-ec" ]]; then
    DRIVER_DIR="$ROOT/msi-ec"
else
    echo "ERROR: cannot find the bundled msi-ec driver directory" >&2
    exit 1
fi
KVER=$(uname -r)

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: run this script with sudo" >&2
    exit 1
fi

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
        echo "WARNING: unknown package manager; install dkms, make and" >&2
        echo "         kernel headers for $KVER manually." >&2
    fi
}

if [[ ! -d "/lib/modules/$KVER/build" ]] || ! command -v dkms >/dev/null 2>&1; then
    echo "==> Installing kernel headers and DKMS"
    install_deps
fi

# Debian/Ubuntu sign DKMS modules with the machine's MOK key if one exists.
if [[ -f /var/lib/dkms/mok.key && -f /var/lib/dkms/mok.pub ]]; then
    echo "==> Configuring DKMS module signing"
    install -d /etc/dkms/framework.conf.d
    cat > /etc/dkms/framework.conf.d/zz-msi-ec-sign.conf <<'EOF'
try_sign_modules=true
mok_signing_key=/var/lib/dkms/mok.key
mok_certificate=/var/lib/dkms/mok.pub
EOF
fi

echo "==> Building and installing msi-ec with DKMS"
cd "$DRIVER_DIR"
make dkms-install

echo "==> Loading the module"
modprobe -r msi_ec 2>/dev/null || true
modprobe msi-ec

if [[ -d /sys/devices/platform/msi-ec ]]; then
    echo "==> msi-ec is ready (firmware: $(cat /sys/devices/platform/msi-ec/fw_version 2>/dev/null || echo unknown))"
else
    echo "WARNING: /sys/devices/platform/msi-ec was not created." >&2
    echo "Check 'dmesg | grep -i msi-ec'. Secure Boot may reject unsigned modules." >&2
fi
