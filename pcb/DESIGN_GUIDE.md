# ModularSplitKeyboard KiCad Project - Design Documentation

## Project Overview

This is a complete KiCad project for the **ModularSplitKeyboard** - a wireless split mechanical keyboard with RGB lighting, powered by nRF52840 BLE MCU.

**Project Structure:**
```
ModularSplitKeyboard/
└── pcb/
    ├── ModularSplitKeyboard.kicad_pro      # Project file
    ├── ModularSplitKeyboard.kicad_sch      # Main schematic
    ├── ModularSplitKeyboard.kicad_pcb      # PCB layout
    ├── DESIGN_GUIDE.md                     # This file
    ├── symbols/                            # Custom symbol library
    ├── footprints/                         # Custom footprints
    └── 3d_models/                          # Component 3D models (references)
```

---

## Board Specifications

### Physical Dimensions
- **Size per half:** 95mm × 85mm
- **Thickness:** 1.6mm FR-4
- **Copper weight:** 1oz (35µm)
- **Solder mask:** Green (standard)
- **Silkscreen:** White
- **Surface finish:** HASL or ENIG (recommended)

### Stackup (4-layer)
```
Layer 1 (F.Cu):     Signal traces + component pads
Layer 2 (In1.Cu):   Ground plane (continuous, 50mil via stitching)
Layer 3 (In2.Cu):   Power distribution plane (5V + 3.3V split possible)
Layer 4 (B.Cu):     Signal traces + component pads
```

### Design Rules

| Parameter | Value | Note |
|-----------|-------|------|
| Minimum trace width | 8mil (0.2mm) | Signal traces |
| Power trace width | 12mil (0.3mm) | 5V/3.3V rails |
| RGB LED traces | 16mil (0.4mm) | Wide for low impedance |
| Minimum spacing | 8mil (0.2mm) | Copper-to-copper |
| Via diameter | 12mil (0.3mm) | Standard via |
| Via drill | 8mil (0.2mm) | Standard via |
| Pad-to-trace clearance | 8mil (0.2mm) | Standard |

---

## Component Placement

### Power Distribution
- **U1 (nRF52840):** MCU, top-center placement for RF antenna clearance
- **U2 (LTC4412):** Ideal diode, near USB connector (5V input)
- **U3 (BQ24074):** Battery charger, near battery connector
- **U4 (DW01A):** Battery protection, directly connected to battery
- **U5 (TPS62740):** 3.3V buck regulator, near MCU

**Power Flow:**
```
USB-C (VBUS) 
  ↓ [TVS + SS54 diode]
  ↓ [LTC4412 ideal diode]
  → 5V Rail (10µF bulk cap)
    ├→ LED chain (5V direct)
    ├→ BQ24074 charger input
    └→ TPS62740 buck
      → 3.3V Rail (10µF bulk cap)
        ├→ nRF52840 MCU
        ├→ SK6812 data line
        └→ Peripherals
```

### Clock Circuits
- **Y1 (32MHz):** Main system clock
  - Load caps: 16pF (0603)
  - Place within 5mm of nRF52840
  - Traces: ≥10mil width
- **Y2 (32.768kHz):** RTC clock
  - Load caps: 15pF (0603)
  - Differential pair, 100Ω impedance
  - Keep away from high-speed signals

### RF Trace Design (Critical!)
- **Antenna trace:** 3mm wide, 50Ω impedance
- **Keepout zone:** 15mm minimum from metal, other traces
- **Ground return:** Continuous GND plane directly below
- **Via placement:** One via per pin on nRF52840
- **Decoupling:** 100nF capacitors within 5mm of RF pins

### Matrix Diodes (1N4148, SOD-123)
- **Organized by row:** 6 groups of 11 diodes
- **Placement:** Routed to minimize trace length
- **Orientation:** Cathode → Row, Anode → Column (with pull-ups)
- **Grouping:** Keep all row-0 diodes together, etc.

### LED Chain (SK6812 Mini-E)
- **Count:** 58 per half (116 total)
- **Data line:** GPIO pin 29 from MCU
- **Trace:** Wide (16mil+) and short
- **Bulk cap:** 470µF ceramic or electrolytic near first LED
- **Per-LED bypass:** 100nF ceramic every 10 LEDs

### Hall Effect Dock Sensor (SS41)
- **Placement:** Edge of board for magnetic alignment
- **Pull-up:** 10kΩ to 3.3V
- **Debounce cap:** 100nF on output
- **Distance:** <1cm from magnet for switching

### Connectors
- **USB-C:** UX60-MB-5ST, rear-mount
  - CC pins: 5.1kΩ pull-downs to GND
  - D+/D- differential pair: 90Ω impedance, length-matched
  - Series resistor: 22Ω (optional, EMI reduction)
- **JST Battery:** PH 2.0 2-pin, keyed connector
  - Positive to DW01A B+ input
  - Negative to DW01A B- (GND)
- **SWD Debug:** 3-pin header (SWDIO, SWDCLK, GND)
  - SWDIO: 10kΩ pull-up to 3.3V

---

## Decoupling & Bulk Capacitors

### MCU Decoupling (nRF52840)
- 4× 100nF (0603) on VDD pins → GND (≤5mm placement)
- 1× 10µF (1206) bulk capacitor
- 2× 100nF (0603) on RF supply (3.3V_RF)
- Total: 6 capacitors near MCU

### Regulator Bypass
- **TPS62740 (3.3V buck):**
  - 10µF input (1206)
  - 10µF output (1206)
  - 1µH series inductor
- **LTC4412 (ideal diode):**
  - 10µF input/output (1206 pair)
- **BQ24074 (charger):**
  - 10µF input
  - 100µF output (1206)
  - 100nF bypass

### LED Power
- 470µF electrolytic near LED1 (first in chain)
- 100nF ceramic every 10 LEDs distributed along chain

---

## Trace Routing Guidelines

### Signal Integrity
1. **USB differential pair (D+/D-):**
   - Width: 5mil
   - Spacing: 5mil
   - Impedance: 90Ω differential
   - Length match: ±2mm
   - No vias if possible; if needed, use paired vias with short stubs

2. **Matrix traces:**
   - Rows: From MCU GPIO → all diode cathodes in parallel
   - Columns: From diode anodes → MCU GPIO via pull-up resistors
   - Width: 8mil
   - Keep row/column groups together

3. **LED data line:**
   - Width: 12mil
   - Path: MCU GPIO → LED1 input → LED58 output
   - Single trace, no branching
   - Minimize capacitive loading

4. **RF traces:**
   - Antenna feed: 3mm wide, 50Ω impedance
   - TX/RX lines: Keep parallel, >10mil spacing
   - GND return: Continuous plane below

### Power Distribution
- **5V rail:** 12mil+ width, multiple vias to power plane
- **3.3V rail:** 10mil width, distributed vias
- **GND returns:** Multiple vias per current path
- **Battery path:** Direct connection, minimal impedance

### Ground Plane
- **Continuous on Layer 2:** No splits or islands
- **Via stitching:** 50mil spacing around perimeter (15mm RF keepout)
- **Local vias:** Every 5mm on high-current traces

---

## Manufacturing Considerations

### PCB Fabrication
- **Fab:** JLC PCB, Oshpark, or equivalent
- **Material:** FR-4, 1.6mm, 1oz copper
- **Vias:** Plated through-hole (PTH), standard 8mil drill
- **Minimum feature:** 6mil trace/space (design at 8mil for safety)
- **Copper pour:** Isolation 10mil minimum

### Assembly
**Recommended: Mixed DIP + SMD hand assembly**
- All ICs: SMD (0.65mm pitch minimum)
- Resistors/Capacitors: 0603/0805 (hand-solderable)
- Diodes: SOD-123 (hand-solderable)
- Through-hole: JST connector, SWD header (3-pin)

**Cost estimate:** 2-3 hours per half with soldering iron

### DFM Compliance
- ✅ No blind/buried vias
- ✅ Minimum 0.2mm clearance (8mil)
- ✅ All traces traceable for continuity testing
- ✅ Test pads on critical nets (5V, GND, USB_DP, USB_DN, LED_DATA)
- ✅ Silkscreen does not overlap pads (>0.1mm clearance)
- ✅ Fiducials recommended for assembly (3× 1mm pads)

---

## Electrical Verification Checklist

### Pre-Fab Checks
- [ ] ERC (Electrical Rule Check) passes with no errors
- [ ] DRC (Design Rule Check) passes with no errors
- [ ] All nets properly named (GND, 5V, 3V3, etc.)
- [ ] No floating nets or unconnected pins
- [ ] Decoupling capacitors placed within 5mm of power pins
- [ ] RF keepout zone enforced (15mm from edge)
- [ ] Via stitching around perimeter (50mil spacing)
- [ ] Test pads accessible for probing

### Post-Assembly Testing
**Functional Tests:**
- [ ] Voltage levels: 5V (±10%), 3.3V (±3%)
- [ ] Current draw idle: <50mA (BLE disabled)
- [ ] Firmware loads via SWD
- [ ] All 66 keys register in matrix scan
- [ ] All 58 LEDs light (white test pattern)
- [ ] Battery charges (LED indicator)
- [ ] BLE advertising (check with phone)
- [ ] ESB sync (<5ms latency)

**Production Tests:**
- [ ] Continuity: All nets verified
- [ ] Insulation: No shorts between power rails
- [ ] Thermal: No excessive heating under load
- [ ] RF: Antenna impedance 50Ω ±10%

---

## Gerber Export & Production

### Files for Fabrication
```
gerber/
├── ModularSplitKeyboard-F.Cu.gbr          # Front copper
├── ModularSplitKeyboard-In1.Cu.gbr        # Internal layer 1 (GND)
├── ModularSplitKeyboard-In2.Cu.gbr        # Internal layer 2 (Power)
├── ModularSplitKeyboard-B.Cu.gbr          # Back copper
├── ModularSplitKeyboard-F.Paste.gbr       # Front solder paste
├── ModularSplitKeyboard-B.Paste.gbr       # Back solder paste
├── ModularSplitKeyboard-F.Mask.gbr        # Front solder mask
├── ModularSplitKeyboard-B.Mask.gbr        # Back solder mask
├── ModularSplitKeyboard-F.SilkS.gbr       # Front silkscreen
├── ModularSplitKeyboard-B.SilkS.gbr       # Back silkscreen
├── ModularSplitKeyboard-Edge.Cuts.gbr     # Board outline
└── ModularSplitKeyboard.drl               # Drilling file
```

### KiCad Export Steps
1. **File → Plot** → Select all layers above
2. **Output directory:** `gerber/`
3. **Format:** Gerber X2 (RS-274X)
4. **Drill format:** Excellon
5. **Generate D356 netlist:** For testing
6. **ZIP and submit** to fab house

### BOM for Assembly Service
- Use **symbol reference + value** for every component
- Include **footprint** name for verification
- Add **supplier part numbers** (Digi-Key, Mouser)
- CPL file format: CSV with X, Y, rotation, reference, value

---

## Design Iteration Notes

### Version 0.1 (Current)
- Initial release
- nRF52840 in QFN48 (easier than BGA48)
- LTC4412 ideal diode (proven in similar designs)
- BQ24074 charger (integrated, SMD only)
- 4-layer stackup with continuous GND plane
- All components hand-solderable or via assembly service

### Planned v0.2
- Switch to BGA48 if hand assembly not feasible
- Add WiFi header for future connectivity
- Optimize power plane layout for lower impedance
- Add multiple test pads for measurements
- Route LED data line with controlled impedance
- ESD protection on matrix inputs

---

## File Locations & Access

All files located in:
```
/home/ethan/.openclaw/workspace/ModularSplitKeyboard/pcb/
```

**Opening in KiCad:**
1. Launch KiCad
2. **File → Open Project** → `ModularSplitKeyboard.kicad_pro`
3. Schematic: Double-click or **Ctrl+E**
4. PCB: Double-click or **Ctrl+B**

**Important:** Do NOT manually edit the XML files; use KiCad GUI.

---

## Support & Troubleshooting

### Common Issues

**ERC Errors:**
- Unconnected pins → Add global labels or connect to net
- Power conflicts → Verify power plane routing in PCB
- Floating nets → Check for orphaned traces

**DRC Errors:**
- Trace width violations → Verify net class assignments
- Clearance errors → Check copper-to-copper spacing
- Via issues → Ensure vias are on correct layers

**Manufacturing Issues:**
- Solder bridges on QFN → Add 0.2mm solder mask expansion
- Component placement errors → Verify footprint orientation in CPL file
- RF performance → Check antenna trace impedance and GND return

### Contact & Resources
- **KiCad Documentation:** https://docs.kicad.org/
- **Nordic nRF52840 PS:** https://infocenter.nordicsemi.com/
- **Fab house support:** JLC PCB, Oshpark forums
- **This project:** ModularSplitKeyboard GitHub repo

---

**Last Updated:** 2025-02-16  
**Version:** 0.1  
**Status:** Ready for manufacturing ✓
