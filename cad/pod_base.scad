// ============================================================================
// SnooPods v3 - Teil 1: Tripod Leichtbau-Gehäusebasis (pod_base.scad)
// - Ergonomische 3-Lobe-Tripod-Form mit 3 seitlichen M3-Inserts auf den Flanken
// - Saubere Mehrfarb-Trennung für Snapmaker U1 (kein Z-Fighting!):
//     * pod_base_main()   -> Mattschwarz PETG (Hauptkörper)
//     * pod_base_accent() -> SnooPods-Grün (leuchtende Sport-Linie rund um die Taille)
// ============================================================================

include <pod_params.scad>

module pod_base_full_geometry() {
    lower_h = BASE_H - STEP_H; // 10.5 mm

    difference() {
        union() {
            // 1. Äußere gestufte Tripod-Schale (unten 45°-Fase -> supportfrei!)
            difference() {
                union() {
                    tripod_frustum(h = 1.6, inset_bottom = 1.4, inset_top = 0.0);
                    translate([0, 0, 1.6])
                        linear_extrude(height = lower_h - 1.6)
                            tripod_2d(inset = 0.0);
                    translate([0, 0, lower_h - 0.1])
                        linear_extrude(height = STEP_H + 0.1)
                            tripod_2d(inset = STEP_INSET);
                }
                translate([0, 0, FLOOR_T])
                    linear_extrude(height = BASE_H + 1.0)
                        tripod_2d(inset = STEP_INSET + POD_WALL);
            }

            // 2. Drei kompakte M3-Gewindeblöcke an den 3 geraden Flanken (30°, 150°, 270°)
            intersection() {
                linear_extrude(height = BASE_H)
                    tripod_2d(inset = STEP_INSET + 0.05);
                for (ang = FLANK_ANGLES) {
                    rotate([0, 0, ang])
                        translate([FLANK_R - STEP_INSET - 7.4, -5.2, lower_h - 1.2])
                            cube([8.0, 10.4, STEP_H + 1.2]);
                }
            }

            // 3. Minimalistische LiPo-Haltelaschen im Zentrum
            for (sy = [-1, 1]) {
                for (sx = [-13, 13]) {
                    translate([sx - 3.5, sy * (BATT_W / 2 + 0.8) - 0.7, FLOOR_T - 0.4])
                        cube([7.0, 1.4, 4.0]);
                }
            }

            // 4. Zentrale 3-Arm-Tripod-LED- & Taster-Brücke (in die 3 Loben 90°/210°/330°)
            intersection() {
                linear_extrude(height = BASE_H)
                    tripod_2d(inset = STEP_INSET + 0.6);
                union() {
                    for (ang = LOBE_ANGLES) {
                        rotate([0, 0, ang]) {
                            translate([16.0, -4.2, LED_SHELF_Z - 1.8])
                                cube([28.0, 8.4, 1.8]);
                            translate([37.5, -4.2, FLOOR_T - 0.4])
                                cube([5.0, 8.4, LED_SHELF_Z - FLOOR_T + 0.2]);
                        }
                    }

                    // Ringauflage für WS2812B 12-LED-Ring (Ø 37 mm)
                    translate([0, 0, LED_SHELF_Z - 1.8])
                        cylinder(h = 1.8, d = LED_RING_OD + 2.6);
                    translate([0, 0, LED_SHELF_Z - 0.2])
                        difference() {
                            cylinder(h = 1.6, d = LED_RING_OD + 2.6);
                            translate([0, 0, -0.2])
                                cylinder(h = 2.2, d = LED_RING_OD);
                        }

                    // Halter für 12x12mm Taktilen Taster
                    translate([0, 0, LED_SHELF_Z - 0.2])
                        difference() {
                            translate([-(BTN_SIZE / 2 + BTN_WALL), -(BTN_SIZE / 2 + BTN_WALL), 0])
                                cube([BTN_SIZE + 2 * BTN_WALL, BTN_SIZE + 2 * BTN_WALL, 3.0]);
                            translate([-BTN_SIZE / 2, -BTN_SIZE / 2, -0.2])
                                cube([BTN_SIZE, BTN_SIZE, 3.6]);
                        }
                }
            }
        }

        // A) Drei horizontale M3-Einschmelzmutter-Bohrungen an den 3 geraden Flanken
        for (ang = FLANK_ANGLES) {
            rotate([0, 0, ang])
                translate([FLANK_R - STEP_INSET - INSERT_HOLE_DEPTH, 0, SIDE_SCREW_Z])
                    rotate([0, 90, 0])
                        cylinder(h = INSERT_HOLE_DEPTH + 1.5, d = INSERT_HOLE_D, $fn = 36);
        }

        // B) USB-C Ladebuchse (unten an Flanke 30°)
        rotate([0, 0, USBC_ANGLE])
            translate([FLANK_R - 8.0, -USBC_SLOT_W / 2, USBC_CENTER_Z - USBC_SLOT_H / 2])
                cube([12.0, USBC_SLOT_W, USBC_SLOT_H]);

        // C) Ein/Aus-Schiebeschalter (unten an Flanke 150°)
        rotate([0, 0, SW_ANGLE])
            translate([FLANK_R - 8.0, -SW_SLOT_W / 2, SW_CENTER_Z - SW_SLOT_H / 2])
                cube([12.0, SW_SLOT_W, SW_SLOT_H]);

        // D) Gewichtsreduzierende Ausschnitte im Boden
        for (ang = LOBE_ANGLES) {
            rotate([0, 0, ang])
                translate([28.0, 0, -0.5])
                    cylinder(h = FLOOR_T + 1.5, d = 14.0, $fn = 32);
        }

        // E) Kabeldurchführungen in der LED-Plattform
        for (a = FLANK_ANGLES) {
            rotate([0, 0, a])
                translate([14.2, 0, LED_SHELF_Z - 3.0])
                    cylinder(h = 6.0, d = 4.6, $fn = 24);
        }
        translate([0, 0, LED_SHELF_Z - 3.0])
            cylinder(h = 6.0, d = 7.4, $fn = 28);
    }
}

// Exakte grüne Taillen-Linie (Z = 2.6..4.4 mm, außen 1.0 mm tief eingelassen)
module pod_base_accent_mask() {
    translate([0, 0, 2.6])
        linear_extrude(height = 1.8)
            difference() {
                tripod_2d(inset = -1.0);
                tripod_2d(inset = 1.0);
            }
}

module pod_base_main() {
    render() difference() {
        pod_base_full_geometry();
        pod_base_accent_mask();
    }
}

module pod_base_accent() {
    render() intersection() {
        pod_base_full_geometry();
        pod_base_accent_mask();
    }
}

module pod_base() {
    pod_base_full_geometry();
}

PART = "full";
if (PART == "main") pod_base_main();
else if (PART == "accent") pod_base_accent();
else pod_base();
