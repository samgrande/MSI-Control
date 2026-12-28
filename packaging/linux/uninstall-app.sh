#!/usr/bin/env bash
# Compatibility wrapper: remove the installed MSI Control app and helper.
# The full uninstaller lives in uninstall-all.sh.
#
#   sudo ./packaging/linux/uninstall-app.sh
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec "$SCRIPT_DIR/uninstall-all.sh" --app-only "$@"
