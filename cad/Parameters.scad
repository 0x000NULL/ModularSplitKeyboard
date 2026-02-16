/**
 * ModularSplitKeyboard - Shared Design Parameters
 * 
 * This file contains all parametric values used across the keyboard design.
 * Modify values here to update the entire design consistently.
 * 
 * OpenSCAD Version: 2021.01+
 */

// ============================================================================
// GLOBAL KEYBOARD DIMENSIONS
// ============================================================================

// Key spacing (center-to-center, standard MX spacing)
KEY_SPACING = 19.05;

// Case dimensions (per half)
CASE_WIDTH = 95;          // Outer width in mm
CASE_DEPTH = 85;          // Outer depth in mm
CASE_HEIGHT_REAR = 40;    // Height at rear (highest point)
CASE_HEIGHT_FRONT = 25;   // Height at front (lowest point)

// Tent angle (fixed at 15 degrees)
TENT_ANGLE = 15;

// Case wall thickness (minimum)
CASE_WALL_THICKNESS = 2;

// ============================================================================
// ERGONOMIC SCULPTING (DACTYL PROFILE)
// ============================================================================

// Row offsets (curved profile, lower to higher as rows progress upward)
ROW_OFFSET_PER_ROW = 7.5;  // Offset in mm between each row

// Column offsets (lateral stagger)
COL_OFFSET_PER_COL = 5;    // Offset in mm between each column

// Palm rest contour
PALM_REST_DEPTH = 10;      // Integrated rear wrist rest radius

// ============================================================================
// SWITCH & KEY POCKET DIMENSIONS
// ============================================================================

// Hotswap socket cutouts (Kailh 5-pin)
SWITCH_POCKET_WIDTH = 4.6;   // Square cutout for hotswap
SWITCH_POCKET_HEIGHT = 4.6;

// South-facing LED cutouts
LED_CUTOUT_WIDTH = 2.2;
LED_CUTOUT_HEIGHT = 2.2;
LED_CUTOUT_OFFSET_Y = 2.0;  // Offset from switch pocket (south side)

// Key layout matrix (59 keys per half + 1 space key)
KEYS_PER_HALF = 58;
ROWS = 4;                    // Rows of regular keys
COLS_PER_ROW = [11, 10, 10, 9];  // Keys per row (varies by row)
THUMB_CLUSTER_KEYS = 2;      // Space + other thumb key

// ============================================================================
// INTERNAL CAVITY (PCB MOUNTING & BATTERY)
// ============================================================================

// PCB mounting holes (4x M2 brass inserts)
PCB_MOUNTING_HOLES = 4;
PCB_HOLE_DIAMETER = 2.2;    // Clearance for M2 screw
PCB_HOLE_DEPTH = 5;         // Standoff depth (brass insert)

// PCB cavity height
PCB_CAVITY_HEIGHT = 8;       // Clearance for tallest SMD components (8mm)

// Reinforcement ribs
RIB_SPACING = 15;            // Distance between ribs in mm
RIB_HEIGHT = 5;              // Height of internal ribs
RIB_THICKNESS = 1.5;         // Width of rib

// ============================================================================
// BATTERY POCKET DIMENSIONS
// ============================================================================

BATTERY_WIDTH = 70;          // Battery pocket width
BATTERY_DEPTH = 45;          // Battery pocket depth
BATTERY_HEIGHT = 8;          // Battery pocket height (18650 cell: ~8mm)

// Removable side panel for battery access
PANEL_SLOT_WIDTH = 8;        // Width of side panel slot
PANEL_SLOT_DEPTH = 2;        // Depth of slot for panel engagement

// ============================================================================
// CONNECTOR & PORT DIMENSIONS
// ============================================================================

// USB-C rear recess
USB_RECESS_WIDTH = 9;        // USB-C connector width
USB_RECESS_HEIGHT = 3.5;     // USB-C connector height
USB_RECESS_DEPTH = 2;        // Depth of recess into case

// Hall effect sensor magnet pocket (for alignment detection)
MAGNET_POCKET_DIA = 4;       // Neodymium magnet diameter
MAGNET_POCKET_DEPTH = 2;     // Depth to hold magnet

// Daisy-chain pogo pin alignment posts
POGO_PIN_DIA = 1.2;          // Pogo pin outer diameter
POGO_POST_HEIGHT = 5;        // Height of alignment post
POGO_POSTS = 4;              // Number of alignment posts

// ============================================================================
// DOCKING INTERFACE (RIGHT HALF ONLY)
// ============================================================================

// Magnetic docking system
DOCKING_MAGNET_DIA = 4;      // Magnet pocket diameter
DOCKING_MAGNET_DEPTH = 2;    // Magnet pocket depth
DOCKING_MAGNETS = 4;         // Number of magnets for alignment

// Pogo pin receptors (electrical connection)
RECEPTOR_DIA = 1.5;          // Slightly larger than pin
RECEPTOR_DEPTH = 3;          // Depth to receive pin

// ============================================================================
// ALUMINUM PLATE SPECIFICATIONS (CNC REFERENCE)
// ============================================================================

PLATE_MATERIAL = "Aluminum 6061-T6";
PLATE_THICKNESS = 1.5;       // Thickness in mm
PLATE_COLOR = "Black Anodize"; // Finish spec

// Switch cutout specifications (same as pocket above)
PLATE_SWITCH_CUTOUT_W = 4.6;
PLATE_SWITCH_CUTOUT_H = 4.6;

// LED cutouts (south-facing)
PLATE_LED_CUTOUT_W = 2.2;
PLATE_LED_CUTOUT_H = 2.2;

// Cable management hole (rear)
CABLE_HOLE_DIA = 5;

// Mounting holes (4x corner M2 clearance)
PLATE_MOUNTING_HOLES = 4;
PLATE_HOLE_CLEARANCE = 2.5;  // Clearance diameter

// Border around perimeter
PLATE_BORDER = 2;            // Minimum border width

// ============================================================================
// TENKEY MODULE DIMENSIONS
// ============================================================================

TENKEY_WIDTH = 70;
TENKEY_DEPTH = 60;
TENKEY_HEIGHT = 35;

// Tenkey key grid (5 columns × 4 rows = 20 keys)
TENKEY_COLS = 5;
TENKEY_ROWS = 4;
TENKEY_KEYS = 20;

// Encoder specifications (EC11 rotary encoder)
ENCODER_SHAFT_DIA = 6;       // Shaft diameter
ENCODER_SHAFT_HEIGHT = 7;    // Shaft extension above PCB
ENCODER_MOUNT_SPACING = 15;  // Footprint spacing (typical EC11)

// OLED display specifications (0.91" SSD1306)
OLED_WINDOW_WIDTH = 30;      // Bezel opening width
OLED_WINDOW_HEIGHT = 15;     // Bezel opening height
OLED_WINDOW_DEPTH = 2;       // Recess depth for acrylic window

// ============================================================================
// HARDWARE & FASTENERS
// ============================================================================

// M2 brass inserts (PCB mounting)
BRASS_INSERT_DIA = 3;        // Outer diameter
BRASS_INSERT_DEPTH = 5;      // Depth into case

// Neodymium magnets (N52)
MAGNET_STRENGTH = "N52";     // Grade specification
MAGNET_PULL_FORCE = "~500g"; // Approximate holding force

// Stainless fasteners
SCREW_DIAMETER = 2;          // M2 screw
SCREW_LENGTH = 6;            // M2×6 typical

// ============================================================================
// THERMAL & VENTILATION
// ============================================================================

// Vent holes (bottom for thermal dissipation)
VENT_HOLE_DIA = 5;
VENT_HOLE_COUNT = 4;
VENT_HOLE_POSITIONS = [
  [15, 15],
  [CASE_WIDTH - 15, 15],
  [15, CASE_DEPTH - 15],
  [CASE_WIDTH - 15, CASE_DEPTH - 15]
];

// ============================================================================
// MANUFACTURING TOLERANCES
// ============================================================================

TOLERANCE_GENERAL = 0.3;     // General tolerance for 3D printing
TOLERANCE_CRITICAL = 0.1;    // For hotswap pockets, mounting holes
TOLERANCE_MAGNET = 0.2;      // For magnetic alignment

// ============================================================================
// RENDERING SETTINGS
// ============================================================================

// Resolution for curved surfaces (higher = smoother, slower)
$fn = 32;  // Fragments for circles (use 64+ for final render)

// Smoothing/preview settings
PREVIEW = false;  // Set to true for faster preview (lower $fn)
QUALITY = 32;     // Default quality

// ============================================================================
// HELPER VARIABLES (DO NOT EDIT)
// ============================================================================

// Calculated values
CASE_HEIGHT_DIFF = CASE_HEIGHT_REAR - CASE_HEIGHT_FRONT;
CASE_ANGLE_RAD = TENT_ANGLE * 3.14159265 / 180;

// Board outline (used for plate reference)
BOARD_WIDTH = CASE_WIDTH - (CASE_WALL_THICKNESS * 2);
BOARD_DEPTH = CASE_DEPTH - (CASE_WALL_THICKNESS * 2);

// Bottom surface (flat mating with aluminum plate)
BOTTOM_CLEARANCE = 0.5;  // Small gap for gasket or adhesive
