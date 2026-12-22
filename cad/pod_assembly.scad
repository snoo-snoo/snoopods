// ============================================================================
// SnooPods v2 - Explosionsansicht (pod_assembly.scad)
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>

EXPLODE = 14;

color([0.16, 0.18, 0.21])
    pod_base();

translate([0, 0, LED_SHELF_Z + 0.5 + EXPLODE * 0.45])
    color([0.05, 0.95, 0.65, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

translate([0, 0, BASE_H + EXPLODE * 1.1])
    color([0.92, 0.97, 1.0, 0.76])
        pod_dome();

translate([0, 0, BASE_H - STEP_H + EXPLODE * 2.1])
    color([0.12, 0.72, 0.28])
        pod_collar();
