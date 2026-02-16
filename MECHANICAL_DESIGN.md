# Mechanical Design & Manufacturing — ModularSplitKeyboard v0.1

## 1. Case Design

### 1.1 Materials

**Primary Case Material: CF Nylon (Carbon-Fiber Reinforced Nylon)**
- Advantages:
  - High stiffness (stiffer than ABS)
  - Good thermal resistance (fit for internal electronics)
  - Supports 3D printing in fine detail
  - Natural matte finish (premium look)
  - Lightweight (~1.2 g/cm³)
- Suppliers: Protolabs, Xometry, Shapeways
- Cost per half: $15–25 (3D printed)

**Alternative: PETG-CF**
- Easier to 3D print (lower temps than nylon)
- Similar final properties
- Cost: $12–20 per half

**Case Color:** Matte black anodize effect (natural carbon nylon color)

---

### 1.2 Case Geometry

**Left & Right Halves (Dactyl-style sculpted layout):**

```
Top View (Key Layout):
┌─────────────────────────────────┐
│ 1  2  3  4  5  6  7  8  9  0  - │ Row 1 (F-keys or numbers)
│  Q  W  E  R  T  Y  U  I  O  P   │ Row 2 (top letter row)
│   A  S  D  F  G  H  J  K  L     │ Row 3 (home row)
│    Z  X  C  V  B  N  M          │ Row 4 (bottom letter row)
│                                   │ Row 5 (thumb cluster)
└─────────────────────────────────┘

Dimensions (per half):
- Width: 95mm
- Depth: 85mm
- Height: 40mm (rear), 25mm (front) — 15° tent angle
- Key spacing: 19.05mm (standard)
- Column stagger: Typical mechanical keyboard (offset per column)
```

**Dactyl Sculpt Profile:**
- Contoured for palm rest (lower inside, higher outside)
- Row offset: 7.5mm per row (for ergonomic curve)
- Column offset: 5mm per column
- Wrist rest: Integrated 10mm radius curve at rear

---

### 1.3 Mounting & Assembly

**PCB Mounting:**
- 4× M2 brass inserts in case (threaded into nylon)
- PCB holes: 2.2mm clearance for M2 screws
- Standoffs: 5mm height (PCB clearance from bottom plate)

**Bottom Plate:**
- 1.5mm aluminum (black anodized)
- Riveted/glued to case bottom
- Houses battery connector, charging port access
- Magnetic alignment pins (8× Neodymium N52, 4mm dia, 2mm tall)

**Magnetic Alignment System:**
- Left half: 4 pins + 4 magnet pockets (docking face)
- Right half: 4 magnet pockets only (receives pins)
- Allows left ↔ right pairing with repeatable alignment
- Magnet strength: Holds ~500g vertical load (overkill, ensures firm dock)

---

### 1.4 PCB Cutouts & Clearances

**PCB Interior Cavity:**
```
┌─────────────────────┐
│ Battery pocket      │ 70×45×8mm cavity
│ (removable panel)   │
├─────────────────────┤
│ PCB (mounted above) │
│                     │
│ ┌───────────────┐   │
│ │ MCU           │   │
│ │ RGB, wireless │   │
│ │ Matrix diodes │   │
│ └───────────────┘   │
└─────────────────────┘
```

**Connector Placement:**
- USB-C: Rear center (cable exit)
- Battery JST: Internal, accessible from side panel
- Daisy-chain: Side pogo pins (align with right half)

**Internal Cavity Walls:**
- 2mm ribs at 15mm intervals (structural support)
- Clearance for tallest component (~8mm SMD)
- Vented bottom for thermal dissipation (4× 5mm holes)

---

### 1.5 Hot-Swap Socket Mounting

**Socket Type:** Kailh Hotswap (PCB-mount, 5-pin)
- Pocket depth: 9mm (board + switches fit flush)
- Socket holes: 2.0mm diameter (+ and cross pins)

**Switch Support:**
- Aluminum plate: 1.5mm, reinforced center
- Plate cutouts: 4.6×4.6mm per switch
- Spacing: 19.05mm center-to-center (standard)
- South-facing LED cutouts: 2.2×2.2mm per position

**Mechanical Testing:**
- [ ] 100 insertion/removal cycles per socket (no wobble)
- [ ] Switch seating: <0.1mm variance
- [ ] Plate flatness: <1mm deflection under 2kg load

---

## 2. Plate Design

### 2.1 Plate Specifications

**Material:** Aluminum 6061-T6 (aerospace grade)
- Thickness: 1.5mm
- Finish: Black anodize (matte)
- Thermal conductivity: Better heat dissipation
- CNC machined from solid billet

**Plate Geometry:**
- Follows PCB outline + 2mm border
- Cutouts for all 58/62 keys + 58 south-facing LEDs
- Cable management hole (5mm dia) at rear

**No Flex Cuts:**
- Solid plate (unlike split KB with flex cuts)
- Plate absorbs switch vibration → consistent feel
- Weight: ~80g per half

---

### 2.2 Plate Assembly

**Mounting to PCB:**
- 4 points of contact (brass posts welded into case)
- Plate sits 2mm above PCB (for 5mm total switch depth)
- Gasket strips optional (silicone strips under side rails for dampening)

---

## 3. Battery & Power Hardware

### 3.1 Battery Pocket Design

**Specifications:**
- Cell: 2000mAh Li-ion, 18650 form factor (or custom pouch)
- Dimensions: 18×65×8mm (standard)
- Pocket: 70×45×8mm (allows 2mm clearance)
- Removable side panel: Screws for access without full disassembly

**Battery Protection:**
- Thermal fuse: Integrated into cell (standard safety)
- Charge rate limiter: Handled by BQ24074 (500mA–1A)
- Over-discharge protection: DW01A IC

**Wiring:**
- JST PH 2.0 connector (standard RC battery connector)
- Red wire: Battery+ to DW01A input
- Black wire: Battery- to DW01A GND

---

### 3.2 USB-C Port Positioning

**Left & Right Halves:**
- Rear center (perpendicular to typing surface)
- Recessed 2mm into case (prevents accidental contact)
- Strain relief: Overmolded boots recommended

**Tenkey Module:**
- Side-mounted USB-C (for horizontal stacking)

**Daisy-Chain Ports (Pogo Pins):**
- Right half: 2-pin pogo connectors on left side
- Left half: 2-pin pogo receptors on right side
- Spacing: 15mm vertical separation
- Alignment: Magnets ensure mechanical capture before electrical contact

---

## 4. Encoder & OLED (Tenkey Module)

### 4.1 Encoder Mount

**EC11 Rotary Encoder:**
- PCB-mount, 5-pin (A, B, SW, GND×2)
- Threaded shaft: 6mm diameter, 7mm extension
- Mounting nut: M7 (knurled, stainless)

**Knob Design:**
- Knob: Custom 3D-printed POM (Delrin) for smooth feel
- Diameter: 16mm
- Height: 8mm
- Texture: Knurled for grip
- Color: Black or anodized aluminum option

---

### 4.2 OLED Display Mount

**0.91" 128×32 OLED (SSD1306):**
- PCB-mount (I2C connector)
- Bezel: Recessed into top-right corner of tenkey case
- Viewing angle: Flush with keycap surface

**Display Window:**
- Transparent acrylic or polycarbonate overlay
- Mounted with small gasket strips for diffusion
- Prevents dust ingress

---

## 5. Assembly Instructions

### 5.1 Parts List (Per Half)

- [ ] Case (3D-printed CF Nylon)
- [ ] Bottom plate (aluminum, anodized)
- [ ] PCB assembly (pre-soldered from fab)
- [ ] Aluminum switch plate (CNC'd)
- [ ] 2000mAh battery (JST connector)
- [ ] 4× M2×6 stainless screws (PCB mounting)
- [ ] 4× M2 brass inserts (case bottom)
- [ ] 8× 4mm neodymium magnets (alignment)
- [ ] 58–62 mechanical switches (5-pin hotswap compatible)
- [ ] 58–62 keycaps (sculpted, per-key profile)
- [ ] USB-C cable (daisy-chain compatible)

### 5.2 Assembly Steps

**Step 1: Case Prep**
```
1. Install brass inserts into PCB mounting holes
   - Heat insert tool (80–120°C)
   - Press inserts flush
   - Allow to cool
```

**Step 2: PCB Installation**
```
1. Attach PCB to mounting posts (4× M2 screws)
2. Verify battery connector accessible from side panel
3. Check encoder/OLED clearance (tenkey only)
```

**Step 3: Battery Installation**
```
1. Insert 2000mAh cell into pocket
2. Connect JST connector to BQ24074 input
3. Secure with adhesive strip (prevents sliding)
4. Test charging LED lights (briefly apply USB power)
```

**Step 4: Plate Assembly**
```
1. Align aluminum plate with PCB cutouts
2. Place gasket strips along side rails (optional)
3. Seat plate on standoffs (2mm clearance)
4. No screws (floating gasket design)
```

**Step 5: Switch Installation**
```
1. Install all 58–62 mechanical switches
   - Gently press down until sockets click
   - Verify switch is seated flat
   - Check LED orientation (anode side)
2. Verify all switches register via firmware test
```

**Step 6: Keycap Installation**
```
1. Place keycaps on stems
2. Ensure row profile is correct (DSA, SA, or custom sculpted)
3. Check alignment (no tilting, parallel to case edge)
```

**Step 7: Case Closure**
```
1. Apply thin gasket strips along bottom seam (optional)
2. Slide bottom plate into case clips
3. Install alignment magnets into pockets
4. Verify case is flush (no gaps)
5. Apply adhesive (e.g., silicone sealant) to seams for permanent bond
   OR use clips for field-serviceable design
```

**Step 8: Final Testing**
```
1. Connect USB-C cable
2. Flash firmware via SWD
3. Matrix scan test: Press all keys, verify in debug output
4. RGB test: All LEDs light white then off
5. Wireless pairing: BLE connection to PC
6. Battery test: Unplug USB, test wireless range
7. Charging test: Re-plug USB, verify charging LED
```

---

## 6. Manufacturing Vendors & Costs

### 6.1 Case Fabrication

**Option 1: In-house 3D Printing**
- Equipment: Prusa i3 MK3S+ or similar (FDM)
- Material: Nylon filament (120°C bed, 250°C nozzle)
- Time per half: 18–24 hours print + 2 hours cleanup
- Cost: Filament only (~$3–5 per half)
- Quality: Good, but surface finish rough (post-processing needed)

**Option 2: Professional Service**
- Vendor: Protolabs, Xometry, 3DHubs
- Process: SLS (Selective Laser Sintering) or FDM
- Material: Nylon PA11 or PA12
- Cost: $15–25 per half (incl. shipping)
- Quality: Excellent, smooth finish
- Lead time: 1–2 weeks

**Option 3: Injection Molding (Production)**
- Requires mold ($3k–5k tool cost, amortized over 100+ units)
- Per-part cost: $2–5
- Lead time: 4–8 weeks
- Quality: Excellent, repeatable finish

---

### 6.2 Aluminum Plate Machining

**Vendor:** OnlineMetals, Xometry, local CNC shop
- Material: 6061-T6 aluminum billet
- Thickness: 1.5mm
- Finish: Black anodize
- Lead time: 1–2 weeks
- Cost per plate: $10–15

---

### 6.3 PCB Fabrication & Assembly

**PCB Only (Gerbers):**
- Vendor: JLC PCB, Oshpark
- Lead time: 3–5 days
- Cost: $5–15 for 5-unit run (4-layer, 1.6mm)

**PCB + Assembly (BOM soldering):**
- Vendor: JLC PCB (JLCPCB.com)
- Provide BOM + CPL file (component placement)
- Lead time: 5–7 days
- Cost: PCB + labor (~$3–5 per assembly)

---

## 7. Tolerances & Quality Control

### 7.1 Critical Dimensions

| Feature | Tolerance | Method |
|---------|-----------|--------|
| PCB hole to mounting post | ±0.2mm | Drill or CNC |
| Case wall thickness | ±0.3mm | FDM post-processing |
| Aluminum plate flatness | ±0.5mm | Precision CNC |
| Switch pocket depth | ±0.1mm | Hotswap tolerance |
| Magnet pocket depth | ±0.2mm | Magnetic alignment |
| Battery pocket depth | ±1.0mm | Functional tolerance |

---

### 7.2 Cosmetic Standards

- [ ] No visible layer lines (FDM)
- [ ] No sharp edges (sanded smooth)
- [ ] No warping (>2mm deviation)
- [ ] Consistent matte finish
- [ ] No discoloration or stains

---

## 8. Field Serviceability

### 8.1 Replaceable Components

- **Battery:** Access via side panel, JST connector (2 min)
- **Switches:** Hotswap, individual replacement (30 sec per switch)
- **Keycaps:** Standard stem, pull off and replace (30 sec)
- **Encoder knob:** Press-fit or screw-on, easy removal (1 min)
- **PCB:** Unscrew 4 posts, disconnect battery JST (5 min)

### 8.2 Warranty & Repair

- **Battery life:** Rated 500 cycles (~2 years heavy use)
- **Hotswap sockets:** Rated 100 insertions (well exceeded in typical use)
- **Mechanical:** 2-year material defect warranty
- **Electrical:** 1-year component failure warranty

---

## 9. Cost Breakdown

**Per Left/Right Half:**
- Case (3D-printed): $18
- PCB + components: $35
- Plate (aluminum): $12
- Battery: $5
- Switches (58×): $58 (@ $1 each)
- Keycaps (58×): $80 (@ $1.40 each, custom sculpted)
- Hardware (connectors, magnets, fasteners): $8
- **Subtotal: $216 per half**

**Tenkey Module:**
- Case + PCB: $25
- Encoder: $3
- OLED: $2
- Battery: $5
- Switches (20×): $20
- Keycaps (20×): $30
- Hardware: $5
- **Subtotal: $90**

**Full System (Left + Right + Tenkey):**
- **~$522 in parts + labor**
- At-cost pricing: $450–500 per board if self-assembled

---

## 10. Future Enhancements

### v0.2 Design Improvements

- [ ] Integrated wireless charging (Qi coil in bottom plate)
- [ ] Soft-touch rubberized case coating (aesthetic, grip)
- [ ] Adjustable tent angle (magnetic kickstand)
- [ ] Integrated cable management (storage on inside)
- [ ] Heavier aluminum case option (premium variant)

### v0.3 Manufacturing

- [ ] Injection-molded case (volume >50 units)
- [ ] Wireless charging (no USB needed)
- [ ] Premium POM case option
- [ ] Custom keycap sculpting (per user preference)

---

## 11. Assembly Checklist for User

```
□ Unbox all components
□ Install brass inserts into case (if not pre-installed)
□ Mount PCB with 4× M2 screws
□ Insert battery into pocket, connect JST
□ Verify USB charging (LED briefly illuminates)
□ Place aluminum plate onto PCB
□ Install all switches (press until click)
□ Install keycaps on stems
□ Connect left ↔ right via daisy-chain USB or wireless
□ Flash firmware (SWD programmer needed)
□ Test matrix (all 58+58 keys should register)
□ Pair with PC via BLE
□ Enjoy!
```

---

## Next Steps

1. **CAD Design** — Create 3D models in Fusion 360 or FreeCAD
2. **Prototype** — 3D print single unit, verify fit
3. **PCB Layout** — Route schematic into 4-layer board
4. **Mechanical Assembly** — Test hotswap, battery access
5. **Firmware Upload** — Flash via SWD, validate all I/O
6. **Small Production Run** — 3–5 units for beta testing
7. **User Feedback** — Iterate on case design, ergonomics

