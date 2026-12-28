#!/usr/bin/env bash
# Release bundle uninstaller wrapper. The real uninstaller lives in
# usr/share/msi-control/uninstall-all.sh.
#
#   sudo ./uninstall.sh                 # remove helper and driver
#   sudo ./uninstall.sh --app-only      # remove helper (and app files) only
#   sudo ./uninstall.sh --driver-only   # remove the msi-ec driver only
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
UNINSTALLER="$SCRIPT_DIR/usr/share/msi-control/uninstall-all.sh"
if [[ ! -x "$UNINSTALLER" ]]; then
    echo "ERROR: bundle is missing $UNINSTALLER" >&2
    exit 1
fi
exec "$UNINSTALLER" "$@"
