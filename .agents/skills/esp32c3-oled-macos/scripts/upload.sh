#!/usr/bin/env bash
set -euo pipefail

# ESP32-C3 0.42" OLED - Auto Port Detection & Flash Script
# Usage: ./upload.sh [sketch_dir] [port]

SKETCH_DIR="${1:-examples/01_static_frame}"
PORT="${2:-}"
FQBN="esp32:esp32:esp32c3:CDCOnBoot=cdc"

if ! command -v arduino-cli >/dev/null 2>&1; then
  echo "Error: 'arduino-cli' not found. Install it via: brew install arduino-cli" >&2
  exit 1
fi

if [[ -z "${PORT}" ]]; then
  PORT="$(ls /dev/cu.usbmodem* 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "${PORT}" ]]; then
  echo "Error: No ESP32-C3 USB port (/dev/cu.usbmodem*) detected." >&2
  echo "Connect the board via a data-capable USB cable or pass the port explicitly: $0 \"${SKETCH_DIR}\" /dev/cu.usbmodemXXXX" >&2
  exit 1
fi

echo "==> Uploading: ${SKETCH_DIR} -> ${PORT}"
arduino-cli upload \
  -p "${PORT}" \
  -b "${FQBN}" \
  "${SKETCH_DIR}"
echo "==> Upload complete!"
