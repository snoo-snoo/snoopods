#pragma once

#include <Arduino.h>

// ============================================================================
// BlazePods DIY - Gemeinsames Hardware-Pinout & ESP-NOW / BLE Protokoll
// Ziel-Hardware: ESP32-C3 SuperMini (identisch für alle 8 Pods)
// ============================================================================

// --- Hardware Pins (ESP32-C3 SuperMini) ---
#define PIN_PIEZO_ADC     0   // GPIO0 (ADC1_CH0): 27mm Piezo (+ 1MOhm || 3.3V Zener nach GND)
#define PIN_TACTILE_BTN   1   // GPIO1: 12x12mm Taster nach GND (INPUT_PULLUP)
#define PIN_BATT_ADC      2   // GPIO2 (ADC1_CH2): 100k/100k Spannungsteiler an V_SW
#define PIN_LED_DATA      4   // GPIO4: über 330 Ohm an WS2812B DIN
#define PIN_STATUS_LED    8   // GPIO8: Onboard LED am ESP32-C3 SuperMini (Active LOW)

// --- Sensor-Konfiguration (Dual-Sense) ---
#define USE_PIEZO_SENSOR   true
#define USE_TACTILE_SWITCH true

// --- LED Konfiguration ---
#define NUM_LEDS           12
#define DEFAULT_BRIGHTNESS 140   // 0..255 (140 ~ 55%, sehr hell & akkuschonend)

// --- Netzwerk & Pod-Limits ---
#define MAX_PODS           8
#define ESPNOW_CHANNEL     1
#define PACKET_MAGIC       0xB5

// --- BLE Nordic UART Service (NUS) UUIDs ---
#define BLE_DEVICE_NAME    "SnooPod-Master"
#define BLE_SERVICE_UUID   "6E400001-B5A3-F393-E0A9-E50E24DCCA9E"
#define BLE_CHAR_RX_UUID   "6E400002-B5A3-F393-E0A9-E50E24DCCA9E"
#define BLE_CHAR_TX_UUID   "6E400003-B5A3-F393-E0A9-E50E24DCCA9E"

// --- ESP-NOW Nachrichtentypen ---
enum BlazeMsgType : uint8_t {
  MSG_CMD_LIGHT       = 1,  // Master -> Pod: LED einschalten (und ggf. scharfschalten)
  MSG_CMD_OFF         = 2,  // Master -> Pod: LED ausschalten & entschärfen
  MSG_CMD_CONFIG      = 3,  // Master -> Pod: Empfindlichkeit & Helligkeit setzen
  MSG_CMD_PING        = 4,  // Master -> Pod: Status anfordern
  MSG_EVT_HIT         = 10, // Pod -> Master: Treffer erkannt (inkl. Reaktionszeit in ms)
  MSG_EVT_TIMEOUT     = 11, // Pod -> Master: Zeit abgelaufen ohne Treffer
  MSG_EVT_HEARTBEAT   = 12  // Pod -> Master: Online-Status & Akkustand
};

// --- Licht-Modi ---
enum LightMode : uint8_t {
  MODE_ARMED_SOLID    = 0,  // Leuchtet dauerhaft und wartet auf Treffer
  MODE_IDENTIFY_BLINK = 1,  // Blinkt 3x zur Identifikation (nicht scharf)
  MODE_DECOY_ARMED    = 2,  // Leuchtet & scharf (z. B. falsche Farbe im Color-Choice-Modus)
  MODE_INDICATOR_ONLY = 3   // Zeigt Farbe nur an (z. B. Simon-Says Sequenz, nicht scharf)
};

// --- Kompaktes ESP-NOW Paket (16 Bytes) ---
typedef struct __attribute__((packed)) {
  uint8_t  magic;       // Immer PACKET_MAGIC (0xB5)
  uint8_t  msgType;     // BlazeMsgType
  uint8_t  podId;       // Ziel-Pod (bei CMD; 0 = alle) oder Quell-Pod (bei EVT, 1..8)
  uint8_t  seq;         // Laufende Paketnummer
  uint8_t  r;           // Rot (0..255) oder sensitivity (1..10) bei CONFIG
  uint8_t  g;           // Grün (0..255) oder brightness (10..255) bei CONFIG
  uint8_t  b;           // Blau (0..255)
  uint8_t  mode;        // LightMode oder batteryPct (0..100) bei HEARTBEAT
  uint32_t valueMs;     // timeoutMs (bei CMD_LIGHT) oder reactionMs (bei EVT_HIT)
  uint16_t extra;       // force (bei EVT_HIT) oder voltageMv (bei HEARTBEAT)
  uint16_t reserved;    // Padding / Reserve
} BlazePacket;

// --- Hilfsfunktionen: Akkumessung (100k / 100k Teiler) ---
inline uint16_t readBatteryMillivolts() {
  // Mittelwert über 8 ADC-Messungen für ruhige Anzeige
  uint32_t sumMv = 0;
  for (int i = 0; i < 8; i++) {
    sumMv += analogReadMilliVolts(PIN_BATT_ADC);
  }
  // 1:1 Spannungsteiler -> Faktor 2 (leichter Kalibrierungsfaktor 2.02 für Dioden/Leitung)
  return (uint16_t)((sumMv / 8) * 2);
}

inline uint8_t batteryMvToPercent(uint16_t mv) {
  // Typische 1S LiPo Entladekurve (3.30V = 0%, 4.18V = 100%)
  if (mv <= 3300) return 0;
  if (mv >= 4180) return 100;
  return (uint8_t)map(mv, 3300, 4180, 0, 100);
}

// --- Hilfsfunktion: Empfindlichkeit (1..10) in Piezo-ADC-Schwellwert umrechnen ---
inline uint16_t sensitivityToPiezoThreshold(uint8_t sensitivity) {
  // sensitivity 1 = sehr unempfindlich (nur harter Schlag, ~1800 mV)
  // sensitivity 10 = sehr empfindlich (leichtes Tippen, ~140 mV)
  uint8_t s = constrain(sensitivity, 1, 10);
  return (uint16_t)map(s, 1, 10, 1800, 140);
}
