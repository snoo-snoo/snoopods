// ============================================================================
// SnooPods v2 - Teil 1: Leichtbau-Gehäusebasis (pod_base.scad)
// - Kompakter Ø 88 mm Durchmesser, 2.0 mm Wandstärke, gewichtsoptimierte Speichen
// - Gestufter oberer Sitz (Ø 83.4 mm) für seitliche 120°-Tripod-M3-Verschraubung
// - 3-Arm-Tripod-Träger für WS2812B 12-LED-Ring & zentralen 12x12mm Taster
// Material: Elegoo Rapid PETG Black | 0.20 mm | 3 Wände | 15% Gyroid | KEIN Support!
// ============================================================================

include <pod_params.scad>

module pod_base() {
    lower_h = BASE_H - STEP_H;              // 10.5 mm voller Außendurchmesser (88 mm)
    inner_r = STEP_OD / 2 - POD_WALL;       // 39.7 mm durchgehender Innenradius

    difference() {
        union() {
            // 1. Äußere gestufte Gehäuseschale (unten 45°-Fase -> supportfrei!)
            difference() {
                union() {
                    // Unterer Bereich (Ø 88 mm)
                    cylinder(h = 1.6, d1 = POD_OD - 2.8, d2 = POD_OD);
                    translate([0, 0, 1.6])
                        cylinder(h = lower_h - 1.6, d = POD_OD);
                    // Obere abgesetzte Stufe (Ø 83.4 mm) für den seitlich verschraubten Deckel
                    translate([0, 0, lower_h - 0.1])
                        cylinder(h = STEP_H + 0.1, d = STEP_OD);
                }
                // Innenraum aushöhlen
                translate([0, 0, FLOOR_T])
                    cylinder(h = BASE_H + 1.0, r = inner_r);
            }

            // 2. Drei kompakte seitliche M3-Gewindeblöcke im 120°-Tripod-Raster (30°, 150°, 270°)
            // Verstärken lokal die Stufe für die horizontalen M3-Einschmelzmuttern!
            intersection() {
                cylinder(h = BASE_H, d = STEP_OD - 0.1);
                for (ang = TRIPOD_ANGLES) {
                    rotate([0, 0, ang])
                        translate([STEP_OD / 2 - 7.5, -5.0, lower_h - 1.2])
                            cube([8.0, 10.0, STEP_H + 1.2]);
                }
            }

            // 3. Minimalistische Akkufach-Führungsrippen (spart Gewicht gegenüber Vollrahmen)
            for (sy = [-1, 1]) {
                for (sx = [-14, 14]) {
                    translate([sx - 4.0, sy * (BATT_W / 2 + 0.8) - 0.7, FLOOR_T - 0.4])
                        cube([8.0, 1.4, 4.2]);
                }
            }

            // 4. Schlanke TP4056 Positionierstege (+X Seite)
            for (sy = [-1, 1]) {
                translate([inner_r - 21.0, sy * 9.3 - 0.7, FLOOR_T - 0.4])
                    cube([18.0, 1.4, 3.6]);
            }

            // 5. Zentrale 3-Arm-Tripod-LED- & Taster-Brücke (kraftschlüssig zu den 3 Schraubblöcken!)
            intersection() {
                cylinder(h = BASE_H, d = STEP_OD - 0.8);
                union() {
                    // Drei schlanke 120°-Speichenarme statt massiver Platte (sehr leicht & steif!)
                    for (ang = TRIPOD_ANGLES) {
                        rotate([0, 0, ang]) {
                            // Horizontaler Speichenarm auf LED_SHELF_Z
                            translate([16.0, -4.5, LED_SHELF_Z - 1.8])
                                cube([STEP_OD / 2 - 15.0, 9.0, 1.8]);
                            // Schlanke Stütze an der Innenwand (kollidiert nicht mit Akku!)
                            translate([inner_r - 3.6, -4.5, FLOOR_T - 0.4])
                                cube([4.2, 9.0, LED_SHELF_Z - FLOOR_T + 0.2]);
                        }
                    }

                    // Kreisförmiger Ring-Träger für WS2812B 12-LED-Ring (hohl in den Zwischenräumen)
                    translate([0, 0, LED_SHELF_Z - 1.8])
                        cylinder(h = 1.8, d = LED_RING_OD + 2.6);

                    // Zentrierlippe für WS2812B 12-LED-Ring
                    translate([0, 0, LED_SHELF_Z - 0.2])
                        difference() {
                            cylinder(h = 1.6, d = LED_RING_OD + 2.6);
                            translate([0, 0, -0.2])
                                cylinder(h = 2.2, d = LED_RING_OD);
                        }

                    // Zentraler Halter für 12x12mm Taktilen Taster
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

        // --- Alle Ausschnitte & horizontalen M3-Bohrungen ---

        // A) Drei radiale/horizontale Bohrungen für M3-Einschmelzmuttern (30°, 150°, 270°)
        for (ang = TRIPOD_ANGLES) {
            rotate([0, 0, ang])
                translate([STEP_OD / 2 - INSERT_HOLE_DEPTH, 0, SIDE_SCREW_Z])
                    rotate([0, 90, 0])
                        cylinder(h = INSERT_HOLE_DEPTH + 1.5, d = INSERT_HOLE_D, $fn = 36);
        }

        // B) USB-C Ladebuchse Ausschnitt für TP4056 (+X / 0°)
        translate([inner_r - 2.0, -USBC_SLOT_W / 2, USBC_CENTER_Z - USBC_SLOT_H / 2])
            cube([POD_WALL + 8.0, USBC_SLOT_W, USBC_SLOT_H]);

        // C) Schiebeschalter Ausschnitt SS12D00G3 (-X / 180°)
        translate([-POD_OD / 2 - 2.0, -SW_SLOT_W / 2, SW_CENTER_Z - SW_SLOT_H / 2])
            cube([POD_WALL + 8.0, SW_SLOT_W, SW_SLOT_H]);

        // D) Gewichtsreduzierende Boden-Ausschnitte (3 Sektoren außerhalb der LiPo-Auflage)
        for (ang = [90, 210, 330]) {
            rotate([0, 0, ang])
                translate([25.0, 0, -0.5])
                    cylinder(h = FLOOR_T + 1.5, d = 14.0, $fn = 32);
        }

        // E) Kabeldurchführungen & Gewichtsersparnis in der LED-Plattform
        for (a = [0, 120, 240]) {
            rotate([0, 0, a])
                translate([14.2, 0, LED_SHELF_Z - 3.0])
                    cylinder(h = 6.0, d = 4.6, $fn = 24);
        }
        translate([0, 0, LED_SHELF_Z - 3.0])
            cylinder(h = 6.0, d = 7.4, $fn = 28);
    }
}

pod_base();
