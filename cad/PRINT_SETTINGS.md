# 3D-Druck-Anleitung – SnooPods v2 (Leichtbau-Tripod + seitliche Verschraubung)

Alle 5 druckbaren v2-Bauteile sind **komplett supportfrei**, gewichts- und materialoptimiert und als geprüfte, wasserdichte `.stl`-Dateien (`Simple: yes, Volumes: 2`) unter `cad/stl/` exportiert.

## Exakte Bauteilgewichte & Druckparameter (für 8 SnooPods v2)

| STL-Datei | Menge (8 Pods) | Empf. Material (Snapmaker U1) | Schichthöhe / Wände / Infill | Support | Gewicht (1× / 8×) | Ersparnis vs. v1 |
|---|---:|---|---|---|---|---|
| `stl/pod_base.stl` | **8×** | Elegoo Rapid PETG Black | 0,20 mm / 3 Wände / 15 % Gyroid | **Nein** | ~30,5 g / **244 g** | kompakter Ø 88 mm + 3-Arm-Tripod |
| `stl/pod_dome.stl` | **8×** | Elegoo Rapid PETG Transparent | 0,20 mm / 2–3 Wände (1,0 mm Wand) | **Nein** | ~11,4 g / **91 g** | **−39 %** & hellere LEDs |
| `stl/pod_collar.stl` | **8×** | **Elegoo TPU 95A Green** | 0,20 mm / 3 Wände / 15 % Gyroid | **Nein** | ~12,8 g / **103 g** | **−21 %**, glatte Oberseite |
| `stl/snoopod_podbase.stl` | **8×** | **Elegoo TPU 95A Green** | 0,20 mm / 3 Wände / 15 % Gyroid | **Nein** | ~26,3 g / **211 g** | **−56 %** (3-Bein Tripod!) |
| `stl/pod_caddy.stl` | **1×** (Optional) | Elegoo Rapid PETG Black | 0,24 mm / 3 Wände / 15 % Gyroid | **Nein** | ~81,8 g | **−26 %** |

> **Material-Gesamtverbrauch für alle 8 SnooPods v2 (inkl. 8× grüne Tripod-PodBase + Caddy):**
> - **Elegoo TPU 95A Green:** 8× PodBase (~211 g) + 8× Deckelring (~103 g) = **nur ~314 g gesamt!** (1 Spule 1000 g reicht für **über 3 komplette 8-Pod-Sets**!)
> - **Elegoo Rapid PETG Black:** 8× Basis (~244 g) + 1× Caddy (~82 g) = **~326 g**
> - **Elegoo Rapid PETG Transparent:** 8× Diffusor-Kuppel = **nur ~91 g**

## Tipps für den Snapmaker U1

1. **Seitliche 120°-Verschraubung (`pod_base.stl` + `pod_collar.stl`):**
   - Pro Pod werden nur noch **3× M3×6 mm Schrauben** und **3× ruthex M3 Einschmelzmuttern** benötigt (24 statt 32 für 8 Pods!).
   - `pod_collar.stl` liegt bereits **mit der glatten Oberseite nach unten** auf dem Druckbett → perfekt glatte, schraubenfreie Oberfläche ohne Support!
2. **Grüne 3-Bein-Tripod-PodBase (`snoopod_podbase.stl`):**
   - Am Snapmaker U1 für TPU unbedingt **Manual Loading** (kein Auto-Feed), **Dynamic Flow Calibration AUS**, 25–40 mm/s.
   - Die 3 Tripod-Füße haben Ø 4,6 mm Ösen für optionale Rasen-Heringe bei Outdoor-Training.
   - Der gebogene **`SNOOPODS`**-Schriftzug vorne lässt sich in *Snapmaker Orca* per *Color Painting* direkt 2-farbig drucken.
