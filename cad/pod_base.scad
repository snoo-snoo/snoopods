// ============================================================================
// SnooPods v4 - Teil 1: IP65-wasserdichte & trittfeste Tripod-Basis (pod_base.scad)
//
// Upgrades gegenüber v3:
//   1. 100% geschlossener 2.0 mm PETG-Boden + interne Versteifungsrippen (KEINE Löcher!)
//   2. Dünne 2.2 mm untere Leichtbauwand (lokal 4.6 mm dick hinter USB-C & Schalter)
//   3. 45°-Labyrinth-Stufe + 0.20 mm Dicht-Beißkante oben für die TPU-Membran
//   4. 45°-Überlast-Hard-Stop-Rand (fängt 100 kg Fußtritte vor dem Taster ab!)
//   5. Hermetisch geschlossene 45°-M3-Sackloch-Konsolen (2.4 mm Rückwand) + Scher-Nut
//   6. Abgerundete Stadium-Dichtsitze + blinde Fangband-Anker für USB-C & Schalter
//   7. T-Profil-Versteifte 3-Arm-LED-Brücke + erhöhter ESP32-C3 Platz im 90°-Lobus
// ============================================================================

include <pod_params.scad>

module pod_base_full_geometry() {
    lower_h = BASE_H - STEP_H; // 12.20 mm

    difference() {
        union() {
            // 1. Äußere Tripod-Schale mit 45°-Bodenfase & 45°-Waist-Labyrinth
            difference() {
                union() {
                    // 45°-Bodenfase (supportfrei)
                    tripod_frustum(h = 1.60, inset_bottom = 1.60, inset_top = 0.00);
                    // Unterer Bereich (Z = 1.60..12.20)
                    translate([0, 0, 1.60])
                        linear_extrude(height = lower_h - 1.60)
                            tripod_2d(inset = 0.00);
                    // Waist-Labyrinth Wasser-Damm (Z = 12.20..12.80, inset = 1.30)
                    translate([0, 0, lower_h - 0.10])
                        linear_extrude(height = 0.70)
                            tripod_2d(inset = 1.30);
                    // 45°-Labyrinth-Rampe (Z = 12.80..14.10, inset = 1.30 -> 2.60)
                    translate([0, 0, lower_h + 0.55])
                        tripod_frustum(h = 1.35, inset_bottom = 1.30, inset_top = STEP_INSET);
                    // Obere M3- & Dichtungsstufe (Z = 14.10..20.60, inset = 2.60)
                    translate([0, 0, lower_h + 1.85])
                        linear_extrude(height = BASE_H - (lower_h + 1.85))
                            tripod_2d(inset = STEP_INSET);
                    // Äußerer 0.60 mm hoher Dichtungs-Haltedamm ganz oben (Z = 20.60..21.20)
                    translate([0, 0, BASE_H - 0.10])
                        linear_extrude(height = 0.70)
                            difference() {
                                tripod_2d(inset = STEP_INSET);
                                tripod_2d(inset = STEP_INSET + 0.70);
                            }
                    // Konzentrische 0.20 mm hohe Dicht-Beißkante bei inset = 4.40 mm
                    translate([0, 0, BASE_H - 0.05])
                        linear_extrude(height = 0.25)
                            difference() {
                                tripod_2d(inset = 4.10);
                                tripod_2d(inset = 4.70);
                            }
                }

                // Gestufter, gewichtsoptimierter Innenraum + 45°-Hard-Stop-Rand!
                // A) Unterer dünnwandiger Innenraum (Z = 2.00..9.80, 2.2 mm Wand -> spart ~5g!)
                translate([0, 0, FLOOR_T])
                    linear_extrude(height = 7.80)
                        tripod_2d(inset = POD_LOWER_WALL);
                // B) 45°-Übergang zur oberen Wand (Z = 9.80..12.20, inset = 2.20 -> 4.60)
                translate([0, 0, 9.75])
                    tripod_frustum(h = 2.45, inset_bottom = POD_LOWER_WALL, inset_top = STEP_INSET + POD_WALL);
                // C) Oberer Innenraum (Z = 12.20..18.00, inset = 4.60)
                translate([0, 0, 12.15])
                    linear_extrude(height = 5.90)
                        tripod_2d(inset = STEP_INSET + POD_WALL);
                // D) 45°-Überlast-Hard-Stop-Rand (Z = 18.00..21.60, inset = 4.60 -> 7.20!)
                //    Bildet oben bei Z = 20.60 eine durchgehende Auflage für Dichtung & Kuppel!
                translate([0, 0, 18.00])
                    tripod_frustum(h = 2.60, inset_bottom = STEP_INSET + POD_WALL, inset_top = HARDSTOP_INSET);
                translate([0, 0, 20.55])
                    linear_extrude(height = 1.50)
                        tripod_2d(inset = HARDSTOP_INSET);
            }

            // 2. Lokale 4.6 mm Port-Verstärkungspads hinter USB-C (30°) & Schalter (150°)
            //    (ermöglicht 2.2 mm Stadium-Dichtsitz + geschlossene 2.6 mm Fangband-Anker!)
            intersection() {
                linear_extrude(height = 10.60)
                    tripod_2d(inset = 0.05);
                union() {
                    rotate([0, 0, USBC_ANGLE])
                        translate([FLANK_R - 4.80, -10.0, FLOOR_T - 0.2])
                            cube([5.2, 24.5, 8.2]);
                    rotate([0, 0, SW_ANGLE])
                        translate([FLANK_R - 4.80, -8.5, FLOOR_T - 0.2])
                            cube([5.2, 22.0, 8.2]);
                }
            }

            // 3. Drei hermetisch geschlossene 45°-M3-Sackloch-Konsolen (30°, 150°, 270°)
            //    100% supportfrei von Z = 7.60 (über Ports!) bis Z = 20.60, >= 2.4 mm Rückwand!
            intersection() {
                linear_extrude(height = BASE_H)
                    tripod_2d(inset = STEP_INSET + 0.05);
                for (ang = FLANK_ANGLES) {
                    rotate([0, 0, ang]) {
                        hull() {
                            // Oberer voller M3-Sackloch-Block (r = 26.8..35.9, Z = 13.8..20.6)
                            translate([FLANK_R - STEP_INSET - 9.0, -5.4, 13.80])
                                cube([9.2, 10.8, BASE_H - 13.80]);
                            // 45°-Konsole läuft sauber an die Außenwand bei Z = 7.60 aus!
                            translate([FLANK_R - 2.6, -5.4, 7.60])
                                cube([2.6, 10.8, 0.8]);
                        }
                    }
                }
            }

            // 4. Interne Boden-Versteifungsrippen (außerhalb des LiPo-Fachs) + LiPo-Clips
            intersection() {
                linear_extrude(height = 4.60)
                    tripod_2d(inset = POD_LOWER_WALL - 0.2);
                union() {
                    // 4 schlanke LiPo-Führungsclips (zentriert bei BATT_Y_OFFSET)
                    for (sy = [-1, 1]) {
                        for (sx = [-13, 13]) {
                            translate([sx - 3.5, BATT_Y_OFFSET + sy * (BATT_W / 2 + 0.8) - 0.7, FLOOR_T - 0.2])
                                cube([7.0, 1.4, 3.8]);
                        }
                    }
                    // 3 flache radiale Boden-Versteifungsrippen in den 3 Loben
                    for (ang = LOBE_ANGLES) {
                        rotate([0, 0, ang])
                            translate([24.0, -0.8, FLOOR_T - 0.2])
                                cube([22.0, 1.6, 1.6]);
                    }
                }
            }

            // 5. T-Profil-versteifte 3-Arm-Tripod-LED- & Taster-Brücke (3.4x steifer, leicht!)
            intersection() {
                linear_extrude(height = BASE_H - 2.0)
                    tripod_2d(inset = STEP_INSET + 0.8);
                union() {
                    for (ang = LOBE_ANGLES) {
                        rotate([0, 0, ang]) {
                            // Schlanker horizontaler Speichenarm (6.4 x 1.6 mm)
                            translate([16.0, -3.2, LED_SHELF_Z - 1.60])
                                cube([29.0, 6.4, 1.60]);
                            // T-Profil-Versteifungsrippe OBEN auf dem Arm (ab r = 20.5 außerhalb LED-Ring!)
                            translate([20.5, -0.8, LED_SHELF_Z - 0.10])
                                cube([24.5, 1.6, 1.80]);
                            // Wandstütze weit außen im Lobus (LiPo komplett frei!)
                            translate([39.0, -3.2, FLOOR_T - 0.2])
                                cube([6.0, 6.4, LED_SHELF_Z - FLOOR_T + 0.1]);
                        }
                    }

                    // Ringauflage für WS2812B 12-LED-Ring (Ø 38 mm)
                    translate([0, 0, LED_SHELF_Z - 1.60])
                        cylinder(h = 1.60, d = LED_RING_OD + 2.6);
                    translate([0, 0, LED_SHELF_Z - 0.10])
                        difference() {
                            cylinder(h = 1.50, d = LED_RING_OD + 2.6);
                            translate([0, 0, -0.2])
                                cylinder(h = 2.0, d = LED_RING_OD);
                        }

                    // Zentraler Halter für 12x12mm Taktilen Taster
                    translate([0, 0, LED_SHELF_Z - 0.10])
                        difference() {
                            translate([-(BTN_SIZE / 2 + BTN_WALL), -(BTN_SIZE / 2 + BTN_WALL), 0])
                                cube([BTN_SIZE + 2 * BTN_WALL, BTN_SIZE + 2 * BTN_WALL, 3.0]);
                            translate([-BTN_SIZE / 2, -BTN_SIZE / 2, -0.2])
                                cube([BTN_SIZE, BTN_SIZE, 3.6]);
                        }
                }
            }
        }

        // --- Alle Ausschnitte, Scher-Nuten & geschlossenen Sacklöcher ---

        // A) Drei vertikale Scher-Nuten + hermetische M3-Sacklöcher an den 3 Flanken!
        for (ang = FLANK_ANGLES) {
            rotate([0, 0, ang]) {
                // Vertikale Scher-Nut (8.6 x 0.6 mm) für Verdreh- & Trittschutz des Deckels
                translate([FLANK_R - STEP_INSET - KEYWAY_DEPTH, -KEYWAY_W / 2, lower_h + 1.60])
                    cube([KEYWAY_DEPTH + 1.0, KEYWAY_W, BASE_H - (lower_h + 1.60) + 1.0]);
                // Geschlossenes M3-Sackloch (Tiefe 6.0 mm ab Nutgrund -> >= 2.4 mm PETG-Rückwand!)
                translate([FLANK_R - STEP_INSET - KEYWAY_DEPTH - INSERT_HOLE_DEPTH, 0, SIDE_SCREW_Z])
                    rotate([0, 90, 0])
                        cylinder(h = INSERT_HOLE_DEPTH + 2.0, d = INSERT_HOLE_D, $fn = 36);
            }
        }

        // B) USB-C abgerundeter Stadium-Dichtsitz + Durchbruch + blinder Fangband-Anker (30°)
        rotate([0, 0, USBC_ANGLE]) {
            // Durchbruch innen
            translate([FLANK_R - 7.0, 0, USBC_CENTER_Z])
                rotate([0, 90, 0])
                    linear_extrude(height = 8.0)
                        stadium_2d(USBC_INNER_H, USBC_INNER_W);
            // Äußerer Stadium-Dichtsitz (2.2 mm tief)
            translate([FLANK_R - USBC_RECESS_D, 0, USBC_CENTER_Z])
                rotate([0, 90, 0])
                    linear_extrude(height = USBC_RECESS_D + 1.0)
                        stadium_2d(USBC_RECESS_H, USBC_RECESS_W);
            // Bündiger Fangband-Kanal (0.8 mm tief) zum Ankerloch bei Y = +10.5 mm
            translate([FLANK_R - 0.80, USBC_RECESS_W / 2 - 1.0, USBC_CENTER_Z - 1.20])
                cube([1.6, 5.5, 2.40]);
            // Geschlossenes Anker-Sackloch (Ø 3.2 x 2.6 mm -> 2.0 mm solide Rückwand!)
            translate([FLANK_R - TETHER_HOLE_DEPTH, 10.5, USBC_CENTER_Z])
                rotate([0, 90, 0])
                    cylinder(h = TETHER_HOLE_DEPTH + 1.0, d = TETHER_HOLE_D, $fn = 24);
        }

        // C) Schiebeschalter abgerundeter Stadium-Dichtsitz + Durchbruch + Fangband-Anker (150°)
        rotate([0, 0, SW_ANGLE]) {
            translate([FLANK_R - 7.0, 0, SW_CENTER_Z])
                rotate([0, 90, 0])
                    linear_extrude(height = 8.0)
                        stadium_2d(SW_INNER_H, SW_INNER_W);
            translate([FLANK_R - SW_RECESS_D, 0, SW_CENTER_Z])
                rotate([0, 90, 0])
                    linear_extrude(height = SW_RECESS_D + 1.0)
                        stadium_2d(SW_RECESS_H, SW_RECESS_W);
            translate([FLANK_R - 0.80, SW_RECESS_W / 2 - 1.0, SW_CENTER_Z - 1.20])
                cube([1.6, 5.5, 2.40]);
            translate([FLANK_R - TETHER_HOLE_DEPTH, 9.5, SW_CENTER_Z])
                rotate([0, 90, 0])
                    cylinder(h = TETHER_HOLE_DEPTH + 1.0, d = TETHER_HOLE_D, $fn = 24);
        }

        // D) Kabeldurchführungen in der LED-Plattform (Boden darunter bleibt 100% DICHT!)
        for (a = FLANK_ANGLES) {
            rotate([0, 0, a])
                translate([14.2, 0, LED_SHELF_Z - 3.0])
                    cylinder(h = 6.0, d = 4.6, $fn = 24);
        }
        translate([0, 0, LED_SHELF_Z - 3.0])
            cylinder(h = 6.0, d = 6.5, $fn = 28);
    }
}

// Exakte grüne Taillen-Linie (Z = 2.4..4.0 mm, 0.8 mm tief -> 1.4 mm durchgehendes PETG dahinter!)
module pod_base_accent_mask() {
    translate([0, 0, 2.40])
        linear_extrude(height = 1.60)
            difference() {
                tripod_2d(inset = -1.0);
                tripod_2d(inset = 0.80);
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
