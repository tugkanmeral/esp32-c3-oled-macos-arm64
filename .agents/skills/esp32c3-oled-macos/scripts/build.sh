#!/usr/bin/env bash
set -euo pipefail

# ESP32-C3 0.42" OLED - Native macOS Apple Silicon (No-Rosetta) Build Script
# Usage: ./build.sh [sketch_dir]

SKETCH_DIR="${1:-examples/01_static_frame}"
FQBN="esp32:esp32:esp32c3:CDCOnBoot=cdc"

if ! command -v arduino-cli >/dev/null 2>&1; then
  echo "Error: 'arduino-cli' not found. Install it via: brew install arduino-cli" >&2
  exit 1
fi

echo "==> Compiling: ${SKETCH_DIR} (${FQBN})"
arduino-cli compile \
  -b "${FQBN}" \
  --build-property "tools.ctags.pattern=/usr/bin/true" \
  "${SKETCH_DIR}"
echo "==> Build succeeded!"
