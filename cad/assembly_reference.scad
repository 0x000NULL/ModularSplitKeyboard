/**
 * ModularSplitKeyboard - Full Assembly Reference
 * 
 * Complete visualization of the keyboard assembly including:
 * - Left half case + PCB + plate + battery
 * - Right half case + PCB + plate + battery
 * - Tenkey module case + PCB + OLED
 * - Magnetic docking interface
 * - Pogo pin connections (daisy-chain)
 * - Mounting fasteners
 * 
 * This is a reference model for understanding the complete system.
 * Not intended for 3D printing (use individual case models instead).
 * 
 * Rendering: F6 for preview, F5 for final
 * Exploded view: Uncomment and adjust translate() calls below
 * 
 * OpenSCAD Version: 2021.01+
 */

include <Parameters.scad>;
use <Utilities.scad>;
use <case_left_half.scad>;
use <case_right_half.scad>;
use <case_tenkey.scad>;
use <plate_left.scad>;

// ============================================================================
// REFERENCE COMPONENTS (SIMPLIFIED GEOMETRY)
// ============================================================================

/**
 * Simplified PCB model (for visualization only).
 * Actual PCB dimensions from PCB_SPECIFICATION.md
 */
module pcb_left() {
  translate([0, 0, CASE_WALL_THICKNESS + PCB_CAVITY_HEIGHT - 1]) {
    // Main board (1.6mm thick, FR-4)
    rounded_box(
      size = [BOARD_WIDTH - 2, BOARD_DEPTH - 2, 1.6],
      radius = 3,
      center = false
    );
    
    // Component area (visual representation)
    translate([0, 5, 1.6]) {
      cube([BOARD_WIDTH - 4, BOARD_DEPTH - 10, 3], center = false);
    }
  }
}

/**
 * Simplified battery model.
 */
module battery_cell() {
  // 18650 cell: 18mm dia × 65mm tall
  translate([0, 0, CASE_WALL_THICKNESS + 2]) {
    cylinder(h = BATTERY_HEIGHT, d = 18, $fn = 32);
  }
}

/**
 * Simplified aluminum plate model.
 */
module aluminum_plate() {
  translate([0, 0, CASE_WALL_THICKNESS + PCB_CAVITY_HEIGHT]) {
    plate_left();
  }
}

/**
 * Simplified switch model (for visualization).
 */
module switch_simplified() {
  // Cherry MX-style switch outline
  color([0.2, 0.2, 0.2]) {
    cube([13.5, 13.5, 11], center = true);
  }
}

/**
 * Simplified keycap model.
 */
module keycap_simplified() {
  color([0.3, 0.3, 0.3]) {
    translate([0, 0, 5.5]) {
      cube([12, 12, 8], center = true);
    }
  }
}

/**
 * Neodymium magnet (visualization).
 */
module neodymium_magnet() {
  color([0.8, 0.2, 0.2]) {
    cylinder(h = DOCKING_MAGNET_DEPTH, d = DOCKING_MAGNET_DIA, $fn = 32);
  }
}

/**
 * Pogo pin (visualization).
 */
module pogo_pin() {
  color([0.7, 0.7, 0.0]) {
    cylinder(h = 5, d = POGO_PIN_DIA, $fn = 16);
  }
}

/**
 * M2 brass insert (visualization).
 */
module brass_insert() {
  color([0.9, 0.8, 0.3]) {
    cylinder(h = BRASS_INSERT_DEPTH, d = BRASS_INSERT_DIA, $fn = 16);
  }
}

/**
 * M2 mounting screw.
 */
module mounting_screw() {
  color([0.7, 0.7, 0.7]) {
    cylinder(h = SCREW_LENGTH, d = 2, $fn = 12);
    // Head
    translate([0, 0, SCREW_LENGTH]) {
      cylinder(h = 1.5, d = 3.5, $fn = 12);
    }
  }
}

// ============================================================================
// COMPLETE LEFT HALF ASSEMBLY
// ============================================================================

module assembly_left_half() {
  // Case
  case_left_half();
  
  // Aluminum plate
  aluminum_plate();
  
  // PCB
  pcb_left();
  
  // Battery
  battery_cell();
  
  // Switches + keycaps (visualization sample)
  sample_switches_left();
  
  // Hardware
  hardware_left_half();
}

/**
 * Sample switches for visualization (not all 58).
 */
module sample_switches_left() {
  // Show a few switches to understand layout
  for (i = [0:3]) {
    x_pos = (i - 1.5) * KEY_SPACING;
    for (j = [0:2]) {
      y_pos = j * KEY_SPACING;
      z_base = CASE_WALL_THICKNESS + PCB_CAVITY_HEIGHT + PLATE_THICKNESS;
      z_pos = CASE_HEIGHT_FRONT + (CASE_DEPTH - y_pos) * tan(TENT_ANGLE);
      
      translate([x_pos, y_pos, z_pos]) {
        color([0.15, 0.15, 0.15], 0.6) {
          switch_simplified();
        }
        color([0.25, 0.25, 0.25], 0.8) {
          keycap_simplified();
        }
      }
    }
  }
}

/**
 * Hardware assembly for left half.
 */
module hardware_left_half() {
  // Brass inserts (4× PCB mounting)
  post_spacing_x = 85;
  post_spacing_y = 75;
  
  mount_positions = [
    [-post_spacing_x/2, -post_spacing_y/2],
    [post_spacing_x/2, -post_spacing_y/2],
    [-post_spacing_x/2, post_spacing_y/2],
    [post_spacing_x/2, post_spacing_y/2]
  ];
  
  for (pos = mount_positions) {
    translate([pos[0], CASE_WALL_THICKNESS + BOARD_DEPTH/2 + pos[1], CASE_WALL_THICKNESS + 2]) {
      brass_insert();
      translate([0, 0, BRASS_INSERT_DEPTH]) {
        mounting_screw();
      }
    }
  }
  
  // Magnets (docking interface on right edge - shown as reference)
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
      neodymium_magnet();
    }
  }
}

// ============================================================================
// COMPLETE RIGHT HALF ASSEMBLY
// ============================================================================

module assembly_right_half() {
  // Mirror on X axis
  mirror([1, 0, 0]) {
    // Case
    case_right_half();
    
    // Aluminum plate
    aluminum_plate();
    
    // PCB
    pcb_left();
    
    // Battery
    battery_cell();
    
    // Sample switches
    sample_switches_left();
    
    // Hardware
    hardware_left_half();
  }
}

// ============================================================================
// TENKEY ASSEMBLY
// ============================================================================

module assembly_tenkey() {
  // Position tenkey to the right of the main keyboard
  translate([CASE_WIDTH + TENKEY_WIDTH + 20, 0, 0]) {
    // Case
    case_tenkey();
    
    // PCB
    translate([0, 0, CASE_WALL_THICKNESS]) {
      color([0.0, 0.3, 0.8], 0.5) {
        rounded_box(
          size = [TENKEY_WIDTH - 6, TENKEY_DEPTH - 6, 1.6],
          radius = 2,
          center = true
        );
      }
    }
    
    // Battery
    translate([0, TENKEY_DEPTH - 25, CASE_WALL_THICKNESS + 2]) {
      battery_cell();
    }
    
    // OLED display (on top)
    translate([0, TENKEY_DEPTH/4, 22]) {
      color([0.1, 0.1, 0.15]) {
        cube([OLED_WINDOW_WIDTH - 2, OLED_WINDOW_HEIGHT - 2, 2], center = true);
      }
    }
    
    // Encoder knob (top-right)
    translate([(TENKEY_COLS - 1.5) * KEY_SPACING, TENKEY_DEPTH/2 - 1.5 * KEY_SPACING, 24]) {
      color([0.4, 0.4, 0.4]) {
        cylinder(h = 8, d = 16, $fn = 32);
      }
    }
    
    // Sample switches in tenkey grid
    for (row = [0:1]) {
      for (col = [0:3]) {
        x_pos = (col - 2) * KEY_SPACING;
        y_pos = row * KEY_SPACING;
        z_pos = 15 + (TENKEY_DEPTH - y_pos - TENKEY_DEPTH/2) * tan(TENT_ANGLE);
        
        if (!(row == 0 && col == 4)) {  // Skip encoder position
          translate([x_pos, TENKEY_DEPTH/2 + y_pos - TENKEY_DEPTH/2, z_pos]) {
            color([0.15, 0.15, 0.15], 0.6) {
              switch_simplified();
            }
            color([0.25, 0.25, 0.25], 0.8) {
              keycap_simplified();
            }
          }
        }
      }
    }
  }
}

// ============================================================================
// DOCKING INTERFACE VISUALIZATION
// ============================================================================

/**
 * Shows magnetic docking and pogo pin connections.
 */
module docking_visualization() {
  // Magnets on left half (right edge)
  magnet_positions = [
    [-25, -20],
    [25, -20],
    [-25, 20],
    [25, 20]
  ];
  
  // Show docking interaction
  color([0.8, 0.2, 0.2], 0.3) {
    for (pos = magnet_positions) {
      translate([CASE_WIDTH/2 + 1, CASE_DEPTH/2 + pos[0], CASE_HEIGHT_REAR/2 + pos[1]]) {
        sphere(d = DOCKING_MAGNET_DIA + 1, $fn = 16);
      }
    }
  }
  
  // Pogo pins (daisy-chain from left to right)
  color([0.7, 0.7, 0.0], 0.5) {
    for (pos = magnet_positions) {
      translate([CASE_WIDTH/2 - 2, CASE_DEPTH/2 + pos[0], CASE_HEIGHT_REAR/2 + pos[1]]) {
        cylinder(h = 8, d = 1.5, $fn = 16);
      }
    }
  }
}

// ============================================================================
// FULL KEYBOARD ASSEMBLY (DOCKED)
// ============================================================================

module full_assembly_docked() {
  // Left half at origin
  assembly_left_half();
  
  // Right half (adjacent, docked via magnets)
  translate([CASE_WIDTH + 2, 0, 0]) {
    mirror([1, 0, 0]) {
      assembly_right_half();
    }
  }
  
  // Show docking interface
  docking_visualization();
}

// ============================================================================
// EXPLODED VIEW (OPTIONAL)
// ============================================================================

/**
 * Uncomment and adjust translate() Z offsets to create exploded view.
 * This helps visualize component stacking order.
 */
module exploded_view() {
  // Left half base (at origin)
  assembly_left_half();
  
  // Right half (offset to the right and up)
  translate([CASE_WIDTH + 30, 0, 0]) {
    mirror([1, 0, 0]) {
      assembly_right_half();
    }
  }
  
  // Tenkey (offset to upper right)
  translate([CASE_WIDTH/2 + TENKEY_WIDTH/2 + 10, 30, 0]) {
    assembly_tenkey();
  }
}

// ============================================================================
// RENDER SELECTION
// ============================================================================

// Default: Show full docked assembly
full_assembly_docked();

// Alternative: Show exploded view (uncomment to use)
// exploded_view();

// Alternative: Show individual components
// assembly_left_half();
// translate([CASE_WIDTH + 30, 0, 0]) {
//   mirror([1, 0, 0]) {
//     assembly_right_half();
//   }
// }
// assembly_tenkey();

