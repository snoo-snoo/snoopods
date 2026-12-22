// ============================================================================
// SnooPods v2 - Kompakter Leichtbau-Stapel-Caddy für 8 Pods (pod_caddy.scad)
// Angepasst auf den neuen Ø 88.2 mm SnooPod v2 -> ~25% weniger Material!
// ============================================================================

include <pod_params.scad>

CADDY_POD_COUNT = 8;
POD_STACK_H     = 28.2;  // Gesamthöhe 1 SnooPod v2 (~27.3 mm) + 0.9 mm Spiel
CADDY_INNER_D   = COLLAR_OD + 2.2;  // 90.4 mm
CADDY_WALL      = 3.2;              // Schlanke, stabile 3.2 mm Rippen
CADDY_H         = CADDY_POD_COUNT * POD_STACK_H + 5.0;

module pod_caddy() {
    outer_d = CADDY_INNER_D + 2 * CADDY_WALL;
    outer_r = outer_d / 2;
    inner_r = CADDY_INNER_D / 2;

    difference() {
        union() {
            // 1. Leichtbau-Bodenplatte (3.6 mm)
            cylinder(h = 3.6, d = outer_d + 4.0);

            // 2. Drei schlanke 120°-Führungssäulen (60°, 180°, 300° -> vorn offen für USB-C!)
            for (a = [60, 180, 300]) {
                rotate([0, 0, a])
                    translate([0, 0, 2.8])
                        linear_extrude(height = CADDY_H - 2.8)
                            polygon([
                                [inner_r * cos(-15), inner_r * sin(-15)],
                                [outer_r * cos(-15), outer_r * sin(-15)],
                                [outer_r * cos(-5),  outer_r * sin(-5)],
                                [outer_r * cos(5),   outer_r * sin(5)],
                                [outer_r * cos(15),  outer_r * sin(15)],
                                [inner_r * cos(15),  inner_r * sin(15)],
                                [inner_r * cos(5),   inner_r * sin(5)],
                                [inner_r * cos(-5),  inner_r * sin(-5)]
                            ]);
            }

            // 3. Zwei schlanke C-Stabilisierungsringe (Mitte & Oben)
            for (zPos = [CADDY_H * 0.5, CADDY_H - 5.5]) {
                translate([0, 0, zPos])
                    difference() {
                        cylinder(h = 5.5, d = outer_d);
                        translate([0, 0, -0.5])
                            cylinder(h = 6.5, d = CADDY_INNER_D);
                        translate([outer_r * 0.48, -outer_r, -0.5])
                            cube([outer_r, outer_d, 6.5]);
                    }
            }
        }

        // Großes zentrales Gewichtsspar- & Herausdrückloch (Ø 48 mm)
        translate([0, 0, -0.5])
            cylinder(h = 5.0, d = 48.0);
    }
}

pod_caddy();
