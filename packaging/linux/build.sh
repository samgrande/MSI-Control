#!/usr/bin/env bash
# Build MControlCenter (Linux).
#
#   ./packaging/linux/build.sh
#
# Environment:
#   BUILD_DIR          build directory (default: ./build)
#   CMAKE_BUILD_TYPE   Release (default) or Debug
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
BUILD_DIR=${BUILD_DIR:-"$ROOT/build"}
BUILD_TYPE=${CMAKE_BUILD_TYPE:-Release}

cmake -S "$ROOT/MControlCenter-src" -B "$BUILD_DIR" \
      -DCMAKE_BUILD_TYPE="$BUILD_TYPE"
cmake --build "$BUILD_DIR" --parallel "$(nproc)"

echo
echo "Build complete: $BUILD_DIR/mcontrolcenter"
