#!/usr/bin/env bash
# Release bundle installer wrapper. The real installer, progress protocol and
# device/firmware checks live in usr/share/msi-control/install-all.sh.
#
#   sudo ./install.sh                 # install helper and driver
#   sudo ./install.sh --app-only      # install helper (and app) only
#   sudo ./install.sh --driver-only   # install the msi-ec driver only
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
INSTALLER="$SCRIPT_DIR/usr/share/msi-control/install-all.sh"
if [[ ! -x "$INSTALLER" ]]; then
    echo "ERROR: bundle is missing $INSTALLER" >&2
    exit 1
fi
exec "$INSTALLER" "$@"
