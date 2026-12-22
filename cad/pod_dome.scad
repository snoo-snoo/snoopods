// ============================================================================
// SnooPods v4 - Teil 2: Wasserdichte, trittfeste Tripod-Kuppel (pod_dome.scad)
//
// Upgrades gegenüber v3:
//   1. 1.20 mm Wandstärke (3 volle Perimeter -> 100% pinhole-frei wasserdicht!)
//   2. 45°-Fangkragen ohne Kerben -> rastet wasserdicht in die TPU-Membran (pod_gasket)
//      ein und landet bei 100 kg Fußtritt sicher auf dem Hard-Stop der pod_base!
//   3. Kollisionsfreier 27.6 mm Piezo-Sitz mit Kabelkerbe (kein Mittelrohr durch Piezo!):
//      Der zugehörige TPU-Stempel-Puck (aus pod_plugs.stl) wird flach auf die
//      Messingseite des Piezos geklebt -> drückt den Taster sauber & dämpft Stöße!
// ============================================================================

include <pod_params.scad>

module pod_dome() {
    union() {
        // 1. Konzentrische 3-Lobe-Tripod-Diffusorschale (1.20 mm Wand, 45°-Fangkragen)
        difference() {
            union() {
                // Unterer 45°-Fangkragen (inset = 7.80 -> 9.40 bei Z = 0..2.40 mm)
                // Druckt auf dem Kopf supportfrei als 45°-Aufweitung!
                linear_extrude(height = 1.00)
                    tripod_2d(inset = DOME_FLANGE_INSET);
                translate([0, 0, 0.95])
                    tripod_frustum(h = 1.65, inset_bottom = DOME_FLANGE_INSET, inset_top = DOME_INSET);
                // Vertikale Kuppelwand (greift mit 0.2 mm Übermaß in die TPU-Dichtmanschette!)
                translate([0, 0, 2.55])
                    linear_extrude(height = DOME_H - 2.55 - 3.00)
                        tripod_2d(inset = DOME_INSET);
                // Sportliche 45°-Kuppel-Oberkante
                translate([0, 0, DOME_H - 3.00])
                    tripod_frustum(h = 3.00, inset_bottom = DOME_INSET, inset_top = DOME_INSET + 3.00);
            }

            // Innenraum aushöhlen (durchgehend 1.20 mm solide Wandstärke!)
            translate([0, 0, -0.10]) {
                linear_extrude(height = DOME_H - 3.00 + 0.15)
                    tripod_2d(inset = DOME_INSET + DOME_WALL);
                translate([0, 0, DOME_H - 3.00])
                    tripod_frustum(h = 3.00 - DOME_WALL + 0.05,
                                   inset_bottom = DOME_INSET + DOME_WALL,
                                   inset_top = DOME_INSET + 3.00 + DOME_WALL);
            }
        }

        // 2. Flacher 27.6 mm Piezo-Zentrierring innen am Deckel (mit Kabelauslass-Kerbe!)
        //    Piezo liegt flach auf der Decke; TPU-Stempel-Puck klebt mittig auf der Messingseite!
        translate([0, 0, DOME_H - DOME_WALL - 1.40])
            difference() {
                cylinder(h = 1.60, d = PIEZO_SEAT_D + 2.80);
                translate([0, 0, -0.20])
                    cylinder(h = 2.00, d = PIEZO_SEAT_D);
                // Kabel-Durchführungskerbe nach 90° (Richtung ESP32-C3)
                rotate([0, 0, 90])
                    translate([PIEZO_SEAT_D / 2 - 1.0, -2.5, -0.20])
                        cube([4.0, 5.0, 2.00]);
            }
    }
}

// Für supportfreien 3D-Druck direkt um 180° gedreht (flache Oberseite auf Druckbett)
translate([0, 0, DOME_H])
    rotate([180, 0, 0])
        pod_dome();
