#!/usr/bin/env python3
"""Generate the bundled MSI EC firmware allowlist from msi-ec/msi-ec.c.

The kernel driver truncates the EC firmware version to its first 10
characters before matching it against each configuration's allowed_fw list.
This script mirrors that list and extracts a small feature matrix from each
configuration structure so the app can tell users what their firmware
supports before anything is installed.

Usage:
    packaging/linux/generate_allowed_firmware.py
    packaging/linux/generate_allowed_firmware.py --check
    packaging/linux/generate_allowed_firmware.py --output PATH
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "msi-ec" / "msi-ec.c"
DEFAULT_OUTPUT = ROOT / "msi-control-src" / "resources" / "allowed-firmware.txt"

FEATURE_KEYS = [
    "power_modes",
    "super_battery",
    "fan_modes",
    "fan_curve",
    "cooler_boost",
    "charge_limit",
    "webcam",
    "fn_swap",
    "keyboard_light",
    "keyboard_light_mode",
    "cpu_sensors",
    "gpu_sensors",
]

UNSUPPORTED_TOKENS = {"MSI_EC_ADDR_UNSUPP", "MSI_EC_ADDR_UNKNOWN"}


def strip_comments(text: str) -> str:
    """Remove C comments without touching quoted strings."""
    out: list[str] = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c == '"':
            j = i + 1
            while j < n:
                if text[j] == "\\":
                    j += 2
                    continue
                if text[j] == '"':
                    j += 1
                    break
                j += 1
            out.append(text[i:j])
            i = j
        elif text.startswith("//", i):
            j = text.find("\n", i)
            i = n if j == -1 else j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j == -1 else j + 2
        else:
            out.append(c)
            i += 1
    return "".join(out)


def parse_initializer(body: str) -> dict[str, str]:
    """Parse a C designated initializer into top-level field -> value text."""
    fields: dict[str, str] = {}
    i = 0
    n = len(body)
    while i < n:
        # Find the next ".name =" at this brace depth. Nested braces are
        # consumed as a single value below.
        match = re.search(r"\.([A-Za-z_][A-Za-z0-9_]*)\s*=\s*", body[i:])
        if not match:
            break
        start = i + match.start()
        name = match.group(1)
        value_start = i + match.end()
        # Only fields at the current depth belong to this object; since the
        # caller passes the interior of one brace pair and we consume nested
        # braces, every match we see here is at depth 0.
        if value_start < n and body[value_start] == "{":
            depth = 0
            j = value_start
            while j < n:
                if body[j] == "{":
                    depth += 1
                elif body[j] == "}":
                    depth -= 1
                    if depth == 0:
                        j += 1
                        break
                j += 1
            fields[name] = body[value_start:j].strip()
            i = j
        else:
            # Scalar value ends at the next comma at this depth.
            j = value_start
            while j < n and body[j] != ",":
                j += 1
            fields[name] = body[value_start:j].strip()
            i = j + 1
    return fields


def brace_blocks(text: str, pattern: str) -> dict[str, str]:
    """Return name -> block interior for regex-matched struct definitions."""
    result: dict[str, str] = {}
    for match in re.finditer(pattern, text, re.S):
        name = match.group(1)
        open_brace = text.find("{", match.end() - 1)
        if open_brace == -1:
            continue
        depth = 0
        j = open_brace
        while j < len(text):
            if text[j] == "{":
                depth += 1
            elif text[j] == "}":
                depth -= 1
                if depth == 0:
                    result[name] = text[open_brace + 1 : j]
                    break
            j += 1
    return result


def is_supported(value: str | None) -> bool:
    if not value:
        return False
    value = value.strip()
    if not value:
        return False
    if value in UNSUPPORTED_TOKENS:
        return False
    return bool(re.match(r"^(0x[0-9a-fA-F]+|\d+)$", value))


def modes_from(value: str | None) -> list[str]:
    if not value:
        return []
    return re.findall(r"\{?\s*(SM_[A-Z0-9_]+|FM_[A-Z0-9_]+)\s*,", value)


def compute_features(conf_body: str) -> list[str]:
    fields = parse_initializer(conf_body)
    webcam = parse_initializer(fields.get("webcam", ""))
    fn_win_swap = parse_initializer(fields.get("fn_win_swap", ""))
    cooler_boost = parse_initializer(fields.get("cooler_boost", ""))
    shift_mode = parse_initializer(fields.get("shift_mode", ""))
    super_battery = parse_initializer(fields.get("super_battery", ""))
    fan_mode = parse_initializer(fields.get("fan_mode", ""))
    cpu = parse_initializer(fields.get("cpu", ""))
    gpu = parse_initializer(fields.get("gpu", ""))
    kbd_bl = parse_initializer(fields.get("kbd_bl", ""))

    shift_modes = modes_from(shift_mode.get("modes"))
    fan_modes = modes_from(fan_mode.get("modes"))

    features: set[str] = set()
    if is_supported(shift_mode.get("address")) and shift_modes:
        features.add("power_modes")
    if is_supported(super_battery.get("address")):
        features.add("super_battery")
    if is_supported(fan_mode.get("address")) and fan_modes:
        features.add("fan_modes")
    if "FM_ADVANCED_NAME" in fan_modes:
        features.add("fan_curve")
    if is_supported(cooler_boost.get("address")):
        features.add("cooler_boost")
    if is_supported(fields.get("charge_control_address")):
        features.add("charge_limit")
    if is_supported(webcam.get("address")) and is_supported(webcam.get("block_address")):
        features.add("webcam")
    if is_supported(fn_win_swap.get("address")):
        features.add("fn_swap")
    if is_supported(kbd_bl.get("bl_state_address")):
        features.add("keyboard_light")
    if is_supported(kbd_bl.get("bl_mode_address")):
        features.add("keyboard_light_mode")
    if (is_supported(cpu.get("rt_temp_address"))
            or is_supported(cpu.get("rt_fan_speed_address"))):
        features.add("cpu_sensors")
    if (is_supported(gpu.get("rt_temp_address"))
            or is_supported(gpu.get("rt_fan_speed_address"))):
        features.add("gpu_sensors")
    return [key for key in FEATURE_KEYS if key in features]


def generation_for(config: str) -> str:
    prefix = config.split("_", 1)[0]
    if prefix == "G1":
        return "Gen 1 (WMI1)"
    if prefix == "G2":
        return "Gen 2 (WMI2)"
    return prefix


def generate(source: Path) -> str:
    text = strip_comments(source.read_text(encoding="utf-8"))

    allowed = brace_blocks(
        text,
        r'static\s+const\s+char\s+\*ALLOWED_FW_([A-Za-z0-9_]+)\s*\[\]\s*(?:__initconst)?\s*=',
    )
    configs = brace_blocks(
        text,
        r'static\s+struct\s+msi_ec_conf\s+CONF_([A-Za-z0-9_]+)\s*(?:__initdata)?\s*=',
    )

    rows: list[tuple[str, str, str, list[str]]] = []
    seen: set[str] = set()
    for config_name, conf_body in configs.items():
        fields = parse_initializer(conf_body)
        fw_array = fields.get("allowed_fw", "")
        array_match = re.search(r"ALLOWED_FW_([A-Za-z0-9_]+)", fw_array)
        array_name = array_match.group(1) if array_match else config_name
        body = allowed.get(array_name, "")
        firmwares = re.findall(r'"([^"]+)"', body)
        features = compute_features(conf_body)
        for firmware in firmwares:
            if firmware in seen:
                raise SystemExit(f"duplicate firmware entry: {firmware}")
            seen.add(firmware)
            rows.append((firmware, config_name, generation_for(config_name), features))

    rows.sort(key=lambda row: row[0])

    lines = [
        "# MSI Control allowed firmware list",
        "# Generated from msi-ec/msi-ec.c by packaging/linux/generate_allowed_firmware.py.",
        "# Do not edit by hand. Regenerate after updating the bundled msi-ec driver.",
        "#",
        "# Columns are tab-separated:",
        "#   firmware  config  generation  features (comma-separated)",
        "# Feature keys: " + ", ".join(FEATURE_KEYS),
    ]
    for firmware, config, generation, features in rows:
        lines.append("\t".join([firmware, config, generation, ",".join(features)]))
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, default=SOURCE)
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    parser.add_argument(
        "--check",
        action="store_true",
        help="fail if the output file is missing or differs from generated data",
    )
    args = parser.parse_args()

    content = generate(args.source)
    if args.check:
        if not args.output.exists():
            print(f"{args.output} is missing; run {Path(__file__).name}", file=sys.stderr)
            return 1
        current = args.output.read_text(encoding="utf-8")
        if current != content:
            print(
                f"{args.output} is stale; run {Path(__file__).name}",
                file=sys.stderr,
            )
            return 1
        print(f"{args.output} is up to date")
        return 0

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(content, encoding="utf-8")
    print(f"Wrote {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
