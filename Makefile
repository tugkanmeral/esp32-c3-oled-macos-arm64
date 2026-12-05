FQBN      ?= esp32:esp32:esp32c3:CDCOnBoot=cdc
SKETCH    ?= examples/01_static_frame
PORT      ?= $(shell ls /dev/cu.usbmodem* 2>/dev/null | head -n 1)
ESP32_URL := https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json

.PHONY: help setup build upload flash ports monitor

help:
	@echo "Available targets:"
	@echo "  make setup                         - Install ESP32 Arduino core and U8g2 library"
	@echo "  make build [SKETCH=...]            - Compile sketch natively on arm64 (default: $(SKETCH))"
	@echo "  make upload [PORT=...]             - Upload compiled firmware to ESP32-C3"
	@echo "  make flash [SKETCH=...] [PORT=...] - Compile and immediately upload to ESP32-C3"
	@echo "  make ports                         - List connected USB serial ports"
	@echo "  make monitor [PORT=...]            - Open 115200 baud serial monitor"

setup:
	arduino-cli core update-index --additional-urls $(ESP32_URL)
	arduino-cli core install esp32:esp32 --additional-urls $(ESP32_URL)
	arduino-cli lib install "U8g2"

build:
	./.agents/skills/esp32c3-oled-macos/scripts/build.sh "$(SKETCH)"

upload:
	./.agents/skills/esp32c3-oled-macos/scripts/upload.sh "$(SKETCH)" "$(PORT)"

flash: build upload

ports:
	@ls /dev/cu.usbmodem* /dev/cu.usbserial* 2>/dev/null || echo "No USB serial ports detected."

monitor:
	@if [ -z "$(PORT)" ]; then echo "Error: No serial port detected."; exit 1; fi
	arduino-cli monitor -p "$(PORT)" -c baudrate=115200
