// ============================================================================
// SnooPods - Gesamtansicht inkl. grüner PodBase (snoopod_assembly.scad)
// Zeigt einen kompletten SnooPod eingesetzt in der grünen TPU-PodBase!
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>
use <snoopod_podbase.scad>

EXPLODE = 0; // 0 = fertig eingesetzt, 14 = Explosionsansicht

// 0. Grüne SnooPods PodBase (Elegoo TPU 95A Green)
color([0.12, 0.72, 0.28])
    snoopod_podbase();

// 1. Gehäusebasis (Schwarz/Anthrazit PETG) eingesetzt bei Z = 4.2 mm
translate([0, 0, 4.2 + EXPLODE * 0.8])
    color([0.15, 0.17, 0.20])
        pod_base();

// 2. Virtueller WS2812B 12-LED Ring (Cyan/Grün leuchtend)
translate([0, 0, 4.2 + LED_SHELF_Z + 0.5 + EXPLODE * 1.2])
    color([0.0, 0.90, 1.0, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. Diffusor-Kuppel (Transluzent Milchweiß)
translate([0, 0, 4.2 + BASE_H + EXPLODE * 1.8])
    color([0.92, 0.97, 1.0, 0.78])
        pod_dome();

// 4. Stoßschutz-Haltering (Elegoo TPU 95A Green oder Black)
translate([0, 0, 4.2 + BASE_H + EXPLODE * 2.6])
    color([0.12, 0.72, 0.28])
        pod_collar();
