#pragma once

#include <Arduino.h>

// ============================================================================
// BlazePods DIY - Gemeinsames Hardware-Pinout & ESP-NOW / BLE Protokoll
// Ziel-Hardware: ESP32-C3 SuperMini (identisch für alle 8 Pods)
// (Kopie aus firmware/common/blazepod_protocol.h für direkten Arduino-IDE-Build)
// ============================================================================

#define PIN_PIEZO_ADC     0
#define PIN_TACTILE_BTN   1
#define PIN_BATT_ADC      2
#define PIN_LED_DATA      4
#define PIN_STATUS_LED    8

#define USE_PIEZO_SENSOR   true
#define USE_TACTILE_SWITCH true

#define NUM_LEDS           12
#define DEFAULT_BRIGHTNESS 140

#define MAX_PODS           8
#define ESPNOW_CHANNEL     1
#define PACKET_MAGIC       0xB5

#define BLE_DEVICE_NAME    "SnooPod-Master"
#define BLE_SERVICE_UUID   "6E400001-B5A3-F393-E0A9-E50E24DCCA9E"
#define BLE_CHAR_RX_UUID   "6E400002-B5A3-F393-E0A9-E50E24DCCA9E"
#define BLE_CHAR_TX_UUID   "6E400003-B5A3-F393-E0A9-E50E24DCCA9E"

enum BlazeMsgType : uint8_t {
  MSG_CMD_LIGHT       = 1,
  MSG_CMD_OFF         = 2,
  MSG_CMD_CONFIG      = 3,
  MSG_CMD_PING        = 4,
  MSG_EVT_HIT         = 10,
  MSG_EVT_TIMEOUT     = 11,
  MSG_EVT_HEARTBEAT   = 12
};

enum LightMode : uint8_t {
  MODE_ARMED_SOLID    = 0,
  MODE_IDENTIFY_BLINK = 1,
  MODE_DECOY_ARMED    = 2,
  MODE_INDICATOR_ONLY = 3
};

typedef struct __attribute__((packed)) {
  uint8_t  magic;
  uint8_t  msgType;
  uint8_t  podId;
  uint8_t  seq;
  uint8_t  r;
  uint8_t  g;
  uint8_t  b;
  uint8_t  mode;
  uint32_t valueMs;
  uint16_t extra;
  uint16_t reserved;
} BlazePacket;

inline uint16_t readBatteryMillivolts() {
  uint32_t sumMv = 0;
  for (int i = 0; i < 8; i++) {
    sumMv += analogReadMilliVolts(PIN_BATT_ADC);
  }
  return (uint16_t)((sumMv / 8) * 2);
}

inline uint8_t batteryMvToPercent(uint16_t mv) {
  if (mv <= 3300) return 0;
  if (mv >= 4180) return 100;
  return (uint8_t)map(mv, 3300, 4180, 0, 100);
}

inline uint16_t sensitivityToPiezoThreshold(uint8_t sensitivity) {
  uint8_t s = constrain(sensitivity, 1, 10);
  return (uint16_t)map(s, 1, 10, 1800, 140);
}
