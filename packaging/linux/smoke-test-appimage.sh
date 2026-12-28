#!/usr/bin/env bash
# Headless smoke test for a built MSI Control AppImage.
# Renders the five tabs (normal state) plus the forced Setup and Unsupported
# states to PNG files and validates each PNG header/dimensions.
#
# Usage: packaging/linux/smoke-test-appimage.sh <path/to/MSI-Control.AppImage> [outdir]
set -euo pipefail

APPIMAGE=${1:-}
if [[ -z "$APPIMAGE" || ! -x "$APPIMAGE" ]]; then
    echo "Usage: $0 <path/to/MSI-Control.AppImage> [outdir]" >&2
    exit 1
fi
APPIMAGE=$(cd "$(dirname "$APPIMAGE")" && pwd)/$(basename "$APPIMAGE")
OUTDIR=${2:-"$(mktemp -d /tmp/msi-control-smoke-XXXXXX)"}
mkdir -p "$OUTDIR"

export APPIMAGE_EXTRACT_AND_RUN=1
export QT_QPA_PLATFORM=offscreen

run_shot() {
    local name="$1" state="$2" tab="$3" size="$4"
    local out="$OUTDIR/$name.png"
    local log="$OUTDIR/$name.log"
    rm -f "$out"
    echo "==> $name (state=$state tab=$tab ${size})"
    if command -v timeout >/dev/null 2>&1; then
        timeout 60 env MCC_FORCE_STATE="$state" MCC_SCREENSHOT="$out" \
            MCC_SCREENSHOT_TAB="$tab" MCC_SCREENSHOT_SIZE="$size" \
            "$APPIMAGE" >"$log" 2>&1 || {
                echo "ERROR: $name failed" >&2
                cat "$log" >&2
                exit 1
            }
    else
        env MCC_FORCE_STATE="$state" MCC_SCREENSHOT="$out" \
            MCC_SCREENSHOT_TAB="$tab" MCC_SCREENSHOT_SIZE="$size" \
            "$APPIMAGE" >"$log" 2>&1 || {
                echo "ERROR: $name failed" >&2
                cat "$log" >&2
                exit 1
            }
    fi
    if [[ ! -s "$out" ]]; then
        echo "ERROR: $name did not produce $out" >&2
        cat "$log" >&2
        exit 1
    fi
    python3 - "$out" <<'PY'
import struct
import sys
from pathlib import Path

path = Path(sys.argv[1])
data = path.read_bytes()
if len(data) < 24 or data[:8] != b"\x89PNG\r\n\x1a\n":
    raise SystemExit(f"not a PNG: {path}")
width, height = struct.unpack(">II", data[16:24])
if width < 800 or height < 500:
    raise SystemExit(f"unexpected screenshot size {width}x{height} for {path}")
print(f"    ok: {width}x{height}, {len(data)} bytes")
PY
}

for tab in 0 1 2 3 4; do
    run_shot "normal-tab$tab" normal "$tab" 1200x760
done
run_shot "setup" setup 0 900x600
run_shot "unsupported" unsupported 0 900x600
run_shot "unlisted" unlisted 0 900x600
run_shot "unverified" unverified 0 900x600

echo "Smoke test passed. Screenshots: $OUTDIR"
