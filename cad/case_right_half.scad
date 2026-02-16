/**
 * ModularSplitKeyboard - Right Half Case
 * 
 * Mirror of the left half with additional docking interface:
 * - Same outer geometry (mirrored)
 * - Docking face: 4× magnet pockets + 4× pogo pin receptors
 * - Daisy-chain connectors (pogo pin receptors for right-to-tenkey link)
 * - Side panel slot for removable battery access
 * 
 * This is the right-hand side of the keyboard.
 * 
 * Material: CF Nylon (3D printed)
 * OpenSCAD Version: 2021.01+
 */

include <Parameters.scad>;
use <Utilities.scad>;

// ============================================================================
// MAIN RIGHT HALF CASE
// ============================================================================

module case_right_half() {
  difference() {
    // Outer shell (mirrored from left)
    case_outer_shell_right();
    
    // Internal cavity (PCB, battery, ribs)
    case_internal_cavity_right();
    
    // Switch hotswap pockets (58 switches, mirrored)
    hotswap_switch_array_right();
    
    // USB-C recess at rear
    usb_recess_rear_right();
    
    // Vent holes (4x at corners)
    ventilation_holes_right();
    
    // Side panel slot (for removable battery access)
    battery_access_slot_right();
    
    // Pogo pin receptors (for electrical daisy-chain connection to tenkey)
    pogo_pin_receptors();
  }
  
  // Internal structural elements
  internal_ribs_right();
  pcb_mounting_posts_right();
}

// ============================================================================
// OUTER SHELL GEOMETRY (RIGHT HALF - MIRRORED)
// ============================================================================

/**
 * Creates the main outer shell for the right half.
 * Mirrored version of left half with docking interface.
 */
module case_outer_shell_right() {
  mirror([1, 0, 0]) {
    // Mirror the left half design
    hull() {
      // Rear edge (high, 40mm)
      translate([0, 0, CASE_HEIGHT_REAR]) {
        cube([CASE_WIDTH, CASE_WALL_THICKNESS, CASE_WALL_THICKNESS], center = true);
      }
      
      // Front edge (low, 25mm)
      translate([0, CASE_DEPTH - CASE_WALL_THICKNESS, CASE_HEIGHT_FRONT]) {
        cube([CASE_WIDTH, CASE_WALL_THICKNESS, CASE_WALL_THICKNESS], center = true);
      }
      
      // Bottom rear
      translate([0, 0, 0]) {
        cube([CASE_WIDTH, CASE_WALL_THICKNESS, 1], center = true);
      }
      
      // Bottom front
      translate([0, CASE_DEPTH - CASE_WALL_THICKNESS, 0]) {
        cube([CASE_WIDTH, CASE_WALL_THICKNESS, 1], center = true);
      }
      
      // Left side (docking interface side)
      translate([-CASE_WIDTH/2, CASE_DEPTH/2, CASE_HEIGHT_REAR/2]) {
        cube([CASE_WALL_THICKNESS, CASE_DEPTH, CASE_HEIGHT_REAR], center = true);
      }
      
      // Right side (external wall)
      translate([CASE_WIDTH/2, CASE_DEPTH/2, CASE_HEIGHT_REAR/2]) {
        cube([CASE_WALL_THICKNESS, CASE_DEPTH, CASE_HEIGHT_REAR], center = true);
      }
      
      // Bottom plate (flat)
      translate([0, CASE_DEPTH/2, 0]) {
        cube([CASE_WIDTH, CASE_DEPTH, CASE_WALL_THICKNESS], center = true);
      }
    }
  }
  
  // Top surface (sloped for keyboard angle)
  sloped_top_surface_right();
}

/**
 * Creates the sloped top surface for the right half.
 */
module sloped_top_surface_right() {
  mirror([1, 0, 0]) {
    for (row = [0:ROWS-1]) {
      for (col = [0:COLS_PER_ROW[row]-1]) {
        x_pos = (col - COLS_PER_ROW[row]/2) * KEY_SPACING + 2;
        y_pos = row * KEY_SPACING;
        z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
        
        translate([x_pos, y_pos, z_pos]) {
          cube([KEY_SPACING - 1, KEY_SPACING - 1, 3], center = true);
        }
      }
    }
  }
}

// ============================================================================
// INTERNAL CAVITY (PCB MOUNTING AREA - RIGHT)
// ============================================================================

/**
 * Subtractive cavity for PCB, battery, and components (right half).
 */
module case_internal_cavity_right() {
  mirror([1, 0, 0]) {
    cavity_width = BOARD_WIDTH;
    cavity_depth = BOARD_DEPTH;
    cavity_height = PCB_CAVITY_HEIGHT;
    
    translate([0, CASE_WALL_THICKNESS, CASE_WALL_THICKNESS]) {
      rounded_box(
        size = [cavity_width, cavity_depth, cavity_height + 2],
        radius = 3,
        center = false
      );
    }
    
    // Battery pocket (removable compartment)
    battery_pocket_cavity_right();
    
    // Hall sensor magnet pocket
    translate([CASE_WIDTH/2 - 8, CASE_DEPTH/2, CASE_WALL_THICKNESS]) {
      circular_pocket(
        diameter = MAGNET_POCKET_DIA,
        depth = MAGNET_POCKET_DEPTH,
        center_z = false
      );
    }
  }
}

/**
 * Creates the recessed battery pocket area (right half).
 */
module battery_pocket_cavity_right() {
  mirror([1, 0, 0]) {
    translate([0, CASE_DEPTH - BATTERY_DEPTH/2 - CASE_WALL_THICKNESS, CASE_WALL_THICKNESS + 2]) {
      rounded_box(
        size = [BATTERY_WIDTH, BATTERY_DEPTH, BATTERY_HEIGHT + 1],
        radius = 3,
        center = true
      );
    }
  }
}

// ============================================================================
// HOTSWAP SWITCH POCKETS (KEY ARRAY - RIGHT)
// ============================================================================

/**
 * Generates 58 switch pockets (right half, mirrored layout).
 */
module hotswap_switch_array_right() {
  mirror([1, 0, 0]) {
    // Row 1 (top)
    row1_count = 11;
    for (col = [0:row1_count-1]) {
      x_pos = (col - row1_count/2) * KEY_SPACING + 2;
      y_pos = 0 * KEY_SPACING;
      z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
      translate([x_pos, y_pos, z_pos]) {
        hotswap_pocket(include_led = true, z_pos = 0);
      }
    }
    
    // Row 2
    row2_count = 10;
    for (col = [0:row2_count-1]) {
      x_pos = (col - row2_count/2) * KEY_SPACING + 5.5;
      y_pos = 1 * KEY_SPACING;
      z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
      translate([x_pos, y_pos, z_pos]) {
        hotswap_pocket(include_led = true, z_pos = 0);
      }
    }
    
    // Row 3 (home row)
    row3_count = 10;
    for (col = [0:row3_count-1]) {
      x_pos = (col - row3_count/2) * KEY_SPACING + 2.75;
      y_pos = 2 * KEY_SPACING;
      z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
      translate([x_pos, y_pos, z_pos]) {
        hotswap_pocket(include_led = true, z_pos = 0);
      }
    }
    
    // Row 4 (bottom)
    row4_count = 9;
    for (col = [0:row4_count-1]) {
      x_pos = (col - row4_count/2) * KEY_SPACING;
      y_pos = 3 * KEY_SPACING;
      z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
      translate([x_pos, y_pos, z_pos]) {
        hotswap_pocket(include_led = true, z_pos = 0);
      }
    }
    
    // Thumb cluster
    thumb_x_offset = 15;
    thumb_y_pos = 4.5 * KEY_SPACING;
    z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - thumb_y_pos) * tan(TENT_ANGLE);
    
    translate([-thumb_x_offset, thumb_y_pos, z_pos]) {
      hotswap_pocket(include_led = true, z_pos = 0);
    }
    translate([thumb_x_offset, thumb_y_pos, z_pos]) {
      hotswap_pocket(include_led = true, z_pos = 0);
    }
  }
}

// ============================================================================
// USB-C RECESS (REAR CONNECTOR - RIGHT)
// ============================================================================

/**
 * Creates recessed pocket at rear center for USB-C (right half).
 */
module usb_recess_rear_right() {
  mirror([1, 0, 0]) {
    translate([0, CASE_DEPTH - 2, CASE_HEIGHT_REAR]) {
      rectangular_pocket(
        width = USB_RECESS_WIDTH,
        depth = USB_RECESS_HEIGHT,
        height = USB_RECESS_DEPTH + 2,
        radius = 0.5,
        center = true
      );
    }
  }
}

// ============================================================================
// VENTILATION HOLES (RIGHT)
// ============================================================================

/**
 * Creates 4 vent holes at bottom corners (right half).
 */
module ventilation_holes_right() {
  mirror([1, 0, 0]) {
    vent_positions = [
      [15, 15],
      [CASE_WIDTH - 15, 15],
      [15, CASE_DEPTH - 15],
      [CASE_WIDTH - 15, CASE_DEPTH - 15]
    ];
    
    for (pos = vent_positions) {
      translate([pos[0] - CASE_WIDTH/2, pos[1], -1]) {
        cylinder(h = CASE_WALL_THICKNESS + 2, d = VENT_HOLE_DIA, $fn = 16);
      }
    }
  }
}

// ============================================================================
// BATTERY ACCESS PANEL SLOT (RIGHT)
// ============================================================================

/**
 * Creates slot on the left side for removable battery access panel (right half).
 */
module battery_access_slot_right() {
  mirror([1, 0, 0]) {
    slot_y = CASE_DEPTH - 25;
    slot_z = CASE_WALL_THICKNESS + 3;
    
    translate([CASE_WIDTH/2 - 1, slot_y, slot_z]) {
      cube([PANEL_SLOT_WIDTH + 2, 40, PANEL_SLOT_DEPTH + 1], center = true);
    }
  }
}

// ============================================================================
// POGO PIN RECEPTORS (FOR DAISY-CHAIN CONNECTION)
// ============================================================================

/**
 * Creates 4 pogo pin receptors on left docking face for electrical connection
 * to the tenkey module. These receive pogo pins from left half.
 */
module pogo_pin_receptors() {
  // 4 receptor pockets (2×2 grid) on left side (docking face)
  receptor_x_offset = 25;
  receptor_y_offset = 20;
  
  receptor_positions = [
    [-receptor_x_offset, -receptor_y_offset],
    [receptor_x_offset, -receptor_y_offset],
    [-receptor_x_offset, receptor_y_offset],
    [receptor_x_offset, receptor_y_offset]
  ];
  
  for (pos = receptor_positions) {
    translate([-CASE_WIDTH/2 + 1, CASE_DEPTH/2 + pos[0], CASE_HEIGHT_REAR/2 + pos[1]]) {
      // Slightly larger than pogo pin diameter for smooth insertion
      cylinder(h = RECEPTOR_DEPTH + 1, d = RECEPTOR_DIA, $fn = 16);
    }
  }
  
  // Guide walls for pogo pins (thin walls to keep pins aligned)
  for (pos = receptor_positions) {
    translate([-CASE_WIDTH/2 + 1.5, CASE_DEPTH/2 + pos[0], CASE_HEIGHT_REAR/2 + pos[1]]) {
      cube([1, 8, 8], center = true);  // Thin wall for alignment
    }
  }
}

// ============================================================================
// DOCKING MAGNET POCKETS (FOR ALIGNMENT)
// ============================================================================

/**
 * Creates magnet pockets on the left docking face (left side external).
 * These hold magnets that align the two halves when docked.
 */
module docking_magnet_pockets_right() {
  // 4 magnet pockets (2×2 grid) on left external face
  magnet_x_offset = 25;
  magnet_y_offset = 20;
  
  magnet_positions = [
    [-magnet_x_offset, -magnet_y_offset],
    [magnet_x_offset, -magnet_y_offset],
    [-magnet_x_offset, magnet_y_offset],
    [magnet_x_offset, magnet_y_offset]
  ];
  
  for (pos = magnet_positions) {
    translate([-CASE_WIDTH/2 + 1, CASE_DEPTH/2 + pos[0], CASE_HEIGHT_REAR/2 + pos[1]]) {
      circular_pocket(
        diameter = DOCKING_MAGNET_DIA + 0.2,
        depth = DOCKING_MAGNET_DEPTH + 0.2,
        center_z = true
      );
    }
  }
}

// ============================================================================
// INTERNAL REINFORCEMENT RIBS (RIGHT)
// ============================================================================

/**
 * Adds structural ribs inside the cavity (right half).
 */
module internal_ribs_right() {
  mirror([1, 0, 0]) {
    cavity_x = BOARD_WIDTH - 10;
    cavity_y = BOARD_DEPTH - 10;
    
    // Horizontal ribs
    for (i = [0:cavity_y/RIB_SPACING]) {
      y_pos = CASE_WALL_THICKNESS + 5 + (i * RIB_SPACING);
      if (y_pos < CASE_DEPTH - 10) {
        translate([0, y_pos, CASE_WALL_THICKNESS]) {
          reinforcement_rib(
            width = cavity_x,
            height = RIB_HEIGHT,
            depth = RIB_THICKNESS
          );
        }
      }
    }
    
    // Vertical ribs
    for (i = [0:cavity_x/RIB_SPACING]) {
      x_pos = -cavity_x/2 + 5 + (i * RIB_SPACING);
      if (x_pos < cavity_x/2) {
        translate([x_pos, CASE_WALL_THICKNESS + 5, CASE_WALL_THICKNESS]) {
          reinforcement_rib(
            width = RIB_THICKNESS,
            height = RIB_HEIGHT,
            depth = cavity_y
          );
        }
      }
    }
  }
}

// ============================================================================
// PCB MOUNTING POSTS (RIGHT)
// ============================================================================

/**
 * Creates 4 mounting posts for M2 brass inserts (right half).
 */
module pcb_mounting_posts_right() {
  mirror([1, 0, 0]) {
    post_spacing_x = 85;
    post_spacing_y = 75;
    post_z = CASE_WALL_THICKNESS;
    
    mount_positions = [
      [-post_spacing_x/2, -post_spacing_y/2],
      [post_spacing_x/2, -post_spacing_y/2],
      [-post_spacing_x/2, post_spacing_y/2],
      [post_spacing_x/2, post_spacing_y/2]
    ];
    
    for (pos = mount_positions) {
      translate([pos[0], CASE_WALL_THICKNESS + BOARD_DEPTH/2 + pos[1], post_z + 2]) {
        cylinder(h = BRASS_INSERT_DEPTH + 1, d = BRASS_INSERT_DIA, $fn = 16);
      }
    }
  }
}

// ============================================================================
// ASSEMBLY & RENDER
// ============================================================================

// Main case half (right, solid body for 3D printing)
case_right_half();

// Optional: Show internal structures
// %case_internal_cavity_right();
// %internal_ribs_right();
// %pcb_mounting_posts_right();
// %docking_magnet_pockets_right();

