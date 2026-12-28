#!/usr/bin/env bash
# Create a portable Linux tarball containing both parts of MSI Control:
# application, D-Bus helper, bundled msi-ec driver source (installed through
# DKMS), desktop file, icon and install/uninstall scripts.
#
#   ./packaging/linux/build.sh
#   ./packaging/linux/package.sh
#
# Result: dist/MSI-Control-<version>-linux-x86_64.tar.gz
#
# The release tarball can be extracted anywhere and installed with:
#   sudo ./install.sh
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
BUILD_DIR=${BUILD_DIR:-"$ROOT/build"}
SRC="$ROOT/msi-control-src"

VERSION=$(sed -n 's/^project(MSIControl VERSION \([0-9][0-9.]*\).*/\1/p' "$SRC/CMakeLists.txt")
if [[ -z "$VERSION" ]]; then
    echo "ERROR: cannot read the project version" >&2
    exit 1
fi

if [[ ! -x "$BUILD_DIR/msi-control" || ! -x "$BUILD_DIR/helper/msi-control-helper" ]]; then
    echo "ERROR: $BUILD_DIR does not contain a built app." >&2
    echo "Run ./packaging/linux/build.sh first." >&2
    exit 1
fi

if [[ ! -f "$ROOT/msi-ec/msi-ec.c" || ! -f "$ROOT/msi-ec/dkms.conf" ]]; then
    echo "ERROR: bundled msi-ec driver source is missing from $ROOT/msi-ec" >&2
    exit 1
fi

NAME="MSI-Control-$VERSION-linux-x86_64"
DIST="$ROOT/dist"
STAGE="$DIST/$NAME"
APP="$STAGE/app"
DRIVER="$STAGE/driver/msi-ec"

rm -rf "$STAGE" "$DIST/$NAME.tar.gz"
mkdir -p "$APP" "$DRIVER"

# Application and privileged helper
install -m755 "$BUILD_DIR/msi-control" "$APP/msi-control"
install -m755 "$BUILD_DIR/helper/msi-control-helper" "$APP/msi-control-helper"
strip --strip-unneeded "$APP/msi-control" "$APP/msi-control-helper" 2>/dev/null || true

install -m644 "$SRC/src/helper/mcontrolcenter-helper.conf" "$APP/mcontrolcenter-helper.conf"
install -m644 "$SRC/src/helper/mcontrolcenter.helper.service" "$APP/mcontrolcenter.helper.service"
install -m644 "$SRC/resources/msi-control.desktop" "$APP/msi-control.desktop"
install -m644 "$SRC/resources/msi-control.svg" "$APP/msi-control.svg"

# Bundled msi-ec driver source, built against the target kernel by DKMS
for file in dkms.conf Makefile Makefile.vars msi-ec.c ec_memory_configuration.h \
            universalDKMSModuleUninstaller.sh LICENSE README.md; do
    install -m644 "$ROOT/msi-ec/$file" "$DRIVER/$file"
done

# Installer/uninstaller for the combined bundle
install -m755 "$SRC/scripts/install.sh" "$STAGE/install.sh"
install -m755 "$SRC/scripts/uninstall.sh" "$STAGE/uninstall.sh"
install -m755 "$ROOT/packaging/linux/install-driver.sh" "$STAGE/install-driver.sh"
install -m644 "$ROOT/LICENSE" "$STAGE/LICENSE"
install -m644 "$ROOT/README.md" "$STAGE/README.md"

tar -czf "$DIST/$NAME.tar.gz" -C "$DIST" "$NAME"
rm -rf "$STAGE"

echo "Created $DIST/$NAME.tar.gz"
echo "Contents: MSI Control app + helper, bundled msi-ec driver, installers"
