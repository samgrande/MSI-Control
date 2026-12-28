# MSI Control source

Qt Quick (QML) frontend for the MSI embedded controller, talking to the
`msi-ec` kernel driver through a privileged D-Bus helper.

See the [repository README](../README.md) for installation. This file
covers development.

## Layout

```
src/main.cpp, mainwindow.*   Legacy Qt Widgets frontend (not built)
src/qmlmain.cpp              QML entry point, screenshots/selftests
src/mcccontroller.*          QML-facing controller (properties + invokables)
src/devicecheck.*            DMI/EC firmware allowlist check and feature matrix
src/operate.*                High-level EC operations and probing
src/helper.*                 Client for the privileged helper (D-Bus)
src/msi-ec_helper.*          msi-ec sysfs/D-Bus client
src/powermonitor.*           UPower / PowerProfiles integration
src/settings.*               QSettings wrapper (~/.config/MControlCenter.conf, kept for existing settings)
src/helper/                  Privileged helper executable
src/qml/                     QML pages and components
  Theme.qml                  Singleton with every color, size and font token
  Main.qml                   Window shell, navigation, page stack
  PageScroll.qml             Shared scrolling page wrapper
  Card.qml, StatCard.qml, DotBar.qml, SegmentedControl.qml, ...
  OverviewPage.qml, BatteryPage.qml, FanPage.qml, KeyboardPage.qml, AboutPage.qml
  SetupPage.qml, UnsupportedPage.qml   first-run device check/setup screens
resources/                   desktop entry, AppStream metadata, icon, allowed-firmware.txt
```

## Build

```bash
cmake -S . -B ../build -DCMAKE_BUILD_TYPE=Release
cmake --build ../build -j"$(nproc)"
```

The UI-preview build (no D-Bus, no hardware control) is useful for layout work
on any platform:

```bash
cmake -S . -B ../build-preview -DMCC_UI_PREVIEW=ON
cmake --build ../build-preview -j"$(nproc)"
```

## UI rules

- Only layout and styling change in QML; keep every `mcc.*` binding intact.
- All colors, radii, spacing, and font sizes live in `Theme.qml` — no magic
  numbers in pages.
- Reusable widgets live in their own files; pages compose them.
- The HTML/CSS references in `../design/` are the visual specification.
- The reference layout is 1200×760; the UI must remain usable without clipping
  down to 900×600 and expand cleanly on larger windows.

## Visual checks

```bash
QT_QPA_PLATFORM=offscreen MCC_SCREENSHOT=/tmp/page.png \
MCC_SCREENSHOT_TAB=3 MCC_SCREENSHOT_SIZE=1200x760 \
../build/msi-control
```

Tabs: 0 Overview, 1 Battery, 2 Fan control, 3 Keyboard, 4 About.

`MCC_FORCE_STATE=unsupported|setup|unlisted|unverified|normal` forces a
device-check state for screenshots and smoke tests without matching hardware.

`MCC_SELFTEST=kb|kbmode|toggles|modes` exercises write paths and exits.

## Device check and installer integration

`src/devicecheck.*` reads `/sys/class/dmi/id/*` and the EC firmware version
from `/sys/devices/platform/msi-ec/fw_version`, the privileged helper's
`getFWVersion`/`getData` D-Bus methods, or a firmware string entered manually
from BIOS. Firmware is truncated to the first 10 characters and matched
against `resources/allowed-firmware.txt`, generated from `msi-ec/msi-ec.c`
by `packaging/linux/generate_allowed_firmware.py`.

The QML controller runs `$APPDIR/usr/share/msi-control/install-all.sh` through
`pkexec` on supported machines and parses `STEP:`, `DONE` and `FAIL:` lines
from stdout. About exposes `uninstall-all.sh` through the same mechanism.

Build the AppImage with `packaging/linux/build-appimage.sh`; smoke-test it with
`packaging/linux/smoke-test-appimage.sh` (five tabs plus forced Setup and
Unsupported states).

## Translations

Source strings are in `src/i18n/*.ts`. Add a language by copying
`MSIControl_en.ts`, changing its `language` attribute, translating, and
adding the file to `TS_FILES` in `CMakeLists.txt`.
