#!/usr/bin/env bash
# Create a portable Linux tarball containing the MSI Control app, the
# privileged D-Bus helper, D-Bus/polkit integration, the bundled msi-ec driver
# source (installed through DKMS), the allowlist and combined install/uninstall
# scripts.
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
PAYLOAD="$STAGE/usr/share/msi-control"
DRIVER="$PAYLOAD/driver/msi-ec"

rm -rf "$STAGE" "$DIST/$NAME.tar.gz"
mkdir -p "$APP" "$DRIVER"

# Application and privileged helper
install -m755 "$BUILD_DIR/msi-control" "$APP/msi-control"
install -m755 "$BUILD_DIR/helper/msi-control-helper" "$PAYLOAD/msi-control-helper"
strip --strip-unneeded "$APP/msi-control" "$PAYLOAD/msi-control-helper" 2>/dev/null || true

install -m644 "$SRC/src/helper/mcontrolcenter-helper.conf" "$PAYLOAD/mcontrolcenter-helper.conf"
install -m644 "$SRC/src/helper/mcontrolcenter.helper.service" "$PAYLOAD/mcontrolcenter.helper.service"
install -m644 "$ROOT/packaging/linux/io.github.samgrande.MSIControl.policy" \
    "$PAYLOAD/io.github.samgrande.MSIControl.policy"
install -m644 "$SRC/resources/allowed-firmware.txt" "$PAYLOAD/allowed-firmware.txt"
install -m644 "$SRC/resources/msi-control.desktop" "$APP/msi-control.desktop"
install -m644 "$SRC/resources/msi-control.svg" "$APP/msi-control.svg"

# Bundled msi-ec driver source, built against the target kernel by DKMS
for file in dkms.conf Makefile Makefile.vars msi-ec.c ec_memory_configuration.h \
            universalDKMSModuleUninstaller.sh LICENSE README.md; do
    install -m644 "$ROOT/msi-ec/$file" "$DRIVER/$file"
done

# Combined installer/uninstaller in the shared payload plus root wrappers.
install -m755 "$ROOT/packaging/linux/install-all.sh" "$PAYLOAD/install-all.sh"
install -m755 "$ROOT/packaging/linux/uninstall-all.sh" "$PAYLOAD/uninstall-all.sh"
install -m755 "$SRC/scripts/install.sh" "$STAGE/install.sh"
install -m755 "$SRC/scripts/uninstall.sh" "$STAGE/uninstall.sh"
install -m644 "$ROOT/LICENSE" "$STAGE/LICENSE"
install -m644 "$ROOT/README.md" "$STAGE/README.md"

tar -czf "$DIST/$NAME.tar.gz" -C "$DIST" "$NAME"
rm -rf "$STAGE"

echo "Created $DIST/$NAME.tar.gz"
echo "Contents: MSI Control app, helper + D-Bus/polkit integration, bundled msi-ec driver, installers"
