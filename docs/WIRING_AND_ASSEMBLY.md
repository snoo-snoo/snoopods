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

## 4. Schritt-für-Schritt-Aufbau (SnooPods v4 IP65, pro Pod)

1. **3D-Teile drucken (Snapmaker U1, 100 % supportfrei – siehe `cad/PRINT_SETTINGS.md`):**
   - `pod_base.stl` (bzw. Multi-Color `pod_base_black.stl` + `pod_base_accent_green.stl`, PETG, 4 Wände, 5 Bodenlayer für 100 % geschlossenen IP65-Boden)
   - `pod_dome.stl` (PETG Transparent, 3 Wände = 1,2 mm solid)
   - `pod_collar.stl` (bzw. Multi-Color `pod_collar_black.stl` PETG-Kern + `pod_collar_accent_green.stl` TPU/PETG Green)
   - `pod_gasket.stl` (**Elegoo TPU 95A**, 0,20 mm, 100 % Infill, Flow 1,04 → 1-teilige IP65-Membrandichtung!)
   - `pod_plugs.stl` (**Elegoo TPU 95A**, 0,16 mm, 100 % Infill → USB-C-Stopfen, Schalter-Stopfen + Piezo-Stempel-Puck!)
   - `snoopod_podbase.stl` (bzw. Multi-Color `snoopod_podbase_green.stl` + `snoopod_podbase_accent_black.stl`, 45°-Fachwerk-PodBase)
2. **Seitliche M3-Gewindeeinsätze einschmelzen (hermetische Sacklöcher!):**
   - Die **3× ruthex M3×5,7 mm Einschmelzmuttern** horizontal mit dem Lötkolben (~220 °C) bündig in die 3 seitlichen Flanken-Taschen (30°, 150°, 270°) der `pod_base` eindrücken. Dank ≥ 2,4 mm Rückwand bleibt das Gehäuse innen 100 % wasserdicht!
3. **Schalter, TP4056 & Fangband-Stopfen einsetzen:**
   - TP4056 USB-C Modul an der **30°-Flanke** einsetzen (Buchsenfront ~2,0 mm zurückversetzt im Stadium-Dichtsitz), mit **B-7000 / Neutral-Silikon** fixieren.
   - `SS12D00G3` Schiebeschalter an der **150°-Flanke** einsetzen und fixieren.
   - Die Widerhaken-Ankerpins der beiden TPU-Dichtstopfen aus `pod_plugs.stl` fest in die blinden Ø 3,2 mm Ankerlöcher neben den Ports drücken (unverlierbar!).
4. **Akku & ESP32-C3 montieren:**
   - 1S LiPo (ideal **603048**, 48×30×6 mm) mit VHB-Tape zwischen die 4 Bodenclips kleben und an `B+`/`B-` des TP4056 löten (**Polarität prüfen!**).
   - ESP32-C3 SuperMini vorher per USB-C flashen (Pod #1 = `blazepod_master`, Pods #2–#8 = `blazepod_slave`), verkabeln und im freien **90°-Lobus** neben dem LED-Ring (oberhalb des LiPos → optimale BLE/ESP-NOW-Antennen-Reichweite!) fixieren.
   - *Optional für IP65 Outdoor:* Fertig verlötete Elektronik (ohne USB-C-Buchse, Schalter & Taster!) dünn mit **Kontakt Chemie Plastik 70** einsprühen.
5. **LED-Ring, Taster & kollisionsfreier Piezo-Puck:**
   - 12×12 mm Taster zentral und WS2812B 12-LED-Ring auf die T-Profil-Brücke setzen.
   - 27 mm Piezo-Scheibe flach (Keramikseite nach oben, Kabel durch die Kerbe Richtung 90°) mit dünnem Neutral-Silikon / B-7000 in den Sitz der `pod_dome` kleben.
   - Den gedruckten **TPU-Stempel-Puck** (aus `pod_plugs.stl`) mittig auf die robuste Messingseite der Piezo-Scheibe kleben → drückt den Taster sauber ohne das Piezo zu blockieren!
6. **IP65-Endmontage:**
   - Hauchdünnen Film **Silikonfett** auf die 45°-Regenschirm-Lippe & Kuppelmanschette der `pod_gasket` auftragen.
   - `pod_dome` von unten in die elastische Manschette der `pod_gasket` einklicken und gemeinsam auf die obere Dichtnut der `pod_base` auflegen.
   - `pod_collar` über die 3 vertikalen Scher-Nuten aufschieben, leicht andrücken (~2 kg Handkraft) und mit **3× M3×8 mm ISO 7380 Edelstahlschrauben** seitlich bündig verschrauben.
   - SnooPod in die runde grüne 45°-Fachwerk-`snoopod_podbase` einklicken. Fertig!
