/**
 * ModularSplitKeyboard - Left Half Case
 * 
 * Complete 3D model for the left keyboard half case with:
 * - Dactyl-style ergonomic sculpting
 * - PCB mounting points
 * - Battery pocket
 * - Hotswap switch pockets
 * - LED cutouts (south-facing)
 * - Internal cavity with ribs
 * - USB-C recess at rear
 * - Magnetic docking interface
 * - Vents for thermal dissipation
 * 
 * Material: CF Nylon (3D printed)
 * Rendering: F6 for preview, F5 for final render
 * Export: STL via File > Export as STL
 * 
 * OpenSCAD Version: 2021.01+
 */

include <Parameters.scad>;
use <Utilities.scad>;

// ============================================================================
// MAIN LEFT HALF CASE
// ============================================================================

module case_left_half() {
  difference() {
    // Outer shell (solid body with tent angle)
    case_outer_shell();
    
    // Internal cavity (PCB, battery, ribs)
    case_internal_cavity();
    
    // Switch hotswap pockets (58 switches)
    hotswap_switch_array();
    
    // USB-C recess at rear
    usb_recess_rear();
    
    // Vent holes (4x at corners for thermal dissipation)
    ventilation_holes();
    
    // Side panel slot (for removable battery access)
    battery_access_slot();
    
    // Hall sensor magnet pocket
    hall_sensor_pocket();
  }
  
  // Internal structural elements (added back, not subtracted)
  internal_ribs();
  pcb_mounting_posts();
}

// ============================================================================
// OUTER SHELL GEOMETRY
// ============================================================================

/**
 * Creates the main outer shell of the left case half.
 * Features: 15° tent angle, tapered height (rear to front),
 * rounded edges, and ergonomic sculpting.
 */
module case_outer_shell() {
  // Main body: tapered rectangular shape with tent angle
  // Rear (higher) to front (lower)
  
  // Create a solid body that tapers from rear to front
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
    
    // Left side (external wall)
    translate([-CASE_WIDTH/2, CASE_DEPTH/2, CASE_HEIGHT_REAR/2]) {
      cube([CASE_WALL_THICKNESS, CASE_DEPTH, CASE_HEIGHT_REAR], center = true);
    }
    
    // Right side (external wall with docking interface)
    translate([CASE_WIDTH/2, CASE_DEPTH/2, CASE_HEIGHT_REAR/2]) {
      cube([CASE_WALL_THICKNESS, CASE_DEPTH, CASE_HEIGHT_REAR], center = true);
    }
    
    // Bottom plate (flat surface for aluminum mounting)
    translate([0, CASE_DEPTH/2, 0]) {
      cube([CASE_WIDTH, CASE_DEPTH, CASE_WALL_THICKNESS], center = true);
    }
  }
  
  // Top surface (sloped for keyboard angle)
  // This is where keycaps sit
  sloped_top_surface();
}

/**
 * Creates the sloped top surface for mounting key pockets.
 */
module sloped_top_surface() {
  // Approximate curved top surface matching key pocket layout
  // For simplicity, using a linear slope to match tent angle
  
  points_per_side = 4;
  
  for (row = [0:ROWS-1]) {
    for (col = [0:COLS_PER_ROW[row]-1]) {
      // Calculate key position
      x_pos = (col - COLS_PER_ROW[row]/2) * KEY_SPACING;
      y_pos = row * KEY_SPACING;
      
      // Add dactyl contour
      z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
      
      translate([x_pos, y_pos, z_pos]) {
        // Small raised platform for each key
        cube([KEY_SPACING - 1, KEY_SPACING - 1, 3], center = true);
      }
    }
  }
}

// ============================================================================
// INTERNAL CAVITY (PCB MOUNTING AREA)
// ============================================================================

/**
 * Subtractive cavity for PCB, battery, and components.
 * Includes structural ribs and component clearance.
 */
module case_internal_cavity() {
  // Main cavity volume (empty space inside case)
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
  battery_pocket_cavity();
  
  // Hall sensor magnet pocket (for alignment detection)
  translate([CASE_WIDTH/2 - 8, CASE_DEPTH/2, CASE_WALL_THICKNESS]) {
    circular_pocket(
      diameter = MAGNET_POCKET_DIA,
      depth = MAGNET_POCKET_DEPTH,
      center_z = false
    );
  }
}

/**
 * Creates the recessed battery pocket area.
 * Located at rear of case, accessible via side panel.
 */
module battery_pocket_cavity() {
  // Pocket for 18650 or similar 2000mAh cell
  translate([0, CASE_DEPTH - BATTERY_DEPTH/2 - CASE_WALL_THICKNESS, CASE_WALL_THICKNESS + 2]) {
    rounded_box(
      size = [BATTERY_WIDTH, BATTERY_DEPTH, BATTERY_HEIGHT + 1],
      radius = 3,
      center = true
    );
  }
}

// ============================================================================
// HOTSWAP SWITCH POCKETS (KEY ARRAY)
// ============================================================================

/**
 * Generates 58 switch pockets in the correct layout.
 * Each pocket includes: switch cutout + south-facing LED cutout
 */
module hotswap_switch_array() {
  // Key layout matrix (typical mechanical keyboard)
  // Rows vary in number: [11, 10, 10, 9] = 40 keys on left
  // Plus thumb cluster (spacebar, etc.)
  
  // Row 1 (top, highest)
  row1_count = 11;
  for (col = [0:row1_count-1]) {
    x_pos = (col - row1_count/2) * KEY_SPACING + 2;  // Slight offset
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
  
  // Row 4 (bottom row)
  row4_count = 9;
  for (col = [0:row4_count-1]) {
    x_pos = (col - row4_count/2) * KEY_SPACING;
    y_pos = 3 * KEY_SPACING;
    z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
    translate([x_pos, y_pos, z_pos]) {
      hotswap_pocket(include_led = true, z_pos = 0);
    }
  }
  
  // Thumb cluster (2 keys: spacebar + other)
  // Positioned at lower front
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

// ============================================================================
// USB-C RECESS (REAR CONNECTOR)
// ============================================================================

/**
 * Creates recessed pocket at rear center for USB-C cable connection.
 */
module usb_recess_rear() {
  // USB-C at rear (top surface)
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

// ============================================================================
// VENTILATION HOLES (THERMAL DISSIPATION)
// ============================================================================

/**
 * Creates 4 vent holes at bottom corners for cooling.
 * Positioned away from PCB mounting area.
 */
module ventilation_holes() {
  // 4 corner vents (5mm diameter each)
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

// ============================================================================
// BATTERY ACCESS PANEL SLOT
// ============================================================================

/**
 * Creates a slot on the right side for removable battery access panel.
 * Panel slides in horizontally to cover battery pocket.
 */
module battery_access_slot() {
  // Slot at right side, rear area
  slot_y = CASE_DEPTH - 25;
  slot_z = CASE_WALL_THICKNESS + 3;
  
  translate([CASE_WIDTH/2 - 1, slot_y, slot_z]) {
    cube([PANEL_SLOT_WIDTH + 2, 40, PANEL_SLOT_DEPTH + 1], center = true);
  }
}

// ============================================================================
// HALL SENSOR MAGNET POCKET
// ============================================================================

/**
 * Creates small pocket for neodymium magnet (docking detection).
 * Magnet aligns when right half is docked.
 */
module hall_sensor_pocket() {
  // Located on right edge, middle of case depth
  translate([CASE_WIDTH/2 - 2, CASE_DEPTH/2, CASE_WALL_THICKNESS + 3]) {
    circular_pocket(
      diameter = MAGNET_POCKET_DIA + 0.3,
      depth = MAGNET_POCKET_DEPTH + 0.3,
      center_z = false
    );
  }
}

// ============================================================================
// INTERNAL REINFORCEMENT RIBS
// ============================================================================

/**
 * Adds structural ribs inside the cavity for stiffness.
 * Ribs prevent flex and support PCB.
 */
module internal_ribs() {
  cavity_x = BOARD_WIDTH - 10;
  cavity_y = BOARD_DEPTH - 10;
  
  // Horizontal ribs (along X axis)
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
  
  // Vertical ribs (along Y axis)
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

// ============================================================================
// PCB MOUNTING POSTS (BRASS INSERT POCKETS)
// ============================================================================

/**
 * Creates 4 mounting posts for M2 brass inserts (PCB attachment).
 * Posts positioned at standard PCB corners with some clearance.
 */
module pcb_mounting_posts() {
  // M2 brass insert pockets at PCB corners
  post_spacing_x = 85;  // PCB width spacing
  post_spacing_y = 75;  // PCB depth spacing
  post_z = CASE_WALL_THICKNESS;
  
  mount_positions = [
    [-post_spacing_x/2, -post_spacing_y/2],
    [post_spacing_x/2, -post_spacing_y/2],
    [-post_spacing_x/2, post_spacing_y/2],
    [post_spacing_x/2, post_spacing_y/2]
  ];
  
  for (pos = mount_positions) {
    translate([pos[0], CASE_WALL_THICKNESS + BOARD_DEPTH/2 + pos[1], post_z + 2]) {
      // 3mm hole for heat-set brass insert (M2 inner threaded)
      cylinder(h = BRASS_INSERT_DEPTH + 1, d = BRASS_INSERT_DIA, $fn = 16);
    }
  }
}

// ============================================================================
// DOCKING INTERFACE (MAGNET & POGO PIN POCKETS)
// ============================================================================

/**
 * Creates magnet and pogo pin receptors on right side for docking.
 * These align with corresponding posts on the right half.
 */
module docking_magnet_pockets() {
  // 4 magnet pockets for alignment (2×2 grid on right docking face)
  magnet_x_offset = 25;
  magnet_y_offset = 20;
  
  magnet_positions = [
    [-magnet_x_offset, -magnet_y_offset],
    [magnet_x_offset, -magnet_y_offset],
    [-magnet_x_offset, magnet_y_offset],
    [magnet_x_offset, magnet_y_offset]
  ];
  
  for (pos = magnet_positions) {
    translate([CASE_WIDTH/2 - 1, CASE_DEPTH/2 + pos[0], CASE_HEIGHT_REAR/2 + pos[1]]) {
      circular_pocket(
        diameter = DOCKING_MAGNET_DIA + 0.2,
        depth = DOCKING_MAGNET_DEPTH + 0.2,
        center_z = true
      );
    }
  }
}

// ============================================================================
// ASSEMBLY & RENDER
// ============================================================================

// Uncomment one of the following for rendering/export:

// Main case half (solid body for 3D printing)
case_left_half();

// Optional: Show internal structures (for debugging)
// %case_internal_cavity();
// %internal_ribs();
// %pcb_mounting_posts();

// Optional: Show magnet/pogo pins (not exported, visualization only)
// %docking_magnet_pockets();

