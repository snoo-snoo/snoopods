// ============================================================================
// SnooPods v2 - Teil 3: Glatter Überwurf-Deckelring mit SEITLICHER Verschraubung
// - 100% GLATTE Oberseite ohne sichtbare Schraubenlöcher!
// - 3 horizontale M3-Schraublöcher im 120°-Tripod-Raster (30°, 150°, 270°)
// - Stülpt sich 7.0 mm formschlüssig über die Stufe der pod_base -> extrem schlagfest!
// Material: Elegoo TPU 95A Green (oder PETG Black) | 0.20 mm | KEIN Support!
// ============================================================================

include <pod_params.scad>

module pod_collar() {
    difference() {
        union() {
            // 1. Schlanker zylindrischer Überwurf-Mantel (greift seitlich über pod_base)
            cylinder(h = COLLAR_TOTAL_H - 2.2, d = COLLAR_OD);

            // 2. Sanft abgerundete / gefaste, komplett glatte Oberkante
            translate([0, 0, COLLAR_TOTAL_H - 2.2])
                cylinder(h = 2.2, d1 = COLLAR_OD, d2 = COLLAR_OD - 4.4);
        }

        // A) Durchgehende Öffnung oben für die frei bewegliche 70 mm Diffusor-Kuppel
        translate([0, 0, -0.2])
            cylinder(h = COLLAR_TOTAL_H + 1.0, d = COLLAR_INNER_D);

        // B) Untere Tasche für den gefangenen Haltekragen der Kuppel (ca. 1.2 mm freier Hub)
        translate([0, 0, -0.2])
            cylinder(h = STEP_H + COLLAR_LIP_CLEAR + 0.2, d = DOME_FLANGE_OD + 1.2);

        // C) Unterer Überwurf-Sitz über der oberen Stufe der pod_base (Ø 83.8 mm, 7.0 mm tief)
        translate([0, 0, -0.2])
            cylinder(h = STEP_H + 0.2, d = COLLAR_SKIRT_ID);

        // D) Drei SEITLICHE M3-Schraublöcher mit flacher Senkung bei 30°, 150°, 270°
        // Z-Höhe exakt passend zu SIDE_SCREW_Z der pod_base (= STEP_H / 2 = 3.5 mm im Collar!)
        for (ang = TRIPOD_ANGLES) {
            rotate([0, 0, ang]) {
                // Durchgangsloch Ø 3.4 mm
                translate([COLLAR_SKIRT_ID / 2 - 1.5, 0, STEP_H / 2])
                    rotate([0, 90, 0])
                        cylinder(h = 6.0, d = M3_CLEAR_D, $fn = 32);
                // Äußere Senkung Ø 5.8 mm für bündigen M3x6mm Schraubenkopf
                translate([COLLAR_OD / 2 - M3_HEAD_DEPTH, 0, STEP_H / 2])
                    rotate([0, 90, 0])
                        cylinder(h = 3.5, d = M3_HEAD_D, $fn = 36);
            }
        }
    }
}

// Für supportfreien 3D-Druck direkt mit der flachen Oberseite nach UNTEN gedreht!
// (In snoopod_assembly.scad / render_pod_only.scad wird pod_collar() aufrecht verwendet.)
translate([0, 0, COLLAR_TOTAL_H])
    rotate([180, 0, 0])
        pod_collar();
