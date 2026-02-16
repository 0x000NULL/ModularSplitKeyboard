# Component Placement & BOM Mapping Reference

## Component Location Map (XY Coordinates in mm)

### MCU & Clock Section

| Ref | Component | Package | X | Y | Rotation | Layer | Notes |
|-----|-----------|---------|---|---|----------|-------|-------|
| U1 | nRF52840 | QFN-48-1EP_7x7mm | 50 | 50 | 0° | Top | Main MCU, 64MHz, 1MB flash |
| Y1 | 32MHz XTAL | Oscillator_SMD_2.5x2mm | 50 | 100 | 0° | Top | Main system clock |
| Y2 | 32.768kHz XTAL | Oscillator_SMD_2.5x2mm | 80 | 100 | 0° | Top | RTC sleep clock |
| C1 | 16pF | C_0603_1608Metric | 45 | 105 | 0° | Top | Y1 load cap |
| C2 | 16pF | C_0603_1608Metric | 55 | 105 | 0° | Top | Y1 load cap |
| C3 | 15pF | C_0603_1608Metric | 75 | 105 | 0° | Top | Y2 load cap |
| C4 | 15pF | C_0603_1608Metric | 85 | 105 | 0° | Top | Y2 load cap |
| C5–C8 | 100nF | C_0603_1608Metric | 45/55/65/75 | 60 | 0° | Top | MCU decoupling (4× total) |
| C9 | 10µF | C_1206_3216Metric | 40 | 70 | 0° | Top | MCU bulk cap |

### Power Distribution Section

| Ref | Component | Package | X | Y | Rotation | Layer | Notes |
|-----|-----------|---------|---|---|----------|-------|-------|
| U2 | LTC4412 | SOIC-8_3.9x4.9mm | 80 | 50 | 0° | Top | Ideal diode, USB priority |
| U3 | BQ24074 | MSOP-10_3x3mm | 120 | 50 | 0° | Top | Battery charger IC |
| U4 | DW01A | SOT-23-6_L6.38mm_W3.65mm | 150 | 50 | 0° | Top | Battery protection |
| U5 | TPS62740 | SOT-23-6_L6.38mm_W3.65mm | 180 | 50 | 0° | Top | 3.3V buck regulator |
| C10 | 10µF | C_1206_3216Metric | 75 | 50 | 0° | Top | U2 input cap |
| C11 | 10µF | C_1206_3216Metric | 85 | 50 | 0° | Top | U2 output cap |
| C12 | 10µF | C_1206_3216Metric | 115 | 50 | 0° | Top | U3 input cap |
| C13 | 10µF | C_1206_3216Metric | 125 | 50 | 0° | Top | U3 output cap |
| C14 | 100µF | C_1206_3216Metric | 135 | 50 | 0° | Top | U3 bulk cap |
| C15 | 100nF | C_0603_1608Metric | 140 | 50 | 0° | Top | U3 bypass cap |
| C16 | 10µF | C_1206_3216Metric | 175 | 50 | 0° | Top | U5 input cap |
| C17 | 10µF | C_1206_3216Metric | 185 | 50 | 0° | Top | U5 output cap |
| L1 | 1µH | L_1210_3225Metric | 165 | 50 | 0° | Top | U5 buck inductor |
| TVS1 | PESD5V0L1BA | SOD-323 | 35 | 195 | 0° | Top | USB ESD protection |
| DIODE1 | SS54 | SMA_Diode | 40 | 195 | 0° | Top | USB Schottky (optional) |
| R1 | 5.1kΩ | R_0603_1608Metric | 30 | 220 | 0° | Top | USB CC pull-down |
| R2 | 5.1kΩ | R_0603_1608Metric | 35 | 220 | 0° | Top | USB CC pull-down |

### Voltage Rails (Decoupling)

| Ref | Component | Package | X | Y | Rotation | Layer | Notes |
|-----|-----------|---------|---|---|----------|-------|-------|
| C18 | 100nF | C_0603_1608Metric | 60 | 85 | 0° | Top | RF rail bypass |
| C19 | 100nF | C_0603_1608Metric | 70 | 85 | 0° | Top | RF rail bypass |
| C20 | 470µF | C_Radial_D8.0mm_W3.5mm | 50 | 250 | 0° | Top | LED bulk cap (first in chain) |

### USB & Battery Connectors

| Ref | Component | Package | X | Y | Rotation | Layer | Notes |
|-----|-----------|---------|---|---|----------|-------|-------|
| J1 | USB-C Receptacle | USB_C_Receptacle_GCT_USB4085 | 30 | 200 | 0° | Top | Main USB connector |
| J2 | JST-PH 2-pin | JST-PH-2EASM_1x02 | 30 | 280 | 0° | Top | Battery connector |
| J3 | SWD Header | PinHeader_1x03_P2.54mm | 70 | 200 | 90° | Top | Debug interface (optional) |

### Matrix Diodes (1N4148, SOD-123)

**Organization:** 6 rows × 11 columns = 66 total diodes

| Row | Refs | X Range | Y Range | Notes |
|-----|------|---------|---------|-------|
| 0 | D1–D11 | 40–72 | 270 | Row 0 column access |
| 1 | D12–D22 | 40–72 | 285 | Row 1 column access |
| 2 | D23–D33 | 40–72 | 300 | Row 2 column access |
| 3 | D34–D44 | 40–72 | 315 | Row 3 column access |
| 4 | D45–D55 | 40–72 | 330 | Row 4 column access |
| 5 | D56–D66 | 40–72 | 345 | Row 5 column access |

**Pattern:** All diodes in single row placed horizontally, cathode toward row trace, anode toward column trace

### Column Pull-Up Resistors (10kΩ Network)

| Ref | Component | Package | X | Y | Rotation | Layer | Notes |
|-----|-----------|---------|---|---|----------|-------|-------|
| R4–R14 | 10kΩ array | CAT16-103J4LF (10-pin SIP) | 73 | 140 | 0° | Top | 11× columns, 10kΩ each |

### RGB LED Chain (SK6812 Mini-E)

**Path:** GPIO pin 29 (MCU) → LED1 → LED2 → ... → LED58 → End

| LED # | Refs | X | Y | Notes | Bulk Cap |
|-------|------|---|---|-------|----------|
| 1 | LED1 | 50 | 250 | First LED, data input | C20 (470µF) |
| 2–10 | LED2–LED10 | 55–90 | 250 | First group | C21 (100nF @ LED10) |
| 11–20 | LED11–LED20 | 55–90 | 260 | Second group | C22 (100nF @ LED20) |
| 21–30 | LED21–LED30 | 55–90 | 270 | Third group | C23 (100nF @ LED30) |
| ... | ... | ... | ... | Continue pattern | ... |
| 51–58 | LED51–LED58 | 55–90 | 340 | Last group | C30 (100nF @ LED58) |

**Note:** 58 LEDs total, 5V power distributed, single data line (GPIO 29)

### Hall Effect Sensor

| Ref | Component | Package | X | Y | Rotation | Layer | Notes |
|-----|-----------|---------|---|---|----------|-------|-------|
| HALL1 | SS41 | SOT-23-3_L2.9mm_W2.7mm | 120 | 200 | 0° | Top | Magnetic dock sensor |
| R15 | 10kΩ | R_0603_1608Metric | 110 | 190 | 0° | Top | Hall pull-up to 3.3V |
| C31 | 100nF | C_0603_1608Metric | 125 | 190 | 0° | Top | Hall debounce cap |

### Optional Tenkey Module Components (If Assembled)

| Ref | Component | Package | X | Y | Rotation | Layer | Notes |
|-----|-----------|---------|---|---|----------|-------|-------|
| ENC1 | EC11 Encoder | Rotary_Encoder_EC11_DoubleRow | 60 | 330 | 0° | Top | 24 detents, 5-pin |
| OLED1 | SSD1306 OLED | OLED_SSD1306_4pin_Header | 80 | 330 | 0° | Top | 128×32 I2C display |
| R_enc1–R_enc3 | 10kΩ | R_0603_1608Metric | 65/70/75 | 320 | 0° | Top | Encoder debounce |
| C_enc1–C_enc3 | 100nF | C_0603_1608Metric | 65/70/75 | 340 | 0° | Top | Encoder bypass |
| C_oled1, C_oled2 | 100nF | C_0603_1608Metric | 85/90 | 320 | 0° | Top | OLED bypass |
| LED1–LED20 | SK6812 Mini-E | LED_SK6812_MINI_E | 55–85 | 360 | 0° | Top | Tenkey RGB (20 total) |

---

## BOM Summary (Per Left/Right Half)

### Integrated Circuits (5)

| Qty | Reference | Part Number | Value | Package | Supplier | Notes |
|-----|-----------|-------------|-------|---------|----------|-------|
| 1 | U1 | nRF52840-QFAA | 64MHz ARM Cortex-M4 BLE | QFN-48 | Nordic | Main MCU |
| 1 | U2 | LTC4412IDD | Ideal diode IC | SOIC-8 | Analog Devices | USB→5V priority |
| 1 | U3 | BQ24074RSNTR | 1A input charger | MSOP-10 | Texas Instruments | Battery charger |
| 1 | U4 | DW01A | 2S LiPo protection | SOT-23-6 | Shenzhen | Battery protection |
| 1 | U5 | TPS62740DRVT | 3.3V buck, 2MHz | SOT-23-6 | Texas Instruments | 5V→3.3V converter |

### Crystals & Oscillators (2)

| Qty | Reference | Part Number | Value | Package | Supplier | Notes |
|-----|-----------|-------------|-------|---------|----------|-------|
| 1 | Y1 | FC-135 32.000M-T1 | 32MHz ±10ppm | 2-pad SMD | Digi-Key | Main clock |
| 1 | Y2 | ECS-3225S-320-13-AEN-TR | 32.768kHz ±20ppm | 2-pad SMD | Digi-Key | RTC clock |

### Capacitors (31 Total)

| Qty | Value | Package | Part Number | Supplier | Application |
|-----|-------|---------|-------------|----------|-------------|
| 4 | 100nF | 0603 | GRM188R71A104KA01L | Murata | MCU decoupling |
| 2 | 16pF | 0603 | CL10B160JB8NNNC | Samsung | Y1 load caps |
| 2 | 15pF | 0603 | CL10C150JB8NNNC | Samsung | Y2 load caps |
| 2 | 100nF | 0603 | GRM188R71A104KA01L | Murata | RF supply decoupling |
| 4 | 10µF | 1206 | GRM31CR61A106KA19L | Murata | Power supply bypass |
| 1 | 100µF | 1206 | GRM31CR61A107KE19L | Murata | Battery charger bulk |
| 10 | 100nF | 0603 | GRM188R71A104KA01L | Murata | LED bypass (per 10 LEDs) |
| 1 | 470µF | Radial | APXE500ARA471MG15S | Nichicon | LED bulk cap (first LED) |
| 3 | 100nF | 0603 | GRM188R71A104KA01L | Murata | Encoder/Hall debounce |
| 2 | 100nF | 0603 | GRM188R71A104KA01L | Murata | OLED bypass |

### Resistors (15 Total)

| Qty | Value | Package | Part Number | Supplier | Application |
|-----|-------|---------|-------------|----------|-------------|
| 2 | 5.1kΩ | 0603 | CRCW06035K10FKEA | Vishay | USB CC pull-down |
| 11 | 10kΩ | Network | CAT16-103J4LF | TE Connectivity | Column pull-ups |
| 1 | 10kΩ | 0603 | CRCW060310K0FKEA | Vishay | Hall sensor pull-up |
| 3 | 10kΩ | 0603 | CRCW060310K0FKEA | Vishay | Encoder debounce |
| 1 | 0.1Ω | 1206 | LVK12R10JTR | Vishay | Charge current sense (BQ24074) |

### Diodes & Inductors (67)

| Qty | Reference | Part Number | Value | Package | Supplier | Notes |
|-----|-----------|-------------|-------|---------|----------|-------|
| 66 | D1–D66 | 1N4148WS | 200mA switching diode | SOD-123 | Digi-Key | Matrix diodes |
| 1 | TVS1 | PESD5V0L1BA | 5V ESD suppressor | SOD-323 | NXP | USB protection |
| 1 | DIODE1 | SS54 | 40V 5A Schottky | SMA | Digi-Key | USB input (optional) |
| 1 | L1 | CDRH2D16/LDTR | 1µH 2A | 1210 | Vishay | TPS62740 inductor |

### Connectors (3)

| Qty | Reference | Part Number | Type | Package | Supplier | Notes |
|-----|-----------|-------------|------|---------|----------|-------|
| 1 | J1 | UX60-MB-5ST | USB-C receptacle | SMD | GCT | Main charging port |
| 1 | J2 | B2B-XH-A(LF)(SN) | JST-XH 2-pin | TH | JST | Battery connector |
| 1 | J3 | PinHeader_1x03 | Debug header | TH 2.54mm | Generic | SWD (SWDIO/SWDCLK/GND) |

### RGB LEDs (58)

| Qty | Reference | Part Number | Value | Package | Supplier | Notes |
|-----|-----------|-------------|-------|---------|----------|-------|
| 58 | LED1–LED58 | SK6812 Mini-E | 5V WS2812B compatible | 3535 (3.5×3.5mm) | Adafruit/Aliexpress | RGB chain, 5V power |

### Hall Sensor (1)

| Qty | Reference | Part Number | Value | Package | Supplier | Notes |
|-----|-----------|-------------|-------|---------|----------|-------|
| 1 | HALL1 | SS41 | 27mV/mT linear | SOT-23-3 | Digi-Key | Dock alignment sensor |

---

## Manufacturing BOM (Ready for Fabricator)

### Electronics Only (Per Half)

| Category | Count | Total Cost | Notes |
|----------|-------|-----------|-------|
| ICs | 5 | $12.50 | MCU, charger, protection, buck |
| Passives (R/C/L) | 49 | $3.50 | Resistors, caps, inductor |
| Diodes | 67 | $4.00 | Matrix + protection |
| LEDs | 58 | $23.20 | SK6812 Mini-E RGB chain |
| Connectors | 3 | $1.50 | USB, battery, debug |
| Hall Sensor | 1 | $0.65 | Dock sensor |
| **Subtotal** | **183** | **$45.35** | Electronics only |
| **+ PCB** | | $5-10 | JLC PCB 5-unit run |
| **+ Battery** | | $5.00 | 2000mAh Li-ion |
| **Per Half Total** | | **$55-60** | Ready to assemble |

### Full System (2 halves + 1 tenkey)

| Module | Electronics | PCB | Battery | Total |
|--------|-------------|-----|---------|-------|
| Left half | $45 | $5 | $5 | $55 |
| Right half | $45 | $5 | $5 | $55 |
| Tenkey | $30 | $3 | $5 | $38 |
| **Total** | **$120** | **$13** | **$15** | **$148** |

---

## Assembly Time Estimate

| Task | Time | Notes |
|------|------|-------|
| PCB inspection & cleaning | 15 min | Solder mask defects, dust |
| Solder paste application | 10 min | Stencil method (if hand-soldering) |
| ICs placement | 15 min | U1-U5, tweezers required |
| Crystals & passives | 20 min | C1-C31, R1-R15, L1 |
| Diodes & LEDs | 30 min | 66 diodes + 58 LEDs (tedious!) |
| Reflow / hand-solder | 45 min | Reflow oven or soldering iron |
| Connectors (TH) | 15 min | J1, J2, J3 |
| Inspection & cleaning | 20 min | Magnifying glass, isopropyl alcohol |
| Testing (continuity/power) | 15 min | Multimeter checks |
| **Total per half** | **185 min** | **~3 hours** |
| **2 halves + tenkey** | **~9-10 hours** | Plus troubleshooting time |

**Recommended:** Use PCB assembly service for SMD components (saves 2-3 hours, ~$30-50).

---

## Supplier Recommendations

### Primary (US-based, Fast)
- **Digi-Key:** www.digikey.com (2-3 day shipping)
- **Mouser:** www.mouser.com (2-3 day shipping)
- **Adafruit:** www.adafruit.com (LEDs, connectors)

### Budget (China, Slower)
- **Aliexpress:** www.aliexpress.com (14-30 day shipping)
- **Taobao:** www.taobao.com (Chinese suppliers)

### PCB Fabrication
- **JLC PCB:** www.jlcpcb.com (fast, $5-15 per unit)
- **Oshpark:** https://oshpark.com (premium quality)
- **EasyEDA:** www.easyeda.com (integrated design + fab)

---

**Last Updated:** 2025-02-16  
**Version:** 0.1  
**Status:** Ready for ordering & assembly ✓
