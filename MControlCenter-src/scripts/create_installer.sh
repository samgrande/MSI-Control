#!/usr/bin/env bash
# Compatibility wrapper: create the portable tarball from the repository root.
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
exec "$ROOT/packaging/linux/package.sh" "$@"
