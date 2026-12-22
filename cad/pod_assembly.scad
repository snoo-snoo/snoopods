// ============================================================================
// SnooPods v4 - Explosionsansicht (IP65 Tripod-Pod inkl. TPU-Membrandichtung!)
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>
use <pod_gasket.scad>

EXPLODE = 14;

color([0.14, 0.16, 0.19]) pod_base_main();
color([0.10, 0.76, 0.30]) pod_base_accent();

translate([0, 0, LED_SHELF_Z + 0.4 + EXPLODE * 0.40])
    color([0.10, 0.98, 0.55, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 1-teilige IP65 TPU-Membrandichtung (hervorgehoben!)
translate([0, 0, BASE_H + EXPLODE * 0.90])
    color([1.0, 0.42, 0.10])
        pod_gasket();

translate([0, 0, BASE_H + 0.40 + EXPLODE * 1.55])
    color([0.93, 0.97, 1.0, 0.76])
        pod_dome();

translate([0, 0, BASE_H - STEP_H + EXPLODE * 2.55]) {
    color([0.14, 0.16, 0.19]) pod_collar_main_upright();
    color([0.10, 0.76, 0.30]) pod_collar_accent_upright();
}
