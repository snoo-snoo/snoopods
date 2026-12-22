// ============================================================================
// BlazePods DIY - Zusammenbau- & Explosionsansicht (pod_assembly.scad)
// Nur zur Visualisierung (nicht direkt als ein Stück drucken!)
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>

EXPLODE = 14; // 0 = zusammengebaut, 14 = Explosionsansicht

// 1. Basis (Anthrazit)
color([0.18, 0.20, 0.24])
    pod_base();

// 2. Virtueller WS2812B 12-LED Ring (Cyan leuchtend zur Vorschau)
translate([0, 0, LED_SHELF_Z + 0.5 + EXPLODE * 0.45])
    color([0.0, 0.85, 1.0, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. Diffusor-Kuppel (Transluzent Milchweiß)
translate([0, 0, BASE_H + EXPLODE * 1.1])
    color([0.92, 0.96, 1.0, 0.72])
        pod_dome();

// 4. TPU Bumper-Ring (Mattschwarz)
translate([0, 0, BASE_H + EXPLODE * 2.0])
    color([0.10, 0.11, 0.13])
        pod_collar();
