// ============================================================================
// BlazePods DIY - Teil 1: Gehäusebasis (pod_base.scad)
// Material-Empfehlung: PETG oder PLA+ (Schwarz/Anthrazit), 0.2 mm, 25% Infill
// Druckausrichtung: Boden nach unten, KEIN Support nötig!
// ============================================================================

include <pod_params.scad>

module pod_base() {
    inner_r = POD_OD / 2 - POD_WALL;

    difference() {
        union() {
            // 1. Äußere Gehäuseschale mit 45°-Bodenfase (supportfrei druckbar)
            difference() {
                union() {
                    cylinder(h = 2.0, d1 = POD_OD - 3.6, d2 = POD_OD);
                    translate([0, 0, 2.0])
                        cylinder(h = BASE_H - 2.0, d = POD_OD);
                }
                // Innenraum aushöhlen
                translate([0, 0, FLOOR_T])
                    cylinder(h = BASE_H + 1, r = inner_r);
            }

            // 2. Vier Schraubdome (sauber innerhalb der Außenwand beschnitten)
            intersection() {
                cylinder(h = BASE_H, d = POD_OD - 0.2);
                for (ang = [45, 135, 225, 315]) {
                    rotate([0, 0, ang])
                        translate([SCREW_RING_R, 0, FLOOR_T - 0.6])
                            cylinder(h = BASE_H - FLOOR_T + 0.6, d = BOSS_OD);
                }
            }

            // 3. Akkufach-Führungsrippen (hält 1S LiPo bis 52x35mm zentriert)
            for (sy = [-1, 1]) {
                translate([-BATT_L / 2 + 4, sy * (BATT_W / 2 + 1.0) - 0.9, FLOOR_T - 0.6])
                    cube([BATT_L - 8, 1.8, 6.0]);
            }

            // 4. TP4056 Halterippen (+X Seite)
            for (sy = [-1, 1]) {
                translate([inner_r - 23.0, sy * 9.5 - 0.8, FLOOR_T - 0.6])
                    cube([23.5, 1.6, 4.8]);
            }

            // 5. Zentrale LED- & Taster-Brücke (sauber in die Innenwand integriert)
            intersection() {
                cylinder(h = BASE_H, d = POD_OD - 1.0);
                union() {
                    // Brücke in Y-Richtung
                    translate([-11, -POD_OD / 2, LED_SHELF_Z - 2.0])
                        cube([22, POD_OD, 2.0]);

                    // Stützpfeiler der Brücke an +Y und -Y Wand (neben dem Akku)
                    for (sy = [-1, 1]) {
                        translate([-11, sy * (BATT_W / 2 + 3.0) - 2.0, FLOOR_T - 0.6])
                            cube([22, 4.0, LED_SHELF_Z - FLOOR_T + 0.5]);
                    }

                    // Kreisförmige Auflage für den WS2812B 12-LED-Ring (OD 37 mm)
                    translate([0, 0, LED_SHELF_Z - 2.0])
                        cylinder(h = 2.0, d = LED_RING_OD + 3.2);

                    // Äußerer Zentrierrand für WS2812B Ring
                    translate([0, 0, LED_SHELF_Z - 0.2])
                        difference() {
                            cylinder(h = 1.8, d = LED_RING_OD + 3.2);
                            translate([0, 0, -0.2])
                                cylinder(h = 2.4, d = LED_RING_OD);
                        }

                    // Zentraler Rahmen für 12x12mm Taktilen Taster
                    translate([0, 0, LED_SHELF_Z - 0.2])
                        difference() {
                            translate([-(BTN_SIZE / 2 + BTN_WALL), -(BTN_SIZE / 2 + BTN_WALL), 0])
                                cube([BTN_SIZE + 2 * BTN_WALL, BTN_SIZE + 2 * BTN_WALL, 3.4]);
                            translate([-BTN_SIZE / 2, -BTN_SIZE / 2, -0.2])
                                cube([BTN_SIZE, BTN_SIZE, 4.0]);
                        }
                }
            }
        }

        // --- Alle Durchbrüche & Bohrungen zentral am Ende abziehen ---
        // A) Bodenaussparung für 2 mm Anti-Rutsch-Pad (Ø 78 mm)
        translate([0, 0, -0.1])
            cylinder(h = PAD_RECESS_H + 0.1, d = PAD_RECESS_D);

        // B) USB-C Ladebuchse Ausschnitt für TP4056 (+X Seite)
        translate([inner_r - 2.0, -USBC_SLOT_W / 2, USBC_CENTER_Z - USBC_SLOT_H / 2])
            cube([POD_WALL + 5.0, USBC_SLOT_W, USBC_SLOT_H]);

        // C) Schiebeschalter Ausschnitt SS12D00G3 (-X Seite)
        translate([-POD_OD / 2 - 2.0, -SW_SLOT_W / 2, SW_CENTER_Z - SW_SLOT_H / 2])
            cube([POD_WALL + 5.0, SW_SLOT_W, SW_SLOT_H]);

        // D) Vier Sacklöcher für M3x4x5mm Einschmelzmuttern
        for (ang = [45, 135, 225, 315]) {
            rotate([0, 0, ang])
                translate([SCREW_RING_R, 0, BASE_H - INSERT_HOLE_H])
                    cylinder(h = INSERT_HOLE_H + 1.0, d = INSERT_HOLE_D);
        }

        // E) Kabeldurchführungslöcher für LED-Ring & Taster-Pins
        for (a = [0, 90, 180, 270]) {
            rotate([0, 0, a])
                translate([14.5, 0, LED_SHELF_Z - 3.0])
                    cylinder(h = 6.0, d = 4.2);
        }
        translate([0, 0, LED_SHELF_Z - 3.0])
            cylinder(h = 6.0, d = 7.0);
    }
}

pod_base();
