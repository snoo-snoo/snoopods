// ============================================================================
// BlazePods DIY - SLAVE POD (#2 bis #8) Firmware (ESP32-C3 SuperMini)
// ============================================================================
// Aufgaben:
//   1. Empfängt Licht- & Konfigurationsbefehle per ESP-NOW vom Master-Pod (#1)
//   2. Misst Reaktionszeit lokal auf die Millisekunde genau (Dual-Sense: Piezo + Taster)
//   3. Sendet Treffer, Timeouts und Akkustand-Heartbeats per ESP-NOW zurück
//
// WICHTIG VOR DEM FLASHEN IN ARDUINO IDE:
//   Passe POD_ID unten für jeden Slave-Pod an: 2, 3, 4, 5, 6, 7 oder 8!
//   (In PlatformIO wird POD_ID automatisch per Environment -DPOD_ID=2..8 gesetzt.)
//
// Benötigte Bibliothek: Adafruit NeoPixel
// Board in Arduino IDE: ESP32C3 Dev Module (USB CDC On Boot: Enabled)
// ============================================================================

#include <Arduino.h>
#include <WiFi.h>
#include <esp_wifi.h>
#include <esp_now.h>
#include <Adafruit_NeoPixel.h>
#include "blazepod_protocol.h"

#ifndef POD_ID
#define POD_ID 2   // <--- Für Pod #2..#8 anpassen!
#endif

static_assert(POD_ID >= 2 && POD_ID <= MAX_PODS, "Slave POD_ID muss zwischen 2 und 8 liegen!");

// --- LED Ring ---
Adafruit_NeoPixel strip(NUM_LEDS, PIN_LED_DATA, NEO_GRB + NEO_KHZ800);
static const uint8_t BROADCAST_MAC[6] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};

QueueHandle_t espNowRxQueue = nullptr;

// --- Pod-Zustand ---
uint8_t  gSensitivity     = 6;
uint8_t  gBrightness      = DEFAULT_BRIGHTNESS;
uint8_t  gTxSeq           = 0;

bool     podArmed         = false;
uint32_t litAtMs          = 0;
uint32_t timeoutMs        = 0;
uint32_t lastHitMs        = 0;
uint32_t lastHeartbeatMs  = 0;
const uint32_t ARM_GUARD_MS    = 65;
const uint32_t HIT_COOLDOWN_MS = 180;

// ============================================================================
// Hilfsfunktionen
// ============================================================================

void setRingColor(uint8_t r, uint8_t g, uint8_t b) {
  for (int i = 0; i < NUM_LEDS; i++) {
    strip.setPixelColor(i, strip.Color(r, g, b));
  }
  strip.show();
}

void turnOffPod() {
  podArmed = false;
  timeoutMs = 0;
  setRingColor(0, 0, 0);
}

void blinkIdCode(uint8_t count, uint8_t r, uint8_t g, uint8_t b) {
  for (uint8_t i = 0; i < count; i++) {
    setRingColor(r, g, b);
    delay(130);
    setRingColor(0, 0, 0);
    delay(110);
  }
}

void sendPacketToMaster(const BlazePacket& pkt) {
  esp_now_send(BROADCAST_MAC, (const uint8_t*)&pkt, sizeof(BlazePacket));
}

void sendHeartbeat() {
  uint16_t mv = readBatteryMillivolts();
  BlazePacket hb{};
  hb.magic   = PACKET_MAGIC;
  hb.msgType = MSG_EVT_HEARTBEAT;
  hb.podId   = POD_ID;
  hb.seq     = ++gTxSeq;
  hb.mode    = batteryMvToPercent(mv);
  hb.extra   = mv;
  sendPacketToMaster(hb);
}

// ============================================================================
// ESP-NOW Receive Callback (kompatibel mit Arduino-ESP32 2.x UND 3.x!)
// ============================================================================

#if defined(ESP_IDF_VERSION) && ESP_IDF_VERSION >= ESP_IDF_VERSION_VAL(5, 0, 0)
void onEspNowRecv(const esp_now_recv_info_t* info, const uint8_t* data, int len) {
#else
void onEspNowRecv(const uint8_t* mac, const uint8_t* data, int len) {
#endif
  if (len != sizeof(BlazePacket) || espNowRxQueue == nullptr) return;
  BlazePacket pkt;
  memcpy(&pkt, data, sizeof(BlazePacket));
  if (pkt.magic != PACKET_MAGIC) return;
  // Nur Befehle für diesen Pod oder Broadcast (podId == 0) annehmen
  if (pkt.podId != 0 && pkt.podId != POD_ID) return;
  xQueueSendFromISR(espNowRxQueue, &pkt, nullptr);
}

// ============================================================================
// Befehle vom Master verarbeiten
// ============================================================================

void handleMasterPacket(const BlazePacket& pkt) {
  switch (pkt.msgType) {
    case MSG_CMD_LIGHT:
      if (pkt.mode == MODE_IDENTIFY_BLINK) {
        podArmed = false;
        blinkIdCode(3, pkt.r, pkt.g, pkt.b);
      } else {
        setRingColor(pkt.r, pkt.g, pkt.b);
        litAtMs   = millis();
        timeoutMs = pkt.valueMs;
        podArmed  = (pkt.mode == MODE_ARMED_SOLID || pkt.mode == MODE_DECOY_ARMED);
      }
      break;

    case MSG_CMD_OFF:
      turnOffPod();
      break;

    case MSG_CMD_CONFIG:
      gSensitivity = constrain(pkt.r, 1, 10);
      gBrightness  = constrain(pkt.g, 10, 255);
      strip.setBrightness(gBrightness);
      strip.show();
      break;

    case MSG_CMD_PING:
      // Kleiner Versatz je Pod-ID (15 ms * ID), um Funkkollisionen zu vermeiden
      delay(POD_ID * 15);
      sendHeartbeat();
      break;

    default:
      break;
  }
}

// ============================================================================
// Sensor-Abfrage (Piezo + Taktiler Taster) & Timeout
// ============================================================================

void pollSensor() {
  uint32_t now = millis();

  if (timeoutMs > 0 && (now - litAtMs >= timeoutMs)) {
    bool wasArmed = podArmed;
    turnOffPod();
    if (wasArmed) {
      BlazePacket evt{};
      evt.magic   = PACKET_MAGIC;
      evt.msgType = MSG_EVT_TIMEOUT;
      evt.podId   = POD_ID;
      evt.seq     = ++gTxSeq;
      sendPacketToMaster(evt);
    }
    return;
  }

  if (!podArmed) return;
  if (now - litAtMs < ARM_GUARD_MS) return;
  if (now - lastHitMs < HIT_COOLDOWN_MS) return;

  bool hitDetected = false;
  uint16_t force = 0;

  if (USE_TACTILE_SWITCH && digitalRead(PIN_TACTILE_BTN) == LOW) {
    hitDetected = true;
    force = 100;
  }

  if (!hitDetected && USE_PIEZO_SENSOR) {
    uint16_t piezoMv = analogReadMilliVolts(PIN_PIEZO_ADC);
    uint16_t threshold = sensitivityToPiezoThreshold(gSensitivity);
    if (piezoMv >= threshold) {
      hitDetected = true;
      force = (uint16_t)map(constrain(piezoMv, threshold, 3100), threshold, 3100, 30, 100);
    }
  }

  if (hitDetected) {
    uint32_t reactionMs = now - litAtMs;
    lastHitMs = now;
    turnOffPod();

    BlazePacket evt{};
    evt.magic   = PACKET_MAGIC;
    evt.msgType = MSG_EVT_HIT;
    evt.podId   = POD_ID;
    evt.seq     = ++gTxSeq;
    evt.valueMs = reactionMs;
    evt.extra   = force;
    sendPacketToMaster(evt);
  }
}

// ============================================================================
// Setup & Loop
// ============================================================================

void setup() {
  Serial.begin(115200);
  pinMode(PIN_TACTILE_BTN, INPUT_PULLUP);
  pinMode(PIN_STATUS_LED, OUTPUT);
  digitalWrite(PIN_STATUS_LED, HIGH);

  analogReadResolution(12);
  analogSetAttenuation(ADC_11db);

  strip.begin();
  strip.setBrightness(gBrightness);
  // Beim Einschalten eigene Pod-ID in Grün blinken (z. B. 3x für Pod #3)
  blinkIdCode(POD_ID, 0, 220, 90);

  espNowRxQueue = xQueueCreate(16, sizeof(BlazePacket));

  WiFi.mode(WIFI_STA);
  WiFi.disconnect();
  esp_wifi_set_channel(ESPNOW_CHANNEL, WIFI_SECOND_CHAN_NONE);

  if (esp_now_init() != ESP_OK) {
    Serial.println("[ERROR] ESP-NOW Init fehlgeschlagen!");
    setRingColor(255, 0, 0);
    while (true) { delay(500); }
  }
  esp_now_register_recv_cb(onEspNowRecv);

  esp_now_peer_info_t peerInfo{};
  memcpy(peerInfo.peer_addr, BROADCAST_MAC, 6);
  peerInfo.channel = ESPNOW_CHANNEL;
  peerInfo.encrypt = false;
  esp_now_add_peer(&peerInfo);

  // Ersten Heartbeat mit leichtem ID-Versatz senden
  delay(POD_ID * 30);
  sendHeartbeat();
  lastHeartbeatMs = millis();

  Serial.printf("[OK] SnooPod Slave #%d bereit (ESP-NOW Kanal %d).\n", POD_ID, ESPNOW_CHANNEL);
}

void loop() {
  BlazePacket pkt;
  while (xQueueReceive(espNowRxQueue, &pkt, 0) == pdTRUE) {
    handleMasterPacket(pkt);
  }

  pollSensor();

  // Alle 3,5 Sekunden (+ kleiner ID-Versatz) Akkustand & Online-Status melden
  uint32_t interval = 3500 + (POD_ID * 90);
  if (millis() - lastHeartbeatMs >= interval) {
    lastHeartbeatMs = millis();
    sendHeartbeat();
    // Kurzes Lebenszeichen auf der internen Status-LED
    digitalWrite(PIN_STATUS_LED, LOW);
    delay(15);
    digitalWrite(PIN_STATUS_LED, HIGH);
  }
}
