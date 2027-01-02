<p align="center"><img src="msi-control-src/src/images/msi-control.png" width="128" alt="MSI Control icon"></p>

# MSI Control

A control panel for MSI laptops on Linux: temperatures, fan speeds and
curves, performance profiles, battery charge limits and keyboard backlight.

It is a Qt Quick redesign of
[MControlCenter](https://github.com/dmitry-s93/MControlCenter), using the
[msi-ec](https://github.com/BeardOverflow/msi-ec) kernel driver for hardware
access. Linux only.

![Overview](screenshots/Overview.png)

| Battery | Fan control |
| --- | --- |
| ![Battery](screenshots/Battery.png) | ![Fan control](screenshots/Fan%20control.png) |
| **Keyboard** | **About** |
| ![Keyboard](screenshots/Keyboard.png) | ![About](screenshots/About.png) |

## Install

Download the AppImage from the
[latest release](https://github.com/samgrande/MSI-Control/releases/latest),
make it executable and run it:

```bash
chmod +x MSI-Control-*.AppImage
./MSI-Control-*.AppImage
```

If it fails to start with a FUSE error, run it with
`--appimage-extract-and-run` instead.

On first launch the app checks whether your laptop is supported. Support
depends on the EC firmware version, not the model name: the firmware has to
be in the msi-ec driver's allowlist. If it is, the app offers to install the
driver (built for your kernel through DKMS) and a small privileged helper,
after you authenticate with `pkexec`. If it is not, the app says so and
installs nothing. You can also skip setup and use the app read-only.

To uninstall, use **About → Remove driver and helper** in the app, then
delete the AppImage.

A tarball with the same installer is attached to each release if you prefer
that over an AppImage:

```bash
tar -xzf MSI-Control-*-linux-x86_64.tar.gz
cd MSI-Control-*-linux-x86_64
sudo ./install.sh
```

## Build from source

Needs Qt 6.4 or newer.

```bash
./packaging/linux/build.sh
sudo ./install.sh
```

This builds the app and helper, then installs them along with the driver.
`./packaging/linux/build-appimage.sh` builds the AppImage (needs
`linuxdeploy`, `linuxdeploy-plugin-qt` and `appimagetool`).

## Notes

- Secure Boot: the DKMS module needs its MOK key enrolled, or Secure Boot
  turned off. The setup screen shows the command.
- If controls are greyed out after installing, reboot or log out and back
  in so the driver and D-Bus helper start.
- `EC OFFLINE` in the status chip means the msi-ec module is not loaded.
  Check `sudo modprobe msi-ec` and `dmesg | grep -i msi-ec`.
- Tested devices are listed in
  [msi-control-src/docs/tested_devices.md](msi-control-src/docs/tested_devices.md).

## Layout

```
msi-control-src/   app source (QML UI, C++ backend, privileged helper)
msi-ec/            bundled kernel driver source
packaging/linux/   build, packaging and install scripts
screenshots/       README screenshots
```

## License

GPL-3.0-or-later for the app, GPL-2.0 for the bundled driver. See
[LICENSE](LICENSE) and [msi-ec/LICENSE](msi-ec/LICENSE).

## Credits

- [MControlCenter](https://github.com/dmitry-s93/MControlCenter) — the
  original app this is based on
- [msi-ec](https://github.com/BeardOverflow/msi-ec) — kernel driver
- Fonts: Doto, Space Grotesk and Space Mono (SIL Open Font License)
