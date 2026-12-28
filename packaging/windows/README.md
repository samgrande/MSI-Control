# Windows UI preview

The Windows build exists so the redesigned interface can be developed,
reviewed, and demoed on Windows. It has **no hardware control**: the msi-ec
driver and the privileged D-Bus helper are Linux-only, so the EC is reported as
offline and all write controls are disabled.

## Requirements

- Windows 10 or 11 (x64)
- Qt 6.5+ for MSVC 2019/2022 or MinGW, including Qt Quick
- CMake 3.25+ and Ninja
- A Developer PowerShell with the MSVC environment (or MinGW in `PATH`)

## Build

```powershell
# From a Qt-enabled Developer PowerShell, in the repository root:
.\packaging\windows\build.ps1 -QtDir C:\Qt\6.8.0\msvc2022_64
```

The script:

1. configures CMake with `-DMCC_UI_PREVIEW=ON` (CMake also enables this
   automatically on `WIN32`),
2. builds a release `msi-control.exe`,
3. runs `windeployqt`, and
4. writes `dist\MSI-Control-<version>-windows-x64-ui-preview.zip`.

Run `dist\MSI-Control-<version>-windows-x64-ui-preview\msi-control.exe`
directly; the ZIP is self-contained and can be shared as a preview.

## How the preview works

`MCC_UI_PREVIEW` compiles small stubs for `Helper`, `MsiEcHelper`, and
`PowerMonitor` (see the `MCC_NO_EC_BACKEND` guards in
`msi-control-src/src`). The Qt Quick UI and the controller are unchanged, so
layout, animations, resizing, navigation, and keyboard focus can be tested on
Windows; only EC reads/writes are inert.

On Linux the same preview can be built to check the layout without the driver:

```bash
cmake -S msi-control-src -B build-preview -DMCC_UI_PREVIEW=ON
cmake --build build-preview -j"$(nproc)"
```

## Limitations

- No fan, battery, keyboard backlight, or profile control.
- The status chip always shows `EC OFFLINE`.
- The Linux `msi-ec` kernel driver cannot be bundled or loaded on Windows.
  Release ZIPs are named `*-windows-x64-ui-preview.zip` to avoid implying
  hardware support.
- For real hardware control use Linux with the bundled `msi-ec` driver.
