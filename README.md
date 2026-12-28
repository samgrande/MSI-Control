# MSI Control

A Qt Quick (QML) control panel for MSI laptops: live temperatures and fan
speeds, performance profiles, battery charge limits, custom fan curves, and
keyboard backlight control.

The interface is a full redesign built on top of
[MControlCenter](https://github.com/dmitry-s93/MControlCenter), with a shared
component library, a single `Theme.qml` design-token file, and a responsive
layout that scales from 900×600 up to large desktop windows.

![Overview](screenshots/Overview.png)

| Battery | Fan control |
| --- | --- |
| ![Battery](screenshots/Battery.png) | ![Fan control](screenshots/Fan%20control.png) |
| **Keyboard** | **About** |
| ![Keyboard](screenshots/Keyboard.png) | ![About](screenshots/About.png) |

> Linux is the supported platform. Hardware control depends on the
> [`msi-ec`](https://github.com/BeardOverflow/msi-ec) kernel driver. A Windows
> build is available as a **UI preview only** — see
> [Windows](#windows-ui-preview).

## Features

- **Overview** — CPU/GPU temperature, CPU/GPU fan speed, battery level, live
  performance profile, fan mode, Cooler Boost and quick toggles.
- **Battery** — charge limit presets (100 / 80 / 60 %) and a custom threshold,
  charging status, and automatic AC/DC or power-profile switching.
- **Fan control** — automatic mode or a custom 7-point CPU/GPU fan curve with
  editable temperature breakpoints.
- **Keyboard** — backlight brightness and always-on / auto-off mode, plus live
  EC status and firmware information.
- **About** — version, driver status, and project links.
- Responsive layout: 5-across stat cards at 1200 px, 3-across below 1100 px,
  wrapping controls, and per-page scrolling when the window is too small.
- All controls are keyboard accessible; the window minimum is 900×600.

## Requirements

### Supported hardware

Device support comes from the `msi-ec` driver. Check the
[msi-ec tested devices list](https://github.com/BeardOverflow/msi-ec/discussions/277).
Most controls fall back to a limited mode when the driver is missing (the app
shows `EC OFFLINE` or `EC_SYS FALLBACK`), but fan curves and several toggles
require the driver.

### Runtime

- Linux (X11 or Wayland) with a Qt 6.4+ runtime.
- `msi-ec` kernel module (bundled in `msi-ec/`, installed through DKMS).
- D-Bus system bus, plus `ec_sys` with `write_support=1` for the legacy
  fallback on some distributions.

### Building

- CMake ≥ 3.25 and a C++20 compiler.
- Qt 6.4+ development packages: `Qml`, `Quick`, `QuickControls2`,
  `LinguistTools`, and `DBus`.
- On Debian/Ubuntu:

  ```bash
  sudo apt install build-essential cmake dkms \
      qt6-base-dev qt6-declarative-dev qt6-tools-dev \
      qml6-module-qtquick qml6-module-qtquick-controls \
      qml6-module-qtquick-layouts qml6-module-qtquick-window \
      qml6-module-qtqml-workerscript qml6-module-qtquick-templates
  ```

  On Fedora: `qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qttools-devel
  cmake gcc-c++ dkms kernel-devel`.
  On Arch: `qt6-base qt6-declarative qt6-tools cmake base-devel dkms`.

## Install on Linux

### Option A — install the release bundle (app + driver)

Each release provides `MSI-Control-<version>-linux-x86_64.tar.gz`, which bundles
the application, the privileged D-Bus helper, **and the `msi-ec` driver source**.
Extract it and run the installer as root:

```bash
tar -xzf MSI-Control-<version>-linux-x86_64.tar.gz
cd MSI-Control-<version>-linux-x86_64
sudo ./install.sh                 # install app and driver
# or: sudo ./install.sh --app-only
# or: sudo ./install.sh --driver-only
```

`install.sh` installs the app/helper/desktop files and builds/loads the bundled
`msi-ec` module through DKMS for your running kernel (installing DKMS and
kernel headers when needed). Uninstall the bundle with:

```bash
sudo ./uninstall.sh
```

### Option B — build and install from source

#### 1. Install the `msi-ec` driver

The bundled driver is built and installed through DKMS:

```bash
sudo ./packaging/linux/install-driver.sh
```

The script installs kernel headers when needed (Debian-based systems), builds
the module, and loads it. If your system uses Secure Boot, sign the module with
your MOK key first — see the
[msi-ec installation notes](https://github.com/BeardOverflow/msi-ec#installation).

Verify the driver is live:

```bash
cat /sys/devices/platform/msi-ec/fw_version
```

#### 2. Build and install the app

```bash
./packaging/linux/build.sh
sudo ./packaging/linux/install-app.sh
```

Or use the convenience wrapper after building:

```bash
sudo ./install.sh
```

Uninstall either part with:

```bash
sudo ./uninstall.sh
```

#### 3. Launch

Start **MSI Control** from your application menu, or run:

```bash
msi-control
```

If controls are disabled right after installation, log out and back in so the
D-Bus helper service is activated, or reboot to make sure the driver is loaded.

## Build from source

```bash
cmake -S msi-control-src -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build -j"$(nproc)"
```

The executable is `build/msi-control`; the privileged D-Bus helper is
`build/helper/msi-control-helper`.

To create a portable, self-contained folder plus tarball (app, helper, bundled
`msi-ec` driver, desktop file, icon, combined install/uninstall scripts):

```bash
./packaging/linux/package.sh
```

The output is `dist/MSI-Control-<version>-linux-x86_64.tar.gz`. The driver is
shipped as source and compiled against the target machine's kernel by DKMS when
`install.sh` runs; a kernel module cannot be prebuilt for an unknown kernel.

To run from the build directory without installing, the helper must already be
installed (or start `build/helper/msi-control-helper` once as root), because
the app talks to it over the system bus.

### Offscreen rendering / CI

The app can render a page to a PNG without a display, which is useful for
visual regression checks:

```bash
QT_QPA_PLATFORM=offscreen \
MCC_SCREENSHOT=/tmp/overview.png \
MCC_SCREENSHOT_TAB=0 \
MCC_SCREENSHOT_SIZE=1200x760 \
./build/msi-control
```

`MCC_SCREENSHOT_TAB` is 0–4 for Overview, Battery, Fan control, Keyboard and
About.

## Windows (UI preview)

The `msi-ec` driver is a **Linux kernel module** and depends on Linux sysfs and
D-Bus, so it cannot be built, bundled, or loaded on Windows. There is no
Windows hardware driver in this project; a real Windows hardware backend would
require a separate Windows kernel driver/EC interface.

The Windows build is therefore a **layout and interaction preview only**: the
Qt Quick interface runs, but the EC reports offline and hardware controls are
disabled. Release assets are named
`MSI-Control-<version>-windows-x64-ui-preview.zip` to make this clear.

Prerequisites: Windows 10/11, Qt 6.5+ for MSVC (or MinGW), CMake, and Ninja.
From a Qt-enabled Developer PowerShell:

```powershell
.\packaging\windows\build.ps1 -QtDir C:\Qt\6.8.0\msvc2022_64
```

The script configures with `-DMCC_UI_PREVIEW=ON`, builds a release binary, runs
`windeployqt`, and produces `dist\MSI-Control-<version>-windows-x64-ui-preview.zip`.
See [`packaging/windows/README.md`](packaging/windows/README.md) for details.

## Releases (GitHub Actions)

The [`Release`](.github/workflows/release.yml) workflow runs when a GitHub
release is published. It builds:

- **Linux**: the application + helper + bundled `msi-ec` driver tarball
  (`MSI-Control-<version>-linux-x86_64.tar.gz`), and
- **Windows**: the self-contained UI preview
  (`MSI-Control-<version>-windows-x64-ui-preview.zip`).

Both archives plus `SHA256SUMS.txt` are attached to the published release.
Publish a release from the GitHub UI (tag it, e.g. `v0.5.2`) to trigger it.

## Repository layout

```
msi-control-src/   Application source (Qt Quick UI + C++ backend)
  src/qml/            QML pages and reusable components
  src/                controller, D-Bus helper client, EC access
  resources/          desktop entry, AppStream metadata, icon
msi-ec/               msi-ec kernel driver (DKMS), bundled unmodified
packaging/linux/      build, install, uninstall, and packaging scripts
packaging/windows/    UI-preview build script and notes
screenshots/          UI reference renders used in this README
design/               HTML/CSS design references for the QML UI
msi-fan-restore.py    Optional boot-time fan-curve restore helper
install.sh            Convenience installer for Linux
uninstall.sh          Removes the installed app and driver
```

## Troubleshooting

- **`EC OFFLINE` in the status chip** — the `msi-ec` module is not loaded.
  Run `sudo modprobe msi-ec` and check `dmesg | grep -i msi-ec`, or reinstall
  the driver.
- **Fan controls greyed out** — log out and back in so the D-Bus helper is
  activated, or check `systemctl status dbus`.
- **`Failed to register D-Bus service`** — another instance is already running.
- **Secure Boot** — unsigned DKMS modules are rejected; enroll a MOK key or
  disable Secure Boot.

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
