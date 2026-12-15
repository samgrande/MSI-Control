#!/usr/bin/env bash
# Convenience installer for Linux: installs the msi-ec driver and a
# previously built MControlCenter.
#
#   ./packaging/linux/build.sh
#   sudo ./install.sh
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

if [[ $EUID -ne 0 ]]; then
    echo "ERROR: run this script with sudo" >&2
    exit 1
fi

"$ROOT/packaging/linux/install-driver.sh"
"$ROOT/packaging/linux/install-app.sh"
