// ============================================================================
// SnooPods v3 - Teil 3: Mehrfarbiger Tripod-Überwurfdeckel (pod_collar.scad)
// - 100% GLATTE, schraubenfreie Oberseite im 3-Lobe-Tripod-Design!
// - 3 bündige SEITLICHE M3x6mm Schrauben exakt auf den 3 geraden Flanken (30°/150°/270°)
// - Snapmaker U1 Multi-Color Design:
//     * pod_collar_main()   -> Mattschwarz / Anthrazit Sport-Body
//     * pod_collar_accent() -> SnooPods-Grün: leuchtender innerer Tripod-Halo-Rahmen
//                              + 3 grüne Sport-Chevrons auf den 3 Loben-Ecken!
// ============================================================================

include <pod_params.scad>

module pod_collar_full_upright() {
    difference() {
        union() {
            // 1. Schlanker Tripod-Überwurf-Mantel (bündig mit pod_base!)
            linear_extrude(height = COLLAR_TOTAL_H - 2.4)
                tripod_2d(inset = -0.1);
            // 2. Sportlich gefaste, komplett glatte Oberkante
            translate([0, 0, COLLAR_TOTAL_H - 2.4])
                tripod_frustum(h = 2.4, inset_bottom = -0.1, inset_top = 2.3);
        }

        // A) Zentrale Tripod-Öffnung oben für die schwebende Diffusor-Kuppel
        translate([0, 0, -0.2])
            linear_extrude(height = COLLAR_TOTAL_H + 1.0)
                tripod_2d(inset = DOME_INSET - COLLAR_DOME_CLEAR);

        // B) Innere Licht-Halo-Fase oben (rahmt die Diffusor-Kuppel edel ein!)
        translate([0, 0, COLLAR_TOTAL_H - 2.0])
            tripod_frustum(h = 2.2,
                           inset_bottom = DOME_INSET - COLLAR_DOME_CLEAR,
                           inset_top = DOME_INSET - COLLAR_DOME_CLEAR - 1.8);

        // C) Untere Tasche für den gefangenen Haltekragen der Kuppel
        translate([0, 0, -0.2])
            linear_extrude(height = STEP_H + COLLAR_LIP_CLEAR + 0.2)
                tripod_2d(inset = DOME_FLANGE_INSET - 0.6);

        // D) Unterer Überwurf-Sitz über der oberen Stufe der pod_base (7.0 mm tief)
        translate([0, 0, -0.2])
            linear_extrude(height = STEP_H + 0.2)
                tripod_2d(inset = STEP_INSET - COLLAR_CLEAR);

        // E) Drei bündige SEITLICHE M3-Schraublöcher auf den 3 geraden Flanken (30°/150°/270°)
        for (ang = FLANK_ANGLES) {
            rotate([0, 0, ang]) {
                translate([FLANK_R - STEP_INSET - 1.5, 0, STEP_H / 2])
                    rotate([0, 90, 0])
                        cylinder(h = 6.0, d = M3_CLEAR_D, $fn = 32);
                translate([FLANK_R + 0.1 - M3_HEAD_DEPTH, 0, STEP_H / 2])
                    rotate([0, 90, 0])
                        cylinder(h = 3.5, d = M3_HEAD_D, $fn = 36);
            }
        }
    }
}

// Präzise Mehrfarb-Akzentzone (SnooPods-Grün):
// 1) Scharfer 2.8 mm breiter innerer Halo-Rahmen um die Kuppel
// 2) Drei sportliche grüne Eck-Streifen auf den 3 Tripod-Loben
// 3) Eine feine grüne Akzentlinie entlang der oberen Außenfase
module pod_collar_accent_mask() {
    union() {
        // 1) Innerer grüner Halo-Rahmen (Z = top - 2.2 mm .. top)
        translate([0, 0, COLLAR_TOTAL_H - 2.2])
            linear_extrude(height = 2.8)
                difference() {
                    tripod_2d(inset = DOME_INSET - COLLAR_DOME_CLEAR - 3.2);
                    tripod_2d(inset = DOME_INSET + 2.0);
                }

        // 2) Drei grüne Loben-Akzente an den 3 Tripod-Ecken (90°, 210°, 330°)
        for (ang = LOBE_ANGLES) {
            rotate([0, 0, ang])
                translate([TRIPOD_OFFSET_R + TRIPOD_LOBE_R - 4.5, 0, COLLAR_TOTAL_H - 4.8])
                    cylinder(h = 5.4, d = 15.0, $fn = 32);
        }
    }
}

module pod_collar_main_upright() {
    render() difference() {
        pod_collar_full_upright();
        pod_collar_accent_mask();
    }
}

module pod_collar_accent_upright() {
    render() intersection() {
        pod_collar_full_upright();
        pod_collar_accent_mask();
    }
}

module pod_collar() { pod_collar_full_upright(); }

// Für supportfreien 3D-Druck um 180° gedreht (glatte Oberseite auf Druckbett!)
PART = "full";
translate([0, 0, COLLAR_TOTAL_H])
    rotate([180, 0, 0]) {
        if (PART == "main") pod_collar_main_upright();
        else if (PART == "accent") pod_collar_accent_upright();
        else pod_collar_full_upright();
    }
