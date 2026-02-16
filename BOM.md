# Bill of Materials — ModularSplitKeyboard v0.1

## Summary

**Total Components:** ~150 per half + ~80 per tenkey module  
**Total Cost:** ~$60 electronics per half, ~$25 per tenkey  
**Lead Time:** 2–4 weeks (from mixed suppliers)  
**Assembly Time:** 2–3 hours per half (hand-soldering optional)

---

## Electronic Components (Per Left/Right Half)

### Microcontroller & RF

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| U1 | 1 | nRF52840 | Nordic BLE + ESB MCU | QFN48 | 64MHz, 1MB flash | Digi-Key | $8.50 |
| Y1 | 1 | 32MHz XTAL | Main clock crystal | 2-pad SMD | 32.000 MHz | Digi-Key | $0.50 |
| Y2 | 1 | 32.768kHz XTAL | RTC clock | 2-pad SMD | 32768 Hz | Digi-Key | $0.30 |
| C1, C2 | 2 | 16pF Capacitor | Crystal load caps | 0603 | 16pF | Digi-Key | $0.10 |
| C3, C4 | 2 | 15pF Capacitor | RTC load caps | 0603 | 15pF | Digi-Key | $0.10 |
| C5–C8 | 4 | 100nF Capacitor | MCU decoupling | 0603 | 100nF | Digi-Key | $0.20 |
| C9 | 1 | 10µF Capacitor | MCU bulk cap | 1206 | 10µF | Digi-Key | $0.15 |

**Subtotal:** $10.00

### Power Distribution

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| U2 | 1 | LTC4412 | Ideal diode | SOIC-8 | 2.5A, 5V | Analog Devices | $2.50 |
| C10, C11 | 2 | 10µF Capacitor | Ideal diode caps | 1206 | 10µF | Digi-Key | $0.30 |
| TVS1 | 1 | PESD5V0L1BA | USB ESD suppressor | SOD-323 | 5V | Digi-Key | $0.25 |
| DIODE1 | 1 | SS54 | USB Schottky | SMA | 40V 5A | Digi-Key | $0.35 |
| R1, R2 | 2 | 5.1kΩ | USB CC pull-down | 0603 | 5.1kΩ | Digi-Key | $0.10 |

**Subtotal:** $3.50

### Battery Charging

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| U3 | 1 | BQ24074 | LiPo charger IC | MSOP10 | 1A input, 2A batt | TI | $2.00 |
| U4 | 1 | DW01A | Battery protection | SOT-23-6 | Over/under voltage | Digi-Key | $0.50 |
| R3 | 1 | 0.1Ω | Charge current sense | 1206 | 0.1Ω 1% | Digi-Key | $0.25 |
| C12, C13 | 2 | 10µF Capacitor | Charger bypass/output | 1206 | 10µF | Digi-Key | $0.30 |
| C14 | 1 | 100µF Capacitor | Charger bulk | 1206 | 100µF | Digi-Key | $0.20 |
| C15 | 1 | 100nF Capacitor | Charger bypass | 0603 | 100nF | Digi-Key | $0.05 |

**Subtotal:** $3.30

### Voltage Regulation

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| U5 | 1 | TPS62740 | 3.3V buck regulator | SOT23-6 | 2MHz, 600mA | TI | $1.50 |
| C16 | 1 | 10µF Capacitor | Buck input | 1206 | 10µF | Digi-Key | $0.15 |
| C17 | 1 | 10µF Capacitor | Buck output | 1206 | 10µF | Digi-Key | $0.15 |
| L1 | 1 | 1µH Inductor | Buck inductor | 1210 | 1µH 2A | Digi-Key | $0.30 |
| C18, C19 | 2 | 100nF Capacitor | RF rail bypass | 0603 | 100nF | Digi-Key | $0.10 |

**Subtotal:** $2.20

### Matrix & GPIO

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| D1–D66 | 66 | 1N4148 | Matrix diodes | SOD-123 | 200mA switching | Digi-Key | $3.30 |
| R4–R14 | 11 | 10kΩ network | Column pull-ups | CAT16-103J4LF | 10kΩ×11 | Digi-Key | $1.10 |
| C20 | 1 | 470µF | LED bulk cap | Electrolytic 6.3V | 470µF | Digi-Key | $0.50 |

**Subtotal:** $4.90

### RGB LED System

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| LED1–LED58 | 58 | SK6812 Mini-E | RGB LED chain | 3535 | 5V WS2812B compat | Adafruit | $23.20 |
| C21–C30 | 10 | 100nF Capacitor | LED bypass (per 10) | 0603 | 100nF | Digi-Key | $0.50 |

**Subtotal:** $23.70

### Hall Sensor & Debugging

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| HALL1 | 1 | SS41 | Hall effect sensor | SOT-23 | 27mV/mT | Digi-Key | $0.65 |
| R15 | 1 | 10kΩ | Hall pull-up | 0603 | 10kΩ | Digi-Key | $0.05 |
| C31 | 1 | 100nF | Hall debounce | 0603 | 100nF | Digi-Key | $0.05 |
| J1 | 1 | 3-pin SWD Header | Debug (optional) | 2.54mm | SWDIO/SWDCLK/GND | Digi-Key | $0.50 |

**Subtotal:** $1.25

### Connectors & Hardware

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| USB1 | 1 | USB-C Receptacle | Rear mount SMT | UX60-MB-5ST | 24-pin | GCT | $0.75 |
| BATT1 | 1 | JST-PH 2.0 | Battery 2-pin | 2.0mm pitch | Keyed | JST | $0.25 |
| Battery | 1 | 2000mAh Li-ion | 18650 form factor | 18×65mm | 3.7V 2A | Aliexpress | $5.00 |
| Magnets | 4 | 4mm Neodymium | Dock alignment | Dia 4mm, H 2mm | N52 | Aliexpress | $1.00 |
| M2 Inserts | 4 | Brass insert | PCB mounting | M2 threaded | 5mm depth | Digi-Key | $0.40 |
| M2 Screws | 4 | M2×6 Stainless | PCB mounting | Machine screw | — | Aliexpress | $0.20 |
| Resistor Array | 1 | CAT16-103J4LF | 10 resistor network | 10-pin SIP | 10kΩ×10 | Digi-Key | $0.35 |

**Subtotal:** $8.10

### Left/Right Half Total

| Category | Cost |
|----------|------|
| MCU & Clock | $10.00 |
| Power Distribution | $3.50 |
| Battery Charging | $3.30 |
| Voltage Regulation | $2.20 |
| Matrix & GPIO | $4.90 |
| RGB LED System | $23.70 |
| Hall Sensor | $1.25 |
| Connectors & Hardware | $8.10 |
| **Subtotal (Electronics)** | **$57.00** |
| **+ Mechanical (Case, Plate, Switches, Keycaps, Battery, Misc)** | **$250–300** |
| **Per Half Total** | **$307–357** |

---

## Tenkey Module Specific

| Ref | Qty | Part | Description | Package | Value | Supplier | Cost |
|-----|-----|------|-------------|---------|-------|----------|------|
| ENC1 | 1 | EC11 Rotary Encoder | 24 detent + switch | 5-pin TH | 20 clicks/rev | Digi-Key | $2.50 |
| OLED1 | 1 | 0.91" SSD1306 | 128×32 I2C display | 4-pin PCB header | Blue/White | Adafruit | $15.00 |
| R_enc1–R_enc3 | 3 | 10kΩ | Encoder debounce | 0603 | 10kΩ | Digi-Key | $0.15 |
| C_enc1–C_enc3 | 3 | 100nF | Encoder bypass | 0603 | 100nF | Digi-Key | $0.15 |
| C_oled1, C_oled2 | 2 | 100nF | OLED bypass | 0603 | 100nF | Digi-Key | $0.10 |
| Knob | 1 | POM 3D-printed | Custom knob | Custom | Dia 16mm | Self-print | $2.00 |
| LED1–LED20 | 20 | SK6812 Mini-E | Tenkey RGB | 3535 | 5V WS2812B compat | Adafruit | $8.00 |

**Tenkey Electronics:** $27.90  
**Tenkey Mechanical (case, PCB, switches, keycaps, battery):** $60–90  
**Tenkey Total:** $90–120

---

## Full System Cost Summary

| Module | Electronics | Mechanical | Battery | Total |
|--------|-------------|-----------|---------|-------|
| Left half | $57 | $150 | $5 | $212 |
| Right half | $57 | $150 | $5 | $212 |
| Tenkey | $28 | $50 | $5 | $83 |
| **System Total** | **$142** | **$350** | **$15** | **$507** |

**With assembly service:** +$50–100  
**DIY cost (self-assembled):** $507  
**Production cost (100+ units):** $200–250 per system

---

## Supplier Links (Reference)

### Primary Suppliers
- **Digi-Key:** www.digikey.com (US-based, fast shipping)
- **Mouser:** www.mouser.com (US-based)
- **Aliexpress:** www.aliexpress.com (China, slower but cheaper)
- **Adafruit:** www.adafruit.com (US, premium components)
- **TI/Analog Devices:** Direct (sample programs available)

### Mechanical
- **Protolabs:** www.protolabs.com (3D printing, CNC)
- **Xometry:** www.xometry.com (On-demand manufacturing)
- **JLC PCB:** www.jlcpcb.com (PCB fabrication + assembly)
- **Shapeways:** www.shapeways.com (3D printing)

---

## Ordering Strategy

### Phase 1: Component Validation (Week 1–2)
- [ ] Create Digi-Key cart (all components, get quotes)
- [ ] Check Aliexpress for cheaper alternatives
- [ ] Verify nRF52840 availability (longest lead time)
- [ ] Confirm battery sourcing (2000mAh Li-ion)

### Phase 2: PCB Order (Week 7)
- [ ] Upload Gerbers to JLC PCB
- [ ] Create CPL file (component placement)
- [ ] Order 5–10 units (assembly service optional)
- [ ] Lead time: 5–7 days

### Phase 3: Component Order (Week 7–8)
- [ ] Split order between Digi-Key (fast) & Aliexpress (cheap)
- [ ] Order 2–3× backup of critical parts (nRF52840)
- [ ] Lead time: Digi-Key 2–3 days, Aliexpress 2–4 weeks

### Phase 4: Mechanical Order (Week 7–8)
- [ ] Submit case CAD to 3D printing service
- [ ] Submit plate drawing to CNC shop
- [ ] Order switches & keycaps (group buy if possible)
- [ ] Lead time: 1–2 weeks

---

## Component Selection Notes

### nRF52840 (MCU) — CRITICAL PATH
- Only viable option for BLE + ESB support
- Expensive but proven in keyboards
- Sample programs available from Nordic
- Backup: Check GitHub issues if stock is low

### Battery (2000mAh Li-ion) — CRITICAL PATH
- Use quality cells (Samsung, Sony, Panasonic)
- Avoid counterfeits from unknown sellers
- 18650 form factor (standard)
- Alternative: Custom pouch cell (requires custom PCB pocket)

### Ideal Diode (LTC4412) — IMPORTANT
- Ensures left half charges right half
- Alternative: TPS2113A (slightly cheaper, similar function)
- SMD only (difficult to hand-solder)

### Charger (BQ24074) — IMPORTANT
- Integrates charge control + current limiting
- SMD only
- Alternative: TP4056 (cheaper but less integrated)

### LEDs (SK6812 Mini-E) — IMPORTANT
- Must match 5V rail
- WS2812B compatible (same protocol)
- Mini-E footprint (3535, smallest available)
- Alternative: APA102 (SPI, faster, more power)

### Hall Sensor (SS41) — NICE-TO-HAVE
- Could use mechanical switch as fallback
- Magnetic dock is cosmetic (not required for function)

---

## Cost Reduction Tips

**For DIY builders:**
- Buy in bulk with others (group buy on Aliexpress)
- Use assembly service for SMD parts (cheaper than hand-soldering)
- 3D print case yourself (if you have printer, just filament cost)
- Wait for component sales (Digi-Key, Mouser run regular deals)

**For production (100+ units):**
- nRF52840: $3–4 (volume pricing)
- BQ24074: $0.50–0.75
- LTC4412: $1–1.50
- LEDs: $0.30–0.50 each (vs $0.40 retail)
- PCB assembly: $2–5 per board (vs JLC's $3–8)
- **Target BOM: $80–100 per system** (vs $325 DIY)

---

## Quality Assurance Checklist

Before placing orders:
- [ ] All parts in stock (check Digi-Key, Mouser, Aliexpress)
- [ ] Lead times acceptable (4 weeks max)
- [ ] Pricing quotes saved (for budget tracking)
- [ ] Backup components identified (2× nRF52840, 2× batteries)
- [ ] No counterfeits (buy from authorized distributors)
- [ ] Datasheets downloaded & stored locally
- [ ] Part numbers verified against schematic
- [ ] Quantities double-checked (off-by-one errors common)

---

## Next Steps

1. **This week:** Create BOM in spreadsheet (Digi-Key, Aliexpress, Adafruit links)
2. **Week 3:** Finalize schematic & update part values
3. **Week 7:** Submit PCB, create CPL file, place orders
4. **Week 9:** Components arrive, sort & inventory
5. **Week 15:** First assembly & testing

