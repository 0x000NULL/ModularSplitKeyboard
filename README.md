# ModularSplitKeyboard Premium Modular Wireless Split Mechanical Keyboard System

## Overview

**ModularSplitKeyboard** is a high-end, modular split mechanical keyboard system featuring:

- **Unified Firmware Architecture** — Single codebase across all modules (left, right, tenkey)
- **Flexible Connectivity** — USB-C, BLE (Bluetooth), ESB (2.4GHz proprietary), Daisy-chain
- **58–62 Keys Per Half** — Symmetric Dactyl-style sculpt with hot-swap switches
- **Per-Key RGB Lighting** — 116 individually programmable LEDs
- **Wireless & Wired** — Works standalone, wired, wirelessly, or in mixed mode
- **Premium Materials** — Carbon-fiber nylon case, aluminum plate, neodymium magnets
- **Dual 2000mAh Batteries** — 8–12 hours with RGB, 20+ hours without
- **Modular Tenkey** — Optional dedicated numpad + F-row + rotary encoder + OLED display
- **Open-Source** — Full firmware, PCB schematics, CAD models on GitHub

**Author:** Ethan Aldrich  
**Hardware Platform:** Nordic nRF52840 (BLE 5.0 + ESB)  
**Status:** v0.1 Development (Target release Q2 2026)

---

## Quick Start

### For Builders (DIY Assembly)

1. **Read the docs:**
   - `FIRMWARE_ARCHITECTURE.md` — Firmware overview
   - `PCB_SPECIFICATION.md` — Electrical design
   - `MECHANICAL_DESIGN.md` — Case & assembly guide
   - `ROADMAP.md` — Timeline & progress

2. **Get the files:**
   - Firmware source: `firmware/` (C + CMake)
   - PCB Gerbers: `pcb/gerbers/` (ready for fab)
   - Mechanical CAD: `cad/` (STEP + STL for 3D printing)

3. **Order components:**
   - PCB fabrication (JLC PCB)
   - Electronic components (BOM in `PCB_SPECIFICATION.md`)
   - 3D case printing (Protolabs or local FDM)
   - Aluminum plate CNC

4. **Assemble & flash:**
   - Follow `MECHANICAL_DESIGN.md` assembly instructions
   - Flash firmware via SWD debugger
   - Test matrix, wireless, RGB

### For Developers (Contributing to Firmware)

1. Clone the repo
2. Install ARM toolchain: `arm-none-eabi-gcc`, nRF5 SDK
3. Build: `cmake -DMODULE=LEFT -B build && make -C build`
4. Flash: `JLinkExe` or `pyocd` with firmware.hex
5. Debug: UART serial output on pin X

---

## Architecture Overview

### Module Roles

```
Left Half (Master)          Right Half (Slave)          Tenkey Module (Slave)
┌────────────────┐         ┌────────────────┐          ┌────────────────┐
│ nRF52840       │         │ nRF52840       │          │ nRF52840       │
│ 58–62 keys     │◄────ESB──┤ 58–62 keys     │◄────ESB──┤ 20 keys        │
│ RGB ×58        │         │ RGB ×58        │          │ RGB ×20        │
│ Battery        │         │ Battery        │          │ Encoder        │
│ 2000mAh        │         │ 2000mAh        │          │ OLED ×1        │
└────────────────┘         └────────────────┘          └────────────────┘
        ▲                           ▲                           ▲
        │                           │                           │
        │          USB-C (Daisy-chain)                         │
        └─────────────────► 5V Power + GND + Data ◄───────────┘

PC Connection: USB-C or BLE 5.0
Wireless Sync: ESB (2.4GHz, <5ms latency)
```

### Connectivity Modes

| Mode | Data Path | Latency | Power | Best For |
|------|-----------|---------|-------|----------|
| **USB-C** | All modules → Single cable to PC | <1ms | Direct | Wired typing, charging |
| **BLE** | Left half → PC (Bluetooth) | 5–10ms | Battery | Remote work, wireless |
| **ESB** | Right/Tenkey → Left half (2.4GHz) | <5ms | Low | Synchronized keypresses |
| **Daisy-Chain** | Power + data between modules | N/A | Efficient | Charging all modules from one port |
| **Standalone** | Local only (no output) | N/A | Battery | Local RGB adjustments, encoder use |

---

## System Architecture

### Firmware Layers

```
┌─────────────────────────────────────────┐
│          Application Layer              │
│  (Keymaps, RGB effects, animations)     │
├─────────────────────────────────────────┤
│         Core State Machine              │
│  (USB_MASTER, BLE, ESB, STANDALONE)     │
├─────────────────────────────────────────┤
│          Hardware Abstraction Layer     │
│  (Matrix, RGB, Battery, RF, USB, OLED)  │
├─────────────────────────────────────────┤
│      nRF5 SDK (BLE, ESB, USB)           │
├─────────────────────────────────────────┤
│         ARM Cortex-M4 (nRF52840)        │
└─────────────────────────────────────────┘
```

### Module Detection

On boot, each module auto-detects its role:

```
1. USB plugged in?           → USB_MASTER (scan matrix, send to PC)
2. Hall sensor triggered?    → DOCKED (await BLE connection from left)
3. ESB peer detected?        → ESB_SLAVE (listen for left-half sync)
4. BLE capable & isolated?   → BLE_MASTER (try to pair with PC)
5. None of above?            → STANDALONE (local RGB only)
```

---

## Hardware Specifications

### Electronics

| Component | Spec |
|-----------|------|
| **MCU** | nRF52840 (Bluetooth 5.0, 2.4GHz ESB) |
| **Flash/RAM** | 1MB / 256kB |
| **Clock** | 32MHz (main), 32.768kHz (RTC) |
| **Battery** | 2×2000mAh Li-ion (1 per half) |
| **Charging** | BQ24074 (1A) + DW01A protection |
| **Voltage Regulation** | TPS62740 (5V→3.3V buck) |
| **Power Distribution** | LTC4412 ideal diode (USB + battery) |
| **Matrix Diodes** | 66× 1N4148 (per half) |
| **RGB LEDs** | 58× SK6812 Mini-E per half, 20× per tenkey |
| **Hall Sensor** | SS41 (dock detection) |
| **Encoder** | EC11 (tenkey only) |
| **Display** | 0.91" SSD1306 OLED (tenkey only) |

### Mechanical

| Component | Spec |
|-----------|------|
| **Case Material** | Carbon-fiber nylon (3D printed) or PETG-CF |
| **Plate** | 1.5mm aluminum 6061-T6, black anodized |
| **Switch Type** | Mechanical, 5-pin Kailh hotswap |
| **Key Count** | 58–62 per half, 20 tenkey, 116 total |
| **Dimensions** | 95mm × 85mm × 40mm (per half) |
| **Weight** | 200–250g per half (without battery) |
| **Tent Angle** | Fixed 15° (no tenting adjustment) |
| **Alignment** | 8× neodymium magnets (4mm dia) |

### Connectivity

| Interface | Spec |
|-----------|------|
| **USB** | USB-C 2.0, daisy-chain capable |
| **BLE** | Bluetooth 5.0, range 10m+ |
| **ESB** | Nordic proprietary 2.4GHz, <5ms sync |
| **I2C** | OLED display (tenkey) |

---

## File Structure

```
ModularSplitKeyboard/
├── README.md                        ← You are here
├── FIRMWARE_ARCHITECTURE.md         ← Firmware design details
├── PCB_SPECIFICATION.md             ← Electrical schematics & layout
├── MECHANICAL_DESIGN.md             ← Case & assembly guide
├── ROADMAP.md                       ← Development timeline
│
├── firmware/                        ← C source code
│   ├── main.c
│   ├── CMakeLists.txt
│   ├── hal/                         ← Hardware abstraction
│   │   ├── board.h
│   │   ├── matrix.c
│   │   ├── rgb.c
│   │   ├── battery.c
│   │   ├── wireless.c
│   │   ├── usb.c
│   │   ├── hall.c
│   │   └── oled.c
│   ├── core/                        ← Core logic
│   │   ├── state.c
│   │   ├── keymap.c
│   │   ├── scheduler.c
│   │   └── power.c
│   └── wireless/
│       ├── ble.c
│       └── esb.c
│
├── pcb/                             ← KiCad schematics + layout
│   ├── ModularSplitKeyboard.kicad_pro
│   ├── schematic/
│   │   └── *.kicad_sch
│   ├── layout/
│   │   └── *.kicad_pcb
│   └── gerbers/                     ← Ready to fabricate
│       ├── *.kicad_gerbers/
│       └── *.pdf                    ← Visual reference
│
├── cad/                             ← Mechanical design
│   ├── left_half.step
│   ├── right_half.step
│   ├── tenkey_module.step
│   ├── plate_left.step
│   ├── plate_right.step
│   ├── case_assembly.step
│   └── *.stl                        ← 3D print ready
│
├── bom/                             ← Bill of materials
│   ├── BOM_left_half.csv
│   ├── BOM_right_half.csv
│   └── BOM_tenkey.csv
│
├── docs/                            ← Additional docs
│   ├── assembly_guide.md
│   ├── firmware_flashing.md
│   ├── troubleshooting.md
│   └── keyboard_reference.md
│
├── test/                            ← Unit tests & integration tests
│   ├── test_matrix.c
│   ├── test_rgb.c
│   └── test_wireless.c
│
└── LICENSE                          ← GNU GPL v3

```

---

## Getting Started (Step-by-Step)

### Phase 1: Design Review (1 day)
- [ ] Read `FIRMWARE_ARCHITECTURE.md`
- [ ] Review `PCB_SPECIFICATION.md`
- [ ] Check mechanical design in `MECHANICAL_DESIGN.md`
- [ ] Understand the development timeline in `ROADMAP.md`

### Phase 2: Order Components (1 day)
- [ ] Download BOM from `bom/` folder
- [ ] Create Digi-Key cart (electronics)
- [ ] Order from JLC PCB (gerber files)
- [ ] Find 3D printing service (case) & CNC shop (plate)
- [ ] Estimate shipping: 2–4 weeks total lead time

### Phase 3: Firmware Setup (2–3 days)
- [ ] Install ARM toolchain: `sudo apt install gcc-arm-none-eabi`
- [ ] Install nRF5 SDK: Download from Nordic Semiconductor
- [ ] Clone firmware repo
- [ ] Build: `cmake -DMODULE=LEFT -B build && make -C build`
- [ ] Connect SWD debugger, flash `firmware.hex`

### Phase 4: Assembly (1–2 days)
- [ ] Follow assembly checklist in `MECHANICAL_DESIGN.md`
- [ ] Install brass inserts, PCB mounting, battery
- [ ] Mount switches and keycaps
- [ ] Connect USB-C cable
- [ ] Power on, test matrix

### Phase 5: Configuration (1 day)
- [ ] Create custom keymap (if desired)
- [ ] Adjust RGB colors/animations
- [ ] Pair with PC via BLE (if wireless)
- [ ] Test all features

---

## Power Consumption & Battery Life

### Power Modes

| Mode | CPU | Matrix | RF | RGB | Current | Duration |
|------|-----|--------|----|----|---------|----------|
| **Active** | Full | 1ms scan | Active | Full | 200mA | 10h |
| **Idle** | Reduced | 10ms scan | BLE sleep | Off | 50mA | 40h |
| **Sleep** | ~1MHz | 100ms scan | Off | Off | 10mA | 200h |
| **Shutdown** | Off | Off | Off | Off | <1mA | >1 month |

### Recommendations

- **Full RGB + Typing:** Charge every 8–10 hours
- **RGB off + Typing:** Charge every 15–20 hours
- **Idle (no typing):** Auto-sleep after 5 minutes inactivity
- **Overnight:** Shutdown mode (CPU off)

---

## Connectivity & Pairing

### USB-C (Wired)
- Plug in left half, all modules recognized
- No pairing needed, instant use
- Charges all modules (via daisy-chain power distribution)

### Bluetooth (Wireless)
1. Left half auto-detects PC nearby
2. Press custom "Pair" key combination (or use BLE pairing mode)
3. PC prompts for pairing, accept
4. Bonded (persisted across power cycles)

### ESB (Inter-Module Sync)
- Automatic on power-on
- Left half broadcasts every 5ms
- Right & tenkey respond within 2ms
- No user action needed

### Daisy-Chain (Power Pass-Through)
- Connect left ↔ right via USB-C cable
- Left battery charges both modules
- Connect right ↔ tenkey for 3-module system
- Data + power flowing through same cable

---

## Customization

### Keymaps
Edit `firmware/config/keymaps.h`:

```c
const keycode_t keymap[NUM_LAYERS][NUM_ROWS][NUM_COLS] = {
    [0] = {
        { KC_ESC,  KC_1,    KC_2,    ..., KC_BSPC },
        { KC_TAB,  KC_Q,    KC_W,    ..., KC_LBRC },
        // ...
    },
};
```

### RGB Animations
Edit `firmware/core/rgb.c`:

```c
void rgb_animate_rainbow(void) {
    for (int i = 0; i < 58; i++) {
        uint8_t hue = (i * 255 / 58 + frame) % 256;
        color_t color = hsv_to_rgb(hue, 255, 255);
        rgb_set_key(row_from_index(i), col_from_index(i), color);
    }
    rgb_update();
}
```

### Encoder Functions (Tenkey)
Map encoder rotations to volume, brightness, or custom actions:

```c
void encoder_update(bool clockwise) {
    if (clockwise) {
        volume_up();
    } else {
        volume_down();
    }
}
```

---

## Troubleshooting

### Matrix Not Scanning
- [ ] Check diode orientation (cathode to row)
- [ ] Verify column pull-ups installed (10kΩ)
- [ ] Test with multimeter (matrix should show ~3.3V idle)

### RGB Flickering
- [ ] Verify large capacitor (470µF) installed near first LED
- [ ] Check 5V rail voltage (should be 4.8–5.2V under load)
- [ ] Try lower brightness (if voltage drops below 4.5V)

### Wireless Disconnects
- [ ] Check ESB signal strength (oscilloscope or RSSI in firmware logs)
- [ ] Move away from WiFi routers (2.4GHz interference)
- [ ] Try different BLE channel (firmware auto-selects, but manual override possible)

### Battery Not Charging
- [ ] Verify BQ24074 input (should see 5V when USB plugged)
- [ ] Check DW01A output (should see 4.2V nominal when charging)
- [ ] Measure battery voltage directly (should be 3.7–4.2V for healthy cell)

See `docs/troubleshooting.md` for more solutions.

---

## Contributing

We welcome contributions! Areas of interest:

- **Firmware optimizations** (reduce CPU usage, improve battery life)
- **RGB animation effects** (share cool effects)
- **Case design variants** (premium aluminum, ergonomic tweaks)
- **Documentation** (assembly videos, troubleshooting guides)
- **Testing** (beta firmware, edge cases)

See `CONTRIBUTING.md` for guidelines (coming soon).

---

## License

This project is released under **GNU GPL v3**:

- **Firmware:** Free to use, modify, distribute (must share changes)
- **Hardware:** Open-source schematics & CAD (commercial use permitted)
- **Documentation:** Creative Commons BY-SA 4.0

See `LICENSE` file for full terms.

---

## Frequently Asked Questions

### Q: Can I buy a pre-assembled unit?
**A:** Not yet. v0.1 is DIY only. A production run (with pre-assembled units) is planned for 2027.

### Q: How much does it cost to build?
**A:** ~$450–550 in components (at cost). Commercial pricing would be $600–800+ per system.

### Q: Can I use different switches?
**A:** Yes! The hotswap sockets are standard 5-pin Kailh. Any 5-pin mechanical switch works.

### Q: Is the firmware open-source?
**A:** Yes, GPL v3. Full source code on GitHub.

### Q: Can I add a third module?
**A:** The architecture supports it, but v0.1 is left + right + tenkey (3 modules max). Easy to extend.

### Q: Does it work with macOS / Linux?
**A:** Yes! HID is standard. USB works on all OSes. BLE works on all modern systems.

### Q: Can I daisy-chain 4+ modules?
**A:** Theoretically yes (design supports arbitrary chains), but we've only tested 3. Voltage drop might become an issue beyond 3.

---

## Acknowledgments

- **Nordic Semiconductor** — nRF5 SDK & documentation
- **Mechanical Keyboard Community** — Inspiration & feedback (r/MechanicalKeyboards)
- **Open-Source Projects** — Reused patterns from QMK, ZMK, and others

---

## Contact & Support

- **GitHub Issues:** Report bugs, request features
- **Discord:** (future community server)
- **Email:** ethan@example.com (author)

---

## Roadmap Summary

| Phase | Timeline | Status |
|-------|----------|--------|
| v0.1 (Beta) | Weeks 1–40 (Q2 2026) | 🔨 In Development |
| v0.2 (Polish) | Q4 2026 | 📋 Planned |
| v0.3 (Config App) | 2027 | 📋 Planned |
| v1.0 (Production) | 2027 | 💭 Concept |

---

## Next Steps

1. **Read the detailed specs:** Start with `FIRMWARE_ARCHITECTURE.md`
2. **Clone the repo:** (Coming soon, GitHub link)
3. **Order components:** Use BOM in `PCB_SPECIFICATION.md`
4. **Follow the timeline:** Track progress in `ROADMAP.md`
5. **Join the community:** (Discord/forums coming soon)

---

**Happy building! ⌨️✨**

*Version: v0.1 (Draft)  
Last Updated: 2026-02-16*

