// ============================================================================
// BlazePods DIY - Zentrale Konstruktionsparameter (in mm)
// Kollisionsfreie Radial-Abstimmung:
//   Kuppel R = 35.5 | Collar-Öffnung R = 36.2 | Kuppel-Kragen R = 38.8
//   Collar-Tasche R = 39.2 | M3-Lochkreis R = 42.5 | Basis R = 47.0 | TPU R = 48.0
// ============================================================================

$fn = 96;

// --- Hauptabmessungen Pod ---
POD_OD            = 94.0;   // Außendurchmesser Basis (R = 47.0 mm)
POD_WALL          = 3.0;    // Wandstärke Gehäuse (Innenradius = 44.0 mm)
BASE_H            = 19.0;   // Höhe Gehäusebasis
FLOOR_T           = 2.6;    // Bodenstärke inkl. Anti-Rutsch-Aussparung
PAD_RECESS_D      = 78.0;   // Aussparung Unterseite für Moosgummi/Silikonpad
PAD_RECESS_H      = 1.2;    // Tiefe der Bodenaussparung

// --- Schrauben & M3 Einschmelzmuttern ---
SCREW_RING_R      = 42.5;   // Lochkreisradius (4x bei 45°, 135°, 225°, 315°)
INSERT_HOLE_D     = 4.2;    // Bohrung für M3x4x5mm Messing-Gewindeeinsatz
INSERT_HOLE_H     = 6.0;
M3_CLEAR_D        = 3.4;    // Durchgangsloch M3 im Bumper-Ring
M3_HEAD_D         = 5.8;    // Senkung für M3 DIN 912 Zylinderkopf (R=2.9 -> ab R=39.6!)
M3_HEAD_H         = 3.4;
BOSS_OD           = 7.6;    // Außendurchmesser Schraubdom (verschmilzt sauber mit Wand)

// --- Elektronik-Komponenten ---
// 1S LiPo 603048 / 503040 (max. 50 x 34 x 9 mm)
BATT_L            = 52.0;
BATT_W            = 35.0;
BATT_H            = 9.2;

// WS2812B 12-LED Ring (OD ~37 mm, ID ~23 mm)
LED_RING_OD       = 38.2;
LED_RING_ID       = 21.8;
LED_SHELF_Z       = 12.2;   // Z-Höhe der Zwischenplattform (über Akku)

// 12x12x7.3mm Taktiler Taster (zentral)
BTN_SIZE          = 12.4;
BTN_WALL          = 1.6;

// TP4056 USB-C Modul (26 x 17 mm)
USBC_SLOT_W       = 11.2;
USBC_SLOT_H       = 5.4;
USBC_CENTER_Z     = 6.2;

// SS12D00G3 Schiebeschalter
SW_SLOT_W         = 6.8;
SW_SLOT_H         = 3.6;
SW_CENTER_Z       = 7.0;

// --- Diffusor-Kuppel & TPU Bumper-Ring ---
DOME_OD           = 71.0;   // Sichtbarer Kuppeldurchmesser (R = 35.5 mm)
DOME_FLANGE_OD    = 77.6;   // Gefangener Haltekragen (R = 38.8 mm, frei von M3!)
DOME_FLANGE_H     = 1.6;    // Dicke des Haltekragens
DOME_WALL         = 1.2;    // Diffusor-Wandstärke
DOME_H            = 10.5;   // Kuppelhöhe über Basis-Oberkante
PIEZO_SEAT_D      = 27.6;   // Aufnahme für 27 mm Piezo-Scheibe

COLLAR_OD         = 96.0;   // TPU-Stoßschutz-Ring (1 mm Überstand rundum)
COLLAR_INNER_D    = 72.4;   // 0.7 mm radiales Spiel rund um die 71 mm Kuppel
COLLAR_H          = 8.4;    // Höhe des Halterings
COLLAR_LIP_H      = 3.2;    // Überdeckung für freien Hub (~1.6 mm) der Kuppel
