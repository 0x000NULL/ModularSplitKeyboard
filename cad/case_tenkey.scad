/**
 * ModularSplitKeyboard - Tenkey Module Case
 * 
 * Standalone 20-key tenkey/numpad with:
 * - 70mm × 60mm × 35mm dimensions
 * - 5×4 key grid (20 keys total)
 * - EC11 rotary encoder (top-right) with custom knob mount
 * - 0.91" OLED display window (top, flush-mounted)
 * - Battery pocket (same as main halves)
 * - USB-C connector (side-mounted for stacking)
 * - 4× M2 PCB mounting holes
 * - Same Dactyl sculpting as main keyboard
 * 
 * Material: CF Nylon (3D printed)
 * OpenSCAD Version: 2021.01+
 */

include <Parameters.scad>;
use <Utilities.scad>;

// ============================================================================
// MAIN TENKEY MODULE CASE
// ============================================================================

module case_tenkey() {
  difference() {
    // Outer shell
    case_shell_tenkey();
    
    // Internal cavity
    cavity_tenkey();
    
    // Switch hotswap pockets (5×4 = 20 keys)
    hotswap_grid_tenkey();
    
    // Encoder mount (top-right)
    encoder_cavity();
    
    // OLED display window (top center)
    oled_window_tenkey();
    
    // USB-C recess (side-mounted for stacking)
    usb_side_recess();
    
    // Vents (2× on sides)
    vents_tenkey();
  }
  
  // Internal structural elements
  internal_ribs_tenkey();
  pcb_mounting_posts_tenkey();
  encoder_mount_structure();
}

// ============================================================================
// OUTER SHELL (TENKEY)
// ============================================================================

/**
 * Creates the compact case shell for tenkey module.
 * Smaller version of main cases with same ergonomic principles.
 */
module case_shell_tenkey() {
  // Main body with tent angle (same 15° as main keyboard)
  hull() {
    // Rear edge (highest)
    translate([0, 0, 25]) {
      cube([TENKEY_WIDTH, CASE_WALL_THICKNESS, CASE_WALL_THICKNESS], center = true);
    }
    
    // Front edge (lowest)
    translate([0, TENKEY_DEPTH - CASE_WALL_THICKNESS, 15]) {
      cube([TENKEY_WIDTH, CASE_WALL_THICKNESS, CASE_WALL_THICKNESS], center = true);
    }
    
    // Bottom rear
    translate([0, 0, 0]) {
      cube([TENKEY_WIDTH, CASE_WALL_THICKNESS, 1], center = true);
    }
    
    // Bottom front
    translate([0, TENKEY_DEPTH - CASE_WALL_THICKNESS, 0]) {
      cube([TENKEY_WIDTH, CASE_WALL_THICKNESS, 1], center = true);
    }
    
    // Left side
    translate([-TENKEY_WIDTH/2, TENKEY_DEPTH/2, 12]) {
      cube([CASE_WALL_THICKNESS, TENKEY_DEPTH, 25], center = true);
    }
    
    // Right side
    translate([TENKEY_WIDTH/2, TENKEY_DEPTH/2, 12]) {
      cube([CASE_WALL_THICKNESS, TENKEY_DEPTH, 25], center = true);
    }
    
    // Bottom plate (flat)
    translate([0, TENKEY_DEPTH/2, 0]) {
      cube([TENKEY_WIDTH, TENKEY_DEPTH, CASE_WALL_THICKNESS], center = true);
    }
  }
  
  // Top surface (sloped for keyboard ergonomics)
  sloped_top_tenkey();
}

/**
 * Creates sloped top surface for tenkey module.
 */
module sloped_top_tenkey() {
  for (row = [0:TENKEY_ROWS-1]) {
    for (col = [0:TENKEY_COLS-1]) {
      x_pos = (col - TENKEY_COLS/2) * KEY_SPACING;
      y_pos = row * KEY_SPACING;
      z_pos = 15 + (TENKEY_DEPTH - y_pos - TENKEY_DEPTH/2) * tan(TENT_ANGLE);
      
      translate([x_pos, TENKEY_DEPTH/2 + y_pos - TENKEY_DEPTH/2, z_pos]) {
        cube([KEY_SPACING - 1, KEY_SPACING - 1, 2], center = true);
      }
    }
  }
}

// ============================================================================
// INTERNAL CAVITY (TENKEY)
// ============================================================================

/**
 * Creates internal cavity for PCB, components, and battery.
 */
module cavity_tenkey() {
  cavity_width = TENKEY_WIDTH - (CASE_WALL_THICKNESS * 2);
  cavity_depth = TENKEY_DEPTH - (CASE_WALL_THICKNESS * 2);
  cavity_height = 8;  // Component clearance (same as main)
  
  translate([0, CASE_WALL_THICKNESS, CASE_WALL_THICKNESS]) {
    rounded_box(
      size = [cavity_width, cavity_depth, cavity_height + 2],
      radius = 2,
      center = false
    );
  }
  
  // Battery pocket (smaller version, at rear)
  battery_pocket_tenkey();
}

/**
 * Battery pocket for tenkey (same specs as main halves).
 */
module battery_pocket_tenkey() {
  translate([0, TENKEY_DEPTH - 25, CASE_WALL_THICKNESS + 2]) {
    rounded_box(
      size = [BATTERY_WIDTH, BATTERY_DEPTH, BATTERY_HEIGHT + 1],
      radius = 3,
      center = true
    );
  }
}

// ============================================================================
// HOTSWAP GRID (5×4 TENKEY LAYOUT)
// ============================================================================

/**
 * Generates 20 hotswap pockets in 5×4 grid.
 */
module hotswap_grid_tenkey() {
  for (row = [0:TENKEY_ROWS-1]) {
    for (col = [0:TENKEY_COLS-1]) {
      x_pos = (col - TENKEY_COLS/2) * KEY_SPACING;
      y_pos = row * KEY_SPACING;
      z_pos = 15 + (TENKEY_DEPTH - y_pos - TENKEY_DEPTH/2) * tan(TENT_ANGLE);
      
      // Skip top-right corner for encoder
      if (!(row == 0 && col == TENKEY_COLS - 1)) {
        translate([x_pos, TENKEY_DEPTH/2 + y_pos - TENKEY_DEPTH/2, z_pos]) {
          hotswap_pocket(include_led = true, z_pos = 0);
        }
      }
    }
  }
}

// ============================================================================
// ENCODER MOUNT (EC11 ROTARY - TOP RIGHT)
// ============================================================================

/**
 * Creates cavity for EC11 rotary encoder in top-right corner.
 */
module encoder_cavity() {
  encoder_x = (TENKEY_COLS - 1.5) * KEY_SPACING;
  encoder_y = TENKEY_DEPTH/2 - 1.5 * KEY_SPACING;
  encoder_z = 15 + (TENKEY_DEPTH - encoder_y - TENKEY_DEPTH/2) * tan(TENT_ANGLE);
  
  translate([encoder_x, encoder_y, encoder_z]) {
    encoder_mount();
  }
}

/**
 * Creates space for EC11 encoder mounting including shaft and footprint holes.
 */
module encoder_mount() {
  // Shaft clearance (6mm diameter, 7mm extension)
  translate([0, 0, 0]) {
    cylinder(h = ENCODER_SHAFT_HEIGHT + 2, d = ENCODER_SHAFT_DIA + 0.5, $fn = 32);
  }
  
  // Mounting hole grid (typical EC11: 15mm spacing)
  hole_spacing = ENCODER_MOUNT_SPACING;
  for (x = [-1, 1]) {
    for (y = [-1, 1]) {
      translate([x * hole_spacing/2, y * hole_spacing/2, -0.5]) {
        cylinder(h = 2, d = 2.2, $fn = 16);  // M2 clearance holes
      }
    }
  }
}

// ============================================================================
// ENCODER MOUNT STRUCTURAL SUPPORT
// ============================================================================

/**
 * Adds internal support structure around encoder mount area.
 */
module encoder_mount_structure() {
  encoder_x = (TENKEY_COLS - 1.5) * KEY_SPACING;
  encoder_y = TENKEY_DEPTH/2 - 1.5 * KEY_SPACING;
  
  translate([encoder_x, encoder_y, CASE_WALL_THICKNESS]) {
    // Ring support around encoder base
    difference() {
      cylinder(h = 8, d = ENCODER_MOUNT_SPACING + 4, $fn = 32);
      cylinder(h = 8, d = ENCODER_MOUNT_SPACING - 4, $fn = 32);
    }
  }
}

// ============================================================================
// OLED DISPLAY WINDOW (FLUSH TOP MOUNT)
// ============================================================================

/**
 * Creates recessed window for 0.91" OLED display (128×32).
 * Mounted flush with top surface, acrylic overlay held by gasket strips.
 */
module oled_window_tenkey() {
  // Window at top-center of case
  oled_x = 0;
  oled_y = TENKEY_DEPTH/4;  // Upper portion, center
  
  translate([oled_x, oled_y, 21]) {
    rectangular_pocket(
      width = OLED_WINDOW_WIDTH,
      depth = OLED_WINDOW_HEIGHT,
      height = OLED_WINDOW_DEPTH + 1,
      radius = 2,
      center = true
    );
  }
}

// ============================================================================
// USB-C RECESS (SIDE-MOUNTED FOR STACKING)
// ============================================================================

/**
 * Creates side-mounted USB-C recess for stacking with main keyboard.
 * Located on right side for easy connection to right half.
 */
module usb_side_recess() {
  // USB-C on right side (middle height)
  translate([TENKEY_WIDTH/2 - 1, TENKEY_DEPTH/2, 12]) {
    rectangular_pocket(
      width = USB_RECESS_HEIGHT,      // Rotated 90° from main
      depth = USB_RECESS_WIDTH,
      height = USB_RECESS_DEPTH + 2,
      radius = 0.5,
      center = true
    );
  }
}

// ============================================================================
// VENTILATION HOLES (TENKEY)
// ============================================================================

/**
 * Creates 2 vent holes on sides for thermal dissipation.
 */
module vents_tenkey() {
  // Left side vent
  translate([-TENKEY_WIDTH/2 - 0.5, TENKEY_DEPTH/2, CASE_WALL_THICKNESS + 3]) {
    cylinder(h = CASE_WALL_THICKNESS + 2, d = 4, $fn = 16);
  }
  
  // Right side vent (offset from USB)
  translate([TENKEY_WIDTH/2 - 8, TENKEY_DEPTH/2 - 15, CASE_WALL_THICKNESS + 3]) {
    cylinder(h = CASE_WALL_THICKNESS + 2, d = 4, $fn = 16);
  }
}

// ============================================================================
// INTERNAL REINFORCEMENT RIBS (TENKEY)
// ============================================================================

/**
 * Adds structural ribs inside the tenkey cavity.
 */
module internal_ribs_tenkey() {
  cavity_x = TENKEY_WIDTH - 10;
  cavity_y = TENKEY_DEPTH - 10;
  
  // Two horizontal ribs (front and rear)
  for (y_offset = [10, -10]) {
    translate([0, TENKEY_DEPTH/2 + y_offset, CASE_WALL_THICKNESS]) {
      reinforcement_rib(
        width = cavity_x,
        height = 4,
        depth = 1.5
      );
    }
  }
  
  // One vertical rib (center)
  translate([0, TENKEY_DEPTH/2, CASE_WALL_THICKNESS]) {
    reinforcement_rib(
      width = 1.5,
      height = 4,
      depth = cavity_y
    );
  }
}

// ============================================================================
// PCB MOUNTING POSTS (TENKEY)
// ============================================================================

/**
 * Creates 4 mounting posts for M2 brass inserts (tenkey PCB).
 * Positioned at standard PCB corners.
 */
module pcb_mounting_posts_tenkey() {
  // 4 corner mounts (smaller spacing for tenkey)
  post_spacing_x = 60;
  post_spacing_y = 50;
  
  mount_positions = [
    [-post_spacing_x/2, -post_spacing_y/2],
    [post_spacing_x/2, -post_spacing_y/2],
    [-post_spacing_x/2, post_spacing_y/2],
    [post_spacing_x/2, post_spacing_y/2]
  ];
  
  for (pos = mount_positions) {
    translate([pos[0], TENKEY_DEPTH/2 + pos[1], CASE_WALL_THICKNESS + 2]) {
      cylinder(h = BRASS_INSERT_DEPTH + 1, d = BRASS_INSERT_DIA, $fn = 16);
    }
  }
}

// ============================================================================
// CUSTOM ENCODER KNOB (OPTIONAL - REFERENCE)
// ============================================================================

/**
 * Optional: Custom POM (Delrin) encoder knob for EC11.
 * This is a reference design; typically would be 3D printed separately.
 */
module encoder_knob() {
  // Knob: 16mm diameter, 8mm tall
  // Knurled surface for grip
  
  difference() {
    // Main body (cylindrical)
    cylinder(h = 8, d = 16, $fn = 64);
    
    // Hex socket for shaft (standard EC11)
    // Actual shaft size varies; check EC11 datasheet
    translate([0, 0, 6]) {
      cylinder(h = 3, d = 6, $fn = 32);
    }
  }
  
  // Knurled surface (simplified as vertical lines)
  // Real knurling would use more complex geometry
  for (angle = [0:15:360]) {
    rotate([0, 0, angle]) {
      translate([8, 0, 0]) {
        cube([1, 0.5, 8], center = true);
      }
    }
  }
}

// ============================================================================
// ASSEMBLY & RENDER
// ============================================================================

// Main tenkey case (solid body for 3D printing)
case_tenkey();

// Optional: Show internal structures
// %cavity_tenkey();
// %internal_ribs_tenkey();
// %pcb_mounting_posts_tenkey();

// Optional: Show custom encoder knob (separate print)
// translate([TENKEY_WIDTH/2 - 8, TENKEY_DEPTH/2 - 8, 20]) {
//   %encoder_knob();
// }

