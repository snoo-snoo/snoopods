// ============================================================================
// BlazePods DIY - MASTER POD (#1) Firmware (ESP32-C3 SuperMini)
// ============================================================================
// Aufgaben:
//   1. BLE GATT Server ("BlazePod-Master") zur Verbindung mit der Android-App
//   2. ESP-NOW Koordinator für die Slave-Pods #2 bis #8 (< 5 ms Latenz)
//   3. Gleichzeitig vollwertiger, spielbarer Pod #1 (12x WS2812B + Piezo/Taster)
//
// Benötigte Bibliothek: Adafruit NeoPixel
// Board in Arduino IDE: ESP32C3 Dev Module (USB CDC On Boot: Enabled)
// ============================================================================

#include <Arduino.h>
#include <WiFi.h>
#include <esp_wifi.h>
#include <esp_now.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <Adafruit_NeoPixel.h>
#include "blazepod_protocol.h"

#ifndef POD_ID
#define POD_ID 1
#endif

// --- LED Ring ---
Adafruit_NeoPixel strip(NUM_LEDS, PIN_LED_DATA, NEO_GRB + NEO_KHZ800);

// --- Broadcast-Adresse für ESP-NOW (kein manuelles MAC-Pairing nötig!) ---
static const uint8_t BROADCAST_MAC[6] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF};

// --- BLE Zustand ---
BLEServer*         pServer   = nullptr;
BLECharacteristic* pTxChar   = nullptr;
volatile bool      bleConnected = false;
bool               oldBleConnected = false;

// Thread-sichere Warteschlangen (FreeRTOS) für BLE-Befehle & ESP-NOW-Pakete
QueueHandle_t espNowRxQueue = nullptr;
QueueHandle_t bleCmdQueue   = nullptr;

struct BleCmdMsg {
  char text[64];
};

// --- Lokaler Zustand von Pod #1 ---
uint8_t  gSensitivity     = 6;  // 1..10
uint8_t  gBrightness      = DEFAULT_BRIGHTNESS;
uint8_t  gTxSeq           = 0;

bool     localArmed       = false;
uint32_t localLitAtMs     = 0;
uint32_t localTimeoutMs   = 0;
uint32_t localLastHitMs   = 0;
uint32_t localArmGuardMs  = 65; // Kurze Ausblendzeit nach LED-Ein gegen Störimpulse
uint32_t localHitCooldown = 180;

// --- Status-Tabelle aller 8 Pods ---
struct PodStatus {
  bool     online;
  uint8_t  batteryPct;
  uint16_t voltageMv;
  uint32_t lastSeenMs;
};
PodStatus pods[MAX_PODS + 1]; // Index 1..8

uint32_t lastStatusPushMs = 0;

// ============================================================================
// Hilfsfunktionen: LED & BLE Senden
// ============================================================================

void setRingColor(uint8_t r, uint8_t g, uint8_t b) {
  for (int i = 0; i < NUM_LEDS; i++) {
    strip.setPixelColor(i, strip.Color(r, g, b));
  }
  strip.show();
}

void turnOffLocalPod() {
  localArmed = false;
  localTimeoutMs = 0;
  setRingColor(0, 0, 0);
}

void flashIdentify(uint8_t r, uint8_t g, uint8_t b) {
  for (int k = 0; k < 3; k++) {
    setRingColor(r, g, b);
    delay(110);
    setRingColor(0, 0, 0);
    delay(90);
  }
}

void sendBleLine(const char* line) {
  if (!bleConnected || pTxChar == nullptr) return;
  pTxChar->setValue((uint8_t*)line, strlen(line));
  pTxChar->notify();
}

void sendEspNowPacket(const BlazePacket& pkt) {
  esp_now_send(BROADCAST_MAC, (const uint8_t*)&pkt, sizeof(BlazePacket));
}

// ============================================================================
// BLE Callbacks
// ============================================================================

class MasterServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer* server) override {
    bleConnected = true;
  }
  void onDisconnect(BLEServer* server) override {
    bleConnected = false;
  }
};

class MasterRxCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pChar) override {
    String val = pChar->getValue();
    if (val.length() == 0) return;

    // Mehrere durch '\n' getrennte Befehle unterstützen
    int start = 0;
    while (start < (int)val.length()) {
      int nl = val.indexOf('\n', start);
      String line = (nl >= 0) ? val.substring(start, nl) : val.substring(start);
      line.trim();
      if (line.length() > 0 && bleCmdQueue != nullptr) {
        BleCmdMsg msg{};
        strncpy(msg.text, line.c_str(), sizeof(msg.text) - 1);
        xQueueSend(bleCmdQueue, &msg, 0);
      }
      if (nl < 0) break;
      start = nl + 1;
    }
  }
};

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
  xQueueSendFromISR(espNowRxQueue, &pkt, nullptr);
}

// ============================================================================
// Lokale Befehlsausführung für Pod #1
// ============================================================================

void applyLocalLight(uint8_t r, uint8_t g, uint8_t b, uint8_t mode, uint32_t timeoutMs) {
  if (mode == MODE_IDENTIFY_BLINK) {
    localArmed = false;
    flashIdentify(r, g, b);
    return;
  }
  setRingColor(r, g, b);
  if (mode == MODE_ARMED_SOLID || mode == MODE_DECOY_ARMED) {
    localArmed = true;
    localLitAtMs = millis();
    localTimeoutMs = timeoutMs;
  } else {
    localArmed = false;
    localTimeoutMs = timeoutMs;
    localLitAtMs = millis();
  }
}

void pushAllStatusesToApp() {
  uint32_t now = millis();
  // Eigene Akkudaten von Pod #1 aktualisieren
  pods[1].online = true;
  pods[1].voltageMv = readBatteryMillivolts();
  pods[1].batteryPct = batteryMvToPercent(pods[1].voltageMv);
  pods[1].lastSeenMs = now;

  for (int id = 1; id <= MAX_PODS; id++) {
    if (id > 1 && (now - pods[id].lastSeenMs > 9000)) {
      pods[id].online = false;
    }
    char buf[48];
    snprintf(buf, sizeof(buf), "ST,%d,%d,%u,%u\n",
             id, pods[id].online ? 1 : 0, pods[id].batteryPct, pods[id].voltageMv);
    sendBleLine(buf);
    delay(6); // Kurze Pause für stabiles BLE-Notification-Pacing
  }
}

// ============================================================================
// BLE-Befehl verarbeiten (L, O, S, B, P)
// ============================================================================

void processBleCommand(const char* cmd) {
  if (cmd[0] == 'L' && cmd[1] == ',') {
    // Format: L,<podId>,<r>,<g>,<b>,<mode>,<timeoutMs>
    int podId = 0, r = 0, g = 0, b = 0, mode = 0;
    unsigned long timeoutMs = 0;
    int parsed = sscanf(cmd + 2, "%d,%d,%d,%d,%d,%lu", &podId, &r, &g, &b, &mode, &timeoutMs);
    if (parsed >= 5) {
      if (podId == 0 || podId == POD_ID) {
        applyLocalLight(r, g, b, mode, timeoutMs);
      }
      if (podId == 0 || podId > POD_ID) {
        BlazePacket pkt{};
        pkt.magic   = PACKET_MAGIC;
        pkt.msgType = MSG_CMD_LIGHT;
        pkt.podId   = (uint8_t)podId;
        pkt.seq     = ++gTxSeq;
        pkt.r       = (uint8_t)r;
        pkt.g       = (uint8_t)g;
        pkt.b       = (uint8_t)b;
        pkt.mode    = (uint8_t)mode;
        pkt.valueMs = (uint32_t)timeoutMs;
        sendEspNowPacket(pkt);
      }
    }
  } else if (cmd[0] == 'O' && cmd[1] == ',') {
    // Format: O,<podId>  (0 = alle Pods aus)
    int podId = atoi(cmd + 2);
    if (podId == 0 || podId == POD_ID) {
      turnOffLocalPod();
    }
    if (podId == 0 || podId > POD_ID) {
      BlazePacket pkt{};
      pkt.magic   = PACKET_MAGIC;
      pkt.msgType = MSG_CMD_OFF;
      pkt.podId   = (uint8_t)podId;
      pkt.seq     = ++gTxSeq;
      sendEspNowPacket(pkt);
    }
  } else if (cmd[0] == 'S' && cmd[1] == ',') {
    // Format: S,<sensitivity 1..10>
    gSensitivity = (uint8_t)constrain(atoi(cmd + 2), 1, 10);
    BlazePacket pkt{};
    pkt.magic   = PACKET_MAGIC;
    pkt.msgType = MSG_CMD_CONFIG;
    pkt.podId   = 0;
    pkt.seq     = ++gTxSeq;
    pkt.r       = gSensitivity;
    pkt.g       = gBrightness;
    sendEspNowPacket(pkt);
  } else if (cmd[0] == 'B' && cmd[1] == ',') {
    // Format: B,<brightness 10..255>
    gBrightness = (uint8_t)constrain(atoi(cmd + 2), 10, 255);
    strip.setBrightness(gBrightness);
    strip.show();
    BlazePacket pkt{};
    pkt.magic   = PACKET_MAGIC;
    pkt.msgType = MSG_CMD_CONFIG;
    pkt.podId   = 0;
    pkt.seq     = ++gTxSeq;
    pkt.r       = gSensitivity;
    pkt.g       = gBrightness;
    sendEspNowPacket(pkt);
  } else if (cmd[0] == 'P') {
    // Ping an alle Slaves + sofortige Statusmeldung an App
    BlazePacket pkt{};
    pkt.magic   = PACKET_MAGIC;
    pkt.msgType = MSG_CMD_PING;
    pkt.podId   = 0;
    pkt.seq     = ++gTxSeq;
    sendEspNowPacket(pkt);
    pushAllStatusesToApp();
  }
}

// ============================================================================
// Lokale Sensorabfrage für Pod #1 (Piezo + Taktiler Taster)
// ============================================================================

void pollLocalSensor() {
  uint32_t now = millis();

  // Timeout prüfen (auch für Indicator-Only wenn timeoutMs > 0)
  if (localTimeoutMs > 0 && (now - localLitAtMs >= localTimeoutMs)) {
    bool wasArmed = localArmed;
    turnOffLocalPod();
    if (wasArmed) {
      char buf[24];
      snprintf(buf, sizeof(buf), "T,%d\n", POD_ID);
      sendBleLine(buf);
    }
    return;
  }

  if (!localArmed) return;
  if (now - localLitAtMs < localArmGuardMs) return;
  if (now - localLastHitMs < localHitCooldown) return;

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
    uint32_t reactionMs = now - localLitAtMs;
    localLastHitMs = now;
    turnOffLocalPod();

    char buf[36];
    snprintf(buf, sizeof(buf), "H,%d,%lu,%u\n", POD_ID, (unsigned long)reactionMs, force);
    sendBleLine(buf);
  }
}

// ============================================================================
// Setup & Loop
// ============================================================================

void setup() {
  Serial.begin(115200);
  pinMode(PIN_TACTILE_BTN, INPUT_PULLUP);
  pinMode(PIN_STATUS_LED, OUTPUT);
  digitalWrite(PIN_STATUS_LED, HIGH); // Active LOW -> Aus

  analogReadResolution(12);
  analogSetAttenuation(ADC_11db);

  // LEDs initialisieren & Startup-Bestätigung (1x Cyan-Blitz = Master Pod #1)
  strip.begin();
  strip.setBrightness(gBrightness);
  setRingColor(0, 180, 255);
  delay(250);
  setRingColor(0, 0, 0);

  espNowRxQueue = xQueueCreate(32, sizeof(BlazePacket));
  bleCmdQueue   = xQueueCreate(24, sizeof(BleCmdMsg));

  // 1. Wi-Fi im STA-Modus für ESP-NOW konfigurieren (Koexistenz mit BLE!)
  WiFi.mode(WIFI_STA);
  WiFi.disconnect();
  esp_wifi_set_channel(ESPNOW_CHANNEL, WIFI_SECOND_CHAN_NONE);
  // Wichtig für BLE + ESP-NOW Koexistenz auf ESP32-C3:
  esp_wifi_set_ps(WIFI_PS_MIN_MODEM);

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

  // 2. BLE GATT Server starten
  BLEDevice::init(BLE_DEVICE_NAME);
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MasterServerCallbacks());

  BLEService* pService = pServer->createService(BLE_SERVICE_UUID);
  pTxChar = pService->createCharacteristic(
    BLE_CHAR_TX_UUID,
    BLECharacteristic::PROPERTY_NOTIFY
  );
  pTxChar->addDescriptor(new BLE2902());

  BLECharacteristic* pRxChar = pService->createCharacteristic(
    BLE_CHAR_RX_UUID,
    BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_WRITE_NR
  );
  pRxChar->setCallbacks(new MasterRxCallbacks());

  pService->start();
  BLEAdvertising* pAdv = BLEDevice::getAdvertising();
  pAdv->addServiceUUID(BLE_SERVICE_UUID);
  pAdv->setScanResponse(true);
  pAdv->start();

  Serial.println("[OK] SnooPod Master (#1) bereit: BLE + ESP-NOW aktiv.");
}

void loop() {
  // BLE Verbindungswechsel behandeln
  if (!bleConnected && oldBleConnected) {
    delay(200);
    pServer->startAdvertising();
    Serial.println("[BLE] Getrennt -> Advertising neu gestartet.");
    turnOffLocalPod();
    // Alle Slaves sicherheitshalber ausschalten
    BlazePacket offPkt{};
    offPkt.magic = PACKET_MAGIC;
    offPkt.msgType = MSG_CMD_OFF;
    offPkt.podId = 0;
    offPkt.seq = ++gTxSeq;
    sendEspNowPacket(offPkt);
    oldBleConnected = false;
  }
  if (bleConnected && !oldBleConnected) {
    Serial.println("[BLE] Android-App verbunden!");
    oldBleConnected = true;
    pushAllStatusesToApp();
  }

  // Onboard Status-LED: Dauer-AN wenn BLE verbunden, langsames Blinken wenn frei
  digitalWrite(PIN_STATUS_LED, bleConnected ? LOW : ((millis() / 600) % 2));

  // 1. Eingehende BLE-Befehle abarbeiten
  BleCmdMsg cmdMsg;
  while (xQueueReceive(bleCmdQueue, &cmdMsg, 0) == pdTRUE) {
    processBleCommand(cmdMsg.text);
  }

  // 2. Eingehende ESP-NOW-Events von Slave-Pods #2..#8 abarbeiten
  BlazePacket rxPkt;
  while (xQueueReceive(espNowRxQueue, &rxPkt, 0) == pdTRUE) {
    if (rxPkt.podId < 2 || rxPkt.podId > MAX_PODS) continue;

    pods[rxPkt.podId].online = true;
    pods[rxPkt.podId].lastSeenMs = millis();

    if (rxPkt.msgType == MSG_EVT_HIT) {
      char buf[36];
      snprintf(buf, sizeof(buf), "H,%u,%lu,%u\n",
               rxPkt.podId, (unsigned long)rxPkt.valueMs, rxPkt.extra);
      sendBleLine(buf);
    } else if (rxPkt.msgType == MSG_EVT_TIMEOUT) {
      char buf[24];
      snprintf(buf, sizeof(buf), "T,%u\n", rxPkt.podId);
      sendBleLine(buf);
    } else if (rxPkt.msgType == MSG_EVT_HEARTBEAT) {
      pods[rxPkt.podId].batteryPct = rxPkt.mode;
      pods[rxPkt.podId].voltageMv  = rxPkt.extra;
    }
  }

  // 3. Lokalen Sensor von Pod #1 abfragen
  pollLocalSensor();

  // 4. Alle 4 Sekunden Status aller 8 Pods an Android-App senden
  if (bleConnected && (millis() - lastStatusPushMs >= 4000)) {
    lastStatusPushMs = millis();
    pushAllStatusesToApp();
  }
}
