# ModularSplitKeyboard - OpenSCAD CAD Models

Complete parametric 3D CAD design files for the ModularSplitKeyboard keyboard system. All files are designed for **OpenSCAD 2021.01+** and are fully parametric—modify values in `Parameters.scad` to customize the entire design.

## 📁 Files Overview

| File | Purpose | Type |
|------|---------|------|
| **Parameters.scad** | Master parameter file with all dimensions, tolerances, and material specs | Configuration |
| **Utilities.scad** | Common functions: rounded boxes, ribs, switch pockets, battery cavities | Library |
| **case_left_half.scad** | Left keyboard half case with Dactyl sculpting, PCB mounting, battery pocket | 3D Print |
| **case_right_half.scad** | Right keyboard half (mirrored), docking interface, pogo pin receptors | 3D Print |
| **case_tenkey.scad** | Standalone 20-key tenkey/numpad module with encoder and OLED mount | 3D Print |
| **plate_left.scad** | Aluminum 6061-T6 switch plate (CNC reference design) | CNC Machining |
| **assembly_reference.scad** | Complete keyboard assembly visualization (not for printing) | Reference |

## 🚀 Quick Start

### 1. **Open OpenSCAD**
   - Download: https://openscad.org/
   - Install version 2021.01 or later

### 2. **Load a Design File**
   - File → Open → Select any `.scad` file above
   - The file automatically includes `Parameters.scad` and `Utilities.scad`

### 3. **Preview & Render**
   - **F6** = Quick preview (lower resolution, faster)
   - **F5** = Full render (high resolution, slower)
   - Right-click → Rotate, scroll to zoom

### 4. **Export for Manufacturing**

#### **For 3D Printing (STL)**
1. Open case file (e.g., `case_left_half.scad`)
2. Press **F5** to render
3. File → Export as STL
4. Save with a descriptive name (e.g., `case_left_half.stl`)
5. Upload to Protolabs, Xometry, or your local 3D printer

#### **For CNC Aluminum Plate (DXF/SVG)**
1. Open `plate_left.scad`
2. Press **F5** to render
3. View → View as 2D Projection (for laser/waterjet reference)
4. File → Export as SVG or DXF
5. Import into CAM software (e.g., Fusion 360, Lightburn)

## 📐 Customization Guide

All design parameters are centralized in `Parameters.scad`. To modify the keyboard:

### Example: Change Case Dimensions
```scad
// In Parameters.scad, change:
CASE_WIDTH = 95;        // ← Change to 100 for wider case
CASE_DEPTH = 85;        // ← Change to 90 for deeper case
CASE_HEIGHT_REAR = 40;  // ← Increase for taller case
```

### Example: Adjust Tent Angle
```scad
TENT_ANGLE = 15;  // Change to 20 for steeper angle
```

### Example: Modify Battery Pocket
```scad
BATTERY_WIDTH = 70;
BATTERY_DEPTH = 45;
BATTERY_HEIGHT = 8;
// Adjust for different cell sizes
```

### Example: Change Material Thickness
```scad
CASE_WALL_THICKNESS = 2;  // Minimum wall thickness (mm)
```

After editing `Parameters.scad`, all linked files automatically update.

## 🔧 Design Features

### **Dactyl Ergonomic Sculpting**
- **Row offset:** 7.5mm per row (curved profile)
- **Column offset:** 5mm per column
- **Tent angle:** Fixed 15° (rear higher than front)
- **Palm rest:** Contoured shape for comfort

### **PCB Mounting**
- 4× M2 brass insert pockets (5mm depth)
- PCB cavity height: 8mm (component clearance)
- Reinforcement ribs at 15mm intervals

### **Switch & LED System**
- 58 hotswap pockets per half (4.6×4.6mm each)
- South-facing LED cutouts (2.2×2.2mm)
- 20 keys in tenkey module
- Aluminum plate: 1.5mm thick, black anodize

### **Battery & Power**
- Battery pocket: 70×45×8mm (18650 cell or pouch)
- Removable side panel for easy access
- Vents: 4× 5mm holes for thermal cooling

### **Docking Interface**
- Left half: 4 magnet pockets + 4 pogo pin posts
- Right half: 4 magnet pockets + 4 pogo pin receptors
- Magnetic alignment for repeatable docking

### **Display & Input** (Tenkey Only)
- EC11 rotary encoder (shaft clearance: 6mm)
- OLED window: 30×15mm (0.91" SSD1306)
- Encoder knob reference design included

## 📊 Specifications

### **Main Keyboard Halves**
- **Outer dimensions:** 95mm W × 85mm D × 40mm H (rear) / 25mm H (front)
- **Key spacing:** 19.05mm (standard MX)
- **Keys per half:** 58 (including thumb cluster)
- **Tent angle:** 15° fixed
- **Wall thickness:** 2mm minimum
- **Material:** CF Nylon (3D printed) or injection molded

### **Tenkey Module**
- **Dimensions:** 70mm W × 60mm D × 35mm H
- **Keys:** 20 (5×4 grid)
- **Encoder:** EC11 rotary (5-pin)
- **Display:** OLED 0.91" I2C (128×32)
- **Material:** CF Nylon (3D printed)

### **Aluminum Plate** (CNC Reference)
- **Material:** Aluminum 6061-T6
- **Thickness:** 1.5mm
- **Finish:** Black anodize (Type II)
- **Cutouts:** 58 switches + 58 LEDs
- **Mounting holes:** 4× M2 corner clearance
- **Weight:** ~80g per half
- **Cost estimate:** $12–18 per plate

## 🛠️ Manufacturing & Assembly

### **3D Printing (Cases)**
**Recommended Vendors:** Protolabs, Xometry, 3DHubs, Shapeways
- **Material:** Nylon PA11/PA12 (SLS) or CF Nylon (FDM)
- **Lead time:** 1–2 weeks
- **Cost per half:** $15–25
- **Post-processing:** Light sanding, deburring

**In-House Printing:**
- Equipment: Prusa i3 MK3S+ or similar
- Material: Nylon filament (120°C bed, 250°C nozzle)
- Print time: 18–24 hours per half
- Cost: $3–5 material only

### **CNC Aluminum Plate**
**Recommended Vendors:** Xometry, OnlineMetals, local CNC shop
- **Method:** CNC milling from billet or waterjet
- **Lead time:** 1–2 weeks (including anodizing)
- **Cost:** $12–18 per plate
- **Tolerances:** ±0.1mm (switch pockets), ±0.3mm (overall)

### **Assembly Steps**
1. **Install brass inserts** into case PCB mounting holes (heat-set)
2. **Mount PCB** with 4× M2 screws
3. **Install battery** in rear pocket (JST connector)
4. **Place aluminum plate** onto PCB (floating, no glue)
5. **Install switches** (press into hotswap sockets)
6. **Install keycaps** and test matrix
7. **Verify alignment** with magnets and pogo pins
8. **Flash firmware** via SWD programmer
9. **Pair left + right halves** via wireless connection

## 📝 Documentation References

- **MECHANICAL_DESIGN.md** — Detailed case design specs, mounting, tolerances
- **PCB_SPECIFICATION.md** — Electrical specs, BOM, power distribution
- **FIRMWARE_ARCHITECTURE.md** — Firmware logic, I/O mapping, wireless setup
- **BOM.md** — Complete bill of materials with part numbers
- **DESIGN_INTENT.md** — Design philosophy, ergonomic principles

## 🎨 Rendering Settings

### **Preview Mode** (Faster, Suitable for Edits)
```scad
$fn = 16;  // Fewer polygons = faster preview
```

### **Export Mode** (Higher Quality)
```scad
$fn = 64;  // More polygons = smoother surfaces
```

The files default to `$fn = 32`, a good balance for both preview and export.

## 🔍 Troubleshooting

### **"module not found" error**
- Ensure all files are in the same directory
- Check that file paths use `.scad` extension
- Verify OpenSCAD version is 2021.01+

### **Rendering is very slow**
- Reduce `$fn` value in Parameters.scad
- Use F6 (preview) instead of F5 (render)
- Close other applications to free memory

### **Export file is too large**
- Reduce `$fn` before exporting
- Use STL format (smaller than other formats)
- Split models if needed (e.g., left/right halves separately)

### **Dimensions don't match spec**
- Check Parameters.scad for recent edits
- Verify that utility functions are properly included
- Ensure no accidental parameter overrides in main files

## 📦 File Organization

```
ModularSplitKeyboard/
├── cad/
│   ├── Parameters.scad           ← Start here! Edit for customization
│   ├── Utilities.scad            ← Common functions (include in all designs)
│   ├── case_left_half.scad       ← Left keyboard half
│   ├── case_right_half.scad      ← Right keyboard half
│   ├── case_tenkey.scad          ← Tenkey module
│   ├── plate_left.scad           ← Aluminum plate (CNC)
│   ├── assembly_reference.scad   ← Full assembly visualization
│   └── README.md                 ← This file
├── MECHANICAL_DESIGN.md          ← Detailed specifications
├── PCB_SPECIFICATION.md          ← Electrical design
├── BOM.md                        ← Bill of materials
└── [other project files]
```

## 📜 License & Attribution

These designs are part of the **ModularSplitKeyboard** project.
- Designed by: [Author name]
- Created: 2026
- License: [Your chosen license, e.g., CC-BY-SA, MIT]

## 💡 Tips & Best Practices

1. **Always render before exporting** — Use F5 to ensure geometry is correct
2. **Check wall thickness** — Minimum 2mm for structural integrity
3. **Account for shrinkage** — 3D-printed nylon shrinks ~1–2%; verify fit before final printing
4. **Test fit components** — Print samples of hotswap pockets, battery pocket before committing
5. **Tolerance stack-up** — Leave clearance where parts must fit (e.g., magnets, inserts)
6. **Keep version history** — Save backups of Parameters.scad before major changes
7. **Test assembly** — Dry-fit all parts before final gluing/permanent assembly

## 🚀 Next Steps

1. **Review specifications** in MECHANICAL_DESIGN.md and PCB_SPECIFICATION.md
2. **Customize parameters** in Parameters.scad for your build
3. **Render and preview** each case design (F6/F5)
4. **Export STL files** for 3D printing
5. **Send aluminum plate** DXF to CNC vendor
6. **Order all components** (see BOM.md)
7. **Assemble prototype** following assembly steps above
8. **Test and iterate** — Document any improvements for next revision

## 📞 Support

For issues with OpenSCAD:
- Official OpenSCAD Forum: https://forum.openscad.org/
- OpenSCAD Documentation: https://en.wikibooks.org/wiki/OpenSCAD_User_Manual

For design questions:
- Review MECHANICAL_DESIGN.md and PCB_SPECIFICATION.md
- Check project README.md for context
- See BOM.md for component specifications

---

**Last Updated:** 2026-02-16  
**OpenSCAD Version:** 2021.01+  
**Status:** Production-Ready
