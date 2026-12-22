// ============================================================================
// SnooPods v4 - Schnittbild (Cutaway) zur Prüfung von IP65, Hard-Stop & Fachwerk!
// Schneidet exakt durch die 30°-Flanke (USB-C-Stopfen, blindes M3-Sackloch,
// Waist-Labyrinth, TPU-Membrandichtung, 45°-Hard-Stop, Piezo-Puck & PodBase-Fachwerk)
// ============================================================================

include <pod_params.scad>
use <pod_base.scad>
use <pod_dome.scad>
use <pod_collar.scad>
use <pod_gasket.scad>
use <pod_plugs.scad>
use <snoopod_podbase.scad>

POD_Z = PB_FLOOR_T + PB_STANDOFF_H;

// Schneide vordere Hälfte (Y < 0 in gedrehtem Koordinatensystem entlang 30°-Achse) sauber weg!
difference() {
    rotate([0, 0, -30]) {
        // 0. Runde Fachwerk-PodBase
        color([0.10, 0.76, 0.30]) snoopod_podbase_main();
        color([0.13, 0.15, 0.18]) snoopod_podbase_accent();

        // 1. IP65 Tripod-Basis
        translate([0, 0, POD_Z]) {
            color([0.16, 0.18, 0.22]) pod_base_main();
            color([0.10, 0.76, 0.30]) pod_base_accent();
        }

        // 2. IP65 TPU-Membrandichtung (kräftiges Orange-Rot im Schnitt zur Sichtbarkeit!)
        translate([0, 0, POD_Z + BASE_H])
            color([1.0, 0.38, 0.08])
                pod_gasket();

        // 3. Diffusor-Kuppel + TPU-Piezo-Stempel-Puck
        translate([0, 0, POD_Z + BASE_H + 0.40])
            color([0.85, 0.94, 1.0])
                pod_dome();
        translate([0, 0, POD_Z + BASE_H + 0.40 + DOME_H - DOME_WALL - 0.70])
            rotate([180, 0, 0])
                color([1.0, 0.38, 0.08])
                    piezo_plunger_puck();

        // 4. IP65 Überwurfdeckel
        translate([0, 0, POD_Z + BASE_H - STEP_H]) {
            color([0.22, 0.25, 0.30]) pod_collar_main_upright();
            color([0.10, 0.76, 0.30]) pod_collar_accent_upright();
        }

        // 5. USB-C Dichtstopfen (Orange-Rot im Schnitt)
        rotate([0, 0, USBC_ANGLE])
            translate([FLANK_R, 0, POD_Z + USBC_CENTER_Z])
                rotate([0, -90, 0])
                    rotate([0, 0, 90])
                        color([1.0, 0.38, 0.08])
                            usbc_plug();
    }

    // Schnittebene Y < 0 wegschneiden
    translate([-80, -80, -10])
        cube([160, 80, 70]);
}
