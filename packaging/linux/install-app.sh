#!/usr/bin/env bash
# Compatibility wrapper: install only the built MSI Control app and helper.
# The full installer lives in install-all.sh.
#
#   ./packaging/linux/build.sh
#   sudo ./packaging/linux/install-app.sh
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec "$SCRIPT_DIR/install-all.sh" --app-only "$@"
