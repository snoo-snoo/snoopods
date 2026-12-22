// ============================================================================
// SnooPods v3 - Mehrfarb-Gesamtansicht: Tripod-Pod in runder Mehrfarb-PodBase!
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>
use <snoopod_podbase.scad>

EXPLODE = 0;

// 0. Runde Mehrfarb-PodBase (Grün TPU + Mattschwarz Akzentring & SNOOPODS-Inlay)
color([0.10, 0.76, 0.30])
    snoopod_podbase_main();
color([0.13, 0.15, 0.18])
    snoopod_podbase_accent();

// 1. Tripod-Gehäusebasis (Mattschwarz PETG + grüner Taillen-Akzentstreifen)
translate([0, 0, PB_FLOOR_T + EXPLODE * 0.8]) {
    color([0.14, 0.16, 0.19])
        pod_base_main();
    color([0.10, 0.76, 0.30])
        pod_base_accent();
}

// 2. Leuchtender WS2812B 12-LED Ring (Neon-Grün/Cyan)
translate([0, 0, PB_FLOOR_T + LED_SHELF_Z + 0.5 + EXPLODE * 1.2])
    color([0.10, 0.98, 0.55, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. Tripod-Diffusor-Kuppel (Transluzent Milchweiß)
translate([0, 0, PB_FLOOR_T + BASE_H + EXPLODE * 1.8])
    color([0.93, 0.97, 1.0, 0.76])
        pod_dome();

// 4. Mehrfarbiger Tripod-Überwurfdeckel (Mattschwarz + grüner Halo-Ring & 3 Loben-Akzente)
translate([0, 0, PB_FLOOR_T + BASE_H - STEP_H + EXPLODE * 2.6]) {
    color([0.14, 0.16, 0.19])
        pod_collar_main_upright();
    color([0.10, 0.76, 0.30])
        pod_collar_accent_upright();
}

// 5. Drei bündige seitliche M3x6mm Edelstahlschrauben auf den 3 Flanken (30°/150°/270°)
color([0.78, 0.81, 0.85])
    for (ang = FLANK_ANGLES) {
        rotate([0, 0, ang])
            translate([FLANK_R + 0.1 - M3_HEAD_DEPTH, 0, PB_FLOOR_T + SIDE_SCREW_Z + EXPLODE * 2.6])
                rotate([0, 90, 0])
                    cylinder(h = 1.1, d = 5.2, $fn = 24);
    }
