#!/usr/bin/env bash
# Create a portable Linux tarball: application, D-Bus helper, desktop file,
# icon and install/uninstall scripts.
#
#   ./packaging/linux/build.sh
#   ./packaging/linux/package.sh
#
# Result: dist/MControlCenter-<version>-linux-x86_64.tar.gz
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
BUILD_DIR=${BUILD_DIR:-"$ROOT/build"}
SRC="$ROOT/MControlCenter-src"

VERSION=$(sed -n 's/^project(MControlCenter VERSION \([0-9][0-9.]*\).*/\1/p' "$SRC/CMakeLists.txt")
if [[ -z "$VERSION" ]]; then
    echo "ERROR: cannot read the project version" >&2
    exit 1
fi

if [[ ! -x "$BUILD_DIR/mcontrolcenter" || ! -x "$BUILD_DIR/helper/mcontrolcenter-helper" ]]; then
    echo "ERROR: $BUILD_DIR does not contain a built app." >&2
    echo "Run ./packaging/linux/build.sh first." >&2
    exit 1
fi

NAME="MControlCenter-$VERSION-linux-x86_64"
DIST="$ROOT/dist"
STAGE="$DIST/$NAME"
APP="$STAGE/app"

rm -rf "$STAGE" "$DIST/$NAME.tar.gz"
mkdir -p "$APP"

install -m755 "$BUILD_DIR/mcontrolcenter" "$APP/mcontrolcenter"
install -m755 "$BUILD_DIR/helper/mcontrolcenter-helper" "$APP/mcontrolcenter-helper"
strip --strip-unneeded "$APP/mcontrolcenter" "$APP/mcontrolcenter-helper" 2>/dev/null || true

install -m644 "$SRC/src/helper/mcontrolcenter-helper.conf" "$APP/mcontrolcenter-helper.conf"
install -m644 "$SRC/src/helper/mcontrolcenter.helper.service" "$APP/mcontrolcenter.helper.service"
install -m644 "$SRC/resources/mcontrolcenter.desktop" "$APP/mcontrolcenter.desktop"
install -m644 "$SRC/resources/mcontrolcenter.svg" "$APP/mcontrolcenter.svg"

install -m755 "$SRC/scripts/install.sh" "$STAGE/install.sh"
install -m755 "$SRC/scripts/uninstall.sh" "$STAGE/uninstall.sh"

tar -czf "$DIST/$NAME.tar.gz" -C "$DIST" "$NAME"
rm -rf "$STAGE"

echo "Created $DIST/$NAME.tar.gz"
