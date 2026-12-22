# 3D-Druck-Anleitung – SnooPods v4 (IP65-wasserdicht, 100-kg-trittfest & Leichtbau)
**Optimiert für Snapmaker U1 (4-Toolhead Multi-Color / Multi-Material) – 100 % supportfrei!**

## 1. Übersicht aller 13 geprüften STLs & exakte Gewichte (8-Pod Komplettset)

| Bauteil | Standard-STL (1-farbig) | Snapmaker U1 Multi-Color STLs (`cad/stl/multicolor/`) | Menge | Gewicht (1× / Kit) | Material & Slicer-Profil |
|---|---|---|---:|---:|---|
| **IP65 Tripod-Basis** | `stl/pod_base.stl` | `pod_base_black.stl` + `pod_base_accent_green.stl` | **8×** | ~32,3 g / **258 g** | **PETG Black** (+ Grün-Akzent), 4 Wände, 5 Bodenlayer (100 % dicht!) |
| **IP65 Tripod-Kuppel** | `stl/pod_dome.stl` | *(einfarbig transluzent)* | **8×** | ~9,0 g / **72 g** | **PETG Transparent**, 3 Wände (1,2 mm solid, pinhole-frei!) |
| **IP65 Deckelring** | `stl/pod_collar.stl` | `pod_collar_black.stl` + `pod_collar_accent_green.stl` | **8×** | ~13,8 g / **111 g** | **PETG Black** Kern (steif für Dichtdruck!) + **TPU/PETG Green** Halo & Ecken |
| **IP65 Membrandichtung** *(NEU!)* | `stl/pod_gasket.stl` | *(einfarbig TPU 95A)* | **8×** | **~2,5 g / 20 g** | **Elegoo TPU 95A**, 0,20 mm, **100 % Infill**, Flow 1,04, 25–35 mm/s |
| **IP65 Stopfen + Piezo-Puck** *(NEU!)* | `stl/pod_plugs.stl` | *(einfarbig TPU 95A)* | **8×** | **~1,3 g / 11 g** | **Elegoo TPU 95A**, 0,16 mm, **100 % Infill** (USB-C + Schalter + Piezo-Puck) |
| **Runde Fachwerk-PodBase** | `stl/snoopod_podbase.stl` | `snoopod_podbase_green.stl` + `snoopod_podbase_accent_black.stl` | **8×** | **~35,8 g / 287 g** *(−40 %!)* | **Elegoo TPU 95A Green** + Black Akzente, 2–3 Wände, 15 % Gyroid |
| **45°-Chevron 8-Pod Caddy** | `stl/pod_caddy.stl` | *(einfarbig)* | **1×** | **~82,0 g** *(−41 %!)* | **PETG Black**, 3 Wände, 15 % Gyroid |
| **GESAMT (8-Pod IP65 Kit)** | | | | **~840 g** *(−170 g vs. v3!)* | Je 1 Rolle 1 kg PETG Black, PETG Transp. & TPU Green reicht locker! |

---

## 2. Wichtige Snapmaker-U1-Hinweise für IP65-Dichtheit

1. **PETG + TPU 95A verbinden sich hervorragend (chemisch & thermisch):**
   - Im Gegensatz zu PLA+TPU verschweißen **PETG (240 °C)** und **TPU 95A (228 °C)** am Snapmaker U1 bombenfest!
   - Daher kannst du für `pod_collar` (**PETG Black Kern** für hohen IP65-Anpressdruck + **Elegoo TPU 95A Green Halo/Stoßschutz**) und `pod_base` (**PETG Black** + **grüne Taillenlinie**) **ohne eine einzige zusätzliche grüne PETG-Rolle** drucken!
2. **Abnehmbare Dichtungen (`pod_gasket.stl`, `pod_plugs.stl`) immer separat in reinem TPU 95A drucken:**
   - **TPU vorher trocknen** (6 h @ 55 °C), **Manual Loading** (kein Auto-Feed!), **Dynamic Flow Calibration AUS**, **Scarf Seam** an der Dichtlippe aktivieren.
3. **IP65-Montage-Finish (empfohlen für Outdoor / nassen Rasen):**
   - Hauchdünner Film **Silikonfett (Armaturenfett)** auf die 45°-Regenschirm-Lippe von `pod_gasket`, die Kuppel-Manschette und die 2 Dichtrippen von `pod_plugs`.
   - **3× M3×8 mm ISO 7380 Edelstahlschrauben (A2)** pro Pod in die **3 geschlossenen ruthex M3×5,7 Sacklöcher** (≥ 2,4 mm PETG-Rückwand → 100 % wasserdicht ohne Gummi-Unterlegscheiben!).
   - Optional 2 dünne Schichten **Kontakt Chemie Plastik 70** Schutzlack auf die verlötete Elektronik (USB-C-Buchse, Schalter & Taster vorher abkleben) und **B-7000 / Neutral-Silikon** statt Heißkleber für Piezo & TP4056.
