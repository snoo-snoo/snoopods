// ============================================================================
// SnooPods v4 - Render-Szene: IP65 Tripod-Pod alleine (assembled inkl. Dichtung & Stopfen)
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>
use <pod_gasket.scad>
use <pod_plugs.scad>

// 1. IP65 Tripod-Basis (Mattschwarz PETG + grüner Akzentstreifen)
color([0.14, 0.16, 0.19]) pod_base_main();
color([0.10, 0.76, 0.30]) pod_base_accent();

// 2. WS2812B 12-LED Ring
translate([0, 0, LED_SHELF_Z + 0.4])
    color([0.10, 0.98, 0.55, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. 1-teilige IP65 TPU-Membrandichtung
translate([0, 0, BASE_H])
    color([0.08, 0.62, 0.24])
        pod_gasket();

// 4. Wasserdichte Tripod-Diffusor-Kuppel
translate([0, 0, BASE_H + 0.40])
    color([0.93, 0.97, 1.0, 0.76])
        pod_dome();

// 5. Mehrfarbiger IP65 Tripod-Überwurfdeckel
translate([0, 0, BASE_H - STEP_H]) {
    color([0.14, 0.16, 0.19]) pod_collar_main_upright();
    color([0.10, 0.76, 0.30]) pod_collar_accent_upright();
}

// 6. Drei bündige seitliche M3x8mm Edelstahlschrauben
color([0.78, 0.81, 0.85])
    for (ang = FLANK_ANGLES) {
        rotate([0, 0, ang])
            translate([FLANK_R - M3_HEAD_DEPTH, 0, SIDE_SCREW_Z])
                rotate([0, 90, 0])
                    cylinder(h = 1.1, d = 5.4, $fn = 24);
    }

// 7. Bündig eingesetzte unverlierbare TPU-Dichtstopfen (USB-C & Schalter)
color([0.10, 0.76, 0.30]) {
    rotate([0, 0, USBC_ANGLE])
        translate([FLANK_R, 0, USBC_CENTER_Z])
            rotate([0, -90, 0])
                rotate([0, 0, 90])
                    usbc_plug();
    rotate([0, 0, SW_ANGLE])
        translate([FLANK_R, 0, SW_CENTER_Z])
            rotate([0, -90, 0])
                rotate([0, 0, 90])
                    switch_plug();
}
