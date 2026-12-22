# Schaltplan, Pinout & Aufbauanleitung – SnooPods

Alle **8 SnooPods** werden elektrisch **100 % identisch** aufgebaut. Der einzige Unterschied zwischen **SnooPod #1 (Master)** und **SnooPods #2–#8 (Slaves)** ist die geflashte Firmware bzw. die Pod-ID.

---

## 1. Pinbelegung (ESP32-C3 SuperMini)

| ESP32-C3 SuperMini Pin | Funktion | Verbindung |
|---|---|---|
| `5V` (VBUS/VIN) | Versorgungseingang (onboard 3,3 V LDO) | Über Ein/Aus-Schalter an `TP4056 OUT+` (3,4–4,2 V) |
| `GND` | Masse | `TP4056 OUT-`, LED-Ring `GND`, Piezo `-`, Taster, Spannungsteiler |
| `GPIO0` (A0 / ADC1_CH0) | Piezo Schlag-/Vibrationssensor (analog) | Piezo `+` (parallel dazu `1 MΩ` nach GND + `3,3 V Zener` Kathode an GPIO0, Anode an GND) |
| `GPIO1` | Taktiler Taster (digital, `INPUT_PULLUP`) | 12×12 mm Taster Pin A (Pin B an `GND`) |
| `GPIO2` (A2 / ADC1_CH2) | Akkuspannung-Messung (analog) | Mittelpunkt aus `100 kΩ` (nach `V_SW`) und `100 kΩ` (nach `GND`) |
| `GPIO4` | WS2812B LED-Ring Datenleitung | Über `330 Ω` Serienwiderstand an WS2812B `DIN` |
| `GPIO8` | Onboard Status-LED (active LOW) | Intern am ESP32-C3 SuperMini (Herzschlag/Verbindungsstatus) |

> **Wichtig bei ESP32-C3 SuperMini:** `GPIO2`, `GPIO8` und `GPIO9` sind Strapping-Pins beim Booten.
> - `GPIO2` hat bei uns den 100 kΩ / 100 kΩ Spannungsteiler (~1,8–2,1 V = HIGH beim Boot) → **perfekt**, da `GPIO2` beim Booten HIGH sein muss!
> - Verwende **nicht** `GPIO9` als Sensor-Pin (das ist der BOOT-Taster).

---

## 2. Schaltplan (ASCII-Übersicht)

```text
                       +-------------------+
  USB-C (Laden) ======>| TP4056 (DW01A)    |
                       |   B+         OUT+ |----+---[ Schiebeschalter ]---+--- V_SW (3.4V - 4.2V)
     +----------+      |   |               |    |                         |
     | 1S LiPo  |------|---+               |    |                         +---> ESP32-C3 [5V]
     | 3.7V     |      |   B-         OUT- |----+---> GND (Gemeinsam)     |
     | 800-1000 |------|---+               |                              +---> WS2812B [VCC]
     |   mAh    |      +-------------------+                              |        |
     +----------+                                                         |     [220-470uF]
                                                                          |        |
  Akkumessung (1:1 Teiler):                                               |       GND
     V_SW ---[ 100 kOhm ]---+---[ 100 kOhm ]--- GND                       |
                            |
                            +---> ESP32-C3 [GPIO2 / ADC]

  LED-Ring (12x WS2812B):
     ESP32-C3 [GPIO4] ---[ 330 Ohm ]---> WS2812B [DIN]
     WS2812B [GND] --------------------> GND

  Dual-Sense Treffererkennung:
     1) Piezo-Scheibe (27mm, unter Diffusor):
        Piezo (+) ---+---[ 1 MOhm ]---+--- GND
                     |                |
                     +---|< Zener 3.3V+   (Kathode/Ring an GPIO0, Anode an GND!)
                     |
                     +---> ESP32-C3 [GPIO0 / ADC]
        Piezo (-) -------> GND

     2) Taktiler Taster (12x12mm, zentral unter Kuppel-Stempel):
        Taster Pin 1 ----> ESP32-C3 [GPIO1] (interner Pull-Up aktiv)
        Taster Pin 2 ----> GND
```

---

## 3. Wichtige Sicherheitshinweise (LiPo & Piezo)

1. **TP4056 mit Schutzschaltung wählen:** Achte unbedingt auf die 6-Pad-Version mit zwei zusätzlichen kleinen ICs (`DW01A` + `FS8205A`) und getrennten Anschlüssen `B+/B-` (nur Akku!) und `OUT+/OUT-` (Schaltung!). So wird der Akku bei < 2,5 V automatisch abgeschaltet und nicht tiefentladen.
2. **Nicht gleichzeitig an ESP32 USB-C und Akku mit eingeschaltetem Schalter betreiben:** Schalte den Pod über den Schiebeschalter **AUS**, bevor du den ESP32-C3 per USB-C zum Flashen anschließt! Zum Laden des Akkus immer ausschließlich die **TP4056 USB-C Buchse** (außen am Gehäuse zugänglich) verwenden.
3. **Zener-Diode (3,3 V) richtig herum einlöten:** Ein harter Schlag auf eine Piezo-Scheibe kann kurzzeitig 15–30 V erzeugen. Die Zener-Diode (Schwarzer Ring = Kathode an `GPIO0`, Anode an `GND`) begrenzt jede positive Spitze auf 3,3 V und jede negative Spitze auf −0,7 V und rettet deinen ESP32-C3.

---

## 4. Schritt-für-Schritt-Aufbau (pro Pod)

1. **3D-Teile drucken:**
   - `pod_base.stl` (PETG/PLA+, 0,2 mm Schichthöhe, 25 % Gyroid-Infill, 3 Wände)
   - `pod_dome.stl` (Transluzentes/Weißes PETG oder PLA, 0,2 mm Schichthöhe, 100 % Infill / 3 Perimeter, kein Support nötig)
   - `pod_collar.stl` (TPU 95A oder PETG, 0,2 mm Schichthöhe, 20 % Infill)
2. **Gewindeeinsätze einschmelzen:** Die 4× M3×4×5 mm Einschmelzmuttern mit dem Lötkolben (~220 °C) bündig in die 4 Eckdome der `pod_base` drücken.
3. **Schalter & TP4056 einsetzen:**
   - TP4056 USB-C Modul in die Führung an der Seitenwand einsetzen (USB-C-Buchse fluchtet mit der Gehäuseöffnung), mit einem Tropfen Heißkleber sichern.
   - Mini-Schiebeschalter `SS12D00G3` in den seitlichen Schlitz einsetzen und fixieren.
4. **Akku einsetzen:** Den 1S LiPo (z. B. 603048) mit doppelseitigem Schaumklebeband in die rechteckige Bodenwanne kleben und an `B+`/`B-` des TP4056 anlöten (**Polarität prüfen!**).
5. **LED-Ring & Mitteltaster montieren:**
   - Den 12×12 mm Taster in die zentrale Aufnahme des Trägerrings/Basis einsetzen.
   - Den 12-LED WS2812B-Ring auf die kreisförmige Auflage (Ø 37 mm) setzen und mit Kabeln nach unten durch die Kabeldurchführung führen.
   - Die 27 mm Piezo-Scheibe mit einem kleinen Stück dünnem doppelseitigem Klebeband (oder Silikon) von innen an den Rand/Boden der Diffusor-Auflage bzw. mittig auf den Stempel-Puffer kleben, sodass jeder Schlag Vibrationen sauber überträgt.
6. **ESP32-C3 verkabeln & flashen:**
   - Zuerst Firmware über USB-C auf den ESP32-C3 flashen (Pod #1 = `blazepod_master`, Pods #2–#8 = `blazepod_slave` mit `POD_ID` 2..8).
   - Alle Leitungen gemäß Pinout-Tabelle sauber verlöten und den ESP32-C3 in die seitliche Halterung stecken.
7. **Test & Endmontage:**
   - Schiebeschalter einschalten → LED-Ring blinkt kurz im Startup-Regenbogen und zeigt dann seine Pod-ID (Anzahl kurzer blauer Blitze = Pod-Nummer).
   - `pod_dome` auflegen (Stempel sitzt leicht über dem Mitteltaster mit ~0,5 mm Spiel).
   - `pod_collar` (TPU-Bumper) darüber setzen und mit 4× M3×10 mm Schrauben anziehen.
   - Anti-Rutsch-Moosgummipad (Ø 78 mm) in die Bodenvertiefung kleben. Fertig!
