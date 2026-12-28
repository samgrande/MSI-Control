# MSI Control

A Linux control panel for MSI laptops: live temperatures and fan speeds,
performance profiles, battery charge limits, custom fan curves, and keyboard
backlight control.

The interface is a Qt Quick (QML) redesign built on top of
[MControlCenter](https://github.com/dmitry-s93/MControlCenter), with a shared
component library, a single `Theme.qml` design-token file, and a responsive
layout that scales from 900×600 up to large desktop windows.

![Overview](screenshots/Overview.png)

| Battery | Fan control |
| --- | --- |
| ![Battery](screenshots/Battery.png) | ![Fan control](screenshots/Fan%20control.png) |
| **Keyboard** | **About** |
| ![Keyboard](screenshots/Keyboard.png) | ![About](screenshots/About.png) |

## Download and run (recommended)

1. Open the [latest release](https://github.com/samgrande/MSI-Control/releases/latest).
2. Download **`MSI-Control-<version>-x86_64.AppImage`**.
3. Make it executable and run it:

   ```bash
   chmod +x MSI-Control-*.AppImage
   ./MSI-Control-*.AppImage
   ```

   If FUSE 2 is not available on your system, use the extract-and-run fallback:

   ```bash
   ./MSI-Control-*.AppImage --appimage-extract-and-run
   ```

The AppImage bundles the Qt runtime; the one-click setup installs the
`msi-ec` kernel driver (built for your running kernel through DKMS), the
privileged D-Bus helper, and the D-Bus/polkit configuration.

### First launch: device check and setup

MSI Control checks your hardware before offering any installation:

- **Not an MSI laptop** — an Unsupported screen explains that nothing was
  changed, shows diagnostics (vendor, product, board, BIOS, EC firmware and
  helper status), offers **Copy diagnostics**, and links to a pre-filled
  support request. Installation stays disabled.
- **MSI laptop with unlisted EC firmware** — an Unsupported screen explains
  that the firmware is not in the bundled `msi-ec` allowlist and provides the
  same diagnostics/support actions. Installation stays disabled.
- **Firmware could not be read** — the screen explains how to find the EC
  firmware version in BIOS and lets you enter it manually. It is checked
  against the bundled allowlist before installation is offered.
- **Supported MSI laptop** — the Setup screen shows your laptop, EC firmware,
  matched driver config and the feature matrix for that firmware. Choose
  **Install driver and helper** to authenticate with `pkexec` and run the
  installer, or **Not now (read-only)** to use the app without installing.

The installer verifies the MSI vendor and EC firmware again as root before it
touches the system, then shows each step in the app. If installation fails,
the log can be selected/copied for a support request. On Secure Boot systems
the Setup screen explains how to enroll the DKMS MOK key and reboot.

### Uninstall

- To remove the **driver and helper**: open **About → Driver and helper →
  Remove driver and helper**, then authenticate with `pkexec`. This removes
  the `msi-ec` DKMS module, the D-Bus helper, the D-Bus/polkit files and the
  installed allowlist.
- To remove the **app**: delete the AppImage file.

## Features

- **Overview** — CPU/GPU temperature, CPU/GPU fan speed, battery level, live
  performance profile, fan mode, Cooler Boost and quick toggles.
- **Battery** — charge limit presets (100 / 80 / 60 %) and a custom threshold,
  charging status, and automatic AC/DC or power-profile switching.
- **Fan control** — automatic mode or a custom 7-point CPU/GPU fan curve with
  editable temperature breakpoints.
- **Keyboard** — backlight brightness and always-on / auto-off mode, plus live
  EC status and firmware information.
- **About** — version, driver status, project setup and driver/helper removal.
- **Setup / Unsupported** — guided first-run device check, firmware feature
  matrix, one-click driver/helper install with live progress, failure log
  copying and Secure Boot/MOK guidance.
- Responsive layout: 5-across stat cards at 1200 px, 3-across below 1100 px,
  wrapping controls, and per-page scrolling when the window is too small.
- All controls are keyboard accessible; the window minimum is 900×600.

## Requirements

- Linux x86_64 with a Qt 6.4+ runtime for source/tarball builds (the AppImage
  bundles its own Qt runtime).
- An MSI laptop whose EC firmware is in the bundled `msi-ec` allowlist; the
  Setup screen checks this automatically.
- D-Bus system bus. The installer uses `pkexec` (PolicyKit) for
  authentication.
- `msi-ec` is provided as source and built through DKMS for your running
  kernel by the installer (it installs DKMS, compilers and kernel headers
  automatically on Debian/Ubuntu, Fedora or Arch when needed).
- Secure Boot: enroll the DKMS MOK key (see Setup) or disable Secure Boot.

## Other install methods

### Release tarball (app + helper + driver)

Each release also provides `MSI-Control-<version>-linux-x86_64.tar.gz` with the
app, helper, D-Bus/polkit files, bundled `msi-ec` driver source, allowlist and
combined installer. Extract it and run:

```bash
tar -xzf MSI-Control-<version>-linux-x86_64.tar.gz
cd MSI-Control-<version>-linux-x86_64
sudo ./install.sh                 # verify device/firmware, install driver + helper
# or: sudo ./install.sh --app-only
# or: sudo ./install.sh --driver-only
sudo ./uninstall.sh               # remove driver, helper and system files
```

### Build and install from source

```bash
cmake -S msi-control-src -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"
```

The executable is `build/msi-control`; the privileged D-Bus helper is
`build/helper/msi-control-helper`.

Install through the same verified installer:

```bash
./packaging/linux/build.sh
sudo ./install.sh                 # or ./packaging/linux/install-all.sh
sudo ./uninstall.sh
```

Launch **MSI Control** from your application menu or run `msi-control`. If
controls are disabled right after installation, reboot (or log out and back in)
so the driver loads and the D-Bus helper is activated.

### Build the AppImage locally

`packaging/linux/build-appimage.sh` expects `linuxdeploy`,
`linuxdeploy-plugin-qt`, `appimagetool` and `qmake6` (set `LINUXDEPLOY`,
`LINUXDEPLOY_PLUGIN_QT`, `APPIMAGETOOL` and `QMAKE` if they are not in `PATH`):

```bash
./packaging/linux/build.sh
./packaging/linux/build-appimage.sh
# Result: dist/MSI-Control-<version>-x86_64.AppImage (+ .zsync)
```

`APPIMAGE_EXTRACT_AND_RUN=1` is used for the tools automatically, so FUSE is
not needed during the build. The AppImage embeds update information for
`gh-releases-zsync` and publishes a `.zsync` file alongside it.

Smoke-test a built AppImage (renders five tabs plus forced Setup/Unsupported
states):

```bash
./packaging/linux/smoke-test-appimage.sh dist/MSI-Control-<version>-x86_64.AppImage /tmp/msi-shots
```

### Offscreen rendering / forced states

```bash
QT_QPA_PLATFORM=offscreen \
MCC_SCREENSHOT=/tmp/overview.png \
MCC_SCREENSHOT_TAB=0 \
MCC_SCREENSHOT_SIZE=1200x760 \
./build/msi-control
```

`MCC_SCREENSHOT_TAB` is 0–4 for Overview, Battery, Fan control, Keyboard and
About. Set `MCC_FORCE_STATE=unsupported|setup|unlisted|unverified|normal` to
render a device-check state without matching hardware (used by CI smoke
tests).

## Driver allowlist and CI

`msi-control-src/resources/allowed-firmware.txt` is generated from
`msi-ec/msi-ec.c`:

```bash
python3 packaging/linux/generate_allowed_firmware.py          # regenerate
python3 packaging/linux/generate_allowed_firmware.py --check  # verify in CI
```

The [`Release`](.github/workflows/release.yml) workflow runs on `v*` tags. It
checks that the tag matches the CMake project version and that the allowlist
is fresh, builds the app/helper, packages the tarball, builds the AppImage and
`.zsync`, runs the AppImage smoke tests, uploads the screenshots, and
publishes the release with all assets and checksums. Publish a release by
tagging a commit whose CMake version matches the tag, e.g. `v0.5.2`:

```bash
git tag v0.5.2
git push origin v0.5.2
```

## Troubleshooting

- **AppImage won't start (FUSE error)** — run it with
  `./MSI-Control-*.AppImage --appimage-extract-and-run`.
- **Unsupported device/firmware screen** — this is expected on non-MSI or
  unlisted firmware; use **Copy diagnostics** / **Request support**. If the
  firmware is readable in BIOS, check whether it is in the bundled allowlist;
  a driver update is needed for new firmware.
- **Setup asks for the EC firmware version** — restart into BIOS (usually Del
  or F2), find the EC firmware string (for example `14C1EMS1.0`), enter it in
  the app and check it against the allowlist.
- **Installation failed** — copy the install log from Setup. Common causes:
  cancelled authentication, no network for DKMS/kernel headers, or Secure
  Boot rejecting the unsigned module.
- **Secure Boot / MOK** — Setup shows the `mokutil --import` command. Enroll
  the DKMS key in the reboot MOK manager or disable Secure Boot.
- **`EC OFFLINE` in the status chip** — the `msi-ec` module is not loaded. Run
  `sudo modprobe msi-ec` and check `dmesg | grep -i msi-ec`, or reinstall the
  driver from Setup/About.
- **Fan controls greyed out / helper unavailable** — reboot or log out and
  back in so the D-Bus helper is activated; check `systemctl status dbus`.

## Repository layout

```
msi-control-src/          Application source (Qt Quick UI + C++ backend)
  src/qml/                  QML pages and reusable components
  src/                      controller, device check, D-Bus/EC access
  src/helper/               Privileged D-Bus helper executable
  src/i18n/                 Qt translation sources
  resources/                allowlist, desktop entry, AppStream metadata, icon
msi-ec/                   Bundled msi-ec kernel driver source (DKMS)
packaging/linux/          build/package/AppImage/install/uninstall scripts
screenshots/              UI reference renders used in this README
design/                   HTML/CSS design references for the QML UI
msi-fan-restore.py        Optional boot-time fan-curve restore helper
install.sh, uninstall.sh  Convenience wrappers for source checkouts
```

## License

- Application (`msi-control-src/`): GPL-3.0-or-later — see [LICENSE](LICENSE).
- Driver (`msi-ec/`): GPL-2.0 — see [msi-ec/LICENSE](msi-ec/LICENSE).

## Credits

- [MControlCenter](https://github.com/dmitry-s93/MControlCenter) by Dmitry
  Serov and contributors — application backend and original UI.
- [msi-ec](https://github.com/BeardOverflow/msi-ec) by the msi-ec contributors —
  kernel driver and EC protocol definitions.
- Fonts: [Doto](https://fonts.google.com/specimen/Doto),
  [Space Grotesk](https://fonts.google.com/specimen/Space+Grotesk), and
  [Space Mono](https://fonts.google.com/specimen/Space+Mono), licensed under
  the SIL Open Font License.
