# ESP32-C3 0.42" OLED on macOS Apple Silicon (No Rosetta 2, No IDE)

A clean, minimal, **100% native `arm64`** starter project, documentation guide, and AI Agent Skill for compiling and flashing the **ESP32-C3 SuperMini 0.42" OLED (`72×40` SSD1306)** board on Apple Silicon Macs—**without installing Rosetta 2, Arduino IDE, or multi-gigabyte ESP-IDF environments**.

---

## Why This Repository Exists: The Problem & How We Solved It

This repository was born out of a real-world roadblock: getting a simple program onto an **ESP32-C3 0.42" OLED** board from an Apple Silicon Mac (`arm64`) running strictly without **Rosetta 2** and without bloated toolchains.

### What Went Wrong With Standard Approaches

1. **PlatformIO Failed Immediately (`x86_64` Toolchain):**
   The default PlatformIO `espressif32` platform pulled an Intel (`x86_64`) RISC-V toolchain (`toolchain-riscv32-esp`), failing right away on a Rosetta-free Apple Silicon Mac with `bad CPU type in executable`.
2. **ESP-IDF Was Overkill for Lightweight Projects:**
   Full ESP-IDF installations required downloading gigabytes of dependencies, Python virtual environments, and CMake/Ninja toolchains—while losing direct compatibility with lightweight Arduino sketches and libraries.
3. **Arduino IDE Hit the Hidden `ctags` Trap:**
   Espressif's official Arduino core (`esp32:esp32`) actually ships **native `arm64`** binaries for both the RISC-V compiler (`riscv32-esp-elf-g++`) and `esptool`. Yet compiling inside Arduino IDE *still* failed with:
   ```text
   fork/exec .../packages/builtin/tools/ctags/5.8-arduino11/ctags: bad CPU type in executable
   ```
   **Root cause:** Before invoking the compiler, Arduino unconditionally runs `builtin:ctags@5.8-arduino11`—a legacy Intel-only (`x86_64`) binary—to auto-generate C++ function prototypes from `.ino` files. Worse, replacing that binary with a standard `arm64` `ctags` from Homebrew caused mysterious C++ syntax errors (`expected constructor, destructor, or type conversion before ';' token`) because Arduino's preprocessor expects custom `arduino-ctags` output fields and strips the `void` return type from `void setup()` and `void loop()` when those fields are absent.
4. **The `72×40` OLED Offset Quirks:**
   Standard `128×64` SSD1306 libraries display nothing or garbled pixels because the `0.42"` panel maps a `72×40` window centered at offset `(28, 24)` inside the SSD1306's `128×64` GDDRAM, hardwired to `SDA = GPIO 5` and `SCL = GPIO 6`.

### How We Solved It

* **Native CLI Engine:** Used **`arduino-cli`** (`arm64` native via Homebrew) paired with Espressif's `esp32:esp32` core—keeping the native `arm64` RISC-V compiler and `esptool` while dropping the GUI IDE.
* **Clean `ctags` Bypass:** Passed a single build property to `arduino-cli compile`:
  ```text
  --build-property "tools.ctags.pattern=/usr/bin/true"
  ```
  This cleanly skips the legacy `x86_64` `ctags` binary using macOS's built-in `/usr/bin/true` without touching or patching any system files. As long as sketches follow standard C++ declaration order (declaring helper functions above `setup()`), `ctags` prototype generation is completely unnecessary.
* **Exact `72×40` Display Driver & Native USB:** Configured **`U8g2`** (`U8G2_SSD1306_72X40_ER_F_HW_I2C`) for pixel-accurate `72×40` rendering and enabled `CDCOnBoot=cdc` so native USB-Serial/JTAG flashing finishes in ~1.1 seconds.

---

## Hardware Specifications & Pinout

| Feature | Specification |
| :--- | :--- |
| **Microcontroller** | Espressif ESP32-C3 (32-bit RISC-V, 160 MHz, 4 MB Flash) |
| **USB Interface** | Native USB-Serial/JTAG (`CDCOnBoot=cdc`) |
| **OLED Controller** | SSD1306 (`0.42"` Monochrome I2C OLED, Address `0x3C`) |
| **Visible Resolution** | `72 × 40` pixels |
| **Hardwired I2C Pins** | `SCL = GPIO 6`, `SDA = GPIO 5`, `Reset = U8X8_PIN_NONE` |

---

## Required Tools & Libraries

| Component | Package | Purpose |
| :--- | :--- | :--- |
| **CLI Builder** | `arduino-cli` | Native `arm64` build & upload tool (`brew install arduino-cli`) |
| **Board Core** | `esp32:esp32` | Official Espressif Arduino core (includes `esp-rv32` compiler, `esptool`, and `Wire`) |
| **OLED Library** | `U8g2` (`oliver`) | Graphics library with native `72×40` SSD1306 buffer offset support |
| **I2C Library** | `Wire` | Built into `esp32:esp32` core (no separate installation required) |

For the complete dependency breakdown, font selection table, and macOS troubleshooting steps, see **[docs/SETUP_AND_LIBRARIES.md](./docs/SETUP_AND_LIBRARIES.md)**.

---

## Quick Start (macOS Apple Silicon)

### 1. One-Time Setup

```bash
# Install arduino-cli
brew install arduino-cli

# Install Espressif ESP32 core and U8g2 library
make setup
```

### 2. Compile an Example

```bash
# Build default example (examples/01_static_frame)
make build

# Build the scrolling text example
make build SKETCH=examples/02_scrolling_text
```

### 3. Flash to ESP32-C3

Connect the board via a data-capable USB cable and run:

```bash
# Compile and upload (auto-detects /dev/cu.usbmodem*)
make flash

# Flash the scrolling text example
make flash SKETCH=examples/02_scrolling_text
```

---

## Repository Structure

```text
.
├── .agents/
│   └── skills/
│       └── esp32c3-oled-macos/                  # Reusable AI Agent Skill package
│           ├── SKILL.md                         # Workflow instructions for AI coding agents
│           ├── scripts/
│           │   ├── build.sh                     # Native arm64 compile script (ctags bypass)
│           │   └── upload.sh                    # Auto port detection & flash script
│           └── references/
│               └── hardware-and-troubleshooting.md
├── docs/
│   └── SETUP_AND_LIBRARIES.md                   # Complete library & troubleshooting guide
├── examples/
│   ├── 01_static_frame/
│   │   └── 01_static_frame.ino                  # 72x40 border + "ESP32-C3 OK" verification sketch
│   └── 02_scrolling_text/
│       └── 02_scrolling_text.ino                # Smooth UTF-8 horizontal scrolling text sketch
├── Makefile                                     # Convenience targets (setup, build, upload, flash)
└── README.md
```

---

## AI Agent Skill (`esp32c3-oled-macos`)

This repository includes a ready-to-use **Agent Skill** under [`.agents/skills/esp32c3-oled-macos/`](./.agents/skills/esp32c3-oled-macos/SKILL.md):

* **Workspace Discovery (Automatic):** Compatible AI coding agents (such as Google Antigravity) automatically load this skill when working inside this repository—applying the exact `72×40` `U8g2` constructor, GPIO pins, `CDCOnBoot=cdc` flag, and `ctags` bypass without trial and error.
* **Optional Global Installation:** To make this skill available across all workspaces on your Mac:
  ```bash
  mkdir -p ~/.gemini/config/skills
  cp -R .agents/skills/esp32c3-oled-macos ~/.gemini/config/skills/
  ```
