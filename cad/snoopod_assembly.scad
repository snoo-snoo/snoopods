// ============================================================================
// SnooPods v4 - Gesamtansicht: IP65 Tripod-Pod (mit TPU-Dichtung & Stopfen)
//               eingesetzt in der runden Leichtbau-Mehrfarb-PodBase!
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>
use <pod_gasket.scad>
use <pod_plugs.scad>
use <snoopod_podbase.scad>

EXPLODE = 0;
POD_Z   = PB_FLOOR_T + PB_STANDOFF_H; // 3.40 mm (1.0 mm Drainagespalt!)

// 0. Runde Leichtbau-PodBase (Grün TPU + Mattschwarz SNOOPODS, Rippen & Rand)
color([0.10, 0.76, 0.30]) snoopod_podbase_main();
color([0.13, 0.15, 0.18]) snoopod_podbase_accent();

// 1. IP65 Tripod-Gehäusebasis (Mattschwarz PETG + grüner Taillenstreifen)
translate([0, 0, POD_Z + EXPLODE * 0.8]) {
    color([0.14, 0.16, 0.19]) pod_base_main();
    color([0.10, 0.76, 0.30]) pod_base_accent();
}

// 2. Leuchtender WS2812B 12-LED Ring
translate([0, 0, POD_Z + LED_SHELF_Z + 0.4 + EXPLODE * 1.1])
    color([0.10, 0.98, 0.55, 0.95])
        difference() {
            cylinder(h = 2.2, d = 37.0);
            translate([0, 0, -0.1]) cylinder(h = 2.6, d = 23.0);
        }

// 3. 1-teilige IP65 TPU-Membrandichtung (sitzt oben auf pod_base bei Z = BASE_H)
translate([0, 0, POD_Z + BASE_H + EXPLODE * 1.5])
    color([0.08, 0.62, 0.24])
        pod_gasket();

// 4. Wasserdichte Tripod-Diffusor-Kuppel (1.2 mm Transluzent PETG)
translate([0, 0, POD_Z + BASE_H + 0.40 + EXPLODE * 2.0])
    color([0.93, 0.97, 1.0, 0.76])
        pod_dome();

// 5. Mehrfarbiger IP65 Tripod-Überwurfdeckel (Mattschwarz PETG + grüner Halo & Ecken)
translate([0, 0, POD_Z + BASE_H - STEP_H + EXPLODE * 2.8]) {
    color([0.14, 0.16, 0.19]) pod_collar_main_upright();
    color([0.10, 0.76, 0.30]) pod_collar_accent_upright();
}

// 6. Drei bündige seitliche M3x8mm Edelstahlschrauben auf den 3 geraden Flanken
color([0.78, 0.81, 0.85])
    for (ang = FLANK_ANGLES) {
        rotate([0, 0, ang])
            translate([FLANK_R - M3_HEAD_DEPTH, 0, POD_Z + SIDE_SCREW_Z + EXPLODE * 2.8])
                rotate([0, 90, 0])
                    cylinder(h = 1.1, d = 5.4, $fn = 24);
    }

// 7. Eingesetzte grüne TPU-Dichtstopfen für USB-C (30°) & Schiebeschalter (150°)
color([0.10, 0.76, 0.30]) {
    rotate([0, 0, USBC_ANGLE])
        translate([FLANK_R, 0, POD_Z + USBC_CENTER_Z + EXPLODE * 0.8])
            rotate([0, -90, 0])
                rotate([0, 0, 90])
                    usbc_plug();
    rotate([0, 0, SW_ANGLE])
        translate([FLANK_R, 0, POD_Z + SW_CENTER_Z + EXPLODE * 0.8])
            rotate([0, -90, 0])
                rotate([0, 0, 90])
                    switch_plug();
}
