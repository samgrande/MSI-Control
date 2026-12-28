#!/usr/bin/env bash
# Convenience installer from a source checkout: verifies the laptop/firmware
# and installs the bundled msi-ec driver (through DKMS) plus the helper.
#
#   ./packaging/linux/build.sh
#   sudo ./install.sh                 # install driver and helper
#   sudo ./install.sh --app-only      # install helper (and built app) only
#   sudo ./install.sh --driver-only   # install the msi-ec driver only
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec "$ROOT/packaging/linux/install-all.sh" "$@"
