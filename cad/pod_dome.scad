// ============================================================================
// SnooPods v3 - Teil 2: Tripod Diffusor-Kuppel (pod_dome.scad)
// - Spiegelt die ikonische 3-Lobe-Tripod-Form des SnooPods wider!
// - 1.0 mm Wandstärke -> ultraleicht (~10 g) & extrem gleichmäßige 360°-Leuchtkraft
// - Offener Rohrstempel + 27 mm Piezo-Sitz -> supportfrei & 100% 2-Manifold
// Material: Elegoo Rapid PETG Transparent | 0.20 mm | KEIN Support!
// ============================================================================

include <pod_params.scad>

module pod_dome() {
    difference() {
        union() {
            // 1. Konzentrische 3-Lobe-Tripod-Diffusorschale mit Haltekragen
            difference() {
                union() {
                    // Gefangener Haltekragen unten
                    linear_extrude(height = DOME_FLANGE_H)
                        tripod_2d(inset = DOME_FLANGE_INSET);
                    // Untere vertikale Wand + sanft verjüngte Kuppel-Oberseite
                    linear_extrude(height = DOME_H - 3.2)
                        tripod_2d(inset = DOME_INSET);
                    translate([0, 0, DOME_H - 3.2])
                        tripod_frustum(h = 3.2, inset_bottom = DOME_INSET, inset_top = DOME_INSET + 3.2);
                }

                // Innenraum aushöhlen (1.0 mm Lichtdiffusorwand)
                translate([0, 0, -0.1]) {
                    linear_extrude(height = DOME_H - 3.2 + 0.1)
                        tripod_2d(inset = DOME_INSET + DOME_WALL);
                    translate([0, 0, DOME_H - 3.2])
                        tripod_frustum(h = 3.2 - DOME_WALL + 0.05,
                                       inset_bottom = DOME_INSET + DOME_WALL,
                                       inset_top = DOME_INSET + 3.2 + DOME_WALL);
                }

                // 3 kleine Entlastungskerben im Kragen an den Loben (klemmfreier Hub)
                for (ang = LOBE_ANGLES) {
                    rotate([0, 0, ang])
                        translate([TRIPOD_OFFSET_R + TRIPOD_LOBE_R - DOME_FLANGE_INSET - 2.0, -1.2, -0.1])
                            cube([4.0, 2.4, DOME_FLANGE_H + 0.4]);
                }
            }

            // 2. Dünner Piezo-Zentrierring innen am Deckel (für 27 mm Piezo-Scheibe)
            translate([0, 0, DOME_H - DOME_WALL - 1.2])
                difference() {
                    cylinder(h = 1.4, d = PIEZO_SEAT_D + 2.4);
                    translate([0, 0, -0.2])
                        cylinder(h = 1.8, d = PIEZO_SEAT_D);
                }

            // 3. Offener rohrförmiger Auslöse-Stempel
            translate([0, 0, 1.0])
                cylinder(h = DOME_H - DOME_WALL - 0.8, d1 = 10.2, d2 = 12.0);
        }

        // Stempel innen hohl (offen nach unten -> Volumes: 2!)
        translate([0, 0, 0.5])
            cylinder(h = DOME_H - DOME_WALL - 1.0, d1 = 6.8, d2 = 8.4);
    }
}

// Für supportfreien 3D-Druck direkt um 180° gedreht (flache Oberseite auf Druckbett)
translate([0, 0, DOME_H])
    rotate([180, 0, 0])
        pod_dome();
