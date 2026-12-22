// ============================================================================
// SnooPods v3 - Render-Szene: Mehrfarbiger Tripod-Pod alleine (assembled)
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>

// 1. Tripod-Basis (Mattschwarz + grüner Akzentstreifen)
color([0.14, 0.16, 0.19])
    pod_base_main();
color([0.10, 0.76, 0.30])
    pod_base_accent();

// 2. Leuchtender WS2812B 12-LED Ring
translate([0, 0, LED_SHELF_Z + 0.5])
    color([0.10, 0.98, 0.55, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. Tripod-Diffusor-Kuppel (Transluzent Milchweiß)
translate([0, 0, BASE_H])
    color([0.93, 0.97, 1.0, 0.76])
        pod_dome();

// 4. Mehrfarbiger Tripod-Überwurfdeckel (Mattschwarz + grüner Halo-Rahmen & Loben-Akzente)
translate([0, 0, BASE_H - STEP_H]) {
    color([0.14, 0.16, 0.19])
        pod_collar_main_upright();
    color([0.10, 0.76, 0.30])
        pod_collar_accent_upright();
}

// 5. Drei bündige seitliche M3x6mm Edelstahlschrauben auf den 3 geraden Flanken
color([0.78, 0.81, 0.85])
    for (ang = FLANK_ANGLES) {
        rotate([0, 0, ang])
            translate([FLANK_R + 0.1 - M3_HEAD_DEPTH, 0, SIDE_SCREW_Z])
                rotate([0, 90, 0])
                    cylinder(h = 1.1, d = 5.2, $fn = 24);
    }
