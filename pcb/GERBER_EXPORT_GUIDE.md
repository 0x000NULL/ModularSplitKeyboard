# Gerber Export & Manufacturing Guide

## Pre-Submission Checklist

### In KiCad Schematic (ModularSplitKeyboard.kicad_sch)

- [ ] **ERC Check:** Tools → Electrical Rules Checker → No errors
- [ ] **All nets named:** GND, 5V, 3V3, VBUS, USB_DP, USB_DN, LED_DATA, ROW0-5, COL0-10, etc.
- [ ] **No floating pins:** Every pin connected to a net or explicitly marked as NC (Not Connected)
- [ ] **Power distribution verified:** USB → LTC4412 → 5V; 5V → TPS62740 → 3V3
- [ ] **Crystal load caps present:** Y1 (32MHz) with 16pF caps; Y2 (32.768kHz) with 15pF caps
- [ ] **Decoupling capacitors complete:** 100nF × 4 on nRF52840, extras on RF supply
- [ ] **All connectors labeled:** USB-C (J1), JST Battery (J2), SWD (J3)
- [ ] **No schematic errors:** All component references unique (U1, U2, ...; D1-D66; C1-C31; R1-R15; LED1-LED58)

### In KiCad PCB (ModularSplitKeyboard.kicad_pcb)

- [ ] **DRC Check:** Tools → Design Rule Checker → No errors
- [ ] **All footprints placed:** No missing components from schematic
- [ ] **Traces routed:** 
  - [ ] Power rails (5V, 3.3V): 12mil+ width
  - [ ] Signal traces: 8mil minimum
  - [ ] LED data: 16mil wide, continuous path
  - [ ] USB differential pair: 5mil width, 5mil spacing, length-matched
- [ ] **Ground plane continuous:** Layer 2 solid, no breaks or islands
- [ ] **Via stitching:** 50mil spacing around perimeter (15mm RF keepout)
- [ ] **RF keepout enforced:** 15mm from antenna, traces, metal
- [ ] **Decoupling caps placed:** <5mm from power pins
- [ ] **Test pads present:** On 5V, GND, USB_DP, USB_DN, LED_DATA
- [ ] **Silkscreen clear:** No overlaps with pads (>0.1mm clearance)
- [ ] **Board outline:** 95mm × 85mm rectangle, Edge.Cuts layer
- [ ] **No unrouted nets:** All connections completed or documented as intentional

---

## Gerber Export Steps (KiCad 7.0+)

### Step 1: Generate Gerber Files

1. **Open PCB editor** (ModularSplitKeyboard.kicad_pcb)
2. **File → Plot**
3. **Plot window setup:**
   - **Output directory:** `./gerber/` (create folder if needed)
   - **Plot format:** Gerber X2 (RS-274X) ← **Important: NOT RS-274D**
   - **Gerber precision:** 4.6 format (default is good)
   - **Output negative:** Unchecked
   - **Color settings:** Do NOT change
4. **Layers to plot:** Select all 12 copper & mask layers:
   - [x] F.Cu (Front copper)
   - [x] In1.Cu (Ground plane)
   - [x] In2.Cu (Power plane)
   - [x] B.Cu (Back copper)
   - [x] F.Paste (Front solder paste)
   - [x] B.Paste (Back solder paste)
   - [x] F.Mask (Front solder mask)
   - [x] B.Mask (Back solder mask)
   - [x] F.SilkS (Front silkscreen)
   - [x] B.SilkS (Back silkscreen)
   - [x] Edge.Cuts (Board outline)
5. **Click "Plot"** → Files generated in `gerber/` folder

### Step 2: Generate Drill File

1. **File → Fabrication Outputs → Drill Files**
2. **Drill file format:**
   - **Format:** Excellon 2 (metric, legacy format OK)
   - **Output directory:** `./gerber/`
   - **Drill file units:** Millimeters
3. **Click "Generate Drill File"** → Creates `.drl` file

### Step 3: Generate D356 Netlist (Optional but Recommended)

1. **File → Fabrication Outputs → Netlist → D356**
2. **Output:** For electrical testing/verification
3. **Keep in gerber/ folder** for fab house reference

---

## File Verification

### Check Generated Gerber Files

After export, verify folder contains:
```
gerber/
├── ModularSplitKeyboard-F.Cu.gbr
├── ModularSplitKeyboard-In1.Cu.gbr
├── ModularSplitKeyboard-In2.Cu.gbr
├── ModularSplitKeyboard-B.Cu.gbr
├── ModularSplitKeyboard-F.Paste.gbr
├── ModularSplitKeyboard-B.Paste.gbr
├── ModularSplitKeyboard-F.Mask.gbr
├── ModularSplitKeyboard-B.Mask.gbr
├── ModularSplitKeyboard-F.SilkS.gbr
├── ModularSplitKeyboard-B.SilkS.gbr
├── ModularSplitKeyboard-Edge.Cuts.gbr
├── ModularSplitKeyboard.drl
└── ModularSplitKeyboard.d356 (optional)
```

### Gerber Viewer (Verification)

Use **Gerbv** (free tool) or online viewer to verify:

1. **Trace continuity:** All traces connected properly
2. **Layer alignment:** Drill holes centered on pads
3. **Copper clearance:** No shorts or bridges visible
4. **Silkscreen:** Readable, not overlapping critical areas
5. **Board outline:** Correct shape and dimensions (95×85mm)

```bash
# Linux: Install & view
sudo apt install gerbv
gerbv gerber/*.gbr
```

---

## BOM & CPL File for Assembly Service

### Generate CPL File (Component Placement)

**If using JLC PCB assembly service:**

1. **In KiCad PCB editor:** File → Fabrication Outputs → Component Placement (CPL)
2. **Format:** CSV (comma-separated values)
3. **Columns:** Reference, Value, Package, X, Y, Rotation, Layer
4. **File:** `ModularSplitKeyboard.csv` or similar
5. **Verify placement:** Open in spreadsheet, check XY coordinates are reasonable

**Manual CPL Format Example:**
```csv
Designator,Value,Package,X,Y,Rotation,Layer
U1,nRF52840,QFN-48-1EP_7x7mm,50.0,50.0,0,Top
U2,LTC4412,SOIC-8_3.9x4.9mm,80.0,50.0,0,Top
U3,BQ24074,MSOP-10_3x3mm,120.0,50.0,0,Top
U4,DW01A,SOT-23-6,150.0,50.0,0,Top
U5,TPS62740,SOT-23-6,180.0,50.0,0,Top
Y1,32MHz,Oscillator_SMD_2.5x2mm,50.0,100.0,0,Top
Y2,32.768kHz,Oscillator_SMD_2.5x2mm,80.0,100.0,0,Top
J1,USB-C,USB_C_Receptacle_GCT_USB4085,30.0,200.0,0,Top
J2,JST Battery,JST-PH-2EASM_1x02,30.0,280.0,0,Top
...
```

---

## Submission to PCB Fabricator

### JLC PCB (Recommended - Fast, Cheap)

1. **Website:** https://jlcpcb.com
2. **Upload files:**
   - Gerber ZIP: All `.gbr` files zipped
   - Drill file: `.drl`
   - BOM: `.csv` (if using assembly service)
   - CPL: `.csv` (if using assembly service)
3. **Specifications:**
   - Layers: 4
   - Base material: FR-4
   - Thickness: 1.6mm
   - Copper weight: 1oz (outer), 0.5oz (inner)
   - Solder mask: Green
   - Silkscreen: White
   - Surface finish: HASL-RoHS or ENIG (HASL cheaper)
4. **PCB quantity:** 5-10 units recommended for first batch
5. **Assembly service:** Optional (adds cost but saves labor)
6. **Estimated cost:** $5-15 for 5 units PCB; +$50-100 for assembly service
7. **Lead time:** 5-7 days

### Oshpark (Premium, Excellent Quality)

1. **Website:** https://oshpark.com
2. **Upload:** Gerber ZIP file
3. **Auto-detection:** Recognizes stackup from gerber layer names
4. **Cost:** $12-18 per unit (3-unit minimum)
5. **Quality:** Excellent RF performance (verified impedance)
6. **Lead time:** 3-5 weeks
7. **Panelization:** Automatic if submitting multiple halves

### Other Options
- **EasyEDA:** Built-in design tool + PCB service
- **PCBWay:** Similar to JLC, good for quick turnaround
- **Xometry:** For custom requirements (expensive)

---

## Post-Fabrication Assembly

### Components to Hand-Solder

**If NOT using assembly service:**

**SMD components (reflow recommended, but can hand-solder with tweezers):**
- U1, U2, U3, U4, U5 (ICs)
- Y1, Y2 (crystals)
- C1-C31 (capacitors, 0603/1206)
- R1-R15 (resistors, 0603)
- L1 (inductor)
- D1-D66 (diodes, SOD-123)
- LED1-LED58 (SK6812 Mini-E)

**Through-hole assembly (simple soldering iron):**
- J1 (USB-C receptacle) - Solder pads carefully
- J2 (JST battery connector)
- J3 (SWD debug header)

### Assembly Tools Needed
- **Soldering iron:** 350-400°C
- **Solder:** Pb-free (SAC305), 0.5-0.75mm diameter
- **Solder flux:** Liquid flux helps significantly
- **Tweezers:** For placing tiny components
- **Magnifying glass:** For inspecting joints
- **Multimeter:** For continuity testing
- **Wire strippers & jumper wire:** For power rail testing

### Recommended Solder Iron Tips
- **SMD tips:** 1-2mm flat blade (for QFN pads)
- **Through-hole tips:** 3mm conical

### Assembly Order (Recommended)

1. **Clean board:** Isopropyl alcohol + soft brush
2. **Apply solder paste:** Use stencil or syringe (if hand-soldering, skip)
3. **Place ICs:** U1-U5 first (easiest if grouped)
4. **Place crystals:** Y1, Y2
5. **Place caps/resistors:** C1-C31, R1-R15
6. **Place diodes:** D1-D66 (check polarity!)
7. **Solder SMD components:** Reflow oven or hand-solder
8. **Place LEDs:** LED1-LED58 (in series chain order)
9. **Place connectors:** J1 (USB), J2 (battery), J3 (SWD)
10. **Clean flux:** Isopropyl alcohol + toothbrush
11. **Inspect:** Magnifying glass for solder bridges
12. **Test:** Continuity test before power-on

---

## Testing After Assembly

### Continuity Test (Before Power-On!)

1. **Power off:** Unplug USB, no battery inserted
2. **Check 5V rail:**
   ```
   Multimeter: Resistance between 5V and GND
   Expected: Open circuit (infinity Ω)
   ```
3. **Check 3.3V rail:**
   ```
   Multimeter: Resistance between 3V3 and GND
   Expected: Open circuit (infinity Ω)
   ```
4. **Check battery pins:**
   ```
   Multimeter: Resistance between VBAT and GND
   Expected: Open circuit (infinity Ω)
   ```
5. **Check USB differential:**
   ```
   Multimeter: Resistance between USB_DP and USB_DN
   Expected: ~100Ω (series resistor + trace)
   ```

### Power-On Test

1. **Power supply:** 5V USB connection only (no battery initially)
2. **Check voltages:**
   ```
   5V rail: 4.75-5.25V (±5%)
   3.3V rail: 3.2-3.4V (±3%)
   ```
3. **Current draw:**
   ```
   Idle (MCU powered, BLE disabled): <50mA
   BLE advertising: 20-40mA
   Normal operation: 30-100mA
   ```
4. **No smoke, no unusual heat** ← Critical!

### Functional Testing

1. **Load firmware:** Via SWD header using programmer (STLink, J-Link, etc.)
2. **Serial debug:** UART output on dedicated pin (check firmware config)
3. **Matrix test:** Press each key, verify GPIO reads correct row/column
4. **LED test:** Run pattern (white, rainbow, etc.)
5. **Battery charge test:** Insert battery, check if BQ24074 charge LED lights
6. **BLE advertising:** Use phone app to detect keyboard broadcasting

---

## Common Assembly Issues & Fixes

| Problem | Cause | Fix |
|---------|-------|-----|
| No power on 5V | Shorted USB pins | Inspect U1 (USB connector), remove solder bridges |
| Faint 5V (2-3V) | LTC4412 not conducting | Check ideal diode IC orientation, test with multimeter |
| No 3.3V | TPS62740 not switching | Verify inductor L1 installed, caps present |
| LEDs don't light | Data line not connected | Check GPIO pin on MCU to LED1 |
| Some keys don't register | Diode orientation wrong | Check D1-D66, 1N4148 polarity (band = cathode) |
| Battery doesn't charge | BQ24074 missing | Verify U3 installed, check battery connector polarity |
| RF poor / no BLE | Antenna clearance | Check 15mm keepout around antenna, add shield if needed |
| USB doesn't enumerate | Series resistor missing | Check 22Ω resistors on DP/DN (optional but recommended) |

---

## Gerber Checklist for Fab House

Before submitting to fabricator, verify:

- [ ] Board size: 95mm × 85mm (±0.1mm tolerance OK)
- [ ] Layer count: 4-layer
- [ ] Copper weight: 1oz (35µm)
- [ ] Solder mask: Green
- [ ] Silkscreen: White
- [ ] Surface finish: HASL-RoHS (or ENIG for RF)
- [ ] Trace width: Minimum 8mil (meets 10mil fab minimum for safety)
- [ ] Clearance: Minimum 8mil (meets 10mil fab minimum)
- [ ] Via size: 12mil diameter, 8mil drill (standard)
- [ ] Panelization: Individual modules (not panelized unless multiple on board)
- [ ] No blind/buried vias
- [ ] Impedance: 50Ω antenna trace, 90Ω USB differential (caller-specific tuning)
- [ ] Fiducials: 3× 1mm pads (if using assembly service)

---

**Status:** Ready for manufacturing ✓  
**Last Updated:** 2025-02-16  
**Version:** 0.1
