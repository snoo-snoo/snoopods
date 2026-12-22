# 3D-Druck-Anleitung – SnooPods v3 (Tripod-Pod + runde Mehrfarb-PodBase)
**Optimiert für Snapmaker U1 (4-Toolhead Mehrfarbdruck) – komplett supportfrei!**

## 1. Übersicht der Druckteile & exakte Gewichte (für 8 SnooPods v3)

| Bauteil | Standard-STL (1-farbig) | Snapmaker U1 Multi-Color STLs (`cad/stl/multicolor/`) | Menge (8 Pods) | Gewicht (1× / 8×) | Empf. Filament |
|---|---|---|---:|---:|---|
| **Tripod-Gehäusebasis** | `stl/pod_base.stl` | `pod_base_black.stl` + `pod_base_accent_green.stl` | **8×** | ~29,8 g / **239 g** | Rapid PETG Black + Grün-Akzent |
| **Tripod-Diffusor-Kuppel** | `stl/pod_dome.stl` | *(einfarbig transluzent)* | **8×** | **~8,4 g / 67 g** | Rapid PETG Transparent (1,0 mm Wand!) |
| **Tripod-Deckelring** *(glatt oben, 3 seitl. M3)* | `stl/pod_collar.stl` | `pod_collar_black.stl` + `pod_collar_accent_green.stl` | **8×** | **~11,2 g / 90 g** | PETG/TPU Black + Grüner Halo & Ecken |
| **Runde PodBase** *(mit Tripod-Aufnahme)* | `stl/snoopod_podbase.stl` | `snoopod_podbase_green.stl` + `snoopod_podbase_accent_black.stl` | **8×** | ~59,5 g / **476 g** | Elegoo TPU 95A Green + Black Akzente |
| **Tripod 8-Pod Lade-Caddy** | `stl/pod_caddy.stl` | *(einfarbig)* | **1×** | ~138 g | Rapid PETG Black |

> **1 kompletter SnooPod v3 (Basis + Kuppel + Deckel) wiegt gedruckt nur ~49,4 g!**
> Alle 8 Pods + 8 runde PodBases passen bequem auf **je 1 Spule (1000 g)** *Elegoo Rapid PETG Black*, *Elegoo Rapid PETG Transparent* und *Elegoo TPU 95A Green* (plus optional *Elegoo Rapid TPU 95A Black* für die schwarzen Kontrast-Akzente der PodBase).

---

## 2. Mehrfarbdruck am Snapmaker U1 (Snapmaker Orca – 3 Klicks!)

Alle Dateien in `cad/stl/multicolor/` liegen **exakt auf demselben Ursprung `[0, 0, 0]`**:
1. Markiere im Explorer **beide zusammengehörigen Dateien** gleichzeitig (z. B. `pod_collar_black.stl` + `pod_collar_accent_green.stl`) und ziehe sie gemeinsam in **Snapmaker Orca**.
2. Wenn Orca fragt: *„Als ein einziges Objekt mit mehreren Teilen laden?“* → **JA** klicken!
3. Weise unter *Objekte* einfach jedem Teil seinen Toolhead zu:
   - **Pod-Basis & Deckel:** Toolhead 1 = `Rapid PETG Black`, Toolhead 2 = `Rapid PETG Green` *(oder `TPU 95A Green`)*
   - **Runde PodBase:** Toolhead 1 = `Elegoo TPU 95A Green`, Toolhead 2 = `Elegoo Rapid TPU 95A Black` *(Manual Loading für TPU, Dynamic Flow Calibration AUS!)*
4. **Druckausrichtung:** `pod_dome.stl` und `pod_collar*.stl` sind bereits **um 180° gedreht** (glatte Oberseite auf dem Druckbett) → **komplett ohne Support druckbar!**
5. **Seitliche Verschraubung:** Pro SnooPod nur **3× M3×6 mm Schrauben** (ISO 7380 / DIN 912) seitlich auf die 3 geraden Flanken in **3× ruthex M3×5,7 Einschmelzmuttern** (24 Stk. für alle 8 Pods).
