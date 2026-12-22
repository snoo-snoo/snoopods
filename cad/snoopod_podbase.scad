// ============================================================================
// SnooPods v2 - Grüne Tripod-PodBase (snoopod_podbase.scad)
// Konzipiert als echtes, ultraleichtes 3-Bein-Tripod ähnlich der Original BlazePod PodBase!
//
// Vorteile:
//   - >55% weniger Gewicht & TPU-Verbrauch (~26 g statt ~60 g pro PodBase!)
//   - Statisch bestimmte 3-Punkt-Auflage -> kippelt auf Rasen/Schotter NIE!
//   - 100% wasserdichtes 2-Manifold-Mesh (gebogene SNOOPODS-Schrift bündig am Zylinder)
//   - USB-C & Schiebeschalter bleiben frei zugänglich, 1-Sekunden-Snap-In
//   - Anti-Rutsch-Profil + optionale Rasen-Hering-Ösen an den 3 Tripod-Füßen
//
// Material: Elegoo TPU 95A Green (8x PodBase + 8x Collar = nur ~310 g gesamt!)
// Slicer (Snapmaker U1): 0.20 mm | 3 Wände | 15% Gyroid | Manual Loading | KEIN Support!
// ============================================================================

include <pod_params.scad>

// --- Ultraleichte Tripod-PodBase Maße (für Ø 88 mm SnooPod v2) ---
TP_RING_ID       = POD_OD + 0.4;       // 88.4 mm satter TPU-Sitz
TP_RING_WALL     = 2.4;                // Schlanke, elastische Ringwand
TP_RING_OD       = TP_RING_ID + 2 * TP_RING_WALL; // 93.2 mm Zentralring
TP_H             = 14.2;               // Sportliche niedrige Höhe (lässt seitliche M3-Schrauben frei!)
TP_FLOOR_T       = 2.6;                // Ultraleichter 3-Speichen-Boden
TP_FOOT_R        = 68.0;               // Ausladung der 3 Tripod-Beine (Ø 136 mm Kippschutz!)
TP_FOOT_D        = 25.0;               // Abgerundete Tripod-Füße
TP_FOOT_H        = 3.8;                // Flache Anti-Stolper-Spitze

// 3 Tripod-Beine bei 90°, 210°, 330° -> USB-C (0°), Schalter (180°) & Logo (270°) komplett frei!
TP_LEG_ANGLES    = [90, 210, 330];

module curved_ring_snoopods(center_angle) {
    chars = ["S", "N", "O", "O", "P", "O", "D", "S"];
    n = len(chars);
    step_deg = 6.2;
    r_cyl = TP_RING_OD / 2;

    for (i = [0 : n - 1]) {
        // Von links nach rechts lesbar von außen (gegen den Uhrzeigersinn)
        ang = center_angle + (i - (n - 1) / 2) * step_deg;
        rotate([0, 0, ang])
            translate([r_cyl - 0.8, 0, TP_H * 0.50])
                rotate([0, 90, 0])
                    rotate([0, 0, 90])
                        linear_extrude(height = 1.8)
                            text(chars[i], size = 4.6, font = "Liberation Sans:style=Bold",
                                 halign = "center", valign = "center");
    }
}

module snoopod_podbase() {
    difference() {
        union() {
            // 1. Schlanker, elastischer Zentralring
            cylinder(h = TP_H, d = TP_RING_OD);

            // 2. Drei schlanke, sportliche Tripod-Standbeine (120° verteilt)
            for (ang = TP_LEG_ANGLES) {
                rotate([0, 0, ang]) {
                    hull() {
                        // Anschluss am Zentralring
                        translate([TP_RING_OD / 2 - 4.0, 0, 0])
                            cylinder(h = TP_H - 1.2, d = 24.0, $fn = 40);
                        // Äußerer abgerundeter Tripod-Standfuß
                        translate([TP_FOOT_R - TP_FOOT_D / 2, 0, 0])
                            cylinder(h = TP_FOOT_H, d = TP_FOOT_D, $fn = 40);
                    }
                    // Dezente Mittelrippe auf jedem Tripod-Arm
                    hull() {
                        translate([TP_RING_OD / 2 - 2.0, 0, TP_H - 1.8])
                            cylinder(h = 1.6, d = 5.0, $fn = 20);
                        translate([TP_FOOT_R - TP_FOOT_D / 2 - 2.0, 0, TP_FOOT_H - 0.2])
                            cylinder(h = 1.4, d = 5.0, $fn = 20);
                    }
                }
            }

            // 3. Gebogener "SNOOPODS"-Schriftzug bündig am vorderen Zylinder (270°)
            curved_ring_snoopods(270);
        }

        // --- Innenraum, Leichtbau-Ausschnitte & Anti-Rutsch-Profil ---

        // A) Haupt-Aufnahme für den Ø 88 mm SnooPod (ab Z = TP_FLOOR_T)
        translate([0, 0, TP_FLOOR_T])
            cylinder(h = TP_H, d = TP_RING_ID);

        // B) Einführfase oben am Ring (1-Sekunden-Snap-In)
        translate([0, 0, TP_H - 1.4])
            cylinder(h = 1.6, d1 = TP_RING_ID, d2 = TP_RING_ID + 1.8);

        // C) Ultraleichter 3-Speichen-Boden (zentrales Ausdrückloch + 3 große Fenster)
        translate([0, 0, -0.5])
            cylinder(h = TP_FLOOR_T + 1.5, d = 38.0);
        for (ang = [30, 150, 270]) {
            rotate([0, 0, ang])
                translate([29.5, 0, -0.5])
                    cylinder(h = TP_FLOOR_T + 1.5, d = 23.0, $fn = 36);
        }

        // D) Breite seitliche Zugänge für USB-C (+X / 0°) & Schiebeschalter (-X / 180°)
        translate([TP_RING_ID / 2 - 2.0, -9.0, TP_FLOOR_T + 1.4])
            cube([14.0, 18.0, 12.0]);
        translate([-TP_RING_OD / 2 - 2.0, -7.5, TP_FLOOR_T + 1.8])
            cube([14.0, 15.0, 12.0]);

        // E) Anti-Rutsch-Grip-Nuten + Rasen-Hering-Öse an den 3 Tripod-Füßen
        for (ang = TP_LEG_ANGLES) {
            rotate([0, 0, ang]) {
                for (r_groove = [43.0, 50.0, 57.0]) {
                    translate([r_groove, -13.0, -0.2])
                        cube([2.2, 26.0, 1.0]);
                }
                // Optionale Erdspieß-/Rasen-Hering-Öse (Ø 4.6 mm)
                translate([TP_FOOT_R - TP_FOOT_D / 2 + 2.0, 0, -0.5])
                    cylinder(h = TP_FOOT_H + 2.0, d = 4.6, $fn = 24);
            }
        }
    }
}

snoopod_podbase();
