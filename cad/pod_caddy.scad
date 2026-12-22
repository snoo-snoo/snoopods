// ============================================================================
// SnooPods v4 - Ultraleichter 45°-Chevron Tripod 8-Pod Caddy (pod_caddy.scad)
//
// Upgrades gegenüber v3 (~138.6 g -> ~85 g = -38% PETG & 100% supportfrei!):
//   1. Schlankere 2.4 mm Säulen + 21x supportfreie 45°-Sechseck-Fenster (LEDs sichtbar!)
//   2. 45°-V-Chevron-Flankenstreben an 150° & 270° fest in die Ecksäulen eingebunden!
//   3. 30° USB-C Flanke komplett offen über volle Höhe zum gleichzeitigen Laden
//   4. Leichte 2.8 mm 3-Speichen-Bodenplatte
// ============================================================================

include <pod_params.scad>

CADDY_POD_COUNT = 8;
POD_STACK_H     = 31.40;
CADDY_CLEAR     = 1.20;
CADDY_WALL      = 2.40;
CADDY_H         = CADDY_POD_COUNT * POD_STACK_H + 4.00; // 255.2 mm

// 45°-Sechseck-Fenster (100% supportfrei!)
module hex_window_2d(w = 14.0, h = 20.0) {
    hw = w / 2;
    hh = h / 2;
    mid = hh - hw;
    polygon([
        [-hw, -mid],
        [  0,  -hh],
        [ hw, -mid],
        [ hw,  mid],
        [  0,   hh],
        [-hw,  mid]
    ]);
}

// 45°-Chevron-Verstrebung über eine offene Flanke (greift bis ±31 mm sauber in beide Säulen!)
module chevron_brace(flank_ang, z_apex) {
    intersection() {
        linear_extrude(height = CADDY_H)
            difference() {
                tripod_2d(inset = -(CADDY_CLEAR + CADDY_WALL));
                tripod_2d(inset = -CADDY_CLEAR);
            }
        rotate([0, 0, flank_ang])
            for (sy = [-1, 1]) {
                hull() {
                    translate([FLANK_R - 2.0, -1.5, z_apex - 5.5])
                        cube([16.0, 3.0, 5.5]);
                    translate([FLANK_R - 2.0, sy * 31.0 - 1.5, z_apex - 36.5])
                        cube([16.0, 3.0, 5.5]);
                }
            }
    }
}

module pod_caddy() {
    render() difference() {
        union() {
            // 1. Leichte 2.8 mm Tripod-Bodenplatte
            linear_extrude(height = 2.80)
                tripod_2d(inset = -(CADDY_CLEAR + CADDY_WALL + 1.20));

            // 2. Drei vertikale 2.4 mm Eck-Säulen an den 3 Tripod-Loben (90°, 210°, 330°)
            translate([0, 0, 2.20])
                linear_extrude(height = CADDY_H - 2.20)
                    difference() {
                        tripod_2d(inset = -(CADDY_CLEAR + CADDY_WALL));
                        tripod_2d(inset = -CADDY_CLEAR);
                        // 54 mm breite Flankenfenster (Säulen beginnen bei ±27 mm -> Chevrons greifen 4 mm tief!)
                        for (ang = FLANK_ANGLES) {
                            rotate([0, 0, ang])
                                translate([14.0, -27.0])
                                    square([55.0, 54.0]);
                        }
                    }

            // 3. 45°-Chevron-Verstrebungen an 150° & 270° (30° USB-C komplett offen!)
            for (ang = [150, 270]) {
                chevron_brace(ang, CADDY_H * 0.52);
                chevron_brace(ang, CADDY_H);
            }
        }

        // A) 3-Speichen-Leichtbau-Bodenöffnung
        translate([0, 0, -0.50])
            linear_extrude(height = 4.00)
                difference() {
                    tripod_2d(inset = 6.00);
                    for (ang = LOBE_ANGLES)
                        rotate([0, 0, ang])
                            translate([0, -3.00])
                                square([48.0, 6.00]);
                }

        // B) 21x supportfreie 45°-Sechseck-Gewichtsfenster in den 3 Säulen (7 pro Säule)
        for (ang = LOBE_ANGLES) {
            for (k = [0 : 6]) {
                rotate([0, 0, ang])
                    translate([TRIPOD_OFFSET_R + TRIPOD_LOBE_R - 2.0, 0, 22.0 + k * POD_STACK_H])
                        rotate([0, 90, 0])
                            rotate([0, 0, 90])
                                linear_extrude(height = 14.0)
                                    hex_window_2d(14.0, 20.0);
            }
        }
    }
}

pod_caddy();
