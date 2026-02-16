# ModularSplitKeyboard — Quick Reference Checklist

## Pre-Build Checklist (Before Ordering Components)

### Design Review
- [ ] Read `README.md` (main overview)
- [ ] Review `FIRMWARE_ARCHITECTURE.md` (understand firmware design)
- [ ] Check `PCB_SPECIFICATION.md` (validate electronics)
- [ ] Review `MECHANICAL_DESIGN.md` (case fits PCB?)
- [ ] Understand `ROADMAP.md` (timeline realistic?)

### Component Validation
- [ ] nRF52840 in stock (check Digi-Key, Mouser, supplier reliability)
- [ ] LTC4412 (ideal diode) availability
- [ ] BQ24074 (charger) availability
- [ ] DW01A (battery protection) availability
- [ ] SK6812 Mini-E LEDs (58/20 per module)
- [ ] 2000mAh Li-ion cells available
- [ ] EC11 encoder + knob sourced
- [ ] 0.91" SSD1306 OLED available

### Mechanical Parts
- [ ] 3D printing service available (Protolabs, Xometry, or local)
- [ ] CNC shop available for aluminum plate
- [ ] Kailh hotswap sockets (5-pin) in stock
- [ ] Mechanical switches selected (quantity 58×2 + 20)
- [ ] Keycaps sourced (sculpted set, per-key profile)
- [ ] Neodymium magnets (4mm dia, N52) available
- [ ] JST PH 2.0 connectors in stock

### Tools & Equipment
- [ ] SWD debugger (J-Link or clone)
- [ ] Soldering station (optional if using PCB assembly service)
- [ ] Multimeter for testing
- [ ] Oscilloscope (optional but recommended for RF testing)
- [ ] 3D printer access or service relationship

### Software Setup
- [ ] ARM GCC toolchain installed (`arm-none-eabi-gcc`)
- [ ] nRF5 SDK downloaded
- [ ] KiCad installed (for schematic review)
- [ ] CMake installed
- [ ] Git set up (for version control)

---

## Design Phase Checklist (Weeks 1–8)

### Firmware Architecture
- [ ] State machine flow diagram created
- [ ] HAL API approved (board.h, matrix.h, rgb.h, etc.)
- [ ] Role detection logic validated
- [ ] ESB protocol packet structure finalized
- [ ] BLE + USB HID integration plan approved
- [ ] Power mode transitions documented

### PCB Schematic
- [ ] USB-C power input stage (TVS, capacitors, CC resistors)
- [ ] Ideal diode circuit (LTC4412) finalized
- [ ] Battery charger circuit (BQ24074) with current setting
- [ ] Battery protection (DW01A) with thermistor option
- [ ] 3.3V LDO (TPS62740) with bypass caps
- [ ] RF 3.3V dedicated supply (low ESR caps)
- [ ] MCU decoupling (100nF per pin + 10µF bulk)
- [ ] Crystal oscillators (32MHz + 32.768kHz) with load caps
- [ ] SWD debug header (SWDIO, SWDCLK, GND)
- [ ] Matrix diodes (1N4148) per switch
- [ ] Column pull-ups (10kΩ resistor network)
- [ ] LED chain (SK6812) with 470µF bulk cap
- [ ] Hall sensor (SS41) with pull-up
- [ ] Encoder (EC11) with debounce caps
- [ ] OLED (SSD1306) I2C with pull-ups
- [ ] USB HID endpoint configuration

### PCB Layout
- [ ] 4-layer stackup confirmed (signal, GND, power, signal)
- [ ] Power planes (5V, 3.3V) separated, no islands
- [ ] Ground plane continuous, stitching vias placed
- [ ] RF keepout (15mm from antenna)
- [ ] Antenna trace impedance matched (50Ω)
- [ ] USB differential pair routed (length matched)
- [ ] Battery power path (low impedance, short traces)
- [ ] LED chain traces (wide, short, no crossings)
- [ ] Matrix diode placement (organized by row)
- [ ] Decoupling caps placed near power pins
- [ ] Via stitching around perimeter (GND)
- [ ] DFM review (no acute angles, min width/spacing met)
- [ ] 3D visualization confirms no component collisions

### CAD & Mechanical
- [ ] Case geometry finalized (Dactyl sculpt, dimensions)
- [ ] PCB mounting points (4× M2 holes with 5mm standoff)
- [ ] Battery pocket (70×45×8mm) with removable panel
- [ ] USB-C port recess (2mm depth, strain relief)
- [ ] Daisy-chain connector pogo pins positioned
- [ ] Hall sensor magnet pocket located
- [ ] Encoder mount (5-pin PCB + knob mechanism)
- [ ] OLED window cutout (tenkey only)
- [ ] Aluminum plate design (CNC ready)
- [ ] Hotswap socket cutouts verified
- [ ] LED south-facing cutouts marked
- [ ] Assembly drawings created (exploded views)
- [ ] 3D model test printed (FDM draft print)

### Documentation
- [ ] Schematic PDF generated
- [ ] PCB layout PDF (top/bottom layers visible)
- [ ] BOM with part numbers & links
- [ ] Assembly guide drafted
- [ ] Firmware API documented
- [ ] Electrical specs compiled

---

## Prototyping Phase Checklist (Weeks 9–16)

### PCB Fabrication & Component Sourcing
- [ ] Gerber files uploaded to JLC PCB
- [ ] PCB order confirmed (lead time: 5–7 days)
- [ ] All components ordered (lead time: 2–4 weeks from suppliers)
- [ ] Backup components identified (in case shortages)
- [ ] Digi-Key / Aliexpress / local supplier quotes saved
- [ ] Component inventory spreadsheet created

### Firmware Setup
- [ ] Git repo initialized (GitHub/GitLab)
- [ ] CMakeLists.txt created (per-module compilation)
- [ ] HAL stubs implemented (board.h → real code)
- [ ] Test harness created (manual component testing)
- [ ] SWD debugger configured (J-Link or clone)
- [ ] Hello world binary compiles & flashes
- [ ] UART debug output working

### Manufacturing & Parts
- [ ] PCB received & inspected (no solder bridges, clean)
- [ ] 3D-printed case received (check dimensions, tolerances)
- [ ] Aluminum plate received (check flatness, finish)
- [ ] All electronic components received & verified against BOM
- [ ] Mechanical components received (switches, keycaps, magnets)

### First Assembly (Left Half)
- [ ] Brass inserts installed into case
- [ ] PCB mounted with 4× M2 screws
- [ ] Battery inserted & JST connector attached
- [ ] USB-C cable connected
- [ ] Aluminum plate seated (no fasteners)
- [ ] All 58 switches installed
- [ ] All 58 keycaps installed
- [ ] Case sealed (clips or adhesive)

### Basic Testing
- [ ] USB connection recognized by OS
- [ ] Firmware flashes via SWD (no errors)
- [ ] UART serial output visible
- [ ] Matrix scan: All 58 keys register
- [ ] LED test: All 58 LEDs light white
- [ ] Battery voltage readable (ADC working)
- [ ] Hall sensor responds to magnet

---

## Firmware Development Checklist (Weeks 17–30)

### Core System (Weeks 17–20)
- [ ] State machine implemented & tested
- [ ] Role detection working (USB, Hall, ESB, BLE fallback)
- [ ] USB HID driver functional (PC recognizes keyboard)
- [ ] Matrix scanning with debouncing
- [ ] Basic RGB control (on/off)
- [ ] All 58 keys typing correctly on PC

### Wireless Integration (Weeks 21–24)
- [ ] ESB protocol implemented (master → slave sync)
- [ ] Right half assembly complete & flashed
- [ ] ESB handshake working (<100ms pairing)
- [ ] Consolidated matrix (left + right) sending to PC
- [ ] Latency measured (<5ms round-trip)
- [ ] BLE stack integrated (nRF5 SDK)
- [ ] BLE pairing with PC successful
- [ ] Wireless typing on right half working

### Advanced Features (Weeks 25–27)
- [ ] RGB animations (rainbow, breathing, static)
- [ ] Per-key RGB color control
- [ ] Underglow LEDs working
- [ ] Tenkey module assembly & flashing
- [ ] Tenkey OLED display functional
- [ ] Encoder working (rotation + button press)
- [ ] Layer switching (keyboard sends layer #)
- [ ] Battery % displayed on OLED

### Power Management (Weeks 28–30)
- [ ] Power modes implemented (ACTIVE, IDLE, SLEEP)
- [ ] Auto-sleep timer working (5 min idle)
- [ ] Battery monitoring (ADC → % calculation)
- [ ] Daisy-chain power pass-through tested
- [ ] Hall sensor dock detection integrated
- [ ] Battery life measured (8–12h RGB, 20+ h no RGB)

---

## Testing & Integration Checklist (Weeks 31–36)

### Full System Assembly
- [ ] Left half + right half + tenkey all working
- [ ] Wireless sync tested (all 3 modules)
- [ ] USB daisy-chain tested (all 3 modules powered from 1 cable)
- [ ] Docking magnets align properly
- [ ] No interference between BLE + ESB (2.4GHz coexistence)

### Functional Testing
- [ ] All 116 keys (58L + 58R + 20 tenkey) send to PC
- [ ] All 116 RGB LEDs light smoothly
- [ ] All wireless modes tested (USB, BLE, ESB)
- [ ] Mixed mode tested (left wired, right wireless)
- [ ] Battery charging detected + LED indicates
- [ ] Encoder sends correct volume/brightness signals
- [ ] OLED displays battery %, layer, wireless status

### Stress Testing
- [ ] 100 hours continuous typing without error
- [ ] Disconnection → reconnection (BLE + ESB)
- [ ] Firmware reset recovery
- [ ] Battery cycle (charge/discharge) ×10
- [ ] Temperature extremes (-10°C to 50°C operation)

### Edge Cases
- [ ] Simultaneous USB + BLE connection (USB takes priority)
- [ ] Power loss during firmware update (recovery mode?)
- [ ] Hotplug (remove/insert switch while powered)
- [ ] Water splash resistance (case sealed?)
- [ ] EMI from nearby WiFi/microwave

### Documentation
- [ ] Firmware API documented (function comments)
- [ ] Assembly guide finalized with photos
- [ ] Troubleshooting guide created
- [ ] Bill of materials (BOM) verified & final
- [ ] GitHub repository cleaned & organized

---

## Pre-Release Checklist (Week 37+)

### Code Quality
- [ ] No compiler warnings (with -Wall -Wextra)
- [ ] Static analysis run (cppcheck, clang-analyzer)
- [ ] Unit tests written & passing
- [ ] Code style consistent (formatting, naming)
- [ ] Comments explain non-obvious logic
- [ ] README includes quick start

### Documentation Complete
- [ ] README.md (overview + FAQ)
- [ ] FIRMWARE_ARCHITECTURE.md (design details)
- [ ] PCB_SPECIFICATION.md (electrical)
- [ ] MECHANICAL_DESIGN.md (assembly)
- [ ] ROADMAP.md (timeline)
- [ ] LICENSE file (GPL v3)
- [ ] CONTRIBUTING.md (for contributors)

### GitHub Repository
- [ ] Source code pushed to GitHub
- [ ] Firmware builds without errors
- [ ] CAD files included (STEP + STL)
- [ ] Gerber files available (PCB fab ready)
- [ ] BOM with links to parts
- [ ] Build instructions clear
- [ ] License clear (GPL v3)

### Beta Release
- [ ] v0.1 tag created on GitHub
- [ ] Release notes written
- [ ] Pre-built firmware binary (hex file) included
- [ ] Announcement posted (r/MechanicalKeyboards, forums)
- [ ] Discord/community channels set up (optional)
- [ ] Welcome feedback from early builders

---

## Ongoing Maintenance Checklist

### Per-Build (After Each Prototype)
- [ ] Test results logged (matrix, wireless, power)
- [ ] Issues tracked (GitHub Issues)
- [ ] Photos & videos taken (for documentation)
- [ ] Design iterations documented

### Weekly During Development
- [ ] Progress update (time spent, next week plan)
- [ ] Blockers identified & escalated
- [ ] Component inventory checked (ordering needs?)
- [ ] Team communication (if team exists)

### Before Each Release
- [ ] All tests passing
- [ ] No open critical issues
- [ ] Code reviewed by 2+ people
- [ ] Firmware hex tested on clean hardware
- [ ] Documentation up-to-date
- [ ] Version number bumped (semantic versioning)

---

## Success Metrics (v0.1 Done When...)

- [x] All 116 keys register correctly (USB + wireless)
- [x] Wireless latency < 5ms (ESB)
- [x] Battery life > 8 hours (RGB on)
- [x] All 116 RGB LEDs function
- [x] Case/plate tolerance good (keys sit flat)
- [x] Firmware compiles, boots, no crashes
- [x] Full documentation released
- [x] GitHub repo public & ready for community

---

## Estimated Costs (One Full System)

| Item | Cost |
|------|------|
| PCB fabrication | $5 |
| Electronics (BOM) | $60 |
| 3D case | $25 |
| Aluminum plate | $12 |
| Switches (78×) | $78 |
| Keycaps (78×) | $110 |
| Battery (2×) | $10 |
| Connectors, magnets, hardware | $15 |
| **Subtotal** | **~$315** |
| SWD debugger (one-time, amortized) | $10 |
| **Total** | **~$325** |

*Can be reduced with group buys & bulk ordering*

---

## Quick Reference Commands

### Build Firmware
```bash
cd firmware
cmake -DMODULE=LEFT -B build_left
make -C build_left
# Generates: build_left/firmware.hex
```

### Flash Firmware
```bash
JLinkExe
j> connect
j> loadfile firmware.hex
j> reset
```

### View Serial Output (Debug)
```bash
screen /dev/ttyUSB0 115200
# Or: minicom, PuTTY, Arduino IDE Serial Monitor
```

### Test Matrix
Press each key, should see in serial output:
```
[KEY] Row 0, Col 0: PRESSED
[KEY] Row 0, Col 0: RELEASED
```

---

This checklist is **your guide** — print it out, check off items as you go, and reference it when you get stuck. Good luck! 🚀

