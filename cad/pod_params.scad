// ============================================================================
// SnooPods v2 - Zentrale Konstruktionsparameter (Leichtbau & Tripod-Design)
// Alle Maße in mm – optimiert für minimalen Materialeinsatz & seitliche M3-Schrauben!
// ============================================================================

$fn = 96;

// --- Kompakte Hauptabmessungen Pod (v2: Ø 88 mm statt 94 mm -> ~35% leichter!) ---
POD_OD            = 88.0;   // Außendurchmesser Basis (bündig mit Überwurfdeckel)
POD_WALL          = 2.0;    // Leichtbau-Wandstärke (stabil dank 3-Arm-Tripod-Rippen)
BASE_H            = 17.5;   // Gesamthöhe der Basis inkl. gestuftem Deckelsitz
STEP_H            = 7.0;    // Höhe der oberen Stufe, über die der Deckel seitlich greift
STEP_OD           = 83.4;   // Außendurchmesser der oberen Stufe (2.3 mm Platz für Collar-Mantel)
FLOOR_T           = 1.8;    // Schlanke, stabile Bodenplatte

// --- Seitliche M3-Verschraubung im 120°-Tripod-Raster (KEINE Schrauben von oben!) ---
// 3 Punkte bei 30°, 150°, 270° (lässt 0° USB-C & 180° Schiebeschalter komplett frei!)
TRIPOD_ANGLES     = [30, 150, 270];
SIDE_SCREW_Z      = BASE_H - STEP_H / 2;  // Mittig auf der 7 mm Überlappungsstufe (Z = 14.0 mm)
INSERT_HOLE_D     = 4.2;    // Horizontale Bohrung für ruthex M3x5,7 / M3x4x5 Messingeinsatz
INSERT_HOLE_DEPTH = 6.2;
M3_CLEAR_D        = 3.4;    // Seitliches Durchgangsloch im Collar-Skirt
M3_HEAD_D         = 5.8;    // Seitliche Senkung für bündige M3x6mm Zylinder-/Linsenkopfschraube
M3_HEAD_DEPTH     = 1.4;

// --- Elektronik-Komponenten (kompakt & leicht zugänglich) ---
// 1S LiPo 603048 / 503040 (max. 50 x 34 x 9 mm)
BATT_L            = 51.0;
BATT_W            = 34.5;

// WS2812B 12-LED Ring (OD ~37 mm, ID ~23 mm)
LED_RING_OD       = 38.0;
LED_SHELF_Z       = 11.2;   // Z-Höhe der 3-Arm-LED-Plattform (über Akku)

// 12x12x7.3mm Taktiler Taster (zentral)
BTN_SIZE          = 12.4;
BTN_WALL          = 1.4;

// TP4056 USB-C Modul (+X / 0°) & SS12D00G3 Schiebeschalter (-X / 180°)
USBC_SLOT_W       = 11.2;
USBC_SLOT_H       = 5.2;
USBC_CENTER_Z     = 5.4;

SW_SLOT_W         = 6.8;
SW_SLOT_H         = 3.6;
SW_CENTER_Z       = 5.8;

// --- Diffusor-Kuppel (v2: 1.0 mm Wand & hohler Stempel -> heller & leichter!) ---
DOME_OD           = 70.0;   // Sichtbare Schlagkuppel
DOME_FLANGE_OD    = 75.4;   // Gefangener Haltekragen unter der glatten Deckel-Lippe
DOME_FLANGE_H     = 1.4;
DOME_WALL         = 1.0;    // 1.0 mm Diffusorwand (max. Lichtausbeute & leicht!)
DOME_H            = 9.8;    // Flache, sportliche Bauhöhe
PIEZO_SEAT_D      = 27.6;   // Aufnahme für 27 mm Piezo-Scheibe

// --- Glatter Überwurf-Deckelring (v2: seitlich verschraubt, oben 100% glatt!) ---
COLLAR_OD         = 88.2;   // Bündig mit Basis (minimaler 0.1 mm Schutzüberstand)
COLLAR_INNER_D    = 71.2;   // 0.6 mm radiales Spiel rund um die 70 mm Kuppel
COLLAR_SKIRT_ID   = STEP_OD + 0.4;  // 83.8 mm (0.2 mm Spiel über oberer Basis-Stufe)
COLLAR_TOP_H      = 4.6;    // Schlanke glatte Oberkante über Basis-Oberkante
COLLAR_TOTAL_H    = STEP_H + COLLAR_TOP_H; // 11.6 mm Gesamthöhe (7.0 mm Skirt + 4.6 mm Lippe)
COLLAR_LIP_CLEAR  = 2.6;    // Freier vertikaler Hub (~1.2 mm) für die Kuppel
