# ESP32-C3 0.42" OLED — Hardware Reference & macOS Troubleshooting

## 1. Hardware Specifications

| Component | Value |
| :--- | :--- |
| **MCU** | Espressif ESP32-C3 (32-bit RISC-V single-core @ 160 MHz) |
| **Flash** | 4 MB Embedded Flash |
| **USB Interface** | Native USB-Serial/JTAG (no external CH340/CP2102 chip) |
| **OLED Controller** | SSD1306 (I2C address `0x3C`) |
| **Visible Resolution** | `72 × 40` pixels (`0.42"` diagonal) |
| **I2C Pins (Hardwired)** | `SDA = GPIO 5`, `SCL = GPIO 6`, `RST = None (U8X8_PIN_NONE)` |
| **Onboard Status LED** | `GPIO 8` (active-low on most SuperMini boards) |
| **BOOT Button** | `GPIO 9` |

### Why 72×40 Needs `U8G2_SSD1306_72X40_ER_F_HW_I2C`
The SSD1306 controller has an internal `128 × 64` pixel GDDRAM buffer, while the physical `0.42"` glass panel only wires a centered `72 × 40` window (`X offset = 28`, `Y offset = 24`). Libraries hard-coded for `128 × 64` or `128 × 32` draw outside the visible glass area. `U8G2_SSD1306_72X40_ER_F_HW_I2C` maps coordinates `(0, 0) .. (71, 39)` directly to the visible panel.

---

## 2. Font & UTF-8 / Turkish Character Tips for 72×40

Because the vertical height is `40` pixels:
* **Small multi-line UI (3–4 lines):** `u8g2_font_6x10_tr` or `u8g2_font_5x8_tr`
* **Medium bold status (1–2 lines):** `u8g2_font_helvB12_tr` or `u8g2_font_helvB14_tr`
* **UTF-8 / Extended Characters:**
  * Call `u8g2.enableUTF8Print();` in `setup()`.
  * Use `u8g2.drawUTF8(x, y, text)` and `u8g2.getUTF8Width(text)` instead of `drawStr` / `getStrWidth`.
  * Font suffixes in U8g2:
    * `_tr`: ASCII `32..127` only (smallest flash footprint).
    * `_tf`: ISO-8859-1 (`32..255`, includes `Ç, Ö, Ü, ç, ö, ü`).
    * `_te` or `u8g2_font_unifont_t_latin`: Latin Extended-A (`0x0100..0x024F`, includes Turkish `Ğ, ğ, Ş, ş, İ, ı`).

---

## 3. macOS Apple Silicon Troubleshooting

### Error: `fork/exec .../ctags/5.8-arduino11/ctags: bad CPU type in executable`
* **Cause:** Arduino's `builtin:ctags@5.8-arduino11` binary is compiled for Intel (`x86_64`) and fails on Apple Silicon (`arm64`) Macs without Rosetta 2. Replacing it with standard Exuberant/Universal `ctags` strips function return types (`void`) because Arduino expects custom `arduino-ctags` output fields.
* **Fix:** Pass `--build-property "tools.ctags.pattern=/usr/bin/true"` to `arduino-cli compile` and ensure any custom functions in `.ino` files are declared above `setup()`/`loop()`.

### Error: `U8g2lib.h: No such file or directory` (when `U8g2` is installed in `~/Documents/Arduino/libraries`)
* **Cause:** macOS Transparency, Consent, and Control (TCC) blocks apps/terminals without **Documents Folder** permission from listing `~/Documents/Arduino/libraries` (`operation not permitted`).
* **Fix:** Grant **Documents Folder** access under **System Settings → Privacy & Security → Files and Folders** for the host app (Terminal, VS Code, or Antigravity), or pass `--libraries <custom_dir>` pointing outside `~/Documents`.

### Port `/dev/cu.usbmodem*` Does Not Appear
* **Cause:** Either a charge-only USB cable is connected, or the board was previously flashed with `CDCOnBoot=default` (disabled).
* **Fix (Bootloader Recovery):**
  1. Hold down the **BOOT** button (`GPIO 9`).
  2. Press and release the **RST** button while still holding **BOOT**.
  3. Release **BOOT**. The ROM USB-Serial/JTAG bootloader will enumerate as `/dev/cu.usbmodem*`.
  4. Flash with `-b esp32:esp32:esp32c3:CDCOnBoot=cdc`, then press **RST** once after upload completes.
