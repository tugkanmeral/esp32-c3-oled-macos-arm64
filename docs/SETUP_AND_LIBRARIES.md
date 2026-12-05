# Required Libraries & macOS Native Setup Guide

This document lists every tool, core package, and library required to compile and flash firmware onto the **ESP32-C3 SuperMini 0.42" OLED (`72×40`)** board on macOS Apple Silicon (`arm64`) without Rosetta 2.

---

## 1. Complete List of Required Tools & Libraries

### A. Command-Line Build Tool (`arduino-cli`)
Provides full compilation, library management, board management, and serial flashing from the terminal or any code editor (VS Code, Antigravity, Neovim, etc.) as a native `arm64` binary.

```bash
brew install arduino-cli
```

### B. ESP32 Board Core (`esp32:esp32`)
Official Arduino core maintained by Espressif Systems (verified with `v3.3.12`). Installing this core automatically fetches the following native `arm64` tools and built-in libraries:

* **`esp-rv32` (`riscv32-esp-elf-g++`):** Native `arm64` C/C++ cross-compiler targeting the ESP32-C3 32-bit RISC-V CPU.
* **`esp32c3-libs`:** Precompiled ESP32-C3 SDK, Wi-Fi, BLE, and USB-Serial/JTAG libraries.
* **`esptool_py`:** Native `arm64` flasher utility used to write `.bin` images over USB.
* **Built-in Core Libraries (bundled automatically—no separate install needed):**
  * `Arduino.h` — Core GPIO, timing (`delay`, `millis`), and USB CDC `Serial` APIs.
  * `Wire.h` — Hardware I2C driver required by the onboard SSD1306 OLED.
  * `WiFi.h`, `BLE`, `WebServer.h`, `Preferences.h`, `SPI.h`, `LittleFS.h` — Ready for connected IoT projects.

**Installation commands:**
```bash
arduino-cli core update-index \
  --additional-urls https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json

arduino-cli core install esp32:esp32 \
  --additional-urls https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
```

### C. Display Graphics Library (`U8g2`)
The onboard `0.42"` OLED screen has a physical resolution of `72×40` pixels mapped to offset `(28, 24)` inside the SSD1306 controller's `128×64` RAM buffer. **`U8g2`** (by `oliver` / `olikraus`, verified with `v2.36.19`) natively supports this exact display geometry.

**Installation command:**
```bash
arduino-cli lib install "U8g2"
```

**Verify installed core and libraries:**
```bash
arduino-cli core list
arduino-cli lib list
```

---

## 2. Mandatory Headers & Display Constructor

Include these three headers and initialize `U8g2` with the exact constructor below in every sketch:

```cpp
#include <Arduino.h>
#include <U8g2lib.h>
#include <Wire.h>

// Parameter order: (rotation, reset_pin, scl_pin, sda_pin)
U8G2_SSD1306_72X40_ER_F_HW_I2C u8g2(U8G2_R0, U8X8_PIN_NONE, 6, 5);
```

* **`_F_` (Full Frame Buffer):** Allocates the full `72×40` frame (`360 bytes`) in RAM for flicker-free `clearBuffer()` → draw → `sendBuffer()` updates.
* **`SCL = 6`, `SDA = 5`:** Fixed onboard I2C traces wired to the `0.42"` OLED panel.
* **`U8X8_PIN_NONE`:** The onboard OLED has no dedicated reset pin wired to a GPIO.

---

## 3. Compiling on Apple Silicon Without Rosetta 2

### Why Standard Arduino Builds Fail Without Rosetta 2
During `.ino` preprocessing, Arduino runs `builtin:ctags@5.8-arduino11` to scan functions and auto-insert C++ forward declarations. That binary is compiled exclusively for Intel (`x86_64`), triggering:

```text
fork/exec .../packages/builtin/tools/ctags/5.8-arduino11/ctags: bad CPU type in executable
```

### The Native Solution
Override `tools.ctags.pattern` with `/usr/bin/true` at compile time:

```bash
arduino-cli compile \
  -b esp32:esp32:esp32c3:CDCOnBoot=cdc \
  --build-property "tools.ctags.pattern=/usr/bin/true" \
  examples/01_static_frame
```

> **Important C++ Rule:** Because automatic prototype generation is skipped, always define custom helper functions **above** `void setup()` and `void loop()` (or place explicit function prototypes at the top of your sketch).

---

## 4. Flashing & Serial Monitor

Always pass **`CDCOnBoot=cdc`** in the board FQBN so the ESP32-C3's native USB-Serial/JTAG port stays active after boot:

```bash
# 1) Check connected USB modem port
ls /dev/cu.usbmodem*

# 2) Flash compiled firmware
arduino-cli upload \
  -p /dev/cu.usbmodem1201 \
  -b esp32:esp32:esp32c3:CDCOnBoot=cdc \
  examples/01_static_frame

# 3) Open serial monitor (Ctrl+C to exit)
arduino-cli monitor -p /dev/cu.usbmodem1201 -c baudrate=115200
```

---

## 5. Recommended `U8g2` Fonts for `72×40` Screens

| Use Case | Font Name | Approx. Height | Character Coverage |
| :--- | :--- | :--- | :--- |
| Compact multi-line info (3–4 lines) | `u8g2_font_6x10_tr` | ~7 px | Standard ASCII (`32..127`) |
| Crisp medium status text | `u8g2_font_helvB10_tr` | ~10 px | Standard ASCII (`32..127`) |
| Bold headline / scrolling banner | `u8g2_font_helvB14_tr` / `_te` | ~14 px | ASCII / Extended Latin |
| Full Unicode Latin Extended-A | `u8g2_font_unifont_t_latin` | ~12 px | Extended Unicode (`drawUTF8`) |

When rendering UTF-8 strings, call `u8g2.enableUTF8Print();` inside `setup()` and use `u8g2.drawUTF8()` + `u8g2.getUTF8Width()`.

---

## 6. Troubleshooting

1. **`U8g2lib.h: No such file or directory` even though `U8g2` is installed:**
   * By default, Arduino stores user libraries in `~/Documents/Arduino/libraries`. macOS privacy controls (TCC) block terminals or editors lacking **Documents Folder** permission from reading that directory.
   * **Fix:** Open **System Settings → Privacy & Security → Files and Folders** and enable **Documents Folder** access for your terminal or IDE.
2. **Board is plugged in, but `/dev/cu.usbmodem*` does not appear:**
   * Verify you are using a USB cable that carries data (not a charge-only cable).
   * If the board previously ran firmware compiled without `CDCOnBoot=cdc`, enter ROM bootloader mode manually: hold **BOOT** (`GPIO 9`), tap **RST**, then release **BOOT**. Once `/dev/cu.usbmodem*` appears, run `make flash` and press **RST** once.
