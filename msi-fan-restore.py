#!/usr/bin/python3
"""Reapply MControlCenter's saved MSI fan curve at boot."""
import configparser
import os
import shutil
import subprocess
import sys
import time

CFG = os.path.join(os.path.expanduser("~"), ".config", "MControlCenter.conf")
DEBUG = "/sys/devices/platform/msi-ec/debug"
PLATFORM = "/sys/devices/platform/msi-ec"
FAN_MODE = PLATFORM + "/fan_mode"
MODPROBE = shutil.which("modprobe") or "/sbin/modprobe"

# (config key, EC start address, number of bytes)
MAP = [
    ("fan1SpeedSettings", 0x72, 7),
    ("fan1TempSettings", 0x6A, 6),
    ("fan2SpeedSettings", 0x8A, 7),
    ("fan2TempSettings", 0x82, 6),
]


def wait_for_debug(timeout=5):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        if os.path.exists(DEBUG + "/ec_set"):
            return True
        time.sleep(0.1)
    return False


def ensure_debug():
    """msi-ec must be loaded with debug=1 for EC byte writes."""
    if wait_for_debug(1):
        return True
    subprocess.run([MODPROBE, "msi-ec", "debug=1"], check=False,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if wait_for_debug(2):
        return True
    # Loaded without debug support: reload with the right option (boot only).
    subprocess.run([MODPROBE, "-r", "msi_ec"], check=False,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    subprocess.run([MODPROBE, "msi-ec", "debug=1"], check=False,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return wait_for_debug(5)


def write_byte(addr, value):
    with open(DEBUG + "/ec_set", "w") as f:
        f.write(f"{addr:02x}={value & 0xFF:02x}\n")


def main():
    if not ensure_debug():
        print("cannot enable msi-ec debug interface", file=sys.stderr)
        return 1

    cfg = configparser.ConfigParser()
    if not cfg.read(CFG):
        print(f"cannot read {CFG}", file=sys.stderr)
        return 1

    for key, base, count in MAP:
        try:
            values = [int(v) for v in cfg.get("Settings", key).split("|")]
        except (configparser.Error, ValueError):
            continue
        if len(values) != count:
            continue
        for offset, value in enumerate(values):
            write_byte(base + offset, value)

    try:
        advanced = cfg.getboolean("Settings", "fanModeAdvanced", fallback=False)
    except ValueError:
        advanced = False
    if os.path.exists(FAN_MODE):
        with open(FAN_MODE, "w") as f:
            f.write("advanced\n" if advanced else "auto\n")

    print("MSI fan curve restored")
    return 0


if __name__ == "__main__":
    sys.exit(main())
