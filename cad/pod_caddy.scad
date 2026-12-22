// ============================================================================
// SnooPods v3 - Stapel- & Lade-Caddy für 8 Tripod-SnooPods (pod_caddy.scad)
// Führt alle 8 Tripod-Pods verdrehsicher mit komplett offenem USB-C-Zugang!
// ============================================================================

include <pod_params.scad>

CADDY_POD_COUNT = 8;
POD_STACK_H     = 28.0;
CADDY_CLEAR     = 1.2;
CADDY_WALL      = 3.4;
CADDY_H         = CADDY_POD_COUNT * POD_STACK_H + 5.0;

module pod_caddy() {
    difference() {
        union() {
            // 1. Tripod-Bodenplatte (leicht & standsicher)
            linear_extrude(height = 3.8)
                tripod_2d(inset = -(CADDY_CLEAR + CADDY_WALL + 2.0));

            // 2. Drei vertikale Eck-Säulen genau an den 3 Tripod-Loben (90°, 210°, 330°)
            //    -> Alle 3 flachen Flanken (inkl. 30° USB-C!) bleiben komplett offen!
            translate([0, 0, 3.0])
                linear_extrude(height = CADDY_H - 3.0)
                    difference() {
                        tripod_2d(inset = -(CADDY_CLEAR + CADDY_WALL));
                        tripod_2d(inset = -CADDY_CLEAR);
                        // 3 große Fenster über den 3 Flanken (30°, 150°, 270°) ausschneiden
                        for (ang = FLANK_ANGLES) {
                            rotate([0, 0, ang])
                                translate([12.0, -24.0])
                                    square([50.0, 48.0]);
                        }
                    }

            // 3. Zwei Stabilisierungs-Ringe (Mitte & Oben, offen bei 30° für USB-C-Kabel!)
            for (zPos = [CADDY_H * 0.5, CADDY_H - 5.5]) {
                translate([0, 0, zPos])
                    linear_extrude(height = 5.5)
                        difference() {
                            tripod_2d(inset = -(CADDY_CLEAR + CADDY_WALL));
                            tripod_2d(inset = -CADDY_CLEAR);
                            rotate([0, 0, USBC_ANGLE])
                                translate([12.0, -18.0])
                                    square([50.0, 36.0]);
                        }
            }
        }

        // Großes zentrales Belüftungs- & Ausdrückloch im Boden
        translate([0, 0, -0.5])
            cylinder(h = 5.0, d = 46.0);
    }
}

pod_caddy();
