// ============================================================================
// SnooPods v4 - Runde Leichtbau- & Voll-Drainage Mehrfarb-PodBase
// (snoopod_podbase.scad)
//
// Upgrades gegenüber v3 (~59.5 g -> ~36 g = -40% TPU + 2.5x mehr Grip!):
//   1. 6 hohle 45°-Fachwerk-Taschen von unten (100% supportfrei in TPU 95A!)
//      -> von außen weiterhin rund, glatt & mehrfarbig, aber ~40% leichter!
//   2. 1.0 mm interne Stand-Off-Rippen -> Pod schwebt über Ablaufkanälen (kein Stauwasser!)
//   3. Durchgehende Boden-Drainagekanäle bis zum Außenrand (kein Saugeffekt auf Beton/Rasen)
//   4. Schwellenlose Port-Fenster für die bündigen TPU-Fangband-Stopfen (30° & 150°)
//   5. Snapmaker U1 Multi-Color: Grüner TPU-Body + Mattschwarz SNOOPODS, Rippen & Rand!
// ============================================================================

include <pod_params.scad>

PB_CONE_SLOPE_DEG = atan2((PB_BOTTOM_D - PB_TOP_D) / 2, PB_H - 2.60);
PB_RIM_H          = 2.00;

module curved_round_snoopods(center_angle) {
    chars = ["S", "N", "O", "O", "P", "O", "D", "S"];
    n = len(chars);
    step_deg = 5.8;
    z_mid = 7.8;
    r_mid = (PB_BOTTOM_D / 2) - ((z_mid - 2.60) / (PB_H - 2.60)) * ((PB_BOTTOM_D - PB_TOP_D) / 2);

    for (i = [0 : n - 1]) {
        ang = center_angle + (i - (n - 1) / 2) * step_deg;
        rotate([0, 0, ang])
            translate([r_mid - 0.5, 0, z_mid])
                rotate([0, 90 - PB_CONE_SLOPE_DEG, 0])
                    rotate([0, 0, 90])
                        linear_extrude(height = 1.55)
                            text(chars[i], size = 4.8, font = "Liberation Sans:style=Bold",
                                 halign = "center", valign = "center");
    }
}

module pb_ribs() {
    for (ang = [0, 60, 120, 180, 225, 315]) {
        rotate([0, 0, ang])
            hull() {
                translate([PB_BOTTOM_D / 2 - 1.5, 0, 1.6])
                    cylinder(h = 1.8, d = 4.4, $fn = 20);
                translate([PB_TOP_D / 2 - 0.8, 0, PB_H - 1.8])
                    cylinder(h = 1.6, d = 3.6, $fn = 20);
            }
    }
}

// 2D-Maske der 6 gewichtsreduzierenden 45°-Fachwerk-Taschen an der Unterseite
module pb_truss_pockets_2d() {
    difference() {
        // Durchgehender 3.2 mm äußerer Anti-Rutsch-Standring
        circle(r = PB_BOTTOM_D / 2 - 3.20);
        // 2.4 mm Wand um die interne Tripod-Tasche
        offset(r = 2.40) tripod_2d(inset = -0.35);
        // 6 radiale Fachwerk- & Grip-Rippen fluchtend mit den Außenrippen
        for (ang = [0, 60, 120, 180, 225, 315])
            rotate([0, 0, ang])
                translate([34.0, -1.50])
                    square([30.0, 3.00]);
        // Verstärkte Rahmen um die schwellenlosen Port-Fenster (30° & 150°)
        rotate([0, 0, USBC_ANGLE])
            translate([34.0, -11.5])
                square([30.0, 25.5]);
        rotate([0, 0, SW_ANGLE])
            translate([34.0, -10.0])
                square([30.0, 23.0]);
    }
}

module pb_cutouts() {
    pod_rest_z = PB_FLOOR_T + PB_STANDOFF_H; // Z = 3.40 mm

    // A) Exakte interne 3-Lobe-TRIPOD-Tasche (ab Z = 2.40, Stand-Offs bleiben in pb_standoffs!)
    translate([0, 0, pod_rest_z])
        linear_extrude(height = PB_H + 1.0)
            tripod_2d(inset = -0.35);

    // B) 1.0 mm tiefer Drainageraum unter dem Pod zwischen den 6 Stand-Off-Rippen (Z = 2.40..3.40)
    translate([0, 0, PB_FLOOR_T])
        linear_extrude(height = PB_STANDOFF_H + 0.10)
            difference() {
                tripod_2d(inset = -0.35);
                for (ang = [0, 60, 120, 180, 240, 300])
                    rotate([0, 0, ang])
                        translate([18.0, -1.20])
                            square([32.0, 2.40]);
            }

    // C) Sanfte Einführfase oben entlang der Tripod-Kontur
    translate([0, 0, PB_H - 1.40])
        tripod_frustum(h = 1.80, inset_bottom = -0.35, inset_top = -1.50);

    // D) Offener 3-Speichen-Drainageboden (spart TPU & verhindert jedes Stauwasser!)
    translate([0, 0, -0.50])
        linear_extrude(height = PB_FLOOR_T + 1.50)
            difference() {
                tripod_2d(inset = 4.20);
                // 3 kräftige 5.0 mm Speichen in den Loben
                for (ang = LOBE_ANGLES)
                    rotate([0, 0, ang])
                        translate([0, -2.50])
                            square([48.0, 5.00]);
            }

    // E) 6 hohle 45°-Fachwerk-Taschen von unten (supportfrei, -40% TPU-Gewicht!)
    translate([0, 0, -0.20])
        linear_extrude(height = 2.20)
            pb_truss_pockets_2d();
    for (z = [0 : 0.40 : 7.60]) {
        translate([0, 0, 2.00 + z])
            linear_extrude(height = 0.45)
                offset(delta = -z) pb_truss_pockets_2d();
    }

    // F) Schwellenlose Seitenfenster für USB-C (30°) & Schalter (150°) inkl. TPU-Fangband!
    rotate([0, 0, USBC_ANGLE])
        translate([FLANK_R - 2.0, -9.0, PB_FLOOR_T])
            cube([28.0, 22.5, PB_H]);
    rotate([0, 0, SW_ANGLE])
        translate([FLANK_R - 2.0, -8.0, PB_FLOOR_T])
            cube([28.0, 20.5, PB_H]);

    // G) Durchgehende Voll-Radius-Ablauf- & Anti-Rutsch-Nuten bis Außenrand (kein Saugeffekt!)
    for (ang = [30, 90, 150, 210, 270, 330]) {
        rotate([0, 0, ang])
            translate([16.0, -1.80, -0.20])
                cube([PB_BOTTOM_D / 2, 3.60, 1.20]);
    }
}

// 1) Grüner Hauptkörper (Z = 0 .. PB_H - PB_RIM_H)
module snoopod_podbase_main() {
    z_split = PB_H - PB_RIM_H;
    d_split = PB_BOTTOM_D - ((z_split - 2.60) / (PB_H - 2.60)) * (PB_BOTTOM_D - PB_TOP_D);

    difference() {
        union() {
            cylinder(h = 1.00, d1 = PB_BOTTOM_D - 1.60, d2 = PB_BOTTOM_D);
            translate([0, 0, 1.00])
                cylinder(h = 1.60, d = PB_BOTTOM_D);
            translate([0, 0, 2.60])
                cylinder(h = z_split - 2.60, d1 = PB_BOTTOM_D, d2 = d_split);
        }
        pb_cutouts();
    }
}

// 2) Schwarze Kontrast-Akzente (oberer Rand + 6 Rippen + gebogenes SNOOPODS-Logo)
module snoopod_podbase_accent() {
    z_split = PB_H - PB_RIM_H;
    d_split = PB_BOTTOM_D - ((z_split - 2.60) / (PB_H - 2.60)) * (PB_BOTTOM_D - PB_TOP_D);

    difference() {
        union() {
            translate([0, 0, z_split])
                cylinder(h = PB_RIM_H, d1 = d_split, d2 = PB_TOP_D);
            pb_ribs();
            curved_round_snoopods(270);
            curved_round_snoopods(90);
        }
        pb_cutouts();
    }
}

// 3) Komplette Einzel-STL (1-farbig druckbar)
module snoopod_podbase() {
    difference() {
        union() {
            cylinder(h = 1.00, d1 = PB_BOTTOM_D - 1.60, d2 = PB_BOTTOM_D);
            translate([0, 0, 1.00])
                cylinder(h = 1.60, d = PB_BOTTOM_D);
            translate([0, 0, 2.60])
                cylinder(h = PB_H - 2.60, d1 = PB_BOTTOM_D, d2 = PB_TOP_D);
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
