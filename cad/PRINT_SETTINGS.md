# 3D-Druck-Anleitung – SnooPods (8 Pods + grüne PodBase)

Alle 5 druckbaren Bauteile liegen sowohl als parametrische OpenSCAD-Quelldateien (`*.scad`) als auch als fertig exportierte, wasserdichte `.stl`-Dateien unter `cad/stl/` vor.

## Übersicht der Druckteile (für 8 SnooPods)

| STL-Datei | Menge (für 8 Pods) | Empf. Material (Snapmaker U1) | Schichthöhe | Wände / Infill | Support | Gewicht (1× / 8×) |
|---|---:|---|---|---|---|---|
| `stl/pod_base.stl` | **8×** | Elegoo Rapid PETG Black | 0,20 mm | 3 Wände / 25 % Gyroid | **Nein** | ~32 g / ~260 g |
| `stl/pod_dome.stl` | **8×** | Elegoo Rapid PETG Transparent | 0,20 mm | 3 Wände / 100 % (Deckel) | **Nein** | ~18 g / ~150 g |
| `stl/pod_collar.stl` | **8×** | **Elegoo TPU 95A Green** (oder Black) | 0,20 mm | 3 Wände / 20 % Gyroid | **Nein** | ~16 g / ~130 g |
| `stl/snoopod_podbase.stl` | **8×** | **Elegoo TPU 95A Green** | 0,20 mm | 3 Wände / 15 % Gyroid | **Nein** | ~60 g / ~480 g |
| `stl/pod_caddy.stl` | **1×** (Optional) | Elegoo Rapid PETG Black | 0,24 mm | 3 Wände / 15 % Gyroid | **Nein** | ~110 g |

> **Filament-Rechnung für 1 kg Elegoo TPU 95A Green:**
> 8× `snoopod_podbase.stl` (~480 g) + 8× `pod_collar.stl` (~130 g) = **~610 g gesamt** → **1 einzige 1000 g Spule Elegoo TPU 95A Green (€ 14,39) reicht locker für alle 8 PodBases UND alle 8 Stoßschutz-Ringe** (inkl. ~390 g Reserve)!

## Tipps für beste Lichtstreuung & Haltbarkeit

1. **Grüne Stabilisierungs-PodBase (`snoopod_podbase.stl`):**
   - Druckt **komplett ohne Support** auf der flachen Anti-Rutsch-Unterseite (am Snapmaker U1 per *Manual Loading*, 25–40 mm/s, Dynamic Flow Calibration AUS).
   - Durch **15 % Gyroid-Infill** und 3 Wände bleibt die PodBase flexibel genug, um den SnooPod in 1 Sekunde einzuklicken, bietet aber maximalen Kippschutz auf Rasen, Kunstrasen & Hallenboden.
   - **Snapmaker-U1 Multi-Color-Tipp:** Du kannst im *Snapmaker Orca* Slicer den erhabenen **`SNOOPODS`**-Schriftzug auf der grünen PodBase per *Color Painting* in Schwarz oder Weiß einfärben (2. Toolhead)!
2. **Diffusor-Kuppel (`pod_dome.stl`):**
   - Die STL ist bereits **um 180° gedreht** (flache Oberseite auf dem Druckbett) → druckt **komplett ohne Support** und ergibt eine perfekt glatte bzw. leicht strukturierte Schlagfläche (bei strukturierter PEI-Platte!).
   - Nutze **transparentes / milchweißes PETG** – durch `1,2 mm` Wandstärke streut der 12-LED-WS2812B-Ring das Licht gleichmäßig über die gesamte Kuppel.
3. **Stoßschutz-Ring (`pod_collar.stl`):**
   - Gedruckt in **Elegoo TPU 95A Green** (passend zur PodBase) oder **Black** (für starken Kontrast).
4. **Einschmelzmuttern (`pod_base.stl`):**
   - Bohrungen (`Ø 4,2 mm × 6,0 mm`) passen direkt für **ruthex M3×5,7** Messing-Gewindeeinsätze.
   - Falls du stattdessen direkt M3-Schrauben ins Kunststoffgewinde schneiden willst, ändere in `cad/pod_params.scad` einfach `INSERT_HOLE_D = 2.8;` und exportiere `pod_base.stl` neu.
