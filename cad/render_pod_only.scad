// ============================================================================
// SnooPods - Render-Szene: Pod alleine (fertig zusammengebaut, ohne PodBase)
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>

// 1. Gehäusebasis (Schwarz/Anthrazit PETG)
color([0.16, 0.18, 0.21])
    pod_base();

// 2. WS2812B 12-LED Ring (Grün/Cyan leuchtend)
translate([0, 0, LED_SHELF_Z + 0.5])
    color([0.05, 0.95, 0.55, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. Diffusor-Kuppel (Transluzent Milchweiß)
translate([0, 0, BASE_H])
    color([0.92, 0.97, 1.0, 0.78])
        pod_dome();

// 4. Stoßschutz-Haltering (Elegoo TPU 95A Green)
translate([0, 0, BASE_H])
    color([0.12, 0.72, 0.28])
        pod_collar();
