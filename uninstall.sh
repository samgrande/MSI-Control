#!/usr/bin/env bash
# Remove the installed MSI Control driver, helper and system integration.
#
#   sudo ./uninstall.sh                 # remove helper and driver
#   sudo ./uninstall.sh --app-only      # remove helper (and installed app) only
#   sudo ./uninstall.sh --driver-only   # remove the msi-ec driver only
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec "$ROOT/packaging/linux/uninstall-all.sh" "$@"
