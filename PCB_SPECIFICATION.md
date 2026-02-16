# PCB Design & Electrical Specification — ModularSplitKeyboard v0.1

## 1. Schematic Design Checklist

### 1.1 Power Distribution

**[ ] USB Input Stage**
- USB-C receptacle (UX60-MB-5ST or equivalent)
- Schottky diode on VBUS (SS54 or SB240)
- 5.1kΩ pull-down resistors on CC lines (for dead battery charging)
- 4.7µF ceramic capacitor near USB connector

**[ ] Protection & Ideal Diode**
- TVS diode on VBUS (ESD9B5.0ST5G)
- Ideal diode IC: LTC4412 or TPS2113A
  - Input 1: USB VBUS
  - Input 2: Battery (through BQ24074 charger)
  - Output: System 5V rail
- 10µF bulk capacitor downstream of ideal diode

**[ ] Battery Charger (per half)**
- IC: BQ24074 (1A input, 2A battery)
- Input from daisy-chain 5V rail (via ideal diode priority)
- Sense resistor (Rsns) for charge current
- Thermistor input (NTC 10kΩ) for safety
- ByPass capacitor (10µF) on VBUS input
- 100µ on output

**[ ] Battery Management IC (per half)**
- IC: DW01A (2S or 1S cell protection)
- Connects directly to 2000mAh Li-ion cell
- Pads: B+ (output), B- (GND), P (thermistor optional)
- Small PCB footprint (6-pin SOT)

**[ ] LDO 3.3V Regulator (per module)**
- IC: TPS62740 (2MHz buck, 600mA) or LD1117S33TR
- Input: 5V rail (from ideal diode)
- Output: 3.3V for MCU, RF, peripherals
- 10µF input, 10µF output capacitors (ceramic)
- 1µH series inductor on input (buck only)

**[ ] RF Power Supply (dedicated)**
- Separate 3.3V with 2.2µF + 100nF capacitors near nRF52840 RF pins
- 100nF on VDDH (if present)
- Low ESR capacitors preferred

---

### 1.2 MCU & Clock

**[ ] nRF52840 Microcontroller**
- BGA48 or QFN48 footprint
- Decoupling: 100nF per power pin (min 4x for VDD)
- 10µF bulk on main supply
- RF shielding keepout: 15mm from antenna traces

**[ ] Crystal Oscillator (32MHz)**
- External XTAL: 32.0 MHz ±10ppm
- Load capacitors: 16pF to GND (per side)
- Footprint: 2-pad SMD or 4-pad

**[ ] Low-Frequency Clock (32.768kHz)**
- RTC oscillator for sleep timing
- Load caps: 15pF (per side)
- Traces: Differential pair, 100Ω impedance

**[ ] SWD Debug Port (optional)**
- 3-pin header: SWDIO, SWDCLK, GND
- 10kΩ pull-up on SWDIO
- For development/debugging only

---

### 1.3 Matrix & GPIO

**[ ] Key Matrix Diodes**
- 1N4148 SOD-123 (one per switch)
- Cathode to row, anode to column
- Recommended orientation: Silk-screened marking visible
- Grouped by row for easy assembly

**[ ] Pull-up Resistors (Column)**
- 10kΩ per column (11 per half, 4 per tenkey)
- Simple network resistor: CAT16-103J4LF (resistor array)

**[ ] ESD Protection (optional)**
- ESD suppressor on matrix inputs if external connectors used
- Example: Diodes Inc. DPPAK6

---

### 1.4 RGB LED System

**[ ] SK6812 Mini-E LED Chain**
- 58 per half (left), 58 per half (right), 20 per tenkey
- Single data line from GPIO pin 29
- 5V power (from system rail via ideal diode)
- GND

**[ ] LED Decoupling**
- 470µF bulk capacitor near first LED
- 100nF ceramic per 10 LEDs (distributed)
- Keep traces short & wide (>10mil)

**[ ] LED Voltage Regulation (optional)**
- If VBUS drops below 4.5V, LEDs may flicker
- Alternative: Dedicated 5V boost converter (TPS61023)

---

### 1.5 Battery & Charging

**[ ] Battery Connector**
- JST PH 2.0 connector (standard RC battery connector)
- Keying: Prevents reverse insertion
- Use quality connectors (JST official, not counterfeits)

**[ ] Battery Protection**
- DW01A provides:
  - Over-voltage protection (OVP)
  - Under-voltage protection (UVP)
  - Over-current protection (OCP)
  - Short-circuit protection
- Test: Attempt short-circuit → P line should disconnect

**[ ] Charge Current Tuning**
- BQ24074: Set via Rsns resistor
- For 2000mAh: Use 0.1Ω sense resistor (1A charging)
- Formula: Icharge = 10V / (Rsns × 1000)

---

### 1.6 Hall Effect Dock Sensor

**[ ] SS41 Linear Hall Sensor**
- 3-pin: VCC, GND, OUT
- Sensitivity: 27 mV/mT
- Pulls OUT low when magnet near (<1cm)
- 10kΩ pull-up to 3.3V

**[ ] Debouncing**
- Hardware: 100nF capacitor on output
- Software: Read every 100ms, require 5 consecutive same reads

---

### 1.7 Encoder (Tenkey Only)

**[ ] EC11 Rotary Encoder**
- 5-pin footprint (A, B, SW, GND, GND)
- 24 detents, integrated pushbutton
- 10kΩ pull-ups on A, B, SW
- 100nF debounce caps on each line

**[ ] GPIO Assignment**
- Pin 3: Encoder A (interrupt)
- Pin 4: Encoder B
- Pin 5: Encoder Switch
- Software debouncing in firmware

---

### 1.8 OLED Display (Tenkey Only)

**[ ] 0.91" I2C OLED (SSD1306)**
- I2C address: 0x3C (default, no jumpers needed)
- 128×32 resolution
- 4-pin: VCC, GND, SDA, SCL

**[ ] I2C Pullups**
- 4.7kΩ pull-ups on SDA + SCL (if not on module)
- Capacitors: 100nF decoupling on VCC

---

### 1.9 USB-C Connectors (per module)

**[ ] USB-C Receptacle**
- UX60-MB-5ST or GCT USB4085-GF
- 5.1kΩ pull-downs on both CC pins
- TVS on VBUS (SMA4F20A)

**[ ] Daisy-Chain Pins**
- Utilize USB-C SBU1/SBU2 pins (or separate pogo pins)
- Carry 5V + GND + optional data (I2C)
- Connector design: Magnetic pogo pins for alignment

---

## 2. PCB Layout Rules

### 2.1 Stackup (4-layer)

```
Layer 1 (Top):    Signals + Pads
Layer 2:          Ground Plane (solid)
Layer 3:          5V & 3.3V Power Planes
Layer 4 (Bottom): Signals + Pads
```

**Thickness:** 1.6mm FR-4, 1oz copper (default)

---

### 2.2 Trace Width & Spacing

| Net | Width | Spacing | Via Size |
|-----|-------|---------|----------|
| Matrix 5V | 12mil | 12mil | 12mil |
| RGB 5V | 16mil | 12mil | 12mil |
| 3.3V | 10mil | 10mil | 12mil |
| Signal | 8mil | 8mil | 12mil |
| GND | 12mil+ | 8mil | 12mil |

---

### 2.3 RF Layout (nRF52840)

**Critical:**
- **Antenna trace:** 3mm wide, 50Ω impedance
- **Keepout:** 15mm from metal plate, 5mm from other traces
- **Via placement:** One via per pin on nRF52840
- **Ground return:** Continuous GND plane under RF traces
- **Decoupling:** 100nF within 5mm of RF pins

---

### 2.4 USB Layout

- USB_DP / USB_DN: Differential pair
  - Trace width: 5mil
  - Spacing: 5mil
  - Length matched to ±2mm
  - Impedance: 90Ω differential
- Series resistor: 22Ω per line (optional, for EMI)

---

### 2.5 Battery Power Routing

- Battery → DW01A (short, direct)
- DW01A → BQ24074 (short)
- BQ24074 → Ideal Diode (short)
- Ideal Diode output → 5V plane (via large pad)
- Separate pads for Battery return path

---

### 2.6 Ground Plane

- Continuous plane on Layer 2
- Stitching vias (12mil, 50mil spacing) around perimeter
- Multiple vias from top/bottom to GND plane
- Return path for all high-speed signals

---

## 3. Component Schematic

### 3.1 Power Section (Ideal Diode Selection)

**Option A: LTC4412 (Recommended)**
- Lower quiescent current (~1mA)
- Adjustable threshold (via resistive divider)
- Supports up to 2.5A
- Cost: ~$1.50

**Option B: TPS2113A (Alternative)**
- Integrated USB detection
- Automatic input selection
- Supports up to 2A
- Cost: ~$2.00

---

### 3.2 Battery Charger (BQ24074)

**Key Settings:**
- Input current limit: 1A (jumper selectable)
- Battery charge current: 500mA–2A (via Rsns)
- Pre-charge current: 100mA
- Thermistor sensing: Optional (use GND if not present)

**Design Tip:** Use 0805 resistors for easy debugging (adjust Rsns if charging speed wrong)

---

### 3.3 Battery Protection (DW01A)

**Pin Configuration:**
- Pin 1: B+ (output to load)
- Pin 2: B- (to battery negative)
- Pin 3: P (pull-down via resistor, typically no thermistor needed)
- Pins 4–6: GND

**Integrated FETs:**
- Discharge FET protects against OVP/OCP
- Charge FET protects during DW01A reset

---

## 4. Manufacturing Notes

### 4.1 PCB Fabrication

**Specifications:**
- 4-layer, 1.6mm, FR-4
- 1oz copper (outer), 0.5oz (inner)
- Solder mask: Green (standard)
- Silkscreen: White
- Panelization: 2×3 for per-half modules, 1×1 for tenkey

**Fab Partner:** JLC PCB, Oshpark, or similar

---

### 4.2 Assembly (Hand-Solderable)

**Recommendation:** Use 0805 passives, QFN48 (easier than BGA)
- DIP header for SWD (optional)
- Through-hole battery connector
- All components >0.65mm pitch for hand assembly

---

### 4.3 BOM Example (Per Left Half)

| Qty | Reference | Value | Footprint | Notes |
|-----|-----------|-------|-----------|-------|
| 1 | U1 | nRF52840 | QFN48 | Microcontroller |
| 1 | U2 | TPS62740 | SOT23-6 | 3.3V buck |
| 1 | U3 | LTC4412 | DFN8 | Ideal diode |
| 1 | U4 | BQ24074 | MSOP10 | Battery charger |
| 1 | U5 | DW01A | SOT23-6 | Battery protection |
| 1 | Y1 | 32MHz XTAL | 2-pin | Main clock |
| 1 | Y2 | 32.768kHz XTAL | 2-pin | RTC |
| 66 | D1–D66 | 1N4148 | SOD-123 | Matrix diodes |
| 11 | R1–R11 | 10k | 0805 | Column pull-ups |
| 1 | R_sense | 0.1Ω | 1206 | Charge current |
| 58 | LED1–LED58 | SK6812 Mini-E | 3535 | Per-key RGB |
| Various | C* | Capacitors | 0805/1206 | See schematic |
| 1 | J1 | USB-C | UX60-MB-5ST | Main connector |
| 1 | J2 | JST PH 2.0 | 2-pin | Battery connector |
| 1 | SW1 | Soft power | SPST | Optional power button |

---

## 5. Testing & Validation

### 5.1 Pre-Assembly Checklist

- [ ] PCB visually inspected (no solder bridges, clean)
- [ ] BOM verified against schematic
- [ ] Component footprints match PCB designators
- [ ] All capacitors & resistors rated for voltage/current
- [ ] Battery connector polarity verified
- [ ] Antenna clearance confirmed (>15mm from metal)

### 5.2 Post-Assembly Testing

**Power-on Test:**
- Multimeter: Measure 5V rail (should be ±10%)
- Multimeter: Measure 3.3V rail (should be ±3%)
- Current draw: Idle <50mA (with BLE disabled)

**Functionality Test:**
- [ ] Firmware flashes via SWD
- [ ] Serial debug output (UART) works
- [ ] Matrix scanning: All 66 keys register
- [ ] RGB test: All 58 LEDs light (white)
- [ ] Battery charging: LED indicator illuminates
- [ ] Wireless: BLE pairing succeeds
- [ ] ESB sync: Right half responds to left <5ms

---

## 6. Revision Control

### v0.1 (Current)

- Initial release
- nRF52840, LTC4412 ideal diode, BQ24074 charger
- 4-layer PCB, 1.6mm
- DFN/QFN components for hand assembly
- All modules identical (compile-time role selection)

### v0.2 (Planned)

- Switch to QFN48 (easier hand assembly)
- Add WiFi optional header (for future)
- Optimize power plane routing
- Add test pads for ESD/EMI measurements

---

## 7. Cost Estimate

**Per Module (Left/Right Half):**
- PCB: $5–10 (Oshpark or similar, 3-unit run)
- Components: $25–35
- Battery: $5 (2000mAh Li-ion)
- Connector/hardware: $3
- **Total: $38–53 per half**

**Tenkey Module:**
- PCB: $3–5
- Components: $20–25
- Encoder, OLED: $5
- Battery: $5
- **Total: $33–40 per module**

**Full System (Left + Right + Tenkey):**
- **~$105–150** in component cost (excluding labor)

---

## Next Steps

1. **Schematic review** — Check power flow, RF layout
2. **PCB layout** — Import netlist, route traces
3. **Fab submission** — Upload Gerbers to JLC PCB
4. **BOM sourcing** — Verify all parts available (China suppliers, Digi-Key)
5. **Assembly** — Hand-solder or order assembly service
6. **Testing** — Functional validation per section 5.2
7. **Firmware integration** — Upload firmware.hex via SWD

