/*
 * ESP32-C3 SuperMini 0.42" OLED - Example 01: Static Frame & Hardware Check
 *
 * Hardware:
 *   Board   : ESP32-C3 (32-bit RISC-V, 160 MHz, 4 MB Flash)
 *   Display : 0.42" Monochrome OLED, 72x40 pixels, SSD1306 (I2C address: 0x3C)
 *   Pins    : SCL = GPIO 6, SDA = GPIO 5, Reset = None (U8X8_PIN_NONE)
 *
 * Note:
 *   When compiling natively on macOS Apple Silicon without Rosetta 2, the legacy
 *   x86_64 ctags preprocessor step is bypassed. Always declare helper functions
 *   above setup() and loop() as required by standard C++.
 */

#include <Arduino.h>
#include <U8g2lib.h>
#include <Wire.h>

// Parameter order: (rotation, reset, clock/SCL, data/SDA)
U8G2_SSD1306_72X40_ER_F_HW_I2C u8g2(U8G2_R0, U8X8_PIN_NONE, 6, 5);

void drawTestScreen() {
  u8g2.clearBuffer();

  // Outer border confirming exact 72x40 pixel alignment
  u8g2.drawFrame(0, 0, 72, 40);

  // Header line
  u8g2.setFont(u8g2_font_6x10_tr);
  u8g2.drawStr(12, 14, "ESP32-C3");

  // Status line
  u8g2.setFont(u8g2_font_helvB12_tr);
  u8g2.drawStr(23, 33, "OK");

  u8g2.sendBuffer();
}

void setup() {
  Serial.begin(115200);
  delay(300);

  u8g2.begin();
  drawTestScreen();

  Serial.println("ESP32-C3 72x40 OLED static test initialized.");
}

void loop() {
  delay(1000);
}
