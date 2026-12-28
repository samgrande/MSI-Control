#!/usr/bin/env bash
# Compatibility wrapper: install only the bundled msi-ec kernel driver.
# The full verifier/installer lives in install-all.sh.
#
#   sudo ./packaging/linux/install-driver.sh
set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
exec "$SCRIPT_DIR/install-all.sh" --driver-only "$@"
