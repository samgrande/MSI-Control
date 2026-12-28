#!/usr/bin/env bash
# Build the self-contained MSI Control AppImage using linuxdeploy, the Qt
# plugin, and appimagetool. The AppImage contains the app, the install payload
# (driver source, helper, D-Bus/polkit files, allowlist and install scripts),
# desktop file and icon.
#
# Environment:
#   BUILD_DIR            build directory (default: ./build)
#   LINUXDEPLOY          path to linuxdeploy (default: linuxdeploy in PATH)
#   LINUXDEPLOY_PLUGIN_QT path to linuxdeploy-plugin-qt (default: sibling/PATH)
#   APPIMAGETOOL         path to appimagetool (default: appimagetool in PATH)
#   APPIMAGE_EXTRACT_AND_RUN=1 is exported for the tools so no FUSE is needed.
#
# Result: dist/MSI-Control-<version>-x86_64.AppImage (+ .zsync)
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
BUILD_DIR=${BUILD_DIR:-"$ROOT/build"}
SRC="$ROOT/msi-control-src"
DIST="$ROOT/dist"

VERSION=$(sed -n 's/^project(MSIControl VERSION \([0-9][0-9.]*\).*/\1/p' "$SRC/CMakeLists.txt")
if [[ -z "$VERSION" ]]; then
    echo "ERROR: cannot read the project version" >&2
    exit 1
fi

resolve_tool() {
    local name="$1" value="$2"
    if [[ -n "$value" ]]; then
        if [[ -x "$value" ]]; then
            (cd "$(dirname "$value")" && printf '%s/%s\n' "$(pwd)" "$(basename "$value")")
            return 0
        fi
        if command -v "$value" >/dev/null 2>&1; then
            command -v "$value"
            return 0
        fi
        echo "ERROR: $name not found or not executable: $value" >&2
        return 1
    fi
    if command -v "$name" >/dev/null 2>&1; then
        command -v "$name"
        return 0
    fi
    return 1
}

LINUXDEPLOY_BIN=$(resolve_tool linuxdeploy "${LINUXDEPLOY:-}" || true)
LINUXDEPLOY_PLUGIN_QT_BIN=$(resolve_tool linuxdeploy-plugin-qt "${LINUXDEPLOY_PLUGIN_QT:-}" || true)
APPIMAGETOOL_BIN=$(resolve_tool appimagetool "${APPIMAGETOOL:-}" || true)
if [[ -z "$LINUXDEPLOY_BIN" || -z "$LINUXDEPLOY_PLUGIN_QT_BIN" || -z "$APPIMAGETOOL_BIN" ]]; then
    echo "ERROR: linuxdeploy, linuxdeploy-plugin-qt and appimagetool are required." >&2
    echo "Set LINUXDEPLOY, LINUXDEPLOY_PLUGIN_QT and APPIMAGETOOL to their paths." >&2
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

APPDIR=${APPDIR:-"$ROOT/build-appimage/AppDir"}
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" \
         "$APPDIR/usr/share/applications" \
         "$APPDIR/usr/share/icons/hicolor/scalable/apps" \
         "$APPDIR/usr/share/icons/hicolor/512x512/apps" \
         "$APPDIR/usr/share/msi-control/driver/msi-ec"

# Main application
install -m755 "$BUILD_DIR/msi-control" "$APPDIR/usr/bin/msi-control"
install -m644 "$SRC/resources/msi-control.desktop" \
    "$APPDIR/usr/share/applications/msi-control.desktop"
install -m644 "$SRC/resources/msi-control.svg" \
    "$APPDIR/usr/share/icons/hicolor/scalable/apps/msi-control.svg"
install -m644 "$SRC/src/images/msi-control.png" \
    "$APPDIR/usr/share/icons/hicolor/512x512/apps/msi-control.png"
install -m644 "$SRC/src/images/msi-control.png" "$APPDIR/msi-control.png"
install -m644 "$SRC/src/images/msi-control.png" "$APPDIR/.DirIcon"

# Installer payload: the app's Install button runs
# $APPDIR/usr/share/msi-control/install-all.sh through pkexec.
PAYLOAD="$APPDIR/usr/share/msi-control"
DRIVER="$PAYLOAD/driver/msi-ec"
install -m755 "$BUILD_DIR/helper/msi-control-helper" "$PAYLOAD/msi-control-helper"
install -m644 "$SRC/src/helper/mcontrolcenter-helper.conf" "$PAYLOAD/mcontrolcenter-helper.conf"
install -m644 "$SRC/src/helper/mcontrolcenter.helper.service" "$PAYLOAD/mcontrolcenter.helper.service"
install -m644 "$ROOT/packaging/linux/io.github.samgrande.MSIControl.policy" \
    "$PAYLOAD/io.github.samgrande.MSIControl.policy"
install -m644 "$SRC/resources/allowed-firmware.txt" "$PAYLOAD/allowed-firmware.txt"
install -m755 "$ROOT/packaging/linux/install-all.sh" "$PAYLOAD/install-all.sh"
install -m755 "$ROOT/packaging/linux/uninstall-all.sh" "$PAYLOAD/uninstall-all.sh"

for file in dkms.conf Makefile Makefile.vars msi-ec.c ec_memory_configuration.h \
            universalDKMSModuleUninstaller.sh LICENSE README.md; do
    install -m644 "$ROOT/msi-ec/$file" "$DRIVER/$file"
done

# linuxdeploy-plugin-qt needs to know where the baked-in QML sources are and
# expects a qmake6-compatible binary.
QMAKE_BIN=${QMAKE:-}
if [[ -z "$QMAKE_BIN" ]]; then
    QMAKE_BIN=$(command -v qmake6 || command -v qmake || true)
fi
if [[ -z "$QMAKE_BIN" ]]; then
    echo "ERROR: qmake6/qmake is required for the Qt deploy plugin." >&2
    exit 1
fi

export QMAKE="$QMAKE_BIN"
export QML_SOURCES_PATHS="$SRC/src/qml"
export EXTRA_QT_MODULES="QuickControls2"
export APPIMAGE_EXTRACT_AND_RUN=1

# Make the Qt plugin discoverable even when tools are not in PATH.
TOOL_DIR=$(dirname "$LINUXDEPLOY_BIN")
if [[ "$(dirname "$LINUXDEPLOY_PLUGIN_QT_BIN")" == "$TOOL_DIR" &&
      "$(basename "$LINUXDEPLOY_PLUGIN_QT_BIN")" != "linuxdeploy-plugin-qt" ]]; then
    ln -sf "$LINUXDEPLOY_PLUGIN_QT_BIN" "$TOOL_DIR/linuxdeploy-plugin-qt"
fi

"$LINUXDEPLOY_BIN" \
    --appdir "$APPDIR" \
    --executable "$APPDIR/usr/bin/msi-control" \
    --desktop-file "$APPDIR/usr/share/applications/msi-control.desktop" \
    --icon-file "$APPDIR/usr/share/icons/hicolor/scalable/apps/msi-control.svg" \
    --plugin qt

# Explicitly include QML modules that are sometimes missed when QML is baked
# into resources: WorkerScript (QtQml), Templates and Controls (QtQuick), plus
# the QuickControls2 module already linked by the app.
QML_SRC=$( "$QMAKE_BIN" -query QT_INSTALL_QML )
QML_DEST="$APPDIR/usr/qml"
if [[ -d "$APPDIR/usr/lib/qt6/qml/QtQuick" ]]; then
    QML_DEST="$APPDIR/usr/lib/qt6/qml"
fi
for module in QtQml/WorkerScript QtQuick/Templates QtQuick/Controls; do
    if [[ -d "$QML_SRC/$module" ]]; then
        mkdir -p "$QML_DEST/$(dirname "$module")"
        # Never overwrite files the deploy plugin already patched (rpath).
        cp -an "$QML_SRC/$module/." "$QML_DEST/$module/"
    else
        echo "WARNING: QML module $module not found under $QML_SRC" >&2
    fi
done

# Include the offscreen platform plugin so the AppImage can render pages in
# headless smoke tests as well as on desktops with an X server/XWayland.
QT_PLUGINS_SRC=$( "$QMAKE_BIN" -query QT_INSTALL_PLUGINS )
if [[ -f "$QT_PLUGINS_SRC/platforms/libqoffscreen.so" ]]; then
    mkdir -p "$APPDIR/usr/plugins/platforms"
    cp -n "$QT_PLUGINS_SRC/platforms/libqoffscreen.so" "$APPDIR/usr/plugins/platforms/libqoffscreen.so"
    chmod 755 "$APPDIR/usr/plugins/platforms/libqoffscreen.so"
fi

# Verify the installer payload made it into the AppDir.
test -x "$PAYLOAD/install-all.sh"
test -x "$PAYLOAD/uninstall-all.sh"
test -x "$PAYLOAD/msi-control-helper"
test -f "$PAYLOAD/allowed-firmware.txt"
test -f "$DRIVER/msi-ec.c"
test -f "$APPDIR/AppRun"

mkdir -p "$DIST"
OUTPUT_NAME="MSI-Control-$VERSION-x86_64.AppImage"
OUTPUT="$DIST/$OUTPUT_NAME"
UPDATE_INFO="gh-releases-zsync|samgrande|MSI-Control|latest|MSI-Control-*.AppImage.zsync"
rm -f "$OUTPUT" "$OUTPUT.zsync" "$ROOT/$OUTPUT_NAME.zsync" "$PWD/$OUTPUT_NAME.zsync"

# appimagetool writes the .zsync next to the current working directory in some
# releases, so run it from dist/ with a basename output.
(
    cd "$DIST"
    ARCH=x86_64 "$APPIMAGETOOL" --no-appstream -u "$UPDATE_INFO" "$APPDIR" "$OUTPUT_NAME"
)

if [[ ! -s "$OUTPUT" ]]; then
    echo "ERROR: appimagetool did not produce $OUTPUT" >&2
    exit 1
fi
if [[ ! -s "$OUTPUT.zsync" ]]; then
    if [[ -s "$PWD/$OUTPUT_NAME.zsync" ]]; then
        mv "$PWD/$OUTPUT_NAME.zsync" "$OUTPUT.zsync"
    fi
fi
if [[ ! -s "$OUTPUT.zsync" ]]; then
    echo "WARNING: $OUTPUT.zsync was not generated (install zsyncmake/zsync)." >&2
fi

echo "Created $OUTPUT"
