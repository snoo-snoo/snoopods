// ============================================================================
// BlazePods DIY - Teil 3: Stoßschutz- & Haltering (pod_collar.scad)
// Material-Empfehlung: TPU 95A (Schwarz) für optimale Stoßdämpfung
//                      Alternativ: PETG oder PLA+
// Slicer: 0.2 mm Schichthöhe, 20% Gyroid-Infill, KEIN Support nötig!
// ============================================================================

include <pod_params.scad>

module pod_collar() {
    difference() {
        union() {
            // Hauptkörper des Bumper-Rings mit griffiger Fase oben
            cylinder(h = COLLAR_H - 2.0, d = COLLAR_OD);
            translate([0, 0, COLLAR_H - 2.0])
                cylinder(h = 2.0, d1 = COLLAR_OD, d2 = COLLAR_OD - 3.6);

            // 16 dezente Anti-Rutsch-Griffrippen am Außenrand
            for (i = [0 : 15]) {
                rotate([0, 0, i * 22.5])
                    translate([COLLAR_OD / 2 - 0.4, 0, 0.6])
                        cylinder(h = COLLAR_H - 2.8, d = 2.0, $fn = 16);
            }
        }

        // 1. Zentrale Öffnung für die frei bewegliche Diffusor-Kuppel (Ø 75.4 mm)
        translate([0, 0, -0.1])
            cylinder(h = COLLAR_H + 1.0, d = COLLAR_INNER_D);

        // 2. Untere Freidrehung für den gefangenen Haltekragen der Kuppel
        // Erlaubt ~1.6 mm vertikalen Federweg ohne Herausfallen!
        translate([0, 0, -0.1])
            cylinder(h = COLLAR_LIP_H + 0.1, d = DOME_FLANGE_OD + 1.2);

        // 3. Vier M3-Durchgangslöcher mit Senkung für DIN 912 Zylinderkopfschrauben
        for (ang = [45, 135, 225, 315]) {
            rotate([0, 0, ang]) {
                translate([SCREW_RING_R, 0, -0.1])
                    cylinder(h = COLLAR_H + 1.0, d = M3_CLEAR_D);
                translate([SCREW_RING_R, 0, COLLAR_H - M3_HEAD_H])
                    cylinder(h = M3_HEAD_H + 0.5, d = M3_HEAD_D);
            }
        }
    }
}

pod_collar();
