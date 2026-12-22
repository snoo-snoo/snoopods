// ============================================================================
// SnooPods v4 - Teil 5 (NEU): Unverlierbare IP65 TPU-Dichtstopfen + Piezo-Puck
// (pod_plugs.scad)
//
// Ein einziger supportfreier TPU-95A-Drucksatz pro Pod (~2.5 g gesamt):
//   1. USB-C Dichtstopfen (30°) mit Doppel-Dichtrippe & unverlierbarem Fangband-Anker
//   2. Schiebeschalter Dichtstopfen (150°) mit interner Hebel-Freikammer & Fangband
//   3. Drop-In TPU-Stempel-Puck (Ø 11 mm, H = 7.6 mm) – wird mittig auf die
//      Messingseite der 27 mm Piezo-Scheibe geklebt (drückt den Taster sauber
//      ohne das Piezo-Element zu blockieren & dämpft harte Stöße!)
//
// Material: Elegoo TPU 95A Green (oder Black) | 0.16 mm | 100% Infill | KEIN Support!
// ============================================================================

include <pod_params.scad>

// Hilfsmodul: Unverlierbares Fangband + Widerhaken-Ankerpin
module captive_tether(x_start, strap_len) {
    // Flaches Fangband (Z = 0..0.80, 1.8 mm breit)
    translate([x_start, -0.90, 0])
        cube([strap_len, 1.80, 0.80]);
    // Anker-Kopf + vertikaler Widerhaken-Pin für das Ø 3.2 mm Sackloch in pod_base
    translate([x_start + strap_len, 0, 0]) {
        cylinder(h = 0.80, d = 3.80, $fn = 24);
        translate([0, 0, 0.75])
            cylinder(h = 2.65, d = 2.55, $fn = 24);
        // Zwei sanfte 45°-Widerhaken (Ø 3.45 mm -> rastet fest im Ø 3.2 mm Loch!)
        for (zb = [1.50, 2.50]) {
            translate([0, 0, zb]) {
                cylinder(h = 0.45, d1 = 2.55, d2 = 3.45, $fn = 24);
                translate([0, 0, 0.45])
                    cylinder(h = 0.35, d1 = 3.45, d2 = 2.55, $fn = 24);
            }
        }
    }
}

// 1. USB-C IP65 Dichtstopfen (mit hohler Daumen-Entlastung & Doppel-Dichtrippe)
module usbc_plug() {
    union() {
        difference() {
            union() {
                // Bündige Kappe (Z = 0..0.80)
                linear_extrude(height = 0.80)
                    stadium_2d(USBC_RECESS_W - 0.15, USBC_RECESS_H - 0.15);
                // Dichtkörper (Z = 0.75..2.20)
                translate([0, 0, 0.75])
                    linear_extrude(height = 1.45)
                        stadium_2d(USBC_RECESS_W - 0.40, USBC_RECESS_H - 0.40);
                // Zwei umlaufende 45°-Dichtrippen (+0.17 mm Übermaß/Seite -> IP65!)
                for (zr = [1.05, 1.70]) {
                    translate([0, 0, zr])
                        linear_extrude(height = 0.35)
                            stadium_2d(USBC_RECESS_W + 0.32, USBC_RECESS_H + 0.32);
                }
                // Innere Führungszunge (Z = 2.15..3.20)
                translate([0, 0, 2.15])
                    linear_extrude(height = 1.05)
                        stadium_2d(USBC_INNER_W - 0.25, USBC_INNER_H - 0.25);
            }
            // Hohle Entlastungskammer (damit der Stopfen leicht mit dem Daumen einrastet!)
            translate([0, 0, 1.20])
                linear_extrude(height = 2.40)
                    stadium_2d(7.20, 2.20);
        }
        captive_tether(USBC_RECESS_W / 2 - 0.6, 5.2);
    }
}

// 2. Schiebeschalter IP65 Dichtstopfen (mit interner Hebel-Freikammer -> kein Versehen-Schalten!)
module switch_plug() {
    union() {
        difference() {
            union() {
                linear_extrude(height = 0.80)
                    stadium_2d(SW_RECESS_W - 0.15, SW_RECESS_H - 0.15);
                translate([0, 0, 0.75])
                    linear_extrude(height = 1.45)
                        stadium_2d(SW_RECESS_W - 0.40, SW_RECESS_H - 0.40);
                for (zr = [1.05, 1.70]) {
                    translate([0, 0, zr])
                        linear_extrude(height = 0.35)
                            stadium_2d(SW_RECESS_W + 0.32, SW_RECESS_H + 0.32);
                }
            }
            // Interne Hebel-Freikammer (7.4 x 3.2 mm -> umschließt SS12D00G3 berührungsfrei!)
            translate([0, 0, 0.85])
                linear_extrude(height = 1.80)
                    stadium_2d(7.40, 3.20);
        }
        captive_tether(SW_RECESS_W / 2 - 0.6, 5.2);
    }
}

// 3. Drop-In TPU-Stempel-Puck (wird auf die Messingseite der 27 mm Piezo-Scheibe geklebt!)
//    Gesamt-Stack: LED_SHELF_Z (12.2) + Taster (7.3) = 19.5 mm; Dome-Decke innen = 29.6 mm;
//    Piezo + Klebeband = 0.7 mm -> Piezo-Unterseite bei 28.9 mm -> Puck-Höhe = 8.9 mm (0.5 mm Spiel)!
module piezo_plunger_puck() {
    difference() {
        union() {
            // Breite Klebefläche (Ø 16 mm x 1.2 mm) für bombensicheren Halt auf Piezo-Messing
            cylinder(h = 1.20, d = 16.0, $fn = 36);
            // Elastischer Stempel-Zylinder (Ø 10.4 mm -> drückt mittig auf 12x12mm Taster)
            translate([0, 0, 1.15])
                cylinder(h = 7.75, d1 = 11.4, d2 = 9.8, $fn = 36);
        }
        // Kleine zentrale Dämpfungsbohrung für weiches, schnelles Auslösegefühl
        translate([0, 0, 2.20])
            cylinder(h = 7.20, d = 5.2, $fn = 24);
    }
}

// Druckbett-Layout: alle 3 TPU-Kleinteile für 1 Pod sauber nebeneinander!
translate([-14,  8, 0]) usbc_plug();
translate([-14, -8, 0]) switch_plug();
translate([ 14,  0, 0]) piezo_plunger_puck();
