/*
 * ESP32-C3 SuperMini 0.42" OLED - Example 02: Smooth Horizontal Scrolling Text
 *
 * Hardware:
 *   Board   : ESP32-C3 (32-bit RISC-V, 160 MHz, 4 MB Flash)
 *   Display : 0.42" Monochrome OLED, 72x40 pixels, SSD1306 (I2C address: 0x3C)
 *   Pins    : SCL = GPIO 6, SDA = GPIO 5, Reset = None (U8X8_PIN_NONE)
 *
 * Description:
 *   Smoothly scrolls UTF-8 text from right to left across the 72x40 display
 *   and seamlessly wraps once the text completely exits the left edge.
 */

#include <Arduino.h>
#include <U8g2lib.h>
#include <Wire.h>

// Parameter order: (rotation, reset, clock/SCL, data/SDA)
U8G2_SSD1306_72X40_ER_F_HW_I2C u8g2(U8G2_R0, U8X8_PIN_NONE, 6, 5);

const char* scrollText = "github.com/tugkanmeral";
const int scrollDelayMs = 28; // Lower value = faster scroll

int16_t textWidth = 0;
int16_t xPos = 72;
const int16_t yPos = 26;

void setup() {
  Serial.begin(115200);

  u8g2.begin();
  u8g2.enableUTF8Print();

  // _te suffix enables extended Latin characters
  u8g2.setFont(u8g2_font_helvB14_te);

  textWidth = u8g2.getUTF8Width(scrollText);
  xPos = 72;
}

void loop() {
  u8g2.clearBuffer();
  u8g2.drawUTF8(xPos, yPos, scrollText);
  u8g2.sendBuffer();

  xPos--;
  if (xPos < -textWidth) {
    xPos = 72;
  }

  delay(scrollDelayMs);
}
