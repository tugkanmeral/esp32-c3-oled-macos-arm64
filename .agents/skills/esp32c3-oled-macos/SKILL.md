---
name: esp32c3-oled-macos
description: >-
  Compile, upload, and troubleshoot Arduino sketches for the ESP32-C3 SuperMini
  0.42" OLED (72x40 SSD1306 I2C) board natively on macOS Apple Silicon (arm64)
  without Rosetta 2 or Arduino IDE. Use this skill whenever the user asks to
  write, build, flash, or debug code for an ESP32-C3 0.42" OLED board on macOS.
---

# ESP32-C3 0.42" OLED — macOS Native (ARM64) Workflow

Use this workflow to write, compile, and flash Arduino sketches to the **ESP32-C3 SuperMini 0.42" OLED** board on Apple Silicon Macs **without Rosetta 2**.

## 1. Mandatory Hardware & Code Rules

Always follow these invariants when authoring `.ino` sketches for this board:

* **Display Driver & Resolution:** `72x40` pixels, `SSD1306`, I2C address `0x3C` (do **not** use `Adafruit_SSD1306`, which lacks native `72x40` buffer offsets; always use **`U8g2`**).
* **Hardwired Pins:** `SCL = GPIO 6`, `SDA = GPIO 5`, `Reset = U8X8_PIN_NONE`.
* **Exact U8g2 Constructor:**
  ```cpp
  #include <Arduino.h>
  #include <U8g2lib.h>
  #include <Wire.h>

  // Parameter order: (rotation, reset, clock/SCL, data/SDA)
  U8G2_SSD1306_72X40_ER_F_HW_I2C u8g2(U8G2_R0, U8X8_PIN_NONE, 6, 5);
  ```
* **Forward Declarations Required (No `ctags`):** Because the legacy Intel `ctags` preprocessor is bypassed on `arm64`, write valid C++ order — define all helper functions (or their prototypes) **above** `void setup()` and `void loop()`.
* **Board FQBN:** Always include `CDCOnBoot=cdc` so native USB serial and auto-reset remain active:
  `esp32:esp32:esp32c3:CDCOnBoot=cdc`

## 2. Check Prerequisites (Ask Before Installing)

Verify that tools and libraries exist before installing anything. Never install packages without explicit user approval:

1. Check `arduino-cli`: `which arduino-cli` (if missing, ask to run `brew install arduino-cli`).
2. Check ESP32 core (`esp32:esp32`): `arduino-cli core list`
   * If missing, ask permission to run:
     ```bash
     arduino-cli core update-index --additional-urls https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
     arduino-cli core install esp32:esp32 --additional-urls https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
     ```
3. Check `U8g2` library: `arduino-cli lib list`
   * If missing, ask permission to run: `arduino-cli lib install "U8g2"`

## 3. Compile Natively (Bypassing x86 `ctags`)

Run the bundled helper script [build.sh](./scripts/build.sh) or invoke `arduino-cli` directly with `tools.ctags.pattern=/usr/bin/true`:

```bash
arduino-cli compile \
  -b esp32:esp32:esp32c3:CDCOnBoot=cdc \
  --build-property "tools.ctags.pattern=/usr/bin/true" \
  "<path/to/sketch_folder>"
```

**Validation:** Confirm exit code `0` and `Sketch uses ... bytes` in the output.

## 4. Detect Port and Upload

1. List serial ports: `ls /dev/cu.usbmodem*` (typical port: `/dev/cu.usbmodem1201` or similar).
2. Flash using [upload.sh](./scripts/upload.sh) or run:
   ```bash
   arduino-cli upload \
     -p /dev/cu.usbmodemXXXX \
     -b esp32:esp32:esp32c3:CDCOnBoot=cdc \
     "<path/to/sketch_folder>"
   ```
3. **Validation:** Confirm `Hash of data verified.` and `Hard resetting via RTS pin...` in the output.

## 5. Detailed Reference & Troubleshooting

Read [hardware-and-troubleshooting.md](./references/hardware-and-troubleshooting.md) if you encounter:
* `fatal error: U8g2lib.h: No such file or directory` when `U8g2` is already in `~/Documents/Arduino/libraries` (macOS TCC Documents folder permission)
* `bad CPU type in executable` errors
* Missing `/dev/cu.usbmodem*` port (ROM bootloader recovery via `BOOT` + `RST`)
* Font selection or Turkish/UTF-8 character rendering on the `72x40` screen
