// ============================================================================
// SnooPods v3 - Zentrale Konstruktionsparameter (Tripod-Pod + Runde PodBase)
// Optimiert für Snapmaker U1 (4-Toolhead Mehrfarbdruck) & Leichtbau!
// ============================================================================

$fn = 96;

// --- 3-Lobe Tripod-Geometrie des SnooPods (ähnlich Original BlazePod!) ---
// 3 Loben bei 90°, 210°, 330° -> 3 flache Seitenflanken bei 30°, 150°, 270°!
LOBE_ANGLES       = [90, 210, 330];
FLANK_ANGLES      = [30, 150, 270];

TRIPOD_OFFSET_R   = 17.0;   // Abstand der 3 Loben-Mittelpunkte vom Zentrum
TRIPOD_LOBE_R     = 29.0;   // Radius jedes Lobes -> Außenradius 46.0 mm (Ø 92 mm),
                            // Flankenabstand = 29 + 17*0.5 = 37.5 mm (Ø 75 mm innen!)

POD_WALL          = 2.1;    // Leichtbau-Wandstärke
BASE_H            = 17.5;   // Gesamthöhe Pod-Basis
STEP_H            = 7.0;    // Überlappungshöhe der oberen Stufe für seitlichen Deckel
STEP_INSET        = 2.3;    // Rücksprung für den seitlich verschraubten Überwurfdeckel
FLOOR_T           = 1.8;    // Schlanker Leichtbau-Boden

// --- Seitliche M3-Verschraubung auf den 3 geraden Flanken (30°, 150°, 270°) ---
// Perfekt bündige Auflage weil die Flanken gerade sind! KEINE Schrauben von oben!
SIDE_SCREW_Z      = BASE_H - STEP_H / 2;   // Z = 14.0 mm
FLANK_R           = TRIPOD_LOBE_R + TRIPOD_OFFSET_R * 0.5; // Exakt 37.5 mm!
INSERT_HOLE_D     = 4.2;    // Horizontale Bohrung für ruthex M3x5,7 Messingeinsatz
INSERT_HOLE_DEPTH = 6.2;
M3_CLEAR_D        = 3.4;    // Seitliches Durchgangsloch im Überwurfdeckel
M3_HEAD_D         = 5.8;    // Bündige Senkung für M3x6mm Schraube
M3_HEAD_DEPTH     = 1.3;

// --- Elektronik-Komponenten (kompakt & sauber in den 3 Tripod-Loben) ---
BATT_L            = 50.5;
BATT_W            = 34.5;
LED_RING_OD       = 38.0;
LED_SHELF_Z       = 11.2;
BTN_SIZE          = 12.4;
BTN_WALL          = 1.4;

// USB-C Ladebuchse (unten an Flanke 30°, 8.6 mm unter der seitlichen M3-Schraube!)
// Schiebeschalter (unten an Flanke 150°, 8.2 mm unter der seitlichen M3-Schraube!)
USBC_ANGLE        = 30;
USBC_SLOT_W       = 11.2;
USBC_SLOT_H       = 5.2;
USBC_CENTER_Z     = 5.2;

SW_ANGLE          = 150;
SW_SLOT_W         = 6.8;
SW_SLOT_H         = 3.6;
SW_CENTER_Z       = 5.6;

// --- Tripod-Diffusor-Kuppel (1.0 mm Wand -> ultraleicht & leuchtstark!) ---
DOME_INSET        = 8.6;    // Rücksprung der sichtbaren Kuppel gegenüber Außenkontur
DOME_FLANGE_INSET = 5.6;    // Gefangener Tripod-Haltekragen unter dem Deckel
DOME_FLANGE_H     = 1.4;
DOME_WALL         = 1.0;
DOME_H            = 9.6;
PIEZO_SEAT_D      = 27.6;

// --- Mehrfarbiger Überwurf-Deckelring (glatt oben, seitlich verschraubt) ---
COLLAR_TOP_H      = 4.6;
COLLAR_TOTAL_H    = STEP_H + COLLAR_TOP_H; // 11.6 mm
COLLAR_CLEAR      = 0.25;   // Spiel zwischen Basis-Stufe und Deckel-Skirt
COLLAR_DOME_CLEAR = 0.6;    // Radiales Spiel rund um die schwebende Tripod-Kuppel
COLLAR_LIP_CLEAR  = 2.6;    // Vertikaler Hubraum für die Kuppel

// --- Runde Stabilisierungs-PodBase (leicht, kippfest, mit Tripod-Verdrehschutz!) ---
PB_BOTTOM_D       = 122.0;  // Sportliche, kompakte runde Standfläche
PB_TOP_D          = 102.0;  // Schlanker oberer Rand
PB_H              = 14.5;   // Lässt seitliche M3-Schrauben & grünen Deckel frei sichtbar!
PB_FLOOR_T        = 2.6;    // Ultraleichter 3-Speichen-Boden

// ============================================================================
// Wiederverwendbares 2D-Tripod-Profil (smooth 3-lobe Reuleaux/BlazePod-Form)
// inset > 0 verkleinert das Profil exakt konzentrisch nach innen!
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

// Konischer 3D-Tripod-Abschnitt (z.B. für Fasen & schräge Sport-Konturen)
module tripod_frustum(h, inset_bottom = 0, inset_top = 0) {
    hull() {
        linear_extrude(height = 0.01)
            tripod_2d(inset = inset_bottom);
        translate([0, 0, h - 0.01])
            linear_extrude(height = 0.01)
                tripod_2d(inset = inset_top);
    }
}
