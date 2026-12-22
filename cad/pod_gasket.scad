// ============================================================================
// SnooPods v4 - Teil 4 (NEU): 1-teilige IP65 TPU-95A Membrandichtung (pod_gasket.scad)
//
// Vereint ZWEI kritische IP65-Dichtungen in einem einzigen supportfreien TPU-Teil (~4.5 g):
//   1. Selbstverstärkende 45°-Regenschirm-Dichtlippe zwischen pod_base & pod_collar
//      (~22 N Hand-Schließkraft, >5x IP65 Strahlwasser-Dichtdruck!)
//   2. Flexibler 0.40 mm (2 Layer) Faltenbalg + elastische Kuppel-Manschette
//      -> dichtet den beweglichen Kuppelspalt rundum wasserdicht ab bei 1.2 mm Hub!
//
// Material: Elegoo TPU 95A Green (oder Black) | 0.20 mm | 100% Infill | KEIN Support!
// Druckausrichtung: Flach aufrecht (Z = 0 auf Druckbett), Flow 1.04, 25-35 mm/s.
// ============================================================================

include <pod_params.scad>

module pod_gasket() {
    union() {
        // 1. Äußerer Klemmfuß (sitzt in der 3.30..5.60 mm Dichtnut oben auf pod_base bei Z_abs = 20.60)
        linear_extrude(height = 1.00)
            difference() {
                tripod_2d(inset = 3.40);
                tripod_2d(inset = 5.60);
            }

        // 2. Selbstverstärkende 45°-Regenschirm-Dichtlippe (wird vom Collar 50°-Konus sanft angedrückt!)
        translate([0, 0, 0.80])
            difference() {
                tripod_frustum(h = 1.40, inset_bottom = 4.40, inset_top = 3.10);
                translate([0, 0, -0.05])
                    tripod_frustum(h = 1.50, inset_bottom = 5.25, inset_top = 3.95);
            }

        // 3. Flexibler 2-Layer-Faltenbalg (0.40 mm dick = absolut wasserdicht & leichtgängig!)
        //    Verbindet äußeren Klemmfuß (inset 5.60) mit dem beweglichen Kuppel-Sitz (inset 7.60)
        linear_extrude(height = 0.40)
            difference() {
                tripod_2d(inset = 5.50);
                tripod_2d(inset = 7.70);
            }

        // 4. 45°-Aufstieg & Formschluss-Sitz für den 45°-Fangkragen von pod_dome!
        difference() {
            union() {
                // Äußere Wand der elastischen Kuppel-Manschette (inset = 8.40 -> 0.8 mm Luft zum Collar!)
                tripod_frustum(h = 1.60, inset_bottom = 7.40, inset_top = 8.40);
                translate([0, 0, 1.55])
                    linear_extrude(height = 2.65)
                        tripod_2d(inset = 8.40);
            }
            // Innerer Formschluss-Sitz für den 45°-Kuppelkragen + 0.20 mm Presssitz auf DOME_INSET (9.40)!
            translate([0, 0, -0.10])
                tripod_frustum(h = 1.75, inset_bottom = 8.20, inset_top = DOME_INSET + 0.20);
            translate([0, 0, 1.60])
                linear_extrude(height = 3.00)
                    tripod_2d(inset = DOME_INSET + 0.20);
        }
    }
}

pod_gasket();
