// ============================================================================
// SnooPods v4 - Teil 3: Mehrfarbiger IP65 Tripod-Deckelring (pod_collar.scad)
//
// Upgrades gegenüber v3:
//   1. 100% supportfreie 45°/50°-Innengeometrie (KEIN 90°-Innenüberhang mehr!)
//   2. 45°-Waist-Labyrinth unten + konische 50°-Kompressionsfläche für TPU-Dichtlippe
//   3. 3 vertikale Scher-Nut-Federn (8.2 x 0.5 mm) bei 30°/150°/270° ->
//      Schraubwandstärke steigt von 0.85 mm auf 1.85 mm (2.2x stärker, M3x8 mm!)
//   4. Snapmaker U1 Multi-Color: Mattschwarz PETG-Kern (steif für IP65-Anpressdruck!)
//      + SnooPods-Grün (TPU 95A oder PETG) Halo-Rahmen & 3 Loben-Akzente!
// ============================================================================

include <pod_params.scad>

module pod_collar_full_upright() {
    difference() {
        union() {
            // 1. Schlanke Tripod-Außenkontur (bündig mit pod_base!)
            linear_extrude(height = COLLAR_TOTAL_H - 2.40)
                tripod_2d(inset = 0.00);
            // 2. Sportlich gefaste, komplett glatte & schraubenfreie Oberkante
            translate([0, 0, COLLAR_TOTAL_H - 2.40])
                tripod_frustum(h = 2.40, inset_bottom = 0.00, inset_top = 2.40);
        }

        // --- 100% supportfreie Innengeometrie (gedruckt auf dem Kopf!) ---
        // A) Untere Labyrinth-Lippe (Z_c = 0..0.60, inset = 1.05 -> 0.25 mm Spalt zum Base-Damm 1.30)
        translate([0, 0, -0.20])
            linear_extrude(height = 0.80)
                tripod_2d(inset = 1.05);

        // B) 45°-Labyrinth-Schräge (Z_c = 0.60..1.90, inset = 1.05 -> 2.35)
        translate([0, 0, 0.55])
            tripod_frustum(h = 1.35, inset_bottom = 1.05, inset_top = STEP_INSET - COLLAR_CLEAR);

        // C) Vertikaler Überwurf-Sitz über der Basis-Stufe (Z_c = 1.90..8.80, inset = 2.35)
        translate([0, 0, 1.85])
            linear_extrude(height = 7.00)
                tripod_2d(inset = STEP_INSET - COLLAR_CLEAR);

        // D) 50°-Kompressions-Decke (Z_c = 8.80..13.20, inset = 2.35 -> COLLAR_APERTURE 7.60)
        //    Drückt die 45°-TPU-Dichtlippe von pod_gasket sauber mit ~22 N an!
        translate([0, 0, 8.80])
            tripod_frustum(h = 4.40, inset_bottom = STEP_INSET - COLLAR_CLEAR, inset_top = COLLAR_APERTURE);

        // E) Obere Kuppel-Öffnung + edle innere Licht-Halo-Fase
        translate([0, 0, 13.15])
            linear_extrude(height = 2.00)
                tripod_2d(inset = COLLAR_APERTURE);
        translate([0, 0, COLLAR_TOTAL_H - 1.40])
            tripod_frustum(h = 1.60, inset_bottom = COLLAR_APERTURE, inset_top = COLLAR_APERTURE - 1.40);
    }

    // 3. Drei vertikale Scher-Nut-Federn (8.2 x 0.50 mm) innen an den 3 Flanken!
    //    Verstärken die M3-Schraubwand auf 1.85 mm & greifen spielfrei in pod_base!
    //    (Die M3-Bohrungen werden in der äußeren difference() sauber durchgebohrt.)
}

module pod_collar_with_keyways_upright() {
    difference() {
        union() {
            pod_collar_full_upright();
            for (ang = FLANK_ANGLES) {
                rotate([0, 0, ang])
                    translate([FLANK_R - (STEP_INSET - COLLAR_CLEAR) - 0.50, -4.10, 1.90])
                        cube([0.70, 8.20, 6.90]);
            }
        }

        // Drei bündige SEITLICHE M3x8mm Schraublöcher (Z_c = SIDE_SCREW_Z - lower_h = 4.20 mm!)
        screw_z_local = SIDE_SCREW_Z - (BASE_H - STEP_H); // 16.40 - 12.20 = 4.20 mm
        for (ang = FLANK_ANGLES) {
            rotate([0, 0, ang]) {
                translate([FLANK_R - STEP_INSET - 2.0, 0, screw_z_local])
                    rotate([0, 90, 0])
                        cylinder(h = 6.5, d = M3_CLEAR_D, $fn = 32);
                translate([FLANK_R - M3_HEAD_DEPTH, 0, screw_z_local])
                    rotate([0, 90, 0])
                        cylinder(h = 3.5, d = M3_HEAD_D, $fn = 36);
            }
        }
    }
}

// Mehrfarb-Akzentzone (SnooPods-Grün: innerer Licht-Halo + 3 Loben-Chevrons)
module pod_collar_accent_mask() {
    union() {
        // 1) Innerer grüner Halo-Rahmen (Z_c = top - 2.2 .. top)
        translate([0, 0, COLLAR_TOTAL_H - 2.20])
            linear_extrude(height = 2.80)
                difference() {
                    tripod_2d(inset = COLLAR_APERTURE - 3.00);
                    tripod_2d(inset = COLLAR_APERTURE + 2.00);
                }

        // 2) Drei grüne Sport-Akzente an den 3 Tripod-Ecken (90°, 210°, 330°)
        for (ang = LOBE_ANGLES) {
            rotate([0, 0, ang])
                translate([TRIPOD_OFFSET_R + TRIPOD_LOBE_R - 4.5, 0, COLLAR_TOTAL_H - 5.20])
                    cylinder(h = 5.80, d = 15.0, $fn = 32);
        }
    }
}

module pod_collar_main_upright() {
    render() difference() {
        pod_collar_with_keyways_upright();
        pod_collar_accent_mask();
    }
}

module pod_collar_accent_upright() {
    render() intersection() {
        pod_collar_with_keyways_upright();
        pod_collar_accent_mask();
    }
}

module pod_collar() { pod_collar_with_keyways_upright(); }

// Für supportfreien 3D-Druck um 180° gedreht (glatte Oberseite auf Druckbett!)
PART = "full";
translate([0, 0, COLLAR_TOTAL_H])
    rotate([180, 0, 0]) {
        if (PART == "main") pod_collar_main_upright();
        else if (PART == "accent") pod_collar_accent_upright();
        else pod_collar_with_keyways_upright();
    }
