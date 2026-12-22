# Stückliste (BOM) – SnooPods (8 Pods Komplettset + grüne PodBase)

Diese Stückliste deckt den Bau von **8 baugleichen SnooPods** ab (1× Master-Pod + 7× Slave-Pods – alle 8 Pods sind voll spielbar und hardwareseitig 100 % identisch) inkl. der 3D-gedruckten **grünen Stabilisierungs-PodBase** (`snoopod_podbase.stl`).

> **Architektur-Vorteil für 8 Pods:** Alle Pods basieren auf dem **ESP32-C3 SuperMini** (programmiert mit Arduino IDE / PlatformIO). Pod #1 verbindet sich per **1 stabiler BLE-Verbindung** mit der Android-App und kommuniziert mit Pods #2–#8 per **ESP-NOW** (< 5 ms Latenz, bis zu 50 m Reichweite, kein WLAN-Router nötig, umgeht das Android-Limit von max. 4–7 gleichzeitigen BLE-Verbindungen).

---

## 1. Kern-Elektronik (für 8 Pods)

| Pos | Bauteil | Spezifikation / Suchbegriff | Menge / Pod | Gesamt (8 Pods) | Empf. Kaufmenge (inkl. Reserve) | Einzelpreis ca. | Gesamt ca. |
|---:|---|---|---:|---:|---:|---:|---:|
| 1 | **Mikrocontroller** | ESP32-C3 SuperMini (USB-C, 4 MB Flash, BLE 5 + Wi-Fi/ESP-NOW) | 1 | 8 | 9–10 | 2,80 € | 22,40 € |
| 2 | **RGB-LED-Ring** | WS2812B 12-Bit Ring (5050 RGB, Ø außen 37 mm, Ø innen 23 mm) | 1 | 8 | 9–10 | 1,30 € | 10,40 € |
| 3 | **Akku (1S LiPo)** | 3,7 V LiPo 800–1000 mAh, Bauform **603048** oder **503040** (max. 50×34×9 mm), mit JST-PH oder Lötpads | 1 | 8 | 8 | 3,50 € | 28,00 € |
| 4 | **Lade- & Schutzmodul** | TP4056 USB-C LiPo Charger **mit Schutzschaltung (DW01A + FS8205A, 6 Pads: B+/B-/OUT+/OUT-)** | 1 | 8 | 10 | 0,60 € | 4,80 € |
| 5 | **Schlag-/Vibrationssensor** | Piezo-Scheibe 27 mm mit angelöteten Litzen (Messingscheibe) | 1 | 8 | 10 | 0,30 € | 2,40 € |
| 6 | **Taktiler Taster (Dual-Sense)** | 12×12×7,3 mm Tactile Pushbutton (4-Pin, Soft-Touch / Standard) | 1 | 8 | 10 | 0,15 € | 1,20 € |
| 7 | **Ein/Aus-Schiebeschalter** | Mini-Schiebeschalter SS12D00G3 (SPDT, 3-Pin, Griffhöhe 3–4 mm) | 1 | 8 | 10 | 0,15 € | 1,20 € |
| 8 | **Widerstand 330 Ω** | 1/4 W Metallschicht (WS2812B Datenleitungsschutz) | 1 | 8 | 20 | 0,03 € | 0,24 € |
| 9 | **Widerstand 1 MΩ** | 1/4 W Metallschicht (Piezo Parallel-/Entladewiderstand) | 1 | 8 | 20 | 0,03 € | 0,24 € |
| 10 | **Widerstand 100 kΩ (1 %)** | 1/4 W Metallschicht (Spannungsteiler für Akkustand-Messung, 2 Stk./Pod) | 2 | 16 | 25 | 0,03 € | 0,48 € |
| 11 | **Zener-Diode 3,3 V** | BZX55C3V3 oder 1N4728A (schützt ESP32 ADC vor Piezo-Spannungsspitzen!) | 1 | 8 | 15 | 0,08 € | 0,64 € |
| 12 | **Elektrolyt-Kondensator** | 220 µF oder 470 µF, 10 V (radial, klein, puffert LED-Stromspitzen) | 1 | 8 | 10 | 0,10 € | 0,80 € |
| | | **Zwischensumme Elektronik (8 Pods)** | | | | | **~72,80 €** |

> **Hinweis zum WS2812B ohne Level-Shifter:** Da der WS2812B-Ring direkt an den `OUT+`/`OUT-` Ausgängen des geschützten TP4056 (3,4 V–4,2 V LiPo-Spannung) betrieben wird, liegt die Logik-Schaltschwelle $V_{IH} = 0{,}7 \times 4{,}2\text{ V} = 2{,}94\text{ V}$ sicher unter den 3,3 V des ESP32-C3. Es wird **kein** Step-Up-Wandler und **kein** Level-Shifter benötigt – das spart Platz, Kosten und Ruhestrom!

---

## 2. Mechanik, 3D-Druck & Befestigung (für 8 Pods)

| Pos | Material / Teil | Spezifikation | Menge / Pod | Gesamt (8 Pods) | Kosten ca. |
|---:|---|---|---:|---:|---:|
| 13 | **Filament Gehäuse, Deckel-Kern & Caddy** | Elegoo Rapid PETG Black (~32,3 g Basis + ~13,8 g Deckel + ~82 g Caddy) | ~46,1 g | ~451 g | 5,50 € |
| 14 | **Filament Diffusor-Kuppel (IP65 1,2 mm)** | **Elegoo Rapid PETG Transparent** (~9,0 g/Pod, 3 volle Perimeter) | ~9,0 g | ~72 g | 2,00 € |
| 15 | **Filament Fachwerk-PodBase + IP65 Dichtungen** | **Elegoo TPU 95A Green** (~35,8 g PodBase + ~2,5 g Membran + ~1,3 g Stopfen/Puck!) | ~39,6 g | ~317 g | 5,00 € |
| 16 | **Schrauben M3×8 mm (seitlich, Edelstahl A2!)** | Linsenkopf (ISO 7380), Edelstahl A2 (3× pro Pod in geschlossene Sacklöcher) | 3 | 24 | 2,50 € |
| 17 | **Gewindeeinsätze M3 (seitlich!)** | ruthex M3×5,7 mm Einschmelzmuttern (Messing, 3× horizontal/Pod) | 3 | 24 | 2,50 € |
| 18 | **Anti-Rutsch-Pad (optional ohne PodBase)** | Moosgummi / Silikonmatte 2 mm (Ø 70 mm ausschneiden, entfällt bei Nutzung in TPU-PodBase) | 0–1 | 0–8 | 0–3,50 € |
| 19 | **Montageband & Neutral-Kleber (IP65)** | 3M VHB + **B-7000 oder Neutral-Silikon (Oxim/Alkoxy)** für Piezo & TP4056 *(kein Essig-Silikon!)* | Set | 1 | 5,00 € |
| | | **Zwischensumme Mechanik & 3D-Druck** | | | **~22,50 €** |

---

## 3. Verbrauchsmaterial, IP65-Dichtmittel & Optionale Erweiterungen

| Pos | Artikel | Zweck | Empfohlen | Kosten ca. |
|---:|---|---|---|---:|
| 20 | **Silikonlitze 26 AWG** (Rot, Schwarz, Gelb/Grün) | Flexible interne Verdrahtung (je 2 m ausreichend für 8 Pods) | Pflicht (falls nicht vorhanden) | 4,00 € |
| 21 | **Schrumpfschlauch-Set (2–4 mm)** | Isolation von Widerständen & Zener-Diode | Pflicht | 2,50 € |
| 22 | **Silikonfett (O-Ring- / Armaturenfett, 15 g)** | Hauchdünn auf `pod_gasket`-Lippe & `pod_plugs` für echte IP65-Dichtheit | Empfohlen (IP65 Outdoor) | 5,00 € |
| 23 | **Kontakt Chemie Plastik 70 (Schutzlack, 200 ml)** | Schützt verlötete ESP32-C3 / TP4056 / LED-Platinen vor Kondenswasser | Empfohlen (IP65 Outdoor) | 10,00 € |
| 24 | **8-Port USB-Ladestation + 8× kurzes USB-C-Kabel** | Gleichzeitiges Laden aller 8 Pods direkt im 45°-Chevron-Caddy | Sehr empfohlen (Optional) | 18,00 € |
| 25 | **3D-gedruckter 8-Pod Chevron-Caddy** | Ultraleichter Stapelhalter (`cad/stl/pod_caddy.stl`), nur ~82 g PETG | Optional | 1,50 € |

---

## 4. Kostenübersicht (8 Pods Komplettset)

| Kategorie | Kosten ca. (AliExpress / direkt) | Kosten ca. (Amazon.de / BerryBase) |
|---|---:|---:|
| Elektronik (8 Pods) | ~73 € | ~110 € |
| 3D-Druck-Filament & Schrauben | ~25 € | ~30 € |
| Verbrauchsmaterial | ~6,50 € | ~10 € |
| **Gesamt (Basis-Set, 8 Pods)** | **~105 € (~13 € / Pod)** | **~150 € (~19 € / Pod)** |
| *Vergleich Original BlazePod (8-Pod Bundle)* | *~500–600 €* | *~500–600 €* |

---

## 5. Akku- & Laufzeitberechnung pro Pod

- **ESP32-C3 (ESP-NOW / BLE aktiv):** ~45–75 mA (Master mit BLE+ESP-NOW ~85 mA)
- **WS2812B 12 LEDs @ 50 % Helligkeit (1 Farbe aktiv, z. B. Grün/Blau/Rot):** ~100–140 mA (nur während der jeweilige Pod leuchtet!)
- **Durchschnittsverbrauch im Training** (bei 8 Pods leuchtet meist 1–2 Pods gleichzeitig → ~20 % LED-Duty-Cycle pro Pod):
  - Slave-Pod: ~60 mA + (0,2 × 120 mA) ≈ **85 mA** → **~9–11 Stunden** mit 850–1000 mAh Akku!
  - Master-Pod: ~85 mA + (0,2 × 120 mA) ≈ **110 mA** → **~7–9 Stunden** mit 850–1000 mAh Akku!
- **Ladezeit mit TP4056 (Standard 1 A):** ~1 Stunde (Hinweis: Bei Akkus < 800 mAh den `Rprog`-Widerstand am TP4056 auf 2 kΩ = 580 mA tauschen oder direkt **800–1000 mAh** Akkus wählen, damit 1 A ≈ 1C sicher ist!).
