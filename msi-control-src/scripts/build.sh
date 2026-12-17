#!/usr/bin/env bash
# Compatibility wrapper: build from the repository root.
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
exec "$ROOT/packaging/linux/build.sh" "$@"
