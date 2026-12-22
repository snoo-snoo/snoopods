// ============================================================================
// BlazePods DIY - Teil 4 (Bonus): Stapel- & Lade-Caddy für 8 Pods (pod_caddy.scad)
// Material-Empfehlung: PETG oder PLA+, 0.24-0.28 mm Schichthöhe, 15-20% Infill
// Funktion: Hält alle 8 Pods gestapelt; komplett offene Vorderseite (+X) erlaubt
//           bequemes Einlegen und gleichzeitiges USB-C Laden aller 8 Pods!
// ============================================================================

include <pod_params.scad>

CADDY_POD_COUNT = 8;
POD_STACK_H     = 29.8;
CADDY_INNER_D   = COLLAR_OD + 2.4;
CADDY_WALL      = 4.2;
CADDY_H         = CADDY_POD_COUNT * POD_STACK_H + 6.0;

module pod_caddy() {
    outer_d = CADDY_INNER_D + 2 * CADDY_WALL;
    outer_r = outer_d / 2;
    inner_r = CADDY_INNER_D / 2;

    difference() {
        union() {
            // 1. Stabile Bodenplatte
            cylinder(h = 4.5, d = outer_d + 6.0);

            // 2. Drei vertikale Führungssäulen bei 60°, 180°, 300° (vorn bei 0° komplett offen!)
            // Beginnen bei Z = 3.5 mm (1 mm Überlappung mit Bodenplatte -> sauber 2-Manifold!)
            for (a = [60, 180, 300]) {
                rotate([0, 0, a])
                    translate([0, 0, 3.5])
                        linear_extrude(height = CADDY_H - 3.5)
                            polygon([
                                [inner_r * cos(-18), inner_r * sin(-18)],
                                [outer_r * cos(-18), outer_r * sin(-18)],
                                [outer_r * cos(-6),  outer_r * sin(-6)],
                                [outer_r * cos(6),   outer_r * sin(6)],
                                [outer_r * cos(18),  outer_r * sin(18)],
                                [inner_r * cos(18),  inner_r * sin(18)],
                                [inner_r * cos(6),   inner_r * sin(6)],
                                [inner_r * cos(-6),  inner_r * sin(-6)]
                            ]);
            }

            // 3. Stabilisierungs-C-Ring in halber Höhe & oben (verbindet 60° -> 180° -> 300°)
            for (zPos = [CADDY_H * 0.5, CADDY_H - 7.0]) {
                translate([0, 0, zPos])
                    difference() {
                        cylinder(h = 7.0, d = outer_d);
                        translate([0, 0, -0.5])
                            cylinder(h = 8.0, d = CADDY_INNER_D);
                        // Saubere Öffnung vorn (+X, exakt zwischen 300° und 60°)
                        translate([outer_r * 0.48, -outer_r, -0.5])
                            cube([outer_r, outer_d, 8.0]);
                    }
            }
        }

        // Mittiges Belüftungs- & Herausdrück-Loch im Boden (Ø 38 mm)
        translate([0, 0, -0.5])
            cylinder(h = 6.0, d = 38.0);
    }
}

pod_caddy();
