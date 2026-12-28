# Changelog

All notable changes to this project will be documented in this file.

## [0.5.2] 2026-12-28

- Renamed the application to MSI Control.
- Added a Linux-only release pipeline: a linuxdeploy AppImage with embedded
  `gh-releases-zsync` update information and `.zsync`, tarball packaging,
  release workflow on `v*` tags, and AppImage smoke-test screenshots.
- Added a pre-install device check: MSI DMI vendor + EC firmware allowlist
  generated from `msi-ec/msi-ec.c`, with Unsupported/Verify screens,
  diagnostics copy, manual BIOS firmware entry, and support links.
- Added a Setup screen with firmware feature matrix, plain-language install
  explanation, `pkexec` one-click driver/helper install with progress and
  copyable failure log, Secure Boot/MOK guidance, and remembered read-only
  mode.
- Merged driver/helper/app installation into `install-all.sh` (root
  re-verification, DKMS, D-Bus reload, `modprobe`, sysfs check, progress
  protocol) and added About → Remove driver and helper.
- Removed Windows packaging, workflow, resources and documentation.
- Redesigned the interface with Qt Quick/QML, a shared component library,
  `Theme.qml` design tokens, and a responsive 900×600–desktop layout.
- Linux-only project; the Qt Quick UI-preview build (`-DMCC_UI_PREVIEW=ON`)
  remains available for layout work without hardware control.
- Hardened EC and D-Bus access: bounds-checked EC reads, null-checked helper
  interfaces, and guarded keyboard-backlight addresses.
- Added Linux build/install/package scripts, a bundled DKMS driver install
  script, and CI screenshot rendering.

## [0.4.1] 2023-08-09
- Fixed UI lags when resizing the window (issue https://github.com/dmitry-s93/MControlCenter/issues/97)
- Updated Norwegian Bokmål (Thanks [msigurdsen](https://github.com/msigurdsen))
- Added support for German language (Thanks [EchterAlsFake](https://github.com/EchterAlsFake))
- Added support for Hungarian language (Thanks [BiRo96](https://github.com/BiRo96))

## [0.4.0] 2023-03-06
- Added fan control support
- Updated Norwegian Bokmål (Thanks [msigurdsen](https://github.com/msigurdsen))
- Updated Spanish translation (Thanks [rottenpants466](https://www.github.com/rottenpants466))
- Updated Italian translation (Thanks [rottenpants466](https://www.github.com/rottenpants466))
- Updated Portuguese translation (Thanks [rottenpants466](https://www.github.com/rottenpants466))

## [0.3.2] 2022-11-28
- Added fan mode display
- Added description on mode tab
- Added "Cooler Boost" item to tray menu
- Added support for [acpi_ec](https://github.com/musikid/acpi_ec) kernel module
- Added support for Italian language (Thanks [marraviglioso](https://github.com/marraviglioso))
- Added support for Portuguese (Brazilian) language (Thanks [rottenpants466](https://www.github.com/rottenpants466))
- Updated Spanish translation (Thanks [rottenpants466](https://www.github.com/rottenpants466))
- Updated Portuguese translation (Thanks [rottenpants466](https://www.github.com/rottenpants466))
- Fixed display of the window when clicking the tray icon if the application was minimized

## [0.3.1] 2022-11-04
- Added support for Norwegian Bokmål (Thanks [msigurdsen](https://github.com/msigurdsen))
- Added support for Turkish language (Thanks [emrgncr](https://github.com/emrgncr))
- Corrected display of the current battery level
- Fixed fan 1 speed display for some devices
- Fixed "FN <-> Super" for some devices (Issue https://github.com/dmitry-s93/MControlCenter/issues/53)

## [0.3.0] 2022-10-28
- Added support for Spanish language (Thanks [ssergio-ll](https://www.github.com/ssergio-ll))
- Ability to set the battery charge limit from 30% to 100% in steps of 1
- Prevent launching more than one instance
- Added application icon to system tray
- Added saving and restoring settings
- Some optimizations
- Fixed turning on/off webcam

## [0.2.0] 2022-10-16
- Added mode change (High Performance, Balanced, Silent, Super Battery)
- Added support for Portuguese language (Thanks [rottenpants466](https://www.github.com/rottenpants466))
- Run helper as D-BUS service
- Some optimizations
- Fixed typos

## [0.1.2] 2022-10-02

- GUI improvements
- Some optimizations
- Added link to bug tracker
- Added "Fully charged" battery status
- Added "Fully charged (Discharging)" battery status

## [0.1.1] 2022-09-21

- Added charging status display
- Added localization support
- Added support for Russian language
- Some optimizations

## [0.1.0 alpha] 2022-09-12

- First release
