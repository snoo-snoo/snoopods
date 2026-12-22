// ============================================================================
// SnooPods v2 - Teil 2: Ultraleichte Diffusor-Kuppel (pod_dome.scad)
// - 1.0 mm Wandstärke für maximale LED-Leuchtkraft & ~11 g Leichtgewicht
// - Offener rohrförmiger Auslöse-Stempel (supportfrei & 100% 2-Manifold)
// Material: Elegoo Rapid PETG Transparent | 0.20 mm | 2-3 Wände | KEIN Support!
// ============================================================================

include <pod_params.scad>

module pod_dome() {
    difference() {
        union() {
            // 1. Dünnwandige Diffusor-Kuppel mit gefangenem Haltekragen
            difference() {
                union() {
                    cylinder(h = DOME_FLANGE_H, d = DOME_FLANGE_OD);
                    cylinder(h = DOME_H - 3.0, d = DOME_OD);
                    translate([0, 0, DOME_H - 3.0])
                        cylinder(h = 3.0, d1 = DOME_OD, d2 = DOME_OD - 6.0);
                }

                translate([0, 0, -0.1])
                    cylinder(h = DOME_H - DOME_WALL + 0.1,
                             d1 = DOME_OD - 2 * DOME_WALL,
                             d2 = DOME_OD - 6.0 - 2 * DOME_WALL);

                // 3 Entlastungskerben im Haltekragen (120°-Symmetrie)
                for (ang = [90, 210, 330]) {
                    rotate([0, 0, ang])
                        translate([DOME_FLANGE_OD / 2 - 2.0, -1.2, -0.1])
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

            // 3. Rohrförmiger Auslöse-Stempel (leicht, stabil, offen nach unten -> Volumes: 2!)
            translate([0, 0, 1.0])
                cylinder(h = DOME_H - DOME_WALL - 0.8, d1 = 10.2, d2 = 12.0);
        }

        // Stempel innen hohl bohren (offen nach unten bei Z = 1.0, endet 0.2 mm unter Deckel-Innenwand)
        translate([0, 0, 0.5])
            cylinder(h = DOME_H - DOME_WALL - 1.0, d1 = 6.8, d2 = 8.4);
    }
}

// Für supportfreien 3D-Druck direkt um 180° gedreht (flache Oberseite auf Druckbett)
translate([0, 0, DOME_H])
    rotate([180, 0, 0])
        pod_dome();
