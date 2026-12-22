// ============================================================================
// SnooPods v4 - Zentrale Konstruktionsparameter
// (IP65-wasserdicht | 100-kg-Hard-Stop | Leichtbau | Snapmaker U1 Multi-Color)
// Alle vertikalen Maße sind saubere Vielfache von 0.20 mm (Layerhöhe)!
// ============================================================================

$fn = 96;

// --- 3-Lobe Tripod-Geometrie des SnooPods (v4: +1 mm Lobe-Radius für volle LiPo/ESP32-Freiheit) ---
LOBE_ANGLES       = [90, 210, 330];
FLANK_ANGLES      = [30, 150, 270];

TRIPOD_OFFSET_R   = 17.0;
TRIPOD_LOBE_R     = 30.0;   // Außenradius 47.0 mm (Ø 94 mm), Flankenabstand = 38.5 mm!
FLANK_R           = TRIPOD_LOBE_R + TRIPOD_OFFSET_R * 0.5; // Exakt 38.5 mm

// --- Wasserdichte, gestufte Leichtbau-Schale (pod_base) ---
FLOOR_T           = 2.00;   // 100% geschlossener, wasserdichter 10-Layer-PETG-Boden!
BASE_H            = 20.60;  // Raum für 603048 LiPo + 45°-M3-Konsole + Labyrinth + Dichtung
STEP_H            = 8.40;   // Obere Stufe (Z = 12.20..20.60); lower_h = 12.20 mm
STEP_INSET        = 2.60;   // Rücksprung für stabilen Collar-Skirt (Flanke bei r = 35.90)
POD_WALL          = 2.00;   // Obere Wandstärke (5 Perimeter); obere Innenwand inset = 4.60
POD_LOWER_WALL    = 2.20;   // Dünne, leichte untere Außenwand (spart ~5g ggü. v3!)
HARDSTOP_INSET    = 7.20;   // Innerer Rand des 45°-Überlast-Hard-Stops (Ø ~62.6 mm frei!)

// --- Hermetische seitliche M3-Sacklöcher + Scher-Nut (30°, 150°, 270°) ---
SIDE_SCREW_Z      = 16.40;  // Über Labyrinth (12.2..13.8) & weit über Ports (<= 7.6)
KEYWAY_W          = 8.60;   // Vertikale Scher-Nut in pod_base (Collar-Feder = 8.20 mm)
KEYWAY_DEPTH      = 0.60;   // Verhindert Verdrehen & entlastet M3-Schrauben bei Tritten!
INSERT_HOLE_D     = 4.20;   // ruthex M3x5,7 Messing-Einschmelzmutter
INSERT_HOLE_DEPTH = 6.00;   // Sackloch-Tiefe (≥ 2.4 mm geschlossene PETG-Rückwand -> IP65!)
M3_CLEAR_D        = 3.40;   // Seitliches Durchgangsloch im Collar
M3_HEAD_D         = 5.80;   // Senkung für M3x8mm ISO 7380 Linsenkopf Edelstahl
M3_HEAD_DEPTH     = 1.10;   // Belässt 1.85 mm starres PETG hinter dem Schraubenkopf (2.2x stärker!)

// --- Elektronik-Passform (603048 LiPo, TP4056, ESP32-C3 SuperMini, 12x WS2812B) ---
BATT_L            = 50.5;
BATT_W            = 34.5;
BATT_Y_OFFSET     = -2.5;   // Zentriert LiPo optimal im Tripod-Schwerpunkt
LED_RING_OD       = 38.0;
LED_SHELF_Z       = 12.20;  // Unterseite Z = 10.60 -> 8.60 mm Z-Höhe für 603048 LiPo + VHB!
BTN_SIZE          = 12.4;
BTN_WALL          = 1.4;

// --- Abgedichtete Stadium-Ports mit unverlierbaren TPU-Stopfen (30° USB-C, 150° Schalter) ---
USBC_ANGLE        = 30;
USBC_CENTER_Z     = 5.20;
USBC_INNER_W      = 10.00;  USBC_INNER_H  = 4.40;
USBC_RECESS_W     = 13.20;  USBC_RECESS_H = 7.00;
USBC_RECESS_D     = 2.20;

SW_ANGLE          = 150;
SW_CENTER_Z       = 5.20;
SW_INNER_W        = 7.20;   SW_INNER_H    = 3.80;
SW_RECESS_W       = 10.40;  SW_RECESS_H   = 6.00;
SW_RECESS_D       = 2.20;

TETHER_HOLE_D     = 3.20;   // Blind-Ankerloch für unverlierbares TPU-Fangband (geschlossen!)
TETHER_HOLE_DEPTH = 2.60;

// --- Tripod-Diffusor-Kuppel, 1-teilige IP65 TPU-Membran & Mehrfarb-Deckelring ---
DOME_INSET        = 9.40;   // Sichtbare Kuppel-Außenwand
DOME_FLANGE_INSET = 7.80;   // 45°-Fangkragen (landet sicher auf HARDSTOP_INSET = 7.20!)
DOME_WALL         = 1.20;   // 3 volle Perimeter -> 100% wasserdicht ohne Pinhole-Lecks!
DOME_H            = 10.20;  // Gesamthöhe Pod zusammengebaut ~30.6 mm (wie Original BlazePod!)
PIEZO_SEAT_D      = 27.60;  // Flacher Sitz für 27 mm Piezo + aufklebbaren TPU-Stempel-Puck!

COLLAR_TOP_H      = 6.00;
COLLAR_TOTAL_H    = STEP_H + COLLAR_TOP_H; // 14.40 mm (Z_abs = 12.20..26.60)
COLLAR_CLEAR      = 0.25;
COLLAR_APERTURE   = 7.60;   // 0.80 mm radiales Spiel rund um den TPU-Dichtkragen (8.40)

// --- Runde Leichtbau-PodBase mit 45°-Fachwerk-Unterseite & Voll-Drainage ---
PB_BOTTOM_D       = 120.0;  // Kippsichere runde Standfläche
PB_TOP_D          = 102.0;  // Sauberer Kragen um den Ø 94 mm Tripod-Pod
PB_H              = 14.20;  // Lässt Labyrinth-Naht (Z_abs = 15.6) & seitl. M3-Schrauben frei!
PB_FLOOR_T        = 2.40;   // Bodenstärke
PB_STANDOFF_H     = 1.00;   // 1.0 mm Drainagespalt unter dem Pod (kein Stauwasser!)

// ============================================================================
// Wiederverwendbare 2D/3D Geometrie-Helfer (Tripod & Stadium-Langloch)
// ============================================================================

module tripod_2d(inset = 0) {
    r = TRIPOD_LOBE_R - inset;
    hull() {
        for (ang = LOBE_ANGLES) {
            rotate([0, 0, ang])
                translate([TRIPOD_OFFSET_R, 0])
                    circle(r = r);
        }
    }
}

module tripod_frustum(h, inset_bottom = 0, inset_top = 0) {
    hull() {
        linear_extrude(height = 0.01)
            tripod_2d(inset = inset_bottom);
        translate([0, 0, h - 0.01])
            linear_extrude(height = 0.01)
                tripod_2d(inset = inset_top);
    }
}

// Abgerundetes Langloch (Stadium-Profil) für gleichmäßige 360°-TPU-Stopfendichtung!
module stadium_2d(w, h) {
    r = h / 2;
    dx = max(0.01, (w - h) / 2);
    hull() {
        translate([-dx, 0]) circle(r = r, $fn = 32);
        translate([ dx, 0]) circle(r = r, $fn = 32);
    }
}
