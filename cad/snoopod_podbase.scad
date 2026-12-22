// ============================================================================
// SnooPods v3 - Runde Mehrfarb-PodBase mit interner Tripod-Aufnahme!
// (snoopod_podbase.scad)
//
// Mehrfarb-Design (Snapmaker U1 – blitzschnell & 100% wasserdicht):
//   - snoopod_podbase_main()   -> Leuchtendes Elegoo TPU 95A Green (runder Hauptkörper)
//   - snoopod_podbase_accent() -> Mattschwarz/Anthrazit: oberer Kontrast-Rand,
//                                 6 sportliche Flanken-Rippen & gebogener SNOOPODS-Schriftzug!
// ============================================================================

include <pod_params.scad>

PB_CONE_SLOPE_DEG = atan2((PB_BOTTOM_D - PB_TOP_D) / 2, PB_H - 3.0);
PB_RIM_H          = 2.0; // Höhe des schwarzen oberen Akzentrands

module curved_round_snoopods(center_angle) {
    chars = ["S", "N", "O", "O", "P", "O", "D", "S"];
    n = len(chars);
    step_deg = 5.8;
    z_mid = 8.0;
    r_mid = (PB_BOTTOM_D / 2) - ((z_mid - 3.0) / (PB_H - 3.0)) * ((PB_BOTTOM_D - PB_TOP_D) / 2);

    for (i = [0 : n - 1]) {
        ang = center_angle + (i - (n - 1) / 2) * step_deg;
        rotate([0, 0, ang])
            translate([r_mid - 0.5, 0, z_mid])
                rotate([0, 90 - PB_CONE_SLOPE_DEG, 0])
                    rotate([0, 0, 90])
                        linear_extrude(height = 1.6)
                            text(chars[i], size = 5.0, font = "Liberation Sans:style=Bold",
                                 halign = "center", valign = "center");
    }
}

module pb_ribs() {
    for (ang = [0, 60, 120, 180, 225, 315]) {
        rotate([0, 0, ang])
            hull() {
                translate([PB_BOTTOM_D / 2 - 1.6, 0, 1.8])
                    cylinder(h = 2.0, d = 4.6, $fn = 20);
                translate([PB_TOP_D / 2 - 0.8, 0, PB_H - 1.8])
                    cylinder(h = 1.6, d = 3.8, $fn = 20);
            }
    }
}

module pb_cutouts() {
    // A) Exakte interne 3-Lobe-TRIPOD-Tasche (+0.35 mm Spiel)
    translate([0, 0, PB_FLOOR_T])
        linear_extrude(height = PB_H + 1.0)
            tripod_2d(inset = -0.35);

    // B) Einführfase oben entlang der Tripod-Kontur
    translate([0, 0, PB_H - 1.5])
        tripod_frustum(h = 1.8, inset_bottom = -0.35, inset_top = -1.5);

    // C) Ultraleichter offener 3-Speichen-Boden
    translate([0, 0, -0.5])
        cylinder(h = PB_FLOOR_T + 1.5, d = 36.0);
    for (ang = LOBE_ANGLES) {
        rotate([0, 0, ang])
            translate([28.5, 0, -0.5])
                cylinder(h = PB_FLOOR_T + 1.5, d = 22.0, $fn = 32);
    }

    // D) Seitliche Zugänge exakt auf USB-C (30°) & Schiebeschalter (150°)
    rotate([0, 0, USBC_ANGLE])
        translate([FLANK_R - 2.0, -9.0, PB_FLOOR_T + 1.2])
            cube([28.0, 18.0, 12.0]);
    rotate([0, 0, SW_ANGLE])
        translate([FLANK_R - 2.0, -7.5, PB_FLOOR_T + 1.6])
            cube([28.0, 15.0, 12.0]);

    // E) Anti-Rutsch-Profil auf der runden Unterseite
    for (k = [0 : 5]) {
        rotate([0, 0, k * 60])
            translate([22.0, -1.5, -0.2])
                cube([PB_BOTTOM_D / 2 - 26.0, 3.0, 1.0]);
    }
    translate([0, 0, -0.2])
        difference() {
            cylinder(h = 1.0, d = 104.0);
            translate([0, 0, -0.2])
                cylinder(h = 1.4, d = 98.0);
        }
}

// 1) Grüner Hauptkörper (Z = 0 .. PB_H - PB_RIM_H) – glatte runde TPU-Basis
module snoopod_podbase_main() {
    z_split = PB_H - PB_RIM_H;
    d_split = PB_BOTTOM_D - ((z_split - 3.0) / (PB_H - 3.0)) * (PB_BOTTOM_D - PB_TOP_D);

    difference() {
        union() {
            cylinder(h = 1.2, d1 = PB_BOTTOM_D - 1.6, d2 = PB_BOTTOM_D);
            translate([0, 0, 1.2])
                cylinder(h = 1.8, d = PB_BOTTOM_D);
            translate([0, 0, 3.0])
                cylinder(h = z_split - 3.0, d1 = PB_BOTTOM_D, d2 = d_split);
        }
        pb_cutouts();
    }
}

// 2) Schwarze Kontrast-Akzente (oberer Rand + 6 Sport-Rippen + gebogenes SNOOPODS-Logo)
module snoopod_podbase_accent() {
    z_split = PB_H - PB_RIM_H;
    d_split = PB_BOTTOM_D - ((z_split - 3.0) / (PB_H - 3.0)) * (PB_BOTTOM_D - PB_TOP_D);

    difference() {
        union() {
            // Oberer schwarzer Kontrast-Ring (nahtlos ab z_split bis PB_H)
            translate([0, 0, z_split])
                cylinder(h = PB_RIM_H, d1 = d_split, d2 = PB_TOP_D);
            // 6 schwarze Schutz-Rippen
            pb_ribs();
            // Schwarzes gebogenes SNOOPODS-Logo vorn & hinten
            curved_round_snoopods(270);
            curved_round_snoopods(90);
        }
        pb_cutouts();
    }
}

// 3) Komplette Einzel-STL (einfarbig druckbar)
module snoopod_podbase() {
    difference() {
        union() {
            cylinder(h = 1.2, d1 = PB_BOTTOM_D - 1.6, d2 = PB_BOTTOM_D);
            translate([0, 0, 1.2])
                cylinder(h = 1.8, d = PB_BOTTOM_D);
            translate([0, 0, 3.0])
                cylinder(h = PB_H - 3.0, d1 = PB_BOTTOM_D, d2 = PB_TOP_D);
            pb_ribs();
            curved_round_snoopods(270);
            curved_round_snoopods(90);
        }
        pb_cutouts();
    }
}

PART = "full";
if (PART == "main") snoopod_podbase_main();
else if (PART == "accent") snoopod_podbase_accent();
else snoopod_podbase();
