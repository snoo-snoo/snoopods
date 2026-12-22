# SnooPods v4 – IP65 8-Pod Reaktions-Trainingssystem (Tripod-Pod & runde Fachwerk-PodBase)

Ein vollständiges Open-Source-DIY-Projekt für **8 kabellose, IP65-spritzwassergeschützte, 100-kg-trittfeste 3-Lobe-Tripod-Reaktions-Pods („SnooPods“)** inkl. **runder grün/schwarzer 45°-Fachwerk-PodBase** (−40 % TPU, Voll-Drainage) für **Arduino (ESP32-C3)**, **Android-App (Kotlin & Jetpack Compose)**, **Snapmaker U1 Multi-Color 3D-Druck (OpenSCAD + 13 STLs)** und kompletter **Stückliste (BOM)**.

| Gesamtansicht: IP65 Tripod-Pod + runde PodBase | IP65-Schnittbild (Dichtungen & Hard-Stop) | Tripod-Pod alleine (glatt oben, seitl. M3) |
|:---:|:---:|:---:|
| ![SnooPod v4 mit runder PodBase](cad/renders/v4_01_snoopod_mit_base.png) | ![SnooPod v4 IP65 Schnittbild](cad/renders/v4_05_schnitt_wasserdicht.png) | ![SnooPod v4 Tripod alleine](cad/renders/v4_03_pod_alleine_assembled.png) |

---

## Systemarchitektur (optimiert für 8 Pods)

Android-Smartphones unterstützen zuverlässig meist nur 4–7 gleichzeitige BLE-Verbindungen. Deshalb nutzt **SnooPods** die bewährte **Master/Hub + ESP-NOW Architektur**:

```mermaid
flowchart LR
    Phone["SnooPods Android App<br/>(Kotlin / Compose)"] <-->|"1x BLE GATT<br/>(SnooPod-Master)"| Pod1["SnooPod #1 (Master)<br/>ESP32-C3 + 12x WS2812B<br/>+ Piezo/Taster"]
    Pod1 <-->|"ESP-NOW (< 5 ms)<br/>ohne Router"| Pod2["SnooPod #2 (Slave)"]
    Pod1 <-->|"ESP-NOW"| Pod3["SnooPod #3 (Slave)"]
    Pod1 <-->|"ESP-NOW"| PodDots["SnooPods #4 – #7 (Slaves)"]
    Pod1 <-->|"ESP-NOW"| Pod8["SnooPod #8 (Slave)"]
```

- **Alle 8 Pods haben 100 % identische Hardware** (Pod #1 ist gleichzeitig Master-Bridge **und** voll spielbarer Pod #1).
- **Reaktionszeit-Genauigkeit:** < 5 ms Funklatenz dank ESP-NOW Broadcast/Unicast und lokaler Millisekunden-Zeitmessung direkt auf dem jeweiligen Pod!
- **Dual-Sense Treffererkennung:** Kombiniert **27 mm Piezo-Schlagsensor** (funktioniert mit Boxhandschuhen, Schuhen, Bällen) mit einem zentralen **12×12 mm Taster** (für leichtes Antippen mit den Fingern). Empfindlichkeit live in der App einstellbar (1–10).

---

## Projektstruktur

```text
blazepods-diy/
├── README.md                          # Diese Übersicht (SnooPods)
├── bom/
│   ├── BOM_8_Pods.md                  # Stückliste für 8 Pods inkl. Kosten & Laufzeit
│   ├── BOM_8_Pods.csv                 # Einkaufsliste als CSV für Excel/Sheets
│   └── 3DJAKE_FILAMENT_EINKAUFSLISTE.md # 3DJake Österreich Filament-Liste (Snapmaker U1)
├── docs/
│   └── WIRING_AND_ASSEMBLY.md         # Pinout, Schaltplan, Sicherheit & Bauanleitung
├── firmware/
│   ├── platformio.ini                 # Fertige PlatformIO-Konfiguration (Master & Slaves 2-8)
│   ├── common/
│   │   └── blazepod_protocol.h        # Gemeinsames ESP-NOW- & BLE-Protokoll (SnooPod-Master)
│   ├── blazepod_master/
│   │   └── blazepod_master.ino        # Arduino-Sketch für SnooPod #1 (BLE <-> ESP-NOW)
│   └── blazepod_slave/
│       └── blazepod_slave.ino         # Arduino-Sketch für SnooPods #2 bis #8 (ESP-NOW)
├── cad/
│   ├── pod_params.scad                # Zentrale Maße (Durchmesser, Schrauben, LED-Ring, Akku)
│   ├── pod_base.scad                  # 3D-Modell: Gehäusebasis
│   ├── pod_dome.scad                  # 3D-Modell: Transluzente Diffusor-Kuppel
│   ├── pod_collar.scad                # 3D-Modell: TPU/PETG Stoßschutz- & Haltering
│   ├── snoopod_podbase.scad           # 3D-Modell: Grüne TPU-Stabilisierungs-PodBase (Ø 134 mm)
│   ├── pod_caddy.scad                 # 3D-Modell: Stapel-Caddy für alle 8 Pods
│   ├── snoopod_assembly.scad          # Gesamtansicht: SnooPod in grüner PodBase
│   ├── stl/                           # Fertig exportierte, druckbare .stl Dateien
│   └── renders/                       # 3D-Vorschaubilder der Bauteile
└── android-app/                       # Komplettes Android Studio Projekt (SnooPods)
    ├── app/src/main/java/com/blazepods/diy/
    │   ├── ble/BlePodManager.kt       # BLE GATT Client + Protokoll-Parser + Simulator
    │   ├── model/PodModels.kt         # Datenmodelle, 5 Trainingsmodi, Statistiken
    │   ├── game/TrainingEngine.kt     # Spiel-Logik (Random, Home Base, Color Choice, 2P, Simon)
    │   ├── ui/BlazePodApp.kt          # Material 3 Oberfläche (Dashboard, Live-Training, Stats)
    │   └── MainActivity.kt            # Einstiegspunkt & BLE-Berechtigungen
    └── ...
```

---

## Schnellstart

### 1. Teile bestellen & 3D-Druck starten
- Siehe [bom/BOM_8_Pods.md](bom/BOM_8_Pods.md) (oder [bom/BOM_8_Pods.csv](bom/BOM_8_Pods.csv)).
- Drucke aus `cad/stl/` je **8×** `pod_base.stl`, `pod_dome.stl`, `pod_collar.stl` und optional **1×** `pod_caddy.stl`.

### 2. Firmware flashen (Arduino IDE oder PlatformIO)
- **Variante A – PlatformIO (empfohlen):**
  ```bash
  cd firmware
  # Pod #1 (Master) flashen:
  pio run -e pod_master -t upload
  # Pods #2 bis #8 (Slaves) nacheinander flashen:
  pio run -e pod_slave_2 -t upload
  pio run -e pod_slave_3 -t upload
  # ... bis pod_slave_8
  ```
- **Variante B – Arduino IDE (2.x):**
  1. Board-Paket `esp32` by Espressif Systems installieren (Version 3.x oder 2.0.14+).
  2. Bibliotheken installieren: `Adafruit NeoPixel` (und `NimBLE-Arduino` optional – unser Sketch nutzt die eingebaute `BLEDevice`-Bibliothek des ESP32-Cores, sodass **nur `Adafruit NeoPixel`** nachinstalliert werden muss!).
  3. Board auswählen: **ESP32C3 Dev Module** (`USB CDC On Boot: Enabled`).
  4. Für Pod #1 `firmware/blazepod_master/blazepod_master.ino` flashen.
  5. Für Pods #2–#8 `firmware/blazepod_slave/blazepod_slave.ino` öffnen, `#define POD_ID 2` (3..8) anpassen und flashen.

### 3. Android-App bauen & testen
- Den Ordner `android-app/` in **Android Studio** öffnen, Gradle syncen und auf ein Android-Smartphone (Android 8.0+ / API 26+) deployen.
- **Tipp:** Die App enthält einen eingebauten **8-Pod-Simulationsmodus**, sodass du alle 5 Trainingsmodi schon vor dem Löten direkt am Handy testen kannst!
