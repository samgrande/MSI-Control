#!/bin/bash -e

SHORTCUT='msi-control.desktop'

echo "Start uninstall"

rm -fv /usr/bin/msi-control
rm -fv /usr/share/applications/$SHORTCUT
rm -fv /home/$SUDO_USER/.local/share/applications/$SHORTCUT
rm -fv /usr/share/icons/hicolor/scalable/apps/msi-control.svg
rm -fv /usr/libexec/msi-control-helper
rm -fv /etc/dbus-1/system.d/mcontrolcenter-helper.conf
rm -fv /usr/share/dbus-1/system.d/mcontrolcenter-helper.conf
rm -fv /usr/share/dbus-1/system-services/mcontrolcenter.helper.service

echo "Uninstall was successful"
