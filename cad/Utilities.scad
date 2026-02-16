/**
 * ModularSplitKeyboard - Common Utility Functions
 * 
 * Provides reusable functions for rounded boxes, ribs, chamfers,
 * and other common geometric operations.
 * 
 * Include this file in other designs:
 *   use <Utilities.scad>;
 */

include <Parameters.scad>;

// ============================================================================
// ROUNDED RECTANGLE BOX (WITH CONTROLLABLE ROUNDING)
// ============================================================================

/**
 * Creates a rounded rectangular box with optional corner rounding.
 * 
 * Parameters:
 *   size [x, y, z] - Box dimensions
 *   radius - Corner radius (0 = sharp corners)
 *   center - Boolean, center box on origin
 */
module rounded_box(size = [100, 100, 50], radius = 5, center = false) {
  x = size[0];
  y = size[1];
  z = size[2];
  r = min(radius, x/2, y/2, z/2); // Clamp radius to box size
  
  translate(center ? [-x/2, -y/2, -z/2] : [0, 0, 0]) {
    hull() {
      // 8 corner spheres
      translate([r, r, r]) sphere(r);
      translate([x-r, r, r]) sphere(r);
      translate([r, y-r, r]) sphere(r);
      translate([x-r, y-r, r]) sphere(r);
      translate([r, r, z-r]) sphere(r);
      translate([x-r, r, z-r]) sphere(r);
      translate([r, y-r, z-r]) sphere(r);
      translate([x-r, y-r, z-r]) sphere(r);
    }
  }
}

// ============================================================================
// RECTANGULAR POCKET (CUTOUT)
// ============================================================================

/**
 * Creates a rectangular pocket/cutout with rounded corners.
 * Useful for switch cutouts, LED cutouts, etc.
 * 
 * Parameters:
 *   width - Pocket width (X)
 *   depth - Pocket depth (Y)
 *   height - Pocket height (Z, typically goes through bottom)
 *   radius - Corner radius
 *   center - Center on XY origin
 */
module rectangular_pocket(width = 4.6, depth = 4.6, height = 2, radius = 0.3, center = true) {
  offset_r = radius;
  
  translate(center ? [0, 0, 0] : [width/2, depth/2, 0]) {
    linear_extrude(height + 1) {
      offset(r = offset_r) {
        offset(delta = -offset_r) {
          square([width, depth], center = true);
        }
      }
    }
  }
}

// ============================================================================
// CIRCULAR POCKET (FOR MAGNETS, HOLES, ETC.)
// ============================================================================

/**
 * Creates a circular pocket with configurable depth.
 * 
 * Parameters:
 *   diameter - Pocket diameter
 *   depth - Pocket depth
 *   center_z - If true, pocket extends above and below Z=0
 */
module circular_pocket(diameter = 4, depth = 2, center_z = false) {
  z_offset = center_z ? -depth/2 : 0;
  translate([0, 0, z_offset]) {
    cylinder(h = depth + 1, d = diameter, $fn = 32);
  }
}

// ============================================================================
// CYLINDRICAL HOLE (FOR SCREWS, FASTENERS, VENTS)
// ============================================================================

/**
 * Creates a clean cylindrical hole through a surface.
 * 
 * Parameters:
 *   diameter - Hole diameter
 *   height - Hole depth
 *   countersink_d - If > 0, adds countersink (clearance hole)
 *   countersink_h - Countersink depth
 */
module cylindrical_hole(diameter = 2.2, height = 5, countersink_d = 0, countersink_h = 0) {
  cylinder(h = height + 1, d = diameter, $fn = 32);
  if (countersink_d > 0) {
    translate([0, 0, -0.5]) {
      cylinder(h = countersink_h + 0.5, d1 = countersink_d, d2 = diameter, $fn = 32);
    }
  }
}

// ============================================================================
// INTERNAL REINFORCEMENT RIB
// ============================================================================

/**
 * Creates a reinforcing rib (useful for internal structures).
 * 
 * Parameters:
 *   width - Rib width (X)
 *   height - Rib height (Z)
 *   depth - Rib depth (Y)
 */
module reinforcement_rib(width = 80, height = 5, depth = 1.5) {
  cube([width, depth, height]);
}

// ============================================================================
// GRID OF RIBS (EVENLY SPACED)
// ============================================================================

/**
 * Creates a grid of parallel ribs at specified intervals.
 * Useful for cavity reinforcement.
 * 
 * Parameters:
 *   width - Rib width
 *   height - Rib height
 *   depth - Rib depth
 *   spacing - Distance between rib centers
 *   count - Number of ribs
 *   direction - "x" or "y" for rib orientation
 */
module rib_grid(width = 80, height = 5, depth = 1.5, spacing = 15, count = 5, direction = "x") {
  for (i = [0:count-1]) {
    offset = i * spacing;
    if (direction == "x") {
      translate([offset, 0, 0]) {
        reinforcement_rib(width = depth, height = height, depth = width);
      }
    } else {
      translate([0, offset, 0]) {
        reinforcement_rib(width = width, height = height, depth = depth);
      }
    }
  }
}

// ============================================================================
// CHAMFERED EDGE (45-DEGREE BEVEL)
// ============================================================================

/**
 * Adds a chamfered edge to an edge of a box.
 * Useful for softening sharp edges.
 * 
 * Parameters:
 *   size - Box size [x, y, z]
 *   chamfer - Chamfer size in mm
 */
module chamfered_box(size = [100, 100, 50], chamfer = 1) {
  x = size[0];
  y = size[1];
  z = size[2];
  c = chamfer;
  
  hull() {
    translate([c, c, c]) cube([x - 2*c, y - 2*c, z - 2*c]);
    translate([c, c, 0]) cube([x - 2*c, y - 2*c, z]);
    translate([c, 0, c]) cube([x - 2*c, y, z - 2*c]);
    translate([0, c, c]) cube([x, y - 2*c, z - 2*c]);
  }
}

// ============================================================================
// SWITCH HOTSWAP POCKET (KAILH 5-PIN)
// ============================================================================

/**
 * Creates a complete hotswap switch pocket including:
 * - Main cutout (4.6×4.6mm)
 * - South-facing LED cutout (2.2×2.2mm)
 * - Rounded corners for smooth edges
 * 
 * Parameters:
 *   include_led - Include LED cutout if true
 *   z_pos - Position on Z axis (depth)
 */
module hotswap_pocket(include_led = true, z_pos = 0) {
  // Main switch cutout
  translate([0, 0, z_pos]) {
    rectangular_pocket(
      width = SWITCH_POCKET_WIDTH,
      depth = SWITCH_POCKET_HEIGHT,
      height = 2,
      radius = 0.3,
      center = true
    );
  }
  
  // South-facing LED cutout
  if (include_led) {
    led_offset = SWITCH_POCKET_HEIGHT / 2 + LED_CUTOUT_HEIGHT / 2 + LED_CUTOUT_OFFSET_Y;
    translate([0, led_offset, z_pos]) {
      rectangular_pocket(
        width = LED_CUTOUT_WIDTH,
        depth = LED_CUTOUT_HEIGHT,
        height = 2,
        radius = 0.2,
        center = true
      );
    }
  }
}

// ============================================================================
// BATTERY POCKET (RECTANGULAR WITH ROUNDED CORNERS)
// ============================================================================

/**
 * Creates a battery pocket with smooth rounded corners.
 * 
 * Parameters:
 *   center - Center the pocket on origin
 */
module battery_pocket(center = true) {
  translate(center ? [0, 0, 0] : [BATTERY_WIDTH/2, BATTERY_DEPTH/2, 0]) {
    rounded_box(
      size = [BATTERY_WIDTH, BATTERY_DEPTH, BATTERY_HEIGHT],
      radius = 5,
      center = true
    );
  }
}

// ============================================================================
// USB RECESS (C-TYPE CONNECTOR)
// ============================================================================

/**
 * Creates a recessed pocket for USB-C connector at case rear.
 */
module usb_c_recess() {
  translate([0, 0, 0]) {
    rectangular_pocket(
      width = USB_RECESS_WIDTH,
      depth = USB_RECESS_HEIGHT,
      height = USB_RECESS_DEPTH + 1,
      radius = 0.5,
      center = true
    );
  }
}

// ============================================================================
// MAGNETIC DOCKING INTERFACE
// ============================================================================

/**
 * Creates magnet and pogo pin pockets for right half docking.
 */
module docking_interface() {
  // 4 magnet pockets arranged in 2×2 grid
  magnet_spacing_x = 30;
  magnet_spacing_y = 25;
  
  for (x = [-1, 1]) {
    for (y = [-1, 1]) {
      translate([x * magnet_spacing_x, y * magnet_spacing_y, 0]) {
        circular_pocket(
          diameter = DOCKING_MAGNET_DIA,
          depth = DOCKING_MAGNET_DEPTH,
          center_z = false
        );
      }
    }
  }
}

// ============================================================================
// M2 BRASS INSERT POCKET
// ============================================================================

/**
 * Creates a pocket for threaded brass inserts (PCB mounting).
 * Slightly larger than actual insert for heat-set installation.
 */
module brass_insert_pocket() {
  // Pocket slightly larger than insert OD
  cylinder(h = BRASS_INSERT_DEPTH + 0.5, d = BRASS_INSERT_DIA + 0.2, $fn = 32);
}

// ============================================================================
// POGO PIN ALIGNMENT POST
// ============================================================================

/**
 * Creates alignment posts for daisy-chain pogo pins.
 */
module pogo_alignment_post() {
  cylinder(h = POGO_POST_HEIGHT, d = POGO_PIN_DIA + 0.5, $fn = 16);
}

// ============================================================================
// TENKEY KEY MATRIX GRID
// ============================================================================

/**
 * Generates switch pockets in a grid pattern (useful for tenkey).
 * 
 * Parameters:
 *   cols - Number of columns
 *   rows - Number of rows
 *   spacing - Center-to-center spacing
 */
module key_matrix_grid(cols = 5, rows = 4, spacing = KEY_SPACING) {
  for (row = [0:rows-1]) {
    for (col = [0:cols-1]) {
      x_pos = col * spacing - (cols-1) * spacing / 2;
      y_pos = row * spacing - (rows-1) * spacing / 2;
      translate([x_pos, y_pos, 0]) {
        hotswap_pocket(include_led = true);
      }
    }
  }
}

// ============================================================================
// ENCODER MOUNT (EC11 ROTARY)
// ============================================================================

/**
 * Creates space for EC11 encoder mounting.
 */
module encoder_mount() {
  // Shaft clearance hole
  cylinder(h = ENCODER_SHAFT_HEIGHT + 2, d = ENCODER_SHAFT_DIA + 0.5, $fn = 32);
  
  // Footprint mounting holes (2×2 grid, typical EC11)
  hole_spacing = ENCODER_MOUNT_SPACING;
  for (x = [-1, 1]) {
    for (y = [-1, 1]) {
      translate([x * hole_spacing/2, y * hole_spacing/2, -0.5]) {
        cylinder(h = 2, d = 2.2, $fn = 16);  // M2 clearance
      }
    }
  }
}

// ============================================================================
// OLED DISPLAY WINDOW
// ============================================================================

/**
 * Creates recessed window for 0.91" OLED display with acrylic mounting.
 */
module oled_display_window() {
  rectangular_pocket(
    width = OLED_WINDOW_WIDTH,
    depth = OLED_WINDOW_HEIGHT,
    height = OLED_WINDOW_DEPTH + 1,
    radius = 2,
    center = true
  );
}

// ============================================================================
// TENT ANGLE CALCULATION
// ============================================================================

/**
 * Returns the Z offset for a point at distance Y from origin,
 * accounting for tent angle (sloped case).
 */
function tent_z_offset(y_pos = 0, angle = TENT_ANGLE) = 
  y_pos * tan(angle);

// ============================================================================
// DACTYL CONTOUR FUNCTION
// ============================================================================

/**
 * Calculates Y offset for a key at row index, creating curved Dactyl profile.
 * 
 * Parameters:
 *   row - Row index (0 = bottom, higher = more offset)
 *   per_row_offset - Offset per row (typically 7.5mm)
 */
function dactyl_row_offset(row = 0, per_row_offset = ROW_OFFSET_PER_ROW) =
  row * per_row_offset;

/**
 * Calculates X offset for a key at column index.
 */
function dactyl_col_offset(col = 0, per_col_offset = COL_OFFSET_PER_COL) =
  col * per_col_offset;

// ============================================================================
// HELPER: TEST GEOMETRY
// ============================================================================

/**
 * Uncomment below to test individual utility functions.
 */

// Test: Rounded box
// rounded_box([100, 100, 50], radius = 5, center = true);

// Test: Hotswap pocket
// hotswap_pocket(include_led = true);

// Test: Battery pocket
// battery_pocket(center = true);

// Test: Key matrix grid
// key_matrix_grid(cols = 5, rows = 4, spacing = KEY_SPACING);
