// ============================================================================
// BlazePods DIY - Teil 2: Transluzente Diffusor-Kuppel (pod_dome.scad)
// Material-Empfehlung: Transluzentes / Milchweißes PETG oder PLA
// Slicer: 0.2 mm Schichthöhe, 3 Wände / 100% Infill im Diffusor-Deckel
// Druckausrichtung: Mit der flachen Oberseite nach UNTEN auf das Druckbett
//                   oder normal (leichte innere Kuppel) -> hier flach gedruckt!
// ============================================================================

include <pod_params.scad>

module pod_dome() {
    // Flache, griffige Schlagfläche mit abgerundeter Kante (optimal druckbar & stoßfest)
    union() {
        // 1. Hauptkuppel-Schale (hohl, 1.2 mm Diffusorwand)
        difference() {
            union() {
                // Gefangener Haltekragen unten (wird vom TPU-Bumper-Ring gehalten)
                cylinder(h = DOME_FLANGE_H, d = DOME_FLANGE_OD);
                // Zylindrische Wand + sanft verjüngte Schlagfläche oben
                cylinder(h = DOME_H - 3.2, d = DOME_OD);
                translate([0, 0, DOME_H - 3.2])
                    cylinder(h = 3.2, d1 = DOME_OD, d2 = DOME_OD - 6.4);
            }

            // Innenraum aushöhlen (1.2 mm Lichtdiffusor-Stärke oben & seitlich)
            translate([0, 0, -0.1])
                cylinder(h = DOME_H - DOME_WALL + 0.1, d1 = DOME_OD - 2 * DOME_WALL, d2 = DOME_OD - 6.4 - 2 * DOME_WALL);

            // 4 leichte Entlastungskerben im Haltekragen (verhindert Klemmen)
            for (ang = [0, 90, 180, 270]) {
                rotate([0, 0, ang])
                    translate([DOME_FLANGE_OD / 2 - 2.0, -1.2, -0.1])
                        cube([4.0, 2.4, DOME_FLANGE_H + 0.4]);
            }
        }

        // 2. Zentraler Auslöse-Stempel + 27mm Piezo-Trägerplatte innen am Deckel
        // Überträgt Schläge sowohl direkt auf die Piezo-Scheibe als auch auf den 12x12mm Taster!
        translate([0, 0, DOME_H - DOME_WALL - 1.6])
            difference() {
                cylinder(h = 1.6, d = PIEZO_SEAT_D + 3.0);
                translate([0, 0, -0.1])
                    cylinder(h = 1.0, d = PIEZO_SEAT_D);
            }

        // Mittiger Stempel nach unten in Richtung 12x12mm Taster
        // Basis Oberkante = Z=0 (Relativ zur Kuppel). Taster-Knopf liegt ~0.5 mm unter Z=0.
        // Stempel reicht von Deckel-Innenseite (DOME_H - DOME_WALL) bis Z = 0.6 mm
        translate([0, 0, 0.8])
            cylinder(h = DOME_H - DOME_WALL - 0.8, d1 = 10.5, d2 = 13.5);
    }
}

// Für supportfreien 3D-Druck direkt um 180° gedreht (Oberseite auf dem Druckbett)
// Hinweis: In pod_assembly.scad wird pod_dome() aufrecht eingebunden!
translate([0, 0, DOME_H])
    rotate([180, 0, 0])
        pod_dome();
