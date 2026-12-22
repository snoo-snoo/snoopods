// ============================================================================
// SnooPods v2 - Gesamtansicht: SnooPod komplett eingesetzt in grüner Tripod-PodBase
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>
use <snoopod_podbase.scad>

EXPLODE = 0; // 0 = fertig eingesetzt, 14 = Explosionsansicht

// 0. Grüne SnooPods Tripod-PodBase (Elegoo TPU 95A Green)
color([0.12, 0.72, 0.28])
    snoopod_podbase();

// 1. Kompakte Leichtbau-Gehäusebasis (Schwarz PETG) bei Z = 2.6 mm (auf Tripod-Speichenboden)
translate([0, 0, 2.6 + EXPLODE * 0.8])
    color([0.15, 0.17, 0.20])
        pod_base();

// 2. WS2812B 12-LED Ring (Cyan/Grün leuchtend)
translate([0, 0, 2.6 + LED_SHELF_Z + 0.5 + EXPLODE * 1.2])
    color([0.05, 0.95, 0.65, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. Ultraleichte Diffusor-Kuppel (Transluzent Milchweiß)
translate([0, 0, 2.6 + BASE_H + EXPLODE * 1.8])
    color([0.92, 0.97, 1.0, 0.76])
        pod_dome();

// 4. Glatter Überwurf-Deckelring mit seitlicher 120°-M3-Verschraubung (Grün TPU 95A)
translate([0, 0, 2.6 + BASE_H - STEP_H + EXPLODE * 2.6])
    color([0.12, 0.72, 0.28])
        pod_collar();

// 5. Visualisierung der 3 seitlichen M3x6mm Edelstahlschrauben
color([0.75, 0.78, 0.82])
    for (ang = TRIPOD_ANGLES) {
        rotate([0, 0, ang])
            translate([COLLAR_OD / 2 - M3_HEAD_DEPTH + 0.1, 0, 2.6 + SIDE_SCREW_Z + EXPLODE * 2.6])
                rotate([0, 90, 0])
                    cylinder(h = 1.1, d = 5.2, $fn = 24);
    }
