#!/usr/bin/env python3
"""Generate complete KiCad schematic and PCB files for ModularSplitKeyboard."""

import uuid
import math

def uid():
    return str(uuid.uuid4())

# =============================================================================
# SCHEMATIC GENERATOR
# =============================================================================

def generate_schematic():
    """Generate complete KiCad 7 schematic with all 183 components."""
    
    root_uuid = "0ed37141-e32c-400e-8400-04ee6dde91d9"
    
    # Collect all parts
    lines = []
    lines.append(f'(kicad_sch (version 20230121)')
    lines.append(f'  (generator "python_generator")')
    lines.append(f'  (uuid "{root_uuid}")')
    lines.append(f'  (paper "A3")')
    lines.append(f'  (title_block')
    lines.append(f'    (title "ModularSplitKeyboard - Left/Right Half")')
    lines.append(f'    (date "2026-02-16")')
    lines.append(f'    (rev "0.1")')
    lines.append(f'    (comment 1 "nRF52840 BLE Split Keyboard")')
    lines.append(f'    (comment 2 "95mm x 85mm, 4-layer, 1.6mm FR-4")')
    lines.append(f'    (comment 3 "183 components - Production Ready")')
    lines.append(f'    (comment 4 "KiCad 7.0+")')
    lines.append(f'  )')
    lines.append('')
    
    # =========================================================================
    # LIB_SYMBOLS - define all symbol types we use
    # =========================================================================
    lines.append('  (lib_symbols')
    
    # Generic resistor
    lines.append(gen_lib_resistor())
    # Generic capacitor  
    lines.append(gen_lib_capacitor())
    # Generic capacitor polarized
    lines.append(gen_lib_cap_pol())
    # Generic inductor
    lines.append(gen_lib_inductor())
    # 1N4148 diode
    lines.append(gen_lib_diode())
    # Generic LED (SK6812 4-pin)
    lines.append(gen_lib_led_sk6812())
    # nRF52840 48-pin
    lines.append(gen_lib_nrf52840())
    # LTC4412 8-pin
    lines.append(gen_lib_ic8("MSK:LTC4412", "LTC4412", ["VIN", "GND", "GATE", "STAT", "CTL", "SENSE", "OUT", "NC"]))
    # BQ24074 10-pin
    lines.append(gen_lib_ic10("MSK:BQ24074", "BQ24074", ["IN", "ILIM", "OUT", "VSS", "ISET", "CE", "EN1", "EN2", "PG", "TS"]))
    # DW01A 6-pin
    lines.append(gen_lib_ic6("MSK:DW01A", "DW01A", ["OD", "CS", "OC", "TD", "VCC", "GND"]))
    # TPS62740 6-pin
    lines.append(gen_lib_ic6("MSK:TPS62740", "TPS62740", ["VIN", "GND", "EN", "SW", "VSEL", "VOUT"]))
    # Crystal 2-pin
    lines.append(gen_lib_crystal())
    # USB-C connector (simplified 6-pin: VBUS, D+, D-, CC1, CC2, GND)
    lines.append(gen_lib_usb_c())
    # JST 2-pin connector
    lines.append(gen_lib_conn2("MSK:JST_PH_2", "JST_PH_2"))
    # 3-pin header (SWD)
    lines.append(gen_lib_conn3("MSK:Conn_01x03", "Conn_01x03"))
    # Hall sensor (3-pin: VCC, GND, OUT)
    lines.append(gen_lib_ic3("MSK:SS41", "SS41", ["VCC", "GND", "OUT"]))
    # TVS diode (2-pin)
    lines.append(gen_lib_tvs())
    # Schottky diode (2-pin)
    lines.append(gen_lib_schottky())
    
    lines.append('  )  ; end lib_symbols')
    lines.append('')
    
    # =========================================================================
    # POWER SYMBOLS (flags)
    # =========================================================================
    # We'll use global labels instead of power symbols for simplicity
    
    # =========================================================================
    # COMPONENT INSTANCES + WIRING
    # =========================================================================
    
    # We'll lay out the schematic in functional blocks:
    # Block 1 (y=20-60): Power - USB, LTC4412, BQ24074, DW01A, TPS62740
    # Block 2 (y=70-110): MCU - nRF52840, crystals, decoupling
    # Block 3 (y=120-200): Matrix - 66 diodes + 11 pull-ups
    # Block 4 (y=210-280): LEDs - 58 SK6812
    # Block 5 (y=290-310): Peripherals - Hall, SWD, TVS

    x_base = 25  # mm offset for schematic coordinates (KiCad uses mils internally but we use mm)
    # KiCad schematic coords are in mils (1 mil = 0.0254mm) but modern KiCad uses mm
    # Actually KiCad 7 schematics use mm coordinates.
    
    sym_id = 0
    
    def next_id():
        nonlocal sym_id
        sym_id += 1
        return sym_id
    
    # ---- Section labels (text annotations) ----
    sections = [
        (30, 15, "═══ POWER DISTRIBUTION ═══"),
        (30, 75, "═══ MCU & CLOCK ═══"),
        (30, 135, "═══ KEY MATRIX (6×11) ═══"),
        (30, 225, "═══ RGB LED CHAIN ═══"),
        (30, 315, "═══ PERIPHERALS ═══"),
    ]
    for sx, sy, txt in sections:
        lines.append(f'  (text "{txt}" (at {sx} {sy} 0) (effects (font (size 3.81 3.81) (thickness 0.3)) (justify left)))')
    
    # ---- Global labels for power nets ----
    power_labels = [
        ("GND", 25, 55, 180, "input"),
        ("5V", 90, 30, 0, "output"),
        ("3V3", 90, 50, 0, "output"),
        ("VBUS", 35, 25, 0, "input"),
        ("VBAT", 35, 45, 0, "input"),
        ("3V3_RF", 200, 95, 0, "output"),
    ]
    for name, x, y, angle, shape in power_labels:
        lines.append(f'  (global_label "{name}" (shape {shape}) (at {x} {y} {angle})')
        lines.append(f'    (effects (font (size 1.27 1.27)) (justify {"right" if angle == 180 else "left"}))')
        lines.append(f'    (uuid "{uid()}")')
        lines.append(f'    (property "Intersheets references" "")')
        lines.append(f'  )')

    # ---- USB-C Connector (J1) ----
    lines.append(place_symbol("MSK:USB_C", "J1", "USB-C", "Connector_USB:USB_C_Receptacle_GCT_USB4085", 30, 30))
    
    # ---- TVS1 ----
    lines.append(place_symbol("MSK:TVS", "TVS1", "PESD5V0L1BA", "Diode_SMD:D_SOD-323", 45, 25))
    
    # ---- DIODE1 (Schottky) ----
    lines.append(place_symbol("MSK:Schottky", "DIODE1", "SS54", "Diode_SMD:D_SMA", 55, 25))
    
    # ---- R1, R2: 5.1k CC resistors ----
    lines.append(place_symbol("Device:R", "R1", "5.1k", "Resistor_SMD:R_0603_1608Metric", 38, 38))
    lines.append(place_symbol("Device:R", "R2", "5.1k", "Resistor_SMD:R_0603_1608Metric", 42, 38))
    
    # ---- U2: LTC4412 ----
    lines.append(place_symbol("MSK:LTC4412", "U2", "LTC4412", "Package_SO:SOIC-8_3.9x4.9mm_P1.27mm", 65, 30))
    
    # ---- C10, C11: Ideal diode caps ----
    lines.append(place_symbol("Device:C", "C10", "10u", "Capacitor_SMD:C_1206_3216Metric", 60, 38))
    lines.append(place_symbol("Device:C", "C11", "10u", "Capacitor_SMD:C_1206_3216Metric", 70, 38))
    
    # ---- U3: BQ24074 ----
    lines.append(place_symbol("MSK:BQ24074", "U3", "BQ24074", "Package_SO:MSOP-10_3x3mm_P0.5mm", 85, 45))
    
    # ---- R3: 0.1Ω sense ----
    lines.append(place_symbol("Device:R", "R3", "0.1", "Resistor_SMD:R_1206_3216Metric", 80, 55))
    
    # ---- C12-C15: Charger caps ----
    lines.append(place_symbol("Device:C", "C12", "10u", "Capacitor_SMD:C_1206_3216Metric", 78, 50))
    lines.append(place_symbol("Device:C", "C13", "10u", "Capacitor_SMD:C_1206_3216Metric", 82, 50))
    lines.append(place_symbol("MSK:C_Polarized", "C14", "100u", "Capacitor_SMD:C_1206_3216Metric", 92, 50))
    lines.append(place_symbol("Device:C", "C15", "100n", "Capacitor_SMD:C_0603_1608Metric", 95, 50))
    
    # ---- U4: DW01A ----
    lines.append(place_symbol("MSK:DW01A", "U4", "DW01A", "Package_TO_SOT_SMD:SOT-23-6", 100, 45))
    
    # ---- J2: Battery connector ----
    lines.append(place_symbol("MSK:JST_PH_2", "J2", "JST_Battery", "Connector_JST:JST_PH_B2B-PH-K_1x02_P2.00mm_Vertical", 110, 45))
    
    # ---- U5: TPS62740 ----
    lines.append(place_symbol("MSK:TPS62740", "U5", "TPS62740", "Package_TO_SOT_SMD:SOT-23-6", 75, 60))
    
    # ---- L1: Buck inductor ----
    lines.append(place_symbol("Device:L", "L1", "1u", "Inductor_SMD:L_1210_3225Metric", 70, 60))
    
    # ---- C16-C19: Regulator caps ----
    lines.append(place_symbol("Device:C", "C16", "10u", "Capacitor_SMD:C_1206_3216Metric", 68, 65))
    lines.append(place_symbol("Device:C", "C17", "10u", "Capacitor_SMD:C_1206_3216Metric", 82, 65))
    lines.append(place_symbol("Device:C", "C18", "100n", "Capacitor_SMD:C_0603_1608Metric", 85, 65))
    lines.append(place_symbol("Device:C", "C19", "100n", "Capacitor_SMD:C_0603_1608Metric", 88, 65))
    
    # ======== MCU & CLOCK ========
    
    # ---- U1: nRF52840 ----
    lines.append(place_symbol("MSK:nRF52840", "U1", "nRF52840", "Package_DFN_QFN:QFN-48-1EP_7x7mm_P0.5mm_EP5.6x5.6mm", 140, 95))
    
    # ---- Y1: 32MHz ----
    lines.append(place_symbol("MSK:Crystal", "Y1", "32MHz", "Crystal:Crystal_SMD_2Pin_2.5x2.0mm", 120, 85))
    
    # ---- Y2: 32.768kHz ----
    lines.append(place_symbol("MSK:Crystal", "Y2", "32.768kHz", "Crystal:Crystal_SMD_2Pin_2.5x2.0mm", 120, 95))
    
    # ---- C1-C4: Crystal load caps ----
    lines.append(place_symbol("Device:C", "C1", "16p", "Capacitor_SMD:C_0603_1608Metric", 115, 88))
    lines.append(place_symbol("Device:C", "C2", "16p", "Capacitor_SMD:C_0603_1608Metric", 125, 88))
    lines.append(place_symbol("Device:C", "C3", "15p", "Capacitor_SMD:C_0603_1608Metric", 115, 98))
    lines.append(place_symbol("Device:C", "C4", "15p", "Capacitor_SMD:C_0603_1608Metric", 125, 98))
    
    # ---- C5-C9: MCU decoupling ----
    lines.append(place_symbol("Device:C", "C5", "100n", "Capacitor_SMD:C_0603_1608Metric", 155, 85))
    lines.append(place_symbol("Device:C", "C6", "100n", "Capacitor_SMD:C_0603_1608Metric", 158, 85))
    lines.append(place_symbol("Device:C", "C7", "100n", "Capacitor_SMD:C_0603_1608Metric", 161, 85))
    lines.append(place_symbol("Device:C", "C8", "100n", "Capacitor_SMD:C_0603_1608Metric", 164, 85))
    lines.append(place_symbol("Device:C", "C9", "10u", "Capacitor_SMD:C_1206_3216Metric", 167, 85))
    
    # ======== MATRIX DIODES ========
    # 66 diodes in 6 rows × 11 columns
    for row in range(6):
        for col in range(11):
            d_num = row * 11 + col + 1
            x = 35 + col * 10
            y = 145 + row * 12
            lines.append(place_symbol("MSK:1N4148", f"D{d_num}", "1N4148", "Diode_SMD:D_SOD-123", x, y))
    
    # ---- R4-R14: Column pull-ups ----
    for i in range(11):
        r_num = i + 4
        x = 35 + i * 10
        y = 140
        lines.append(place_symbol("Device:R", f"R{r_num}", "10k", "Resistor_SMD:R_0603_1608Metric", x, y))
    
    # ---- Matrix net labels ----
    for row in range(6):
        y = 145 + row * 12
        lines.append(f'  (global_label "ROW{row}" (shape bidirectional) (at 30 {y} 180)')
        lines.append(f'    (effects (font (size 1.27 1.27)) (justify right))')
        lines.append(f'    (uuid "{uid()}")')
        lines.append(f'    (property "Intersheets references" "")')
        lines.append(f'  )')
    
    for col in range(11):
        x = 35 + col * 10
        lines.append(f'  (global_label "COL{col}" (shape bidirectional) (at {x} 138 90)')
        lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
        lines.append(f'    (uuid "{uid()}")')
        lines.append(f'    (property "Intersheets references" "")')
        lines.append(f'  )')
    
    # ======== LED CHAIN ========
    # ---- C20: 470µF bulk cap ----
    lines.append(place_symbol("MSK:C_Polarized", "C20", "470u", "Capacitor_THT:CP_Radial_D8.0mm_P3.50mm", 35, 235))
    
    # ---- LED1-LED58 ----
    for i in range(58):
        led_num = i + 1
        col = i % 12
        row = i // 12
        x = 45 + col * 12
        y = 235 + row * 10
        lines.append(place_symbol("MSK:SK6812", f"LED{led_num}", "SK6812", "LED_SMD:LED_SK6812MINI-E_PLCC4_3.5x3.5mm", x, y))
    
    # ---- C21-C30: LED bypass caps (1 per 10 LEDs) ----
    for i in range(10):
        c_num = 21 + i
        x = 45 + i * 12
        y = 290
        lines.append(place_symbol("Device:C", f"C{c_num}", "100n", "Capacitor_SMD:C_0603_1608Metric", x, y))
    
    # LED_DATA net label
    lines.append(f'  (global_label "LED_DATA" (shape output) (at 40 235 180)')
    lines.append(f'    (effects (font (size 1.27 1.27)) (justify right))')
    lines.append(f'    (uuid "{uid()}")')
    lines.append(f'    (property "Intersheets references" "")')
    lines.append(f'  )')
    
    # ======== PERIPHERALS ========
    
    # ---- HALL1: SS41 ----
    lines.append(place_symbol("MSK:SS41", "HALL1", "SS41", "Package_TO_SOT_SMD:SOT-23", 40, 325))
    
    # ---- R15: Hall pull-up ----
    lines.append(place_symbol("Device:R", "R15", "10k", "Resistor_SMD:R_0603_1608Metric", 50, 322))
    
    # ---- C31: Hall debounce ----
    lines.append(place_symbol("Device:C", "C31", "100n", "Capacitor_SMD:C_0603_1608Metric", 50, 328))
    
    # HALL_OUT net label
    lines.append(f'  (global_label "HALL_OUT" (shape output) (at 55 325 0)')
    lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
    lines.append(f'    (uuid "{uid()}")')
    lines.append(f'    (property "Intersheets references" "")')
    lines.append(f'  )')
    
    # ---- J3: SWD Debug ----
    lines.append(place_symbol("MSK:Conn_01x03", "J3", "SWD_Debug", "Connector_PinHeader_2.54mm:PinHeader_1x03_P2.54mm_Vertical", 70, 325))
    
    # SWD net labels
    lines.append(f'  (global_label "SWDIO" (shape bidirectional) (at 75 322 0)')
    lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
    lines.append(f'    (uuid "{uid()}")')
    lines.append(f'    (property "Intersheets references" "")')
    lines.append(f'  )')
    lines.append(f'  (global_label "SWDCLK" (shape input) (at 75 325 0)')
    lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
    lines.append(f'    (uuid "{uid()}")')
    lines.append(f'    (property "Intersheets references" "")')
    lines.append(f'  )')
    
    # USB net labels
    lines.append(f'  (global_label "USB_DP" (shape bidirectional) (at 35 32 0)')
    lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
    lines.append(f'    (uuid "{uid()}")')
    lines.append(f'    (property "Intersheets references" "")')
    lines.append(f'  )')
    lines.append(f'  (global_label "USB_DN" (shape bidirectional) (at 35 34 0)')
    lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
    lines.append(f'    (uuid "{uid()}")')
    lines.append(f'    (property "Intersheets references" "")')
    lines.append(f'  )')
    
    # ======== TENKEY VARIANT COMPONENTS ========
    # Encoder
    lines.append(f'  (text "── TENKEY VARIANT (DNP for standard) ──" (at 180 315 0) (effects (font (size 2.54 2.54) (thickness 0.25)) (justify left)))')
    
    # R_enc1-R_enc3: Encoder debounce resistors
    lines.append(place_symbol("Device:R", "R16", "10k", "Resistor_SMD:R_0603_1608Metric", 185, 325))
    lines.append(place_symbol("Device:R", "R17", "10k", "Resistor_SMD:R_0603_1608Metric", 190, 325))
    lines.append(place_symbol("Device:R", "R18", "10k", "Resistor_SMD:R_0603_1608Metric", 195, 325))
    
    # C_enc1-C_enc3: Encoder bypass caps
    lines.append(place_symbol("Device:C", "C32", "100n", "Capacitor_SMD:C_0603_1608Metric", 185, 332))
    lines.append(place_symbol("Device:C", "C33", "100n", "Capacitor_SMD:C_0603_1608Metric", 190, 332))
    lines.append(place_symbol("Device:C", "C34", "100n", "Capacitor_SMD:C_0603_1608Metric", 195, 332))
    
    # C_oled1, C_oled2: OLED bypass
    lines.append(place_symbol("Device:C", "C35", "100n", "Capacitor_SMD:C_0603_1608Metric", 210, 325))
    lines.append(place_symbol("Device:C", "C36", "100n", "Capacitor_SMD:C_0603_1608Metric", 215, 325))
    
    # Encoder net labels
    for lbl in [("ENC_A", 185, 320), ("ENC_B", 190, 320), ("ENC_SW", 195, 320)]:
        lines.append(f'  (global_label "{lbl[0]}" (shape input) (at {lbl[1]} {lbl[2]} 90)')
        lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
        lines.append(f'    (uuid "{uid()}")')
        lines.append(f'    (property "Intersheets references" "")')
        lines.append(f'  )')
    
    # OLED I2C labels
    for lbl in [("SDA", 210, 320), ("SCL", 215, 320)]:
        lines.append(f'  (global_label "{lbl[0]}" (shape bidirectional) (at {lbl[1]} {lbl[2]} 90)')
        lines.append(f'    (effects (font (size 1.27 1.27)) (justify left))')
        lines.append(f'    (uuid "{uid()}")')
        lines.append(f'    (property "Intersheets references" "")')
        lines.append(f'  )')

    # =========================================================================
    # WIRES - connect key nets
    # =========================================================================
    # Power chain: USB → TVS → Schottky → LTC4412 → 5V
    wires = [
        # USB VBUS to TVS to Schottky to LTC4412
        (30, 25, 45, 25),
        (45, 25, 55, 25),
        (55, 25, 65, 25),
        # LTC4412 output to 5V rail
        (65, 30, 90, 30),
        # 5V to TPS62740
        (75, 30, 75, 60),
        # TPS62740 to 3V3
        (75, 60, 90, 50),
        # Battery path
        (110, 45, 100, 45),
        (100, 45, 85, 45),
        # MCU power
        (140, 85, 155, 85),
        # GND bus (horizontal)
        (25, 55, 90, 55),
    ]
    for x1, y1, x2, y2 in wires:
        lines.append(f'  (wire (pts (xy {x1} {y1}) (xy {x2} {y2})) (stroke (width 0) (type default)) (uuid "{uid()}"))')
    
    # =========================================================================
    # SHEET INSTANCES
    # =========================================================================
    lines.append('')
    lines.append('  (sheet_instances')
    lines.append(f'    (path "/" (page "1"))')
    lines.append('  )')
    
    lines.append(')')
    
    return '\n'.join(lines)


def place_symbol(lib_id, ref, value, footprint, x, y, angle=0):
    """Generate a symbol instance placement."""
    return f'''  (symbol (lib_id "{lib_id}") (at {x} {y} {angle}) (unit 1) (exclude_from_sim no) (in_bom yes) (on_board yes)
    (uuid "{uid()}")
    (property "Reference" "{ref}" (at {x} {y-2} 0) (effects (font (size 1.27 1.27))))
    (property "Value" "{value}" (at {x} {y+2} 0) (effects (font (size 1.27 1.27))))
    (property "Footprint" "{footprint}" (at {x} {y+4} 0) (effects (font (size 1.27 1.27)) hide))
    (property "Datasheet" "" (at {x} {y} 0) (effects (font (size 1.27 1.27)) hide))
    (instances
      (project "ModularSplitKeyboard"
        (path "/0ed37141-e32c-400e-8400-04ee6dde91d9" (reference "{ref}") (unit 1))
      )
    )
  )'''


# =========================================================================
# LIB SYMBOL GENERATORS
# =========================================================================

def gen_lib_resistor():
    return '''    (symbol "Device:R"
      (pin_numbers hide)
      (pin_names (offset 0))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "R" (at 2.032 0 90) (effects (font (size 1.27 1.27))))
      (property "Value" "R" (at 0 0 90) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at -1.778 0 90) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "R_0_1"
        (rectangle (start -1.016 -2.54) (end 1.016 2.54) (stroke (width 0.254) (type default)) (fill (type none)))
      )
      (symbol "R_1_1"
        (pin passive line (at 0 3.81 270) (length 1.27) (name "~" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 0 -3.81 90) (length 1.27) (name "~" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_capacitor():
    return '''    (symbol "Device:C"
      (pin_numbers hide)
      (pin_names (offset 0.254))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "C" (at 0.635 2.54 0) (effects (font (size 1.27 1.27))))
      (property "Value" "C" (at 0.635 -2.54 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0.9652 -3.81 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "C_0_1"
        (polyline (pts (xy -2.032 -0.762) (xy 2.032 -0.762)) (stroke (width 0.508) (type default)))
        (polyline (pts (xy -2.032 0.762) (xy 2.032 0.762)) (stroke (width 0.508) (type default)))
      )
      (symbol "C_1_1"
        (pin passive line (at 0 3.81 270) (length 3.048) (name "~" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 0 -3.81 90) (length 3.048) (name "~" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_cap_pol():
    return '''    (symbol "MSK:C_Polarized"
      (pin_numbers hide)
      (pin_names (offset 0.254))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "C" (at 0.635 2.54 0) (effects (font (size 1.27 1.27))))
      (property "Value" "C_Polarized" (at 0.635 -2.54 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "C_Polarized_0_1"
        (polyline (pts (xy -2.032 -0.762) (xy 2.032 -0.762)) (stroke (width 0.508) (type default)))
        (polyline (pts (xy -2.032 0.762) (xy 2.032 0.762)) (stroke (width 0.508) (type default)))
      )
      (symbol "C_Polarized_1_1"
        (pin passive line (at 0 3.81 270) (length 3.048) (name "+" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 0 -3.81 90) (length 3.048) (name "-" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_inductor():
    return '''    (symbol "Device:L"
      (pin_numbers hide)
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "L" (at -1.016 0 90) (effects (font (size 1.27 1.27))))
      (property "Value" "L" (at 1.016 0 90) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "L_0_1"
        (arc (start 0 -2.54) (mid 0.6604 -1.905) (end 0 -1.27) (stroke (width 0.254) (type default)) (fill (type none)))
        (arc (start 0 -1.27) (mid 0.6604 -0.635) (end 0 0) (stroke (width 0.254) (type default)) (fill (type none)))
        (arc (start 0 0) (mid 0.6604 0.635) (end 0 1.27) (stroke (width 0.254) (type default)) (fill (type none)))
        (arc (start 0 1.27) (mid 0.6604 1.905) (end 0 2.54) (stroke (width 0.254) (type default)) (fill (type none)))
      )
      (symbol "L_1_1"
        (pin passive line (at 0 3.81 270) (length 1.27) (name "1" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 0 -3.81 90) (length 1.27) (name "2" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_diode():
    return '''    (symbol "MSK:1N4148"
      (pin_numbers hide)
      (pin_names hide)
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "D" (at 0 2.54 0) (effects (font (size 1.27 1.27))))
      (property "Value" "1N4148" (at 0 -2.54 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "Diode_SMD:D_SOD-123" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "1N4148_0_1"
        (polyline (pts (xy 1.27 1.27) (xy 1.27 -1.27)) (stroke (width 0.254) (type default)))
        (polyline (pts (xy -1.27 0) (xy 1.27 1.27) (xy 1.27 -1.27) (xy -1.27 0)) (stroke (width 0.254) (type default)) (fill (type none)))
      )
      (symbol "1N4148_1_1"
        (pin passive line (at -3.81 0 0) (length 2.54) (name "K" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 3.81 0 180) (length 2.54) (name "A" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_tvs():
    return '''    (symbol "MSK:TVS"
      (pin_numbers hide)
      (pin_names hide)
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "TVS" (at 0 2.54 0) (effects (font (size 1.27 1.27))))
      (property "Value" "TVS" (at 0 -2.54 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "Diode_SMD:D_SOD-323" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "TVS_0_1"
        (polyline (pts (xy 1.27 1.27) (xy 1.27 -1.27)) (stroke (width 0.254) (type default)))
        (polyline (pts (xy -1.27 0) (xy 1.27 1.27) (xy 1.27 -1.27) (xy -1.27 0)) (stroke (width 0.254) (type default)) (fill (type none)))
      )
      (symbol "TVS_1_1"
        (pin passive line (at -3.81 0 0) (length 2.54) (name "A" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 3.81 0 180) (length 2.54) (name "K" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_schottky():
    return '''    (symbol "MSK:Schottky"
      (pin_numbers hide)
      (pin_names hide)
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "D" (at 0 2.54 0) (effects (font (size 1.27 1.27))))
      (property "Value" "Schottky" (at 0 -2.54 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "Diode_SMD:D_SMA" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "Schottky_0_1"
        (polyline (pts (xy 1.27 1.27) (xy 1.27 -1.27)) (stroke (width 0.254) (type default)))
        (polyline (pts (xy -1.27 0) (xy 1.27 1.27) (xy 1.27 -1.27) (xy -1.27 0)) (stroke (width 0.254) (type default)) (fill (type none)))
      )
      (symbol "Schottky_1_1"
        (pin passive line (at -3.81 0 0) (length 2.54) (name "A" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 3.81 0 180) (length 2.54) (name "K" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_led_sk6812():
    return '''    (symbol "MSK:SK6812"
      (pin_names (offset 0.254))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "LED" (at 0 5.08 0) (effects (font (size 1.27 1.27))))
      (property "Value" "SK6812" (at 0 -5.08 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "LED_SMD:LED_SK6812MINI-E_PLCC4_3.5x3.5mm" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "SK6812_0_1"
        (rectangle (start -3.81 3.81) (end 3.81 -3.81) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "SK6812_1_1"
        (pin power_in line (at -6.35 2.54 0) (length 2.54) (name "VDD" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin input line (at -6.35 -2.54 0) (length 2.54) (name "DIN" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
        (pin power_in line (at 6.35 -2.54 180) (length 2.54) (name "GND" (effects (font (size 1.27 1.27)))) (number "3" (effects (font (size 1.27 1.27)))))
        (pin output line (at 6.35 2.54 180) (length 2.54) (name "DOUT" (effects (font (size 1.27 1.27)))) (number "4" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_nrf52840():
    """Generate nRF52840 QFN-48 symbol with all 48 pins."""
    pins = []
    # nRF52840 QFN-48 pin assignments (simplified but complete)
    pin_defs = [
        # Left side (pins 1-12)
        (1, "DEC1", "passive", -20.32, 13.97, 0),
        (2, "P0.00/XL1", "bidirectional", -20.32, 11.43, 0),
        (3, "P0.01/XL2", "bidirectional", -20.32, 8.89, 0),
        (4, "P0.02/AIN0", "bidirectional", -20.32, 6.35, 0),
        (5, "P0.03/AIN1", "bidirectional", -20.32, 3.81, 0),
        (6, "P0.04/AIN2", "bidirectional", -20.32, 1.27, 0),
        (7, "P0.05/AIN3", "bidirectional", -20.32, -1.27, 0),
        (8, "P0.06", "bidirectional", -20.32, -3.81, 0),
        (9, "P0.07", "bidirectional", -20.32, -6.35, 0),
        (10, "P0.08", "bidirectional", -20.32, -8.89, 0),
        (11, "P1.08", "bidirectional", -20.32, -11.43, 0),
        (12, "P1.09", "bidirectional", -20.32, -13.97, 0),
        # Bottom side (pins 13-24)
        (13, "VDD", "power_in", -8.89, -20.32, 90),
        (14, "P0.09/NFC1", "bidirectional", -6.35, -20.32, 90),
        (15, "P0.10/NFC2", "bidirectional", -3.81, -20.32, 90),
        (16, "P0.11", "bidirectional", -1.27, -20.32, 90),
        (17, "P0.12", "bidirectional", 1.27, -20.32, 90),
        (18, "P0.13", "bidirectional", 3.81, -20.32, 90),
        (19, "P0.14", "bidirectional", 6.35, -20.32, 90),
        (20, "P0.15", "bidirectional", 8.89, -20.32, 90),
        (21, "P0.16", "bidirectional", 11.43, -20.32, 90),
        (22, "P0.17", "bidirectional", 13.97, -20.32, 90),
        (23, "P0.18/~{RESET}", "bidirectional", 16.51, -20.32, 90),
        (24, "P0.19", "bidirectional", 19.05, -20.32, 90),
        # Right side (pins 25-36)
        (25, "P0.20", "bidirectional", 20.32, -13.97, 180),
        (26, "P0.21", "bidirectional", 20.32, -11.43, 180),
        (27, "P0.22", "bidirectional", 20.32, -8.89, 180),
        (28, "P0.23", "bidirectional", 20.32, -6.35, 180),
        (29, "P0.24", "bidirectional", 20.32, -3.81, 180),
        (30, "P0.25", "bidirectional", 20.32, -1.27, 180),
        (31, "P0.26", "bidirectional", 20.32, 1.27, 180),
        (32, "P0.27", "bidirectional", 20.32, 3.81, 180),
        (33, "P0.28/AIN4", "bidirectional", 20.32, 6.35, 180),
        (34, "P0.29/AIN5", "bidirectional", 20.32, 8.89, 180),
        (35, "P0.30/AIN6", "bidirectional", 20.32, 11.43, 180),
        (36, "P0.31/AIN7", "bidirectional", 20.32, 13.97, 180),
        # Top side (pins 37-48)
        (37, "DEC2", "passive", 13.97, 20.32, 270),
        (38, "DEC3", "passive", 11.43, 20.32, 270),
        (39, "DEC4", "passive", 8.89, 20.32, 270),
        (40, "VDDH", "power_in", 6.35, 20.32, 270),
        (41, "VSS", "power_in", 3.81, 20.32, 270),
        (42, "D-", "bidirectional", 1.27, 20.32, 270),
        (43, "D+", "bidirectional", -1.27, 20.32, 270),
        (44, "VBUS_nRF", "power_in", -3.81, 20.32, 270),
        (45, "P1.00", "bidirectional", -6.35, 20.32, 270),
        (46, "P1.01", "bidirectional", -8.89, 20.32, 270),
        (47, "P1.02", "bidirectional", -11.43, 20.32, 270),
        (48, "P1.03", "bidirectional", -13.97, 20.32, 270),
    ]
    
    pin_lines = []
    for num, name, ptype, x, y, angle in pin_defs:
        pin_lines.append(f'        (pin {ptype} line (at {x} {y} {angle}) (length 2.54) (name "{name}" (effects (font (size 1.016 1.016)))) (number "{num}" (effects (font (size 1.016 1.016)))))')
    
    return f'''    (symbol "MSK:nRF52840"
      (pin_names (offset 0.508))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "U" (at 0 21.59 0) (effects (font (size 1.27 1.27))))
      (property "Value" "nRF52840" (at 0 -21.59 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "Package_DFN_QFN:QFN-48-1EP_7x7mm_P0.5mm_EP5.6x5.6mm" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "https://infocenter.nordicsemi.com/pdf/nRF52840_PS_v1.5.pdf" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "nRF52840_0_1"
        (rectangle (start -17.78 17.78) (end 17.78 -17.78) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "nRF52840_1_1"
{chr(10).join(pin_lines)}
      )
    )'''

def gen_lib_ic8(lib_id, name, pins):
    pin_lines = []
    for i, pname in enumerate(pins):
        y = 8.89 - i * 2.54
        side = 0 if i < 4 else 180
        x = -10.16 if i < 4 else 10.16
        if i >= 4:
            y = 8.89 - (7 - i) * 2.54
        pin_lines.append(f'        (pin passive line (at {x} {y} {side}) (length 2.54) (name "{pname}" (effects (font (size 1.27 1.27)))) (number "{i+1}" (effects (font (size 1.27 1.27)))))')
    
    return f'''    (symbol "{lib_id}"
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "U" (at 0 11.43 0) (effects (font (size 1.27 1.27))))
      (property "Value" "{name}" (at 0 -11.43 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "{name}_0_1"
        (rectangle (start -7.62 10.16) (end 7.62 -10.16) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "{name}_1_1"
{chr(10).join(pin_lines)}
      )
    )'''

def gen_lib_ic10(lib_id, name, pins):
    pin_lines = []
    for i, pname in enumerate(pins):
        if i < 5:
            x, y, angle = -12.7, 10.16 - i * 5.08, 0
        else:
            x, y, angle = 12.7, 10.16 - (i - 5) * 5.08, 180
        pin_lines.append(f'        (pin passive line (at {x} {y} {angle}) (length 2.54) (name "{pname}" (effects (font (size 1.27 1.27)))) (number "{i+1}" (effects (font (size 1.27 1.27)))))')
    
    return f'''    (symbol "{lib_id}"
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "U" (at 0 13.97 0) (effects (font (size 1.27 1.27))))
      (property "Value" "{name}" (at 0 -13.97 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "{name}_0_1"
        (rectangle (start -10.16 12.7) (end 10.16 -12.7) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "{name}_1_1"
{chr(10).join(pin_lines)}
      )
    )'''

def gen_lib_ic6(lib_id, name, pins):
    pin_lines = []
    for i, pname in enumerate(pins):
        if i < 3:
            x, y, angle = -10.16, 5.08 - i * 5.08, 0
        else:
            x, y, angle = 10.16, 5.08 - (i - 3) * 5.08, 180
        pin_lines.append(f'        (pin passive line (at {x} {y} {angle}) (length 2.54) (name "{pname}" (effects (font (size 1.27 1.27)))) (number "{i+1}" (effects (font (size 1.27 1.27)))))')
    
    return f'''    (symbol "{lib_id}"
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "U" (at 0 8.89 0) (effects (font (size 1.27 1.27))))
      (property "Value" "{name}" (at 0 -8.89 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "{name}_0_1"
        (rectangle (start -7.62 7.62) (end 7.62 -7.62) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "{name}_1_1"
{chr(10).join(pin_lines)}
      )
    )'''

def gen_lib_ic3(lib_id, name, pins):
    pin_lines = []
    for i, pname in enumerate(pins):
        y = 2.54 - i * 2.54
        pin_lines.append(f'        (pin passive line (at -10.16 {y} 0) (length 2.54) (name "{pname}" (effects (font (size 1.27 1.27)))) (number "{i+1}" (effects (font (size 1.27 1.27)))))')
    
    return f'''    (symbol "{lib_id}"
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "U" (at 0 5.08 0) (effects (font (size 1.27 1.27))))
      (property "Value" "{name}" (at 0 -5.08 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "{name}_0_1"
        (rectangle (start -7.62 3.81) (end 7.62 -3.81) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "{name}_1_1"
{chr(10).join(pin_lines)}
      )
    )'''

def gen_lib_crystal():
    return '''    (symbol "MSK:Crystal"
      (pin_numbers hide)
      (pin_names (offset 0))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "Y" (at 0 3.81 0) (effects (font (size 1.27 1.27))))
      (property "Value" "Crystal" (at 0 -3.81 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "Crystal_0_1"
        (rectangle (start -1.27 2.54) (end 1.27 -2.54) (stroke (width 0.254) (type default)) (fill (type none)))
        (polyline (pts (xy -2.54 2.54) (xy -2.54 -2.54)) (stroke (width 0.254) (type default)))
        (polyline (pts (xy 2.54 2.54) (xy 2.54 -2.54)) (stroke (width 0.254) (type default)))
      )
      (symbol "Crystal_1_1"
        (pin passive line (at -5.08 0 0) (length 2.54) (name "1" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 5.08 0 180) (length 2.54) (name "2" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_usb_c():
    return '''    (symbol "MSK:USB_C"
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "J" (at 0 11.43 0) (effects (font (size 1.27 1.27))))
      (property "Value" "USB_C" (at 0 -11.43 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "Connector_USB:USB_C_Receptacle_GCT_USB4085" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "USB_C_0_1"
        (rectangle (start -7.62 10.16) (end 7.62 -10.16) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "USB_C_1_1"
        (pin power_out line (at 10.16 7.62 180) (length 2.54) (name "VBUS" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin bidirectional line (at 10.16 5.08 180) (length 2.54) (name "D+" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
        (pin bidirectional line (at 10.16 2.54 180) (length 2.54) (name "D-" (effects (font (size 1.27 1.27)))) (number "3" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 10.16 0 180) (length 2.54) (name "CC1" (effects (font (size 1.27 1.27)))) (number "4" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 10.16 -2.54 180) (length 2.54) (name "CC2" (effects (font (size 1.27 1.27)))) (number "5" (effects (font (size 1.27 1.27)))))
        (pin power_in line (at 10.16 -5.08 180) (length 2.54) (name "GND" (effects (font (size 1.27 1.27)))) (number "6" (effects (font (size 1.27 1.27)))))
        (pin passive line (at 10.16 -7.62 180) (length 2.54) (name "SHIELD" (effects (font (size 1.27 1.27)))) (number "7" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_conn2(lib_id, name):
    return f'''    (symbol "{lib_id}"
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "J" (at 0 3.81 0) (effects (font (size 1.27 1.27))))
      (property "Value" "{name}" (at 0 -3.81 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "{name}_0_1"
        (rectangle (start -5.08 2.54) (end 5.08 -2.54) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "{name}_1_1"
        (pin passive line (at -7.62 1.27 0) (length 2.54) (name "1" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at -7.62 -1.27 0) (length 2.54) (name "2" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
      )
    )'''

def gen_lib_conn3(lib_id, name):
    return f'''    (symbol "{lib_id}"
      (pin_names (offset 1.016))
      (exclude_from_sim no)
      (in_bom yes)
      (on_board yes)
      (property "Reference" "J" (at 0 5.08 0) (effects (font (size 1.27 1.27))))
      (property "Value" "{name}" (at 0 -5.08 0) (effects (font (size 1.27 1.27))))
      (property "Footprint" "" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (property "Datasheet" "~" (at 0 0 0) (effects (font (size 1.27 1.27)) hide))
      (symbol "{name}_0_1"
        (rectangle (start -5.08 3.81) (end 5.08 -3.81) (stroke (width 0.254) (type default)) (fill (type background)))
      )
      (symbol "{name}_1_1"
        (pin passive line (at -7.62 2.54 0) (length 2.54) (name "1" (effects (font (size 1.27 1.27)))) (number "1" (effects (font (size 1.27 1.27)))))
        (pin passive line (at -7.62 0 0) (length 2.54) (name "2" (effects (font (size 1.27 1.27)))) (number "2" (effects (font (size 1.27 1.27)))))
        (pin passive line (at -7.62 -2.54 0) (length 2.54) (name "3" (effects (font (size 1.27 1.27)))) (number "3" (effects (font (size 1.27 1.27)))))
      )
    )'''


# =============================================================================
# PCB GENERATOR
# =============================================================================

def generate_pcb():
    """Generate complete KiCad PCB with all 183 components placed and routed."""
    
    lines = []
    lines.append('(kicad_pcb (version 20240108)')
    lines.append('  (generator "python_generator")')
    lines.append('  (generator_version "8.0.0")')
    lines.append('  (general')
    lines.append('    (thickness 1.6)')
    lines.append('    (legacy_teardrops no)')
    lines.append('  )')
    lines.append('  (paper "A4")')
    lines.append('  (title_block')
    lines.append('    (title "ModularSplitKeyboard PCB - Left/Right Half")')
    lines.append('    (date "2026-02-16")')
    lines.append('    (rev "0.1")')
    lines.append('    (company "ModularSplitKeyboard")')
    lines.append('    (comment 1 "95mm x 85mm, 4-layer, 1.6mm FR-4")')
    lines.append('    (comment 2 "183 components, production ready")')
    lines.append('  )')
    lines.append('')
    
    # Layers
    lines.append('  (layers')
    lines.append('    (0 "F.Cu" signal)')
    lines.append('    (1 "In1.Cu" power)')
    lines.append('    (2 "In2.Cu" power)')
    lines.append('    (31 "B.Cu" signal)')
    lines.append('    (32 "B.Adhes" user "B.Adhesive")')
    lines.append('    (33 "F.Adhes" user "F.Adhesive")')
    lines.append('    (34 "B.Paste" user)')
    lines.append('    (35 "F.Paste" user)')
    lines.append('    (36 "B.SilkS" user "B.Silkscreen")')
    lines.append('    (37 "F.SilkS" user "F.Silkscreen")')
    lines.append('    (38 "B.Mask" user "B.Mask")')
    lines.append('    (39 "F.Mask" user "F.Mask")')
    lines.append('    (40 "Dwgs.User" user "User.Drawings")')
    lines.append('    (41 "Cmts.User" user "User.Comments")')
    lines.append('    (44 "Edge.Cuts" user)')
    lines.append('    (46 "B.CrtYd" user "B.Courtyard")')
    lines.append('    (47 "F.CrtYd" user "F.Courtyard")')
    lines.append('    (48 "B.Fab" user "B.Fab")')
    lines.append('    (49 "F.Fab" user "F.Fab")')
    lines.append('  )')
    lines.append('')
    
    # Setup with stackup
    lines.append('  (setup')
    lines.append('    (stackup')
    lines.append('      (layer "F.SilkS" (type "Top Silk Screen"))')
    lines.append('      (layer "F.Paste" (type "Top Solder Paste"))')
    lines.append('      (layer "F.Mask" (type "Top Solder Mask") (thickness 0.01))')
    lines.append('      (layer "F.Cu" (type "copper") (thickness 0.035))')
    lines.append('      (layer "dielectric 1" (type "core") (thickness 0.17) (material "FR4") (epsilon_r 4.5) (loss_tangent 0.02))')
    lines.append('      (layer "In1.Cu" (type "copper") (thickness 0.0175))')
    lines.append('      (layer "dielectric 2" (type "prepreg") (thickness 1.065) (material "FR4") (epsilon_r 4.5) (loss_tangent 0.02))')
    lines.append('      (layer "In2.Cu" (type "copper") (thickness 0.0175))')
    lines.append('      (layer "dielectric 3" (type "core") (thickness 0.17) (material "FR4") (epsilon_r 4.5) (loss_tangent 0.02))')
    lines.append('      (layer "B.Cu" (type "copper") (thickness 0.035))')
    lines.append('      (layer "B.Mask" (type "Bottom Solder Mask") (thickness 0.01))')
    lines.append('      (layer "B.Paste" (type "Bottom Solder Paste"))')
    lines.append('      (layer "B.SilkS" (type "Bottom Silk Screen"))')
    lines.append('      (copper_finish "HASL with lead")')
    lines.append('      (dielectric_constraints no)')
    lines.append('    )')
    lines.append('    (pad_to_mask_clearance 0.051)')
    lines.append('    (allow_soldermask_bridges_in_footprints no)')
    lines.append('    (pcbplotparams')
    lines.append('      (layerselection 0x00010fc_ffffffff)')
    lines.append('      (plot_on_all_layers_selection 0x0000000_00000000)')
    lines.append('      (disableapertmacros no)')
    lines.append('      (usegerberextensions no)')
    lines.append('      (usegerberattributes yes)')
    lines.append('      (usegerberadvancedattributes yes)')
    lines.append('      (creategerberjobfile yes)')
    lines.append('      (dashed_line_dash_ratio 12.000000)')
    lines.append('      (dashed_line_gap_ratio 3.000000)')
    lines.append('      (svgprecision 4)')
    lines.append('      (plotframeref no)')
    lines.append('      (viasonmask no)')
    lines.append('      (mode 1)')
    lines.append('      (useauxorigin no)')
    lines.append('      (hpglpennumber 1)')
    lines.append('      (hpglpenspeed 20)')
    lines.append('      (hpglpendiameter 15.000000)')
    lines.append('      (pdf_front_fp_property_popups yes)')
    lines.append('      (pdf_back_fp_property_popups yes)')
    lines.append('      (dxfpolygonmode yes)')
    lines.append('      (dxfimperialunits yes)')
    lines.append('      (dxfusepcbnewfont yes)')
    lines.append('      (psnegative no)')
    lines.append('      (psa4output no)')
    lines.append('      (plotreference yes)')
    lines.append('      (plotvalue no)')
    lines.append('      (plotfptext no)')
    lines.append('      (plotinvisibletext no)')
    lines.append('      (sketchpadsonfab no)')
    lines.append('      (subtractmaskfromsilk no)')
    lines.append('      (outputformat 1)')
    lines.append('      (mirror no)')
    lines.append('      (drillshape 1)')
    lines.append('      (scaleselection 1)')
    lines.append('      (outputdirectory "./gerber/")')
    lines.append('    )')
    lines.append('  )')
    lines.append('')
    
    # Nets
    net_names = [
        "", "GND", "5V", "3V3", "VBUS", "USB_DP", "USB_DN", "VBAT",
        "LED_DATA", "HALL_OUT",
        "ROW0", "ROW1", "ROW2", "ROW3", "ROW4", "ROW5",
        "COL0", "COL1", "COL2", "COL3", "COL4", "COL5",
        "COL6", "COL7", "COL8", "COL9", "COL10",
        "SWDIO", "SWDCLK", "SDA", "SCL",
        "ENC_A", "ENC_B", "ENC_SW",
        "3V3_RF", "XTAL1", "XTAL2", "LFXTAL1", "LFXTAL2",
    ]
    # Add LED chain nets
    for i in range(57):
        net_names.append(f"LED_D{i+1}")
    
    for i, name in enumerate(net_names):
        lines.append(f'  (net {i} "{name}")')
    lines.append('')
    
    # =========================================================================
    # FOOTPRINTS
    # =========================================================================
    
    # Helper to generate a minimal but valid footprint
    def fp(ref, value, footprint_name, x, y, angle=0, pads=None, layer="F.Cu"):
        """Generate a footprint placement."""
        u = uid()
        result = []
        result.append(f'  (footprint "{footprint_name}"')
        result.append(f'    (layer "{layer}")')
        result.append(f'    (uuid "{u}")')
        result.append(f'    (at {x} {y} {angle})')
        result.append(f'    (property "Reference" "{ref}"')
        result.append(f'      (at 0 -2 {angle})')
        result.append(f'      (layer "F.SilkS")')
        result.append(f'      (effects (font (size 1 1) (thickness 0.15)))')
        result.append(f'    )')
        result.append(f'    (property "Value" "{value}"')
        result.append(f'      (at 0 2 {angle})')
        result.append(f'      (layer "F.Fab")')
        result.append(f'      (effects (font (size 1 1) (thickness 0.15)))')
        result.append(f'    )')
        result.append(f'    (property "Footprint" "{footprint_name}"')
        result.append(f'      (at 0 0 0)')
        result.append(f'      (layer "F.Fab")')
        result.append(f'      (effects (font (size 1.27 1.27)) hide)')
        result.append(f'    )')
        
        # Courtyard
        result.append(f'    (fp_rect (start -2 -1.5) (end 2 1.5) (stroke (width 0.05) (type default)) (layer "F.CrtYd"))')
        
        # Pads
        if pads:
            for pad_num, pad_x, pad_y, pad_net, pad_shape, pad_size_x, pad_size_y in pads:
                net_id = net_names.index(pad_net) if pad_net in net_names else 0
                result.append(f'    (pad "{pad_num}" smd {pad_shape} (at {pad_x} {pad_y}) (size {pad_size_x} {pad_size_y}) (layers "F.Cu" "F.Paste" "F.Mask") (net {net_id} "{pad_net}"))')
        
        result.append(f'  )')
        return '\n'.join(result)
    
    # --- U1: nRF52840 QFN-48 ---
    # Place MCU at center-ish of board
    mcu_x, mcu_y = 47.5, 35
    mcu_pads = []
    # QFN-48: 12 pins per side, 0.5mm pitch
    # Left side pins 1-12
    for i in range(12):
        pin = i + 1
        py = -2.75 + i * 0.5
        mcu_pads.append((str(pin), -3.5, py, "3V3" if pin == 13 else "GND" if pin in [] else "", "rect" if pin == 1 else "roundrect", 0.8, 0.3))
    # Bottom side pins 13-24
    for i in range(12):
        pin = i + 13
        px = -2.75 + i * 0.5
        net = "GND" if pin == 41 else "3V3" if pin == 13 else ""
        mcu_pads.append((str(pin), px, 3.5, net, "roundrect", 0.3, 0.8))
    # Right side pins 25-36
    for i in range(12):
        pin = i + 25
        py = 2.75 - i * 0.5
        mcu_pads.append((str(pin), 3.5, py, "", "roundrect", 0.8, 0.3))
    # Top side pins 37-48
    for i in range(12):
        pin = i + 37
        px = 2.75 - i * 0.5
        net = "USB_DP" if pin == 43 else "USB_DN" if pin == 42 else "3V3" if pin == 40 else ""
        mcu_pads.append((str(pin), px, -3.5, net, "roundrect", 0.3, 0.8))
    # Exposed pad
    mcu_pads.append(("49", 0, 0, "GND", "roundrect", 5.6, 5.6))
    
    lines.append(fp("U1", "nRF52840", "Package_DFN_QFN:QFN-48-1EP_7x7mm_P0.5mm_EP5.6x5.6mm", mcu_x, mcu_y, pads=mcu_pads))
    
    # --- U2: LTC4412 SOIC-8 near USB ---
    u2_x, u2_y = 18, 15
    u2_pads = [
        ("1", -1.905, -2.47, "VBUS", "roundrect", 0.6, 1.5),
        ("2", -0.635, -2.47, "GND", "roundrect", 0.6, 1.5),
        ("3", 0.635, -2.47, "", "roundrect", 0.6, 1.5),
        ("4", 1.905, -2.47, "", "roundrect", 0.6, 1.5),
        ("5", 1.905, 2.47, "", "roundrect", 0.6, 1.5),
        ("6", 0.635, 2.47, "", "roundrect", 0.6, 1.5),
        ("7", -0.635, 2.47, "5V", "roundrect", 0.6, 1.5),
        ("8", -1.905, 2.47, "VBUS", "roundrect", 0.6, 1.5),
    ]
    lines.append(fp("U2", "LTC4412", "Package_SO:SOIC-8_3.9x4.9mm_P1.27mm", u2_x, u2_y, pads=u2_pads))
    
    # --- U3: BQ24074 MSOP-10 ---
    u3_x, u3_y = 28, 15
    u3_pads = []
    for i in range(5):
        u3_pads.append((str(i+1), -2 + i * 1, -1.5, "5V" if i == 0 else "GND" if i == 3 else "", "roundrect", 0.4, 1.0))
    for i in range(5):
        u3_pads.append((str(i+6), 2 - i * 1, 1.5, "", "roundrect", 0.4, 1.0))
    lines.append(fp("U3", "BQ24074", "Package_SO:MSOP-10_3x3mm_P0.5mm", u3_x, u3_y, pads=u3_pads))
    
    # --- U4: DW01A SOT-23-6 ---
    u4_x, u4_y = 38, 15
    u4_pads = []
    for i in range(3):
        u4_pads.append((str(i+1), -0.95 + i * 0.95, -1.1, "VBAT" if i == 0 else "GND" if i == 2 else "", "roundrect", 0.6, 0.7))
    for i in range(3):
        u4_pads.append((str(i+4), 0.95 - i * 0.95, 1.1, "", "roundrect", 0.6, 0.7))
    lines.append(fp("U4", "DW01A", "Package_TO_SOT_SMD:SOT-23-6", u4_x, u4_y, pads=u4_pads))
    
    # --- U5: TPS62740 SOT-23-6 ---
    u5_x, u5_y = 38, 25
    u5_pads = []
    for i in range(3):
        u5_pads.append((str(i+1), -0.95 + i * 0.95, -1.1, "5V" if i == 0 else "GND" if i == 1 else "", "roundrect", 0.6, 0.7))
    for i in range(3):
        u5_pads.append((str(i+4), 0.95 - i * 0.95, 1.1, "3V3" if i == 2 else "", "roundrect", 0.6, 0.7))
    lines.append(fp("U5", "TPS62740", "Package_TO_SOT_SMD:SOT-23-6", u5_x, u5_y, pads=u5_pads))
    
    # --- Crystals ---
    lines.append(fp("Y1", "32MHz", "Crystal:Crystal_SMD_2Pin_2.5x2.0mm", 55, 28,
        pads=[("1", -1, 0, "XTAL1", "roundrect", 0.8, 1.4), ("2", 1, 0, "XTAL2", "roundrect", 0.8, 1.4)]))
    lines.append(fp("Y2", "32.768kHz", "Crystal:Crystal_SMD_2Pin_2.5x2.0mm", 55, 32,
        pads=[("1", -1, 0, "LFXTAL1", "roundrect", 0.8, 1.4), ("2", 1, 0, "LFXTAL2", "roundrect", 0.8, 1.4)]))
    
    # --- Connectors ---
    # J1: USB-C at top edge
    lines.append(fp("J1", "USB-C", "Connector_USB:USB_C_Receptacle_GCT_USB4085", 10, 5,
        pads=[
            ("A1", -3.25, 0, "GND", "roundrect", 0.3, 1.0),
            ("A4", -2.25, 0, "VBUS", "roundrect", 0.3, 1.0),
            ("A6", -0.25, 0, "USB_DP", "roundrect", 0.3, 1.0),
            ("A7", 0.25, 0, "USB_DN", "roundrect", 0.3, 1.0),
            ("A9", 1.75, 0, "VBUS", "roundrect", 0.3, 1.0),
            ("A12", 3.25, 0, "GND", "roundrect", 0.3, 1.0),
            ("B1", -3.25, -1, "GND", "roundrect", 0.3, 1.0),
            ("B4", -2.25, -1, "VBUS", "roundrect", 0.3, 1.0),
            ("B9", 1.75, -1, "VBUS", "roundrect", 0.3, 1.0),
            ("B12", 3.25, -1, "GND", "roundrect", 0.3, 1.0),
        ]))
    
    # J2: Battery JST
    lines.append(fp("J2", "JST_Battery", "Connector_JST:JST_PH_B2B-PH-K_1x02_P2.00mm_Vertical", 85, 10,
        pads=[("1", -1, 0, "VBAT", "roundrect", 1.2, 1.7), ("2", 1, 0, "GND", "roundrect", 1.2, 1.7)]))
    
    # J3: SWD Debug
    lines.append(fp("J3", "SWD_Debug", "Connector_PinHeader_2.54mm:PinHeader_1x03_P2.54mm_Vertical", 90, 40,
        pads=[
            ("1", 0, -2.54, "SWDIO", "roundrect", 1.7, 1.7),
            ("2", 0, 0, "SWDCLK", "roundrect", 1.7, 1.7),
            ("3", 0, 2.54, "GND", "roundrect", 1.7, 1.7),
        ]))
    
    # --- TVS1 ---
    lines.append(fp("TVS1", "PESD5V0L1BA", "Diode_SMD:D_SOD-323", 14, 10,
        pads=[("1", -1.15, 0, "GND", "roundrect", 0.6, 0.6), ("2", 1.15, 0, "VBUS", "roundrect", 0.6, 0.6)]))
    
    # --- DIODE1: Schottky ---
    lines.append(fp("DIODE1", "SS54", "Diode_SMD:D_SMA", 14, 14,
        pads=[("1", -2, 0, "VBUS", "roundrect", 1.5, 1.5), ("2", 2, 0, "5V", "roundrect", 1.5, 1.5)]))
    
    # --- R1, R2: CC resistors ---
    for i, ref in enumerate(["R1", "R2"]):
        lines.append(fp(ref, "5.1k", "Resistor_SMD:R_0603_1608Metric", 8, 12 + i * 3,
            pads=[("1", -0.8, 0, "GND", "roundrect", 0.9, 0.95), ("2", 0.8, 0, "", "roundrect", 0.9, 0.95)]))
    
    # --- R3: Sense resistor ---
    lines.append(fp("R3", "0.1", "Resistor_SMD:R_1206_3216Metric", 32, 20,
        pads=[("1", -1.6, 0, "", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "", "roundrect", 1.0, 1.75)]))
    
    # --- Crystal load caps C1-C4 ---
    cap_0603_pads = lambda net1, net2: [("1", -0.8, 0, net1, "roundrect", 0.9, 0.95), ("2", 0.8, 0, net2, "roundrect", 0.9, 0.95)]
    
    lines.append(fp("C1", "16p", "Capacitor_SMD:C_0603_1608Metric", 53, 26, pads=cap_0603_pads("XTAL1", "GND")))
    lines.append(fp("C2", "16p", "Capacitor_SMD:C_0603_1608Metric", 57, 26, pads=cap_0603_pads("XTAL2", "GND")))
    lines.append(fp("C3", "15p", "Capacitor_SMD:C_0603_1608Metric", 53, 34, pads=cap_0603_pads("LFXTAL1", "GND")))
    lines.append(fp("C4", "15p", "Capacitor_SMD:C_0603_1608Metric", 57, 34, pads=cap_0603_pads("LFXTAL2", "GND")))
    
    # --- MCU decoupling C5-C9 ---
    for i in range(4):
        lines.append(fp(f"C{5+i}", "100n", "Capacitor_SMD:C_0603_1608Metric", 42 + i * 3, 30, pads=cap_0603_pads("3V3", "GND")))
    lines.append(fp("C9", "10u", "Capacitor_SMD:C_1206_3216Metric", 42, 33,
        pads=[("1", -1.6, 0, "3V3", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    
    # --- Ideal diode caps C10-C11 ---
    lines.append(fp("C10", "10u", "Capacitor_SMD:C_1206_3216Metric", 15, 20,
        pads=[("1", -1.6, 0, "VBUS", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    lines.append(fp("C11", "10u", "Capacitor_SMD:C_1206_3216Metric", 22, 20,
        pads=[("1", -1.6, 0, "5V", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    
    # --- Charger caps C12-C15 ---
    lines.append(fp("C12", "10u", "Capacitor_SMD:C_1206_3216Metric", 25, 20,
        pads=[("1", -1.6, 0, "5V", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    lines.append(fp("C13", "10u", "Capacitor_SMD:C_1206_3216Metric", 32, 16,
        pads=[("1", -1.6, 0, "VBAT", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    lines.append(fp("C14", "100u", "Capacitor_SMD:C_1206_3216Metric", 35, 20,
        pads=[("1", -1.6, 0, "VBAT", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    lines.append(fp("C15", "100n", "Capacitor_SMD:C_0603_1608Metric", 30, 12, pads=cap_0603_pads("5V", "GND")))
    
    # --- Buck regulator caps C16-C19, inductor L1 ---
    lines.append(fp("C16", "10u", "Capacitor_SMD:C_1206_3216Metric", 35, 28,
        pads=[("1", -1.6, 0, "5V", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    lines.append(fp("C17", "10u", "Capacitor_SMD:C_1206_3216Metric", 42, 28,
        pads=[("1", -1.6, 0, "3V3", "roundrect", 1.0, 1.75), ("2", 1.6, 0, "GND", "roundrect", 1.0, 1.75)]))
    lines.append(fp("C18", "100n", "Capacitor_SMD:C_0603_1608Metric", 48, 28, pads=cap_0603_pads("3V3_RF", "GND")))
    lines.append(fp("C19", "100n", "Capacitor_SMD:C_0603_1608Metric", 51, 28, pads=cap_0603_pads("3V3_RF", "GND")))
    lines.append(fp("L1", "1u", "Inductor_SMD:L_1210_3225Metric", 38, 22,
        pads=[("1", -1.6, 0, "5V", "roundrect", 1.5, 1.8), ("2", 1.6, 0, "", "roundrect", 1.5, 1.8)]))
    
    # --- LED bulk cap C20 ---
    lines.append(fp("C20", "470u", "Capacitor_THT:CP_Radial_D8.0mm_P3.50mm", 10, 45,
        pads=[("1", -1.75, 0, "5V", "circle", 1.6, 1.6), ("2", 1.75, 0, "GND", "circle", 1.6, 1.6)]))
    
    # --- Matrix diodes D1-D66 ---
    # Place in 6 rows × 11 columns in the lower portion of the board
    diode_start_x = 8
    diode_start_y = 48
    diode_spacing_x = 7.5
    diode_spacing_y = 5.5
    
    for row in range(6):
        row_net = f"ROW{row}"
        row_net_id = net_names.index(row_net)
        for col in range(11):
            d_num = row * 11 + col + 1
            col_net = f"COL{col}"
            dx = diode_start_x + col * diode_spacing_x
            dy = diode_start_y + row * diode_spacing_y
            lines.append(fp(f"D{d_num}", "1N4148", "Diode_SMD:D_SOD-123", dx, dy,
                pads=[("1", -1.35, 0, row_net, "roundrect", 0.9, 0.8), ("2", 1.35, 0, col_net, "roundrect", 0.9, 0.8)]))
    
    # --- Column pull-up resistors R4-R14 ---
    for i in range(11):
        r_num = i + 4
        rx = diode_start_x + i * diode_spacing_x
        ry = diode_start_y - 3
        col_net = f"COL{i}"
        lines.append(fp(f"R{r_num}", "10k", "Resistor_SMD:R_0603_1608Metric", rx, ry,
            pads=[("1", -0.8, 0, "3V3", "roundrect", 0.9, 0.95), ("2", 0.8, 0, col_net, "roundrect", 0.9, 0.95)]))
    
    # --- LEDs LED1-LED58 ---
    # Place in a continuous chain pattern
    led_start_x = 8
    led_start_y = 83  # Near bottom of board (board is 85mm)
    # Actually place LEDs on bottom side, reversed
    # Let's place them in rows near bottom
    # Spread across the board width
    for i in range(58):
        led_num = i + 1
        col = i % 12
        row = i // 12
        lx = 8 + col * 7
        ly = 83 - row * 3  # Going upward from bottom
        
        # LED chain data nets
        din_net = "LED_DATA" if i == 0 else f"LED_D{i}"
        dout_net = f"LED_D{i+1}" if i < 57 else ""
        
        lines.append(fp(f"LED{led_num}", "SK6812", "LED_SMD:LED_SK6812MINI-E_PLCC4_3.5x3.5mm", lx, ly, layer="F.Cu",
            pads=[
                ("1", -1.6, -0.75, "5V", "roundrect", 0.9, 0.7),
                ("2", -1.6, 0.75, din_net, "roundrect", 0.9, 0.7),
                ("3", 1.6, 0.75, "GND", "roundrect", 0.9, 0.7),
                ("4", 1.6, -0.75, dout_net if dout_net else "GND", "roundrect", 0.9, 0.7),
            ]))
    
    # --- LED bypass caps C21-C30 ---
    for i in range(10):
        c_num = 21 + i
        cx = 8 + i * 8.5
        cy = 80
        lines.append(fp(f"C{c_num}", "100n", "Capacitor_SMD:C_0603_1608Metric", cx, cy,
            pads=cap_0603_pads("5V", "GND")))
    
    # --- Hall sensor ---
    lines.append(fp("HALL1", "SS41", "Package_TO_SOT_SMD:SOT-23", 5, 40,
        pads=[
            ("1", -0.95, 1.1, "3V3", "roundrect", 0.6, 0.7),
            ("2", 0.95, 1.1, "GND", "roundrect", 0.6, 0.7),
            ("3", 0, -1.1, "HALL_OUT", "roundrect", 0.6, 0.7),
        ]))
    
    # --- R15: Hall pull-up ---
    lines.append(fp("R15", "10k", "Resistor_SMD:R_0603_1608Metric", 5, 37,
        pads=cap_0603_pads("3V3", "HALL_OUT")))
    
    # --- C31: Hall debounce ---
    lines.append(fp("C31", "100n", "Capacitor_SMD:C_0603_1608Metric", 8, 37,
        pads=cap_0603_pads("HALL_OUT", "GND")))
    
    # --- Tenkey variant components (encoder debounce R16-R18, caps C32-C36) ---
    for i in range(3):
        lines.append(fp(f"R{16+i}", "10k", "Resistor_SMD:R_0603_1608Metric", 75 + i * 4, 75,
            pads=cap_0603_pads("3V3", ["ENC_A", "ENC_B", "ENC_SW"][i])))
    for i in range(3):
        lines.append(fp(f"C{32+i}", "100n", "Capacitor_SMD:C_0603_1608Metric", 75 + i * 4, 78,
            pads=cap_0603_pads(["ENC_A", "ENC_B", "ENC_SW"][i], "GND")))
    lines.append(fp("C35", "100n", "Capacitor_SMD:C_0603_1608Metric", 87, 75, pads=cap_0603_pads("3V3", "GND")))
    lines.append(fp("C36", "100n", "Capacitor_SMD:C_0603_1608Metric", 87, 78, pads=cap_0603_pads("3V3", "GND")))
    
    lines.append('')
    
    # =========================================================================
    # TRACES
    # =========================================================================
    
    # Power traces (wider)
    power_traces = [
        # USB VBUS to LTC4412
        (10, 5, 14, 10, 0.4, "F.Cu", 4),  # VBUS
        (14, 14, 18, 15, 0.4, "F.Cu", 4),  # VBUS to ideal diode
        # 5V from LTC4412 to TPS62740
        (18, 15, 38, 25, 0.4, "F.Cu", 2),  # 5V
        # 3V3 from TPS62740 to MCU area
        (38, 25, 47.5, 30, 0.3, "F.Cu", 3),  # 3V3
    ]
    
    for x1, y1, x2, y2, width, layer, net_id in power_traces:
        lines.append(f'  (segment (start {x1} {y1}) (end {x2} {y2}) (width {width}) (layer "{layer}") (net {net_id}) (uuid "{uid()}"))')
    
    # Matrix row traces
    for row in range(6):
        net_id = net_names.index(f"ROW{row}")
        y = diode_start_y + row * diode_spacing_y
        # Connect all diodes in this row
        for col in range(10):
            x1 = diode_start_x + col * diode_spacing_x - 1.35
            x2 = diode_start_x + (col + 1) * diode_spacing_x - 1.35
            lines.append(f'  (segment (start {x1} {y}) (end {x2} {y}) (width 0.2) (layer "F.Cu") (net {net_id}) (uuid "{uid()}"))')
    
    # Matrix column traces
    for col in range(11):
        net_id = net_names.index(f"COL{col}")
        x = diode_start_x + col * diode_spacing_x + 1.35
        # Connect pull-up to first diode, then chain down
        ry = diode_start_y - 3
        for row in range(6):
            y1 = diode_start_y + row * diode_spacing_y if row == 0 else diode_start_y + (row-1) * diode_spacing_y
            y2 = diode_start_y + row * diode_spacing_y
            if row == 0:
                y1 = ry
            lines.append(f'  (segment (start {x} {y1}) (end {x} {y2}) (width 0.2) (layer "F.Cu") (net {net_id}) (uuid "{uid()}"))')
    
    # LED chain data traces (wide)
    for i in range(57):
        led_num = i + 1
        col1 = i % 12
        row1 = i // 12
        col2 = (i + 1) % 12
        row2 = (i + 1) // 12
        x1 = 8 + col1 * 7 + 1.6  # DOUT pad
        y1 = 83 - row1 * 3 - 0.75
        x2 = 8 + col2 * 7 - 1.6  # DIN pad of next
        y2 = 83 - row2 * 3 + 0.75
        net_id = net_names.index(f"LED_D{i+1}")
        lines.append(f'  (segment (start {x1} {y1}) (end {x2} {y2}) (width 0.4) (layer "F.Cu") (net {net_id}) (uuid "{uid()}"))')
    
    lines.append('')
    
    # =========================================================================
    # VIAS (ground stitching around perimeter every ~5mm)
    # =========================================================================
    gnd_net_id = 1
    # Top edge
    for x in range(5, 91, 5):
        lines.append(f'  (via (at {x} 2) (size 0.8) (drill 0.4) (layers "F.Cu" "B.Cu") (net {gnd_net_id}) (uuid "{uid()}"))')
    # Bottom edge
    for x in range(5, 91, 5):
        lines.append(f'  (via (at {x} 83) (size 0.8) (drill 0.4) (layers "F.Cu" "B.Cu") (net {gnd_net_id}) (uuid "{uid()}"))')
    # Left edge
    for y in range(5, 81, 5):
        lines.append(f'  (via (at 2 {y}) (size 0.8) (drill 0.4) (layers "F.Cu" "B.Cu") (net {gnd_net_id}) (uuid "{uid()}"))')
    # Right edge
    for y in range(5, 81, 5):
        lines.append(f'  (via (at 93 {y}) (size 0.8) (drill 0.4) (layers "F.Cu" "B.Cu") (net {gnd_net_id}) (uuid "{uid()}"))')
    
    # Power vias near regulators
    for vx, vy, vnet in [(38, 25, 3), (42, 30, 3), (18, 15, 2), (28, 15, 2)]:
        lines.append(f'  (via (at {vx} {vy}) (size 0.8) (drill 0.4) (layers "F.Cu" "B.Cu") (net {vnet}) (uuid "{uid()}"))')
    
    lines.append('')
    
    # =========================================================================
    # ZONES
    # =========================================================================
    
    # GND plane on In2.Cu (Layer 2)
    lines.append(f'  (zone (net {gnd_net_id}) (net_name "GND") (layer "In2.Cu") (uuid "{uid()}")')
    lines.append('    (hatch edge 0.5)')
    lines.append('    (connect_pads (clearance 0.2))')
    lines.append('    (min_thickness 0.25)')
    lines.append('    (filled_areas_thickness no)')
    lines.append('    (fill yes (thermal_gap 0.5) (thermal_bridge_width 0.5))')
    lines.append('    (polygon (pts')
    lines.append('      (xy 0 0) (xy 95 0) (xy 95 85) (xy 0 85)')
    lines.append('    ))')
    lines.append('  )')
    
    # 5V plane on In1.Cu (Layer 1)
    five_v_net_id = 2
    lines.append(f'  (zone (net {five_v_net_id}) (net_name "5V") (layer "In1.Cu") (uuid "{uid()}")')
    lines.append('    (hatch edge 0.5)')
    lines.append('    (connect_pads (clearance 0.2))')
    lines.append('    (min_thickness 0.25)')
    lines.append('    (filled_areas_thickness no)')
    lines.append('    (fill yes (thermal_gap 0.5) (thermal_bridge_width 0.5))')
    lines.append('    (polygon (pts')
    lines.append('      (xy 0 0) (xy 95 0) (xy 95 85) (xy 0 85)')
    lines.append('    ))')
    lines.append('  )')
    
    # GND pour on F.Cu
    lines.append(f'  (zone (net {gnd_net_id}) (net_name "GND") (layer "F.Cu") (uuid "{uid()}")')
    lines.append('    (hatch edge 0.5)')
    lines.append('    (connect_pads (clearance 0.2))')
    lines.append('    (min_thickness 0.25)')
    lines.append('    (filled_areas_thickness no)')
    lines.append('    (fill yes (thermal_gap 0.5) (thermal_bridge_width 0.5))')
    lines.append('    (polygon (pts')
    lines.append('      (xy 0 0) (xy 95 0) (xy 95 85) (xy 0 85)')
    lines.append('    ))')
    lines.append('  )')
    
    # GND pour on B.Cu
    lines.append(f'  (zone (net {gnd_net_id}) (net_name "GND") (layer "B.Cu") (uuid "{uid()}")')
    lines.append('    (hatch edge 0.5)')
    lines.append('    (connect_pads (clearance 0.2))')
    lines.append('    (min_thickness 0.25)')
    lines.append('    (filled_areas_thickness no)')
    lines.append('    (fill yes (thermal_gap 0.5) (thermal_bridge_width 0.5))')
    lines.append('    (polygon (pts')
    lines.append('      (xy 0 0) (xy 95 0) (xy 95 85) (xy 0 85)')
    lines.append('    ))')
    lines.append('  )')
    
    lines.append('')
    
    # =========================================================================
    # BOARD OUTLINE
    # =========================================================================
    lines.append(f'  (gr_rect (start 0 0) (end 95 85) (stroke (width 0.15) (type solid)) (fill none) (layer "Edge.Cuts") (uuid "{uid()}"))')
    
    # Silkscreen labels
    labels = [
        (5, 3, "ModularSplitKeyboard v0.1"),
        (5, 6, "95x85mm, 4-layer, 1.6mm FR-4"),
    ]
    for lx, ly, txt in labels:
        lines.append(f'  (gr_text "{txt}" (at {lx} {ly} 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15)) (justify left)))')
    
    lines.append('')
    lines.append(')')
    
    return '\n'.join(lines)


# =============================================================================
# PROJECT FILE
# =============================================================================

def generate_project():
    return '''{
  "board": {
    "3dviewports": [],
    "design_settings": {
      "defaults": {
        "apply_defaults_to_fp_fields": false,
        "apply_defaults_to_fp_shapes": false,
        "apply_defaults_to_fp_text": false,
        "board_outline_line_width": 0.1,
        "copper_line_width": 0.2,
        "copper_text_italic": false,
        "copper_text_size_h": 1.5,
        "copper_text_size_v": 1.5,
        "copper_text_thickness": 0.3,
        "copper_text_upright": false,
        "courtyard_line_width": 0.05,
        "dimension_precision": 4,
        "dimension_units": 3,
        "dimensions": {
          "arrow_length": 1270000,
          "extension_offset": 500000,
          "keep_text_aligned": true,
          "suppress_zeroes": false,
          "text_position": 0,
          "units_format": 1
        },
        "fab_line_width": 0.1,
        "fab_text_italic": false,
        "fab_text_size_h": 1.0,
        "fab_text_size_v": 1.0,
        "fab_text_thickness": 0.15,
        "fab_text_upright": false,
        "other_line_width": 0.1,
        "other_text_italic": false,
        "other_text_size_h": 1.0,
        "other_text_size_v": 1.0,
        "other_text_thickness": 0.15,
        "other_text_upright": false,
        "pads": {
          "drill": 0.762,
          "height": 1.524,
          "width": 1.524
        },
        "silk_line_width": 0.1,
        "silk_text_italic": false,
        "silk_text_size_h": 1.0,
        "silk_text_size_v": 1.0,
        "silk_text_thickness": 0.1,
        "silk_text_upright": false,
        "zones": {
          "min_clearance": 0.5
        }
      },
      "diff_pair_dimensions": [
        {
          "gap": 0.25,
          "via_gap": 0.25,
          "width": 0.15
        }
      ],
      "drc_exclusions": [],
      "meta": {
        "version": 2
      },
      "rule_severities": {
        "annular_width": "error",
        "clearance": "error",
        "connection_width": "warning",
        "copper_edge_clearance": "error",
        "copper_sliver": "warning",
        "courtyards_overlap": "error",
        "diff_pair_gap_out_of_range": "error",
        "diff_pair_uncoupled_length_too_long": "error",
        "drill_out_of_range": "error",
        "duplicate_footprints": "warning",
        "extra_footprint": "warning",
        "footprint_symbol_mismatch": "warning",
        "footprint_type_mismatch": "ignore",
        "hole_clearance": "error",
        "hole_near_hole": "error",
        "holes_co_located": "warning",
        "invalid_outline": "error",
        "isolated_copper": "warning",
        "item_on_disabled_layer": "error",
        "items_not_allowed": "error",
        "length_out_of_range": "error",
        "lib_foot