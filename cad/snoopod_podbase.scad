// ============================================================================
// SnooPods - Stabilisierungs-PodBase (snoopod_podbase.scad)
// Inspiriert von der BlazePod PodBase Duo – optimiert für 3D-Druck in TPU 95A!
//
// Material-Empfehlung: Elegoo TPU 95A Green (1,75 mm, 1000 g reicht für 8x!)
// Slicer (Snapmaker U1): 0.20 mm Schichthöhe, 3 Wände, 15-20% Gyroid-Infill,
//                        25-40 mm/s, KEIN Support nötig, Manual Loading!
//
// Features:
//   - Breite, flache Anti-Kipp-Basis (Ø 134 mm) für Rasen, Halle & Beton
//   - 8 sportliche Schutz- & Griffrippen + freie Branding-Fläche vorn & hinten
//   - Gebogener "SNOOPODS"-Schriftzug bündig entlang des Konus (auch 2-farbig!)
//   - Flexibler TPU-Snap-In-Sitz (hält den SnooPod sicher, 1-Sekunden-Ausbau)
//   - Daumen-Ausdrückloch (Ø 36 mm) + Anti-Rutsch-Bodenprofil
//   - Seitliche Aussparungen für USB-C-Ladebuchse & Ein/Aus-Schalter
// ============================================================================

include <pod_params.scad>

// --- PodBase Maße ---
PB_BOTTOM_D      = 134.0;  // Breite Standfläche gegen Umkippen (vs. 94 mm Pod)
PB_TOP_D         = 108.0;  // Oberer Kragen-Außendurchmesser
PB_H             = 21.5;   // Gesamthöhe der PodBase (umschließt Pod-Basis komplett)
PB_FLOOR_T       = 4.2;    // Stabiler, griffiger TPU-Boden
PB_POCKET_D      = POD_OD + 0.5;   // 94.5 mm (satter Press-/Snap-Sitz für 94 mm Pod)
PB_LIP_ID        = POD_OD - 0.6;   // 93.4 mm sanfte TPU-Haltelippe oben
PB_LIP_H         = 2.0;
PB_PUSH_HOLE_D   = 36.0;   // Mittiges Ausdrück- & Drainageloch

// Konus-Geometrie für bündig gebogene Schrift:
// Bei z = 4..21.5 geht R von 67.0 auf 54.0 (dR = 13.0, dZ = 17.5 -> Steigung atan2(13, 17.5) = 36.6°)
PB_CONE_SLOPE_DEG = atan2((PB_BOTTOM_D - PB_TOP_D) / 2, PB_H - 4.0);

module curved_snoopods_text(center_angle) {
    chars = ["S", "N", "O", "O", "P", "O", "D", "S"];
    n = len(chars);
    step_deg = 5.4;
    z_mid = 12.2;
    r_mid = (PB_BOTTOM_D / 2) - ((z_mid - 4.0) / (PB_H - 4.0)) * ((PB_BOTTOM_D - PB_TOP_D) / 2);

    for (i = [0 : n - 1]) {
        // Von links nach rechts lesbar von außen (gegen den Uhrzeigersinn bei Blick von außen)
        ang = center_angle + (i - (n - 1) / 2) * step_deg;
        rotate([0, 0, ang])
            translate([r_mid - 0.8, 0, z_mid])
                rotate([0, 90 - PB_CONE_SLOPE_DEG, 0])
                    rotate([0, 0, 90])
                        linear_extrude(height = 1.9)
                            text(chars[i], size = 5.6, font = "Liberation Sans:style=Bold",
                                 halign = "center", valign = "center");
    }
}

module snoopod_podbase() {
    difference() {
        union() {
            // 1. Breiter, stabiler Grundkörper mit konischer Anti-Kick-Schräge
            cylinder(h = 1.2, d1 = PB_BOTTOM_D - 1.6, d2 = PB_BOTTOM_D);
            translate([0, 0, 1.2])
                cylinder(h = 2.8, d = PB_BOTTOM_D);
            translate([0, 0, 4.0])
                cylinder(h = PB_H - 4.0, d1 = PB_BOTTOM_D, d2 = PB_TOP_D);

            // 2. 8 sportliche Schutzrippen (lässt vorn 90° & hinten 270° frei für SNOOPODS-Logo
            //    sowie +X / -X frei für USB-C & Schalter!)
            for (ang = [22, 48, 132, 158, 202, 228, 312, 338]) {
                rotate([0, 0, ang])
                    hull() {
                        translate([PB_BOTTOM_D / 2 - 2.0, 0, 2.0])
                            cylinder(h = 3.0, d = 6.2, $fn = 24);
                        translate([PB_TOP_D / 2 - 1.2, 0, PB_H - 2.2])
                            cylinder(h = 2.0, d = 4.6, $fn = 24);
                    }
            }

            // 3. Gebogenes "SNOOPODS"-Branding bündig am Konus (vorn 270° & hinten 90°)
            curved_snoopods_text(90);
            curved_snoopods_text(270);
        }

        // --- Alle Innen- & Funktions-Aussparungen ---

        // A) Haupt-Aufnahme für den SnooPod (ab Z = PB_FLOOR_T)
        translate([0, 0, PB_FLOOR_T])
            cylinder(h = PB_H - PB_FLOOR_T - PB_LIP_H + 0.1, d = PB_POCKET_D);

        // B) Sanfte flexible TPU-Snap-In-Haltelippe ganz oben
        translate([0, 0, PB_H - PB_LIP_H])
            cylinder(h = PB_LIP_H + 0.2, d1 = PB_LIP_ID, d2 = PB_POCKET_D + 1.4);

        // C) Mittiges Ausdrück- & Wasserablaufloch im Boden (Ø 36 mm)
        translate([0, 0, -0.5])
            cylinder(h = PB_FLOOR_T + 1.5, d = PB_PUSH_HOLE_D);

        // D) Seitlicher Kanal für USB-C-Ladekabel (+X Seite, direkt im PodBase ladbar!)
        translate([PB_POCKET_D / 2 - 3.0, -9.0, PB_FLOOR_T + 2.2])
            cube([30.0, 18.0, 11.0]);

        // E) Seitlicher Zugriff für Ein/Aus-Schiebeschalter (-X Seite)
        translate([-PB_BOTTOM_D / 2 - 2.0, -8.0, PB_FLOOR_T + 3.0])
            cube([30.0, 16.0, 10.0]);

        // F) Anti-Rutsch-Profil auf der Unterseite (8 radiale Grip-Nuten + 2 Ringe)
        for (k = [0 : 7]) {
            rotate([0, 0, k * 45 + 22.5])
                translate([PB_PUSH_HOLE_D / 2 + 4.0, -1.6, -0.2])
                    cube([PB_BOTTOM_D / 2 - PB_PUSH_HOLE_D / 2 - 8.0, 3.2, 1.2]);
        }
        for (ring_d = [68.0, 102.0]) {
            translate([0, 0, -0.2])
                difference() {
                    cylinder(h = 1.2, d = ring_d + 3.2);
                    translate([0, 0, -0.2])
                        cylinder(h = 1.6, d = ring_d - 3.2);
                }
        }

        // G) Vier Wasser-/Schmutz-Ablaufkanäle am Bodenrand der Pod-Tasche
        for (a = [45, 135, 225, 315]) {
            rotate([0, 0, a])
                translate([PB_POCKET_D / 2 - 4.0, -3.5, PB_FLOOR_T - 0.6])
                    cube([12.0, 7.0, 3.2]);
        }
    }
}

snoopod_podbase();
