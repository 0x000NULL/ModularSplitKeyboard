/**
 * ModularSplitKeyboard - Aluminum Plate (CNC Reference)
 * 
 * Aluminum 6061-T6 switch plate for the main keyboard halves.
 * This is a reference design for CNC machining/laser cutting.
 * 
 * Specifications:
 * - Material: Aluminum 6061-T6
 * - Thickness: 1.5mm
 * - Finish: Black anodize (matte)
 * - Cutouts: 58 switch pockets + 58 south-facing LED holes
 * - Mounting: 4× M2 clearance holes (corner)
 * - Weight: ~80g per half
 * 
 * Manufacturing:
 * - CNC from solid billet or waterjet from sheet
 * - Post-process: Anodize, clean, quality check
 * 
 * OpenSCAD Version: 2021.01+
 */

include <Parameters.scad>;
use <Utilities.scad>;

// ============================================================================
// ALUMINUM PLATE (LEFT HALF) - CNC REFERENCE
// ============================================================================

module plate_left() {
  difference() {
    // Solid aluminum base plate
    plate_base();
    
    // Switch cutouts (58 pockets)
    switch_cutouts_plate();
    
    // LED south-facing cutouts (58)
    led_cutouts_plate();
    
    // Cable management hole (rear, 5mm dia)
    cable_hole();
    
    // Mounting holes (4× corner M2 clearance)
    mounting_holes_plate();
  }
}

// ============================================================================
// PLATE BASE GEOMETRY
// ============================================================================

/**
 * Creates the solid aluminum base plate.
 * Rectangular with rounded corners and 2mm border around PCB area.
 */
module plate_base() {
  plate_width = CASE_WIDTH - PLATE_BORDER;
  plate_depth = CASE_DEPTH - PLATE_BORDER;
  
  rounded_box(
    size = [plate_width, plate_depth, PLATE_THICKNESS],
    radius = 3,
    center = true
  );
}

// ============================================================================
// SWITCH CUTOUTS (58 POCKETS)
// ============================================================================

/**
 * CNC cutouts for Kailh 5-pin hotswap sockets (4.6×4.6mm each).
 * Matches the switch pocket array from the case.
 */
module switch_cutouts_plate() {
  // Same layout as hotswap_switch_array in case design
  
  // Row 1 (top)
  row1_count = 11;
  for (col = [0:row1_count-1]) {
    x_pos = (col - row1_count/2) * KEY_SPACING + 2;
    y_pos = 0 * KEY_SPACING;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_SWITCH_CUTOUT_W,
        depth = PLATE_SWITCH_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.2,
        center = true
      );
    }
  }
  
  // Row 2
  row2_count = 10;
  for (col = [0:row2_count-1]) {
    x_pos = (col - row2_count/2) * KEY_SPACING + 5.5;
    y_pos = 1 * KEY_SPACING;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_SWITCH_CUTOUT_W,
        depth = PLATE_SWITCH_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.2,
        center = true
      );
    }
  }
  
  // Row 3 (home row)
  row3_count = 10;
  for (col = [0:row3_count-1]) {
    x_pos = (col - row3_count/2) * KEY_SPACING + 2.75;
    y_pos = 2 * KEY_SPACING;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_SWITCH_CUTOUT_W,
        depth = PLATE_SWITCH_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.2,
        center = true
      );
    }
  }
  
  // Row 4 (bottom)
  row4_count = 9;
  for (col = [0:row4_count-1]) {
    x_pos = (col - row4_count/2) * KEY_SPACING;
    y_pos = 3 * KEY_SPACING;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_SWITCH_CUTOUT_W,
        depth = PLATE_SWITCH_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.2,
        center = true
      );
    }
  }
  
  // Thumb cluster (2 keys)
  thumb_x_offset = 15;
  thumb_y_pos = 4.5 * KEY_SPACING;
  
  translate([-thumb_x_offset, thumb_y_pos, -1]) {
    rectangular_pocket(
      width = PLATE_SWITCH_CUTOUT_W,
      depth = PLATE_SWITCH_CUTOUT_H,
      height = PLATE_THICKNESS + 2,
      radius = 0.2,
      center = true
    );
  }
  
  translate([thumb_x_offset, thumb_y_pos, -1]) {
    rectangular_pocket(
      width = PLATE_SWITCH_CUTOUT_W,
      depth = PLATE_SWITCH_CUTOUT_H,
      height = PLATE_THICKNESS + 2,
      radius = 0.2,
      center = true
    );
  }
}

// ============================================================================
// LED SOUTH-FACING CUTOUTS (58 HOLES)
// ============================================================================

/**
 * CNC cutouts for south-facing LEDs (2.2×2.2mm each).
 * Located below each switch pocket.
 */
module led_cutouts_plate() {
  led_y_offset = SWITCH_POCKET_HEIGHT / 2 + LED_CUTOUT_HEIGHT / 2 + LED_CUTOUT_OFFSET_Y;
  
  // Row 1
  row1_count = 11;
  for (col = [0:row1_count-1]) {
    x_pos = (col - row1_count/2) * KEY_SPACING + 2;
    y_pos = 0 * KEY_SPACING + led_y_offset;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_LED_CUTOUT_W,
        depth = PLATE_LED_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.1,
        center = true
      );
    }
  }
  
  // Row 2
  row2_count = 10;
  for (col = [0:row2_count-1]) {
    x_pos = (col - row2_count/2) * KEY_SPACING + 5.5;
    y_pos = 1 * KEY_SPACING + led_y_offset;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_LED_CUTOUT_W,
        depth = PLATE_LED_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.1,
        center = true
      );
    }
  }
  
  // Row 3
  row3_count = 10;
  for (col = [0:row3_count-1]) {
    x_pos = (col - row3_count/2) * KEY_SPACING + 2.75;
    y_pos = 2 * KEY_SPACING + led_y_offset;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_LED_CUTOUT_W,
        depth = PLATE_LED_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.1,
        center = true
      );
    }
  }
  
  // Row 4
  row4_count = 9;
  for (col = [0:row4_count-1]) {
    x_pos = (col - row4_count/2) * KEY_SPACING;
    y_pos = 3 * KEY_SPACING + led_y_offset;
    translate([x_pos, y_pos, -1]) {
      rectangular_pocket(
        width = PLATE_LED_CUTOUT_W,
        depth = PLATE_LED_CUTOUT_H,
        height = PLATE_THICKNESS + 2,
        radius = 0.1,
        center = true
      );
    }
  }
  
  // Thumb cluster LEDs
  thumb_x_offset = 15;
  thumb_y_pos = 4.5 * KEY_SPACING + led_y_offset;
  
  translate([-thumb_x_offset, thumb_y_pos, -1]) {
    rectangular_pocket(
      width = PLATE_LED_CUTOUT_W,
      depth = PLATE_LED_CUTOUT_H,
      height = PLATE_THICKNESS + 2,
      radius = 0.1,
      center = true
    );
  }
  
  translate([thumb_x_offset, thumb_y_pos, -1]) {
    rectangular_pocket(
      width = PLATE_LED_CUTOUT_W,
      depth = PLATE_LED_CUTOUT_H,
      height = PLATE_THICKNESS + 2,
      radius = 0.1,
      center = true
    );
  }
}

// ============================================================================
// CABLE MANAGEMENT HOLE (REAR CENTER)
// ============================================================================

/**
 * Creates a 5mm diameter hole at the rear for cable pass-through.
 * Allows USB cable to exit center of case bottom.
 */
module cable_hole() {
  translate([0, CASE_DEPTH/2 - 5, -1]) {
    cylinder(h = PLATE_THICKNESS + 2, d = CABLE_HOLE_DIA, $fn = 32);
  }
}

// ============================================================================
// MOUNTING HOLES (4× CORNER M2 CLEARANCE)
// ============================================================================

/**
 * CNC clearance holes for M2 mounting screws at plate corners.
 * Allows plate to be secured to PCB via brass inserts in case.
 */
module mounting_holes_plate() {
  // 4 corner positions
  hole_spacing_x = CASE_WIDTH - 15;
  hole_spacing_y = CASE_DEPTH - 15;
  
  mount_positions = [
    [-hole_spacing_x/2, -hole_spacing_y/2],
    [hole_spacing_x/2, -hole_spacing_y/2],
    [-hole_spacing_x/2, hole_spacing_y/2],
    [hole_spacing_x/2, hole_spacing_y/2]
  ];
  
  for (pos = mount_positions) {
    translate([pos[0], pos[1], -1]) {
      // 2.5mm clearance hole for M2 screw
      cylinder(h = PLATE_THICKNESS + 2, d = PLATE_HOLE_CLEARANCE, $fn = 16);
    }
  }
}

// ============================================================================
// MANUFACTURING NOTES & COMMENTS
// ============================================================================

/**
 * CNC MANUFACTURING SPECIFICATIONS:
 * 
 * Material:
 *   - Aluminum 6061-T6 aerospace grade
 *   - 1.5mm thick sheet (or 1/16" imperial)
 *   - Flatness tolerance: ±0.5mm
 * 
 * Cutting Method:
 *   - CNC milling from billet (preferred for precision)
 *   - Waterjet from sheet (faster, tolerances ~±0.1mm)
 *   - Laser cutting not recommended (thermal distortion)
 * 
 * Tool Specifications:
 *   - End mills: 4mm for switch pockets, 2mm for LED holes
 *   - Feeds/speeds: Conservative (aluminum is soft)
 *   - Coolant: Flood with mineral oil or dedicated aluminum coolant
 * 
 * Tolerances:
 *   - Switch pockets: ±0.1mm (critical for hotswap fit)
 *   - LED holes: ±0.2mm (non-critical)
 *   - Mounting holes: ±0.1mm
 *   - Overall dimensions: ±0.3mm
 * 
 * Post-Processing:
 *   1. Deburr all edges (pneumatic deburring tool)
 *   2. Wash with soap + water to remove cutting debris
 *   3. Anodize: Type II, Class 2, Black (25–40µm thickness)
 *   4. Final inspection + QC
 *   5. Protective film or bag for shipping
 * 
 * Vendors:
 *   - Xometry (online portal, fast lead time)
 *   - OnlineMetals (material sourcing + CNC)
 *   - Local machine shop (may be cheaper for small runs)
 * 
 * Estimated Cost: $12–18 per plate (volume of 1–5)
 * Lead Time: 1–2 weeks (including anodizing)
 */

// ============================================================================
// SVG EXPORT (FOR LASER/WATERJET REFERENCE)
// ============================================================================

/**
 * To export as SVG for laser cutting vendors:
 * 1. In OpenSCAD: View > View as 2D Projection
 * 2. File > Export as SVG (top face)
 * 3. Import into Inkscape or similar CAD software
 * 4. Trace cutout paths for your vendor's software
 * 
 * Alternative: Use DXF export for better compatibility
 * File > Export as DXF (requires OpenSCAD 2021.01+)
 */

// ============================================================================
// ASSEMBLY & RENDER
// ============================================================================

// Main left plate (CNC reference)
plate_left();

// Optional: Show with mirrored right plate for reference
// rotate([0, 0, 180]) {
//   translate([100, 0, 0]) {
//     %plate_left();
//   }
// }

