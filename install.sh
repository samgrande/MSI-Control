#!/usr/bin/env bash
# Convenience installer for Linux from a source checkout: installs the msi-ec
# driver and/or a previously built MSI Control.
#
#   ./packaging/linux/build.sh
#   sudo ./install.sh                 # install app and driver
#   sudo ./install.sh --app-only      # install only MSI Control
#   sudo ./install.sh --driver-only   # install only the msi-ec driver
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

usage() {
    cat <<'EOF'
Usage: sudo ./install.sh [--app-only | --driver-only]

Without options, installs both the MSI Control application and the bundled
msi-ec kernel driver through DKMS. Build the app first with
./packaging/linux/build.sh.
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
        "$ROOT/packaging/linux/install-driver.sh"
        "$ROOT/packaging/linux/install-app.sh"
        ;;
    app)
        "$ROOT/packaging/linux/install-app.sh"
        ;;
    driver)
        "$ROOT/packaging/linux/install-driver.sh"
        ;;
esac
