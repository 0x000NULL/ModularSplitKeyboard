# ModularSplitKeyboard v0.1 — Development Roadmap & Timeline

## Executive Summary

**Goal:** Design and prototype a premium, modular split mechanical keyboard system with unified firmware, wireless + wired connectivity, and professional-grade manufacturing.

**Target Release:** v0.1 (Beta) — Q2 2026  
**Target Users:** Mechanical keyboard enthusiasts, remote workers, programmers  
**Estimated Cost:** $450–550 per full system (at-cost)

---

## Phase 1: Design & Validation (Weeks 1–8)

### Week 1–2: Architecture Finalization

**Tasks:**
- [ ] Finalize role detection state machine
- [ ] Define ESB protocol (packet structure, timing)
- [ ] Plan BLE + USB HID implementation
- [ ] Review power budgets (idle, active, sleep)
- [ ] Confirm component selections (nRF52840, LTC4412, etc.)

**Deliverables:**
- Firmware architecture document ✅ (done)
- PCB specification document ✅ (done)
- Component cost estimate

**Owner:** Ethan (you)

---

### Week 3–4: Hardware Design

**Tasks:**
- [ ] Schematic capture (KiCad or Eagle)
  - Power distribution (ideal diode, charger, protection)
  - MCU + clock + SWD debug
  - USB + BLE antenna network
  - Matrix + LED drivers
  - Battery monitoring
  - Hall sensor + encoder
  - OLED I2C
- [ ] PCB footprint library (nRF52840 BGA, passives, connectors)
- [ ] Create Bill of Materials (BOM)
- [ ] Component verification & availability check

**Deliverables:**
- Schematic PDF
- PCB footprint KiCad project
- BOM (Digi-Key, Aliexpress links)

**Owner:** Ethan (you) + community feedback

---

### Week 5–6: PCB Layout

**Tasks:**
- [ ] Create 4-layer stackup (signal, GND, power, signal)
- [ ] Route power distribution (5V rail, 3.3V, battery lines)
- [ ] RF layout (antenna trace, keepouts, ground return)
- [ ] USB differential pair routing
- [ ] Matrix diode placement (organized by row)
- [ ] LED chain routing (short traces, wide width)
- [ ] Ground plane stitching
- [ ] Design for manufacturability (DFM) review

**Deliverables:**
- Gerber files (ready for fab)
- 3D PCB visualization
- Trace/spacing verification report

**Owner:** Ethan (you)

---

### Week 7–8: Mechanical Design

**Tasks:**
- [ ] 3D CAD model (Fusion 360)
  - Case contours (Dactyl sculpt)
  - PCB mounting points
  - Battery pocket + removable panel
  - USB port recesses
  - Hot-swap socket cutouts
  - Encoder/OLED mounts (tenkey only)
- [ ] Aluminum plate design (CNC drawing)
- [ ] Assembly documentation & diagrams
- [ ] 3D print prototype (FDM test print)

**Deliverables:**
- STEP/STL CAD files
- Assembly PDF (exploded view)
- Physical prototype (if printer available)

**Owner:** Ethan (you)

---

## Phase 2: Prototyping (Weeks 9–16)

### Week 9–10: PCB Fabrication & Component Sourcing

**Tasks:**
- [ ] Submit Gerbers to fab (JLC PCB)
- [ ] Order all components (Digi-Key, Aliexpress, local suppliers)
- [ ] Verify component availability & lead times
- [ ] Backup component selection (in case substitution needed)
- [ ] Create Bom2Feeder file for JLCPCB assembly

**Deliverables:**
- PCB order confirmation (in-production)
- Component inventory spreadsheet
- Assembly service cost quote

**Timeline:** PCB fabrication = 5–7 days, components = 2–4 weeks (from China)

---

### Week 11–12: Firmware Skeleton & Testing Setup

**Tasks:**
- [ ] Set up ARM toolchain (arm-none-eabi-gcc, nRF5 SDK)
- [ ] Create CMake build system
- [ ] Implement HAL stubs (board.h, matrix.h, rgb.h, etc.)
- [ ] Write basic test harness
- [ ] Set up SWD debugger (J-Link or generic clone)
- [ ] Verify compiler flags & optimization settings

**Deliverables:**
- Firmware repo structure (GitHub)
- Makefile / CMakeLists.txt
- Hello world binary (blinks LED on nRF52840)

**Owner:** Ethan (you)

---

### Week 13–14: Case & Plate Manufacturing

**Tasks:**
- [ ] Submit case CAD to 3D printing service (Protolabs or self-print)
- [ ] Submit plate design to CNC fab (Xometry or local shop)
- [ ] Order all mechanical components (switches, keycaps, magnets, fasteners)
- [ ] Receive & inspect prototypes

**Deliverables:**
- 3D-printed case (left + right halves + tenkey)
- Aluminum plate (black anodized)
- All mechanical hardware

**Timeline:** 1–2 weeks lead time

---

### Week 15–16: First Assembly & Integration Testing

**Tasks:**
- [ ] Assemble first prototype (left half)
  1. Install brass inserts into case
  2. Mount PCB + battery
  3. Install switches & keycaps
  4. Connect via USB-C
- [ ] Flash firmware, test basic functions
  - Matrix scanning (verify all 58 keys)
  - RGB testing (all LEDs light)
  - Battery monitoring
- [ ] Identify issues & iterate

**Deliverables:**
- Working left-half prototype
- Test results / bug log
- Photos of assembly

---

## Phase 3: Firmware Development (Weeks 17–30)

### Week 17–20: Core System

**Tasks:**
- [ ] Implement state machine (USB_MASTER, BLE, ESB, STANDALONE)
- [ ] Integrate nRF5 SDK (BLE + ESB drivers)
- [ ] Implement matrix scanning with debouncing
- [ ] USB HID driver (PC detection, report sending)
- [ ] Basic RGB control (turn on/off, set colors)

**Tests:**
- [ ] USB connection: Keyboard recognized by OS
- [ ] Matrix: All 58 keys generate HID reports
- [ ] RGB: All LEDs light white then turn off

**Owner:** Ethan (you)

---

### Week 21–24: Wireless Sync

**Tasks:**
- [ ] Implement ESB protocol (master ↔ slave handshake)
- [ ] Right half as ESB_SLAVE: Listen for left-half broadcasts
- [ ] Consolidate matrix data (left + right) into single HID report
- [ ] Test low-latency sync (<5ms)
- [ ] Implement BLE stack (pairing + bonding)

**Tests:**
- [ ] ESB: Right half syncs with left, <5ms latency
- [ ] BLE: Pair with PC, type on right half, PC sees input
- [ ] Wireless range: Test at 10m+ distance

**Owner:** Ethan (you)

---

### Week 25–27: RGB & Advanced Features

**Tasks:**
- [ ] Per-key RGB animations (rainbow, breathing, static)
- [ ] RGB brightness control (encoder or firmware defaults)
- [ ] Underglow LED control
- [ ] Battery percentage display (via OLED on tenkey)
- [ ] Layer support (2–4 layers, layer switching via keys)

**Tests:**
- [ ] RGB: Cycle through 5 animations, all smooth
- [ ] Battery: Accurate percentage display
- [ ] Layers: Switching works, LED indicates current layer

---

### Week 28–30: Power Management & Polish

**Tasks:**
- [ ] Implement power modes (ACTIVE, IDLE, SLEEP)
- [ ] Battery monitoring (voltage ADC, % calculation)
- [ ] Auto-sleep on idle (5 min inactivity → sleep mode)
- [ ] Daisy-chain support (charging pass-through)
- [ ] Hall sensor dock detection

**Tests:**
- [ ] Battery life: 8–12 hours with RGB, 20+ hours without
- [ ] Sleep mode: Current draw <10mA
- [ ] Dock detection: Right half recognizes magnet alignment

---

## Phase 4: Testing & Refinement (Weeks 31–36)

### Week 31–32: Full Integration Testing

**Tasks:**
- [ ] Assemble full system (left + right + tenkey all working together)
- [ ] Test all connectivity modes:
  - USB-C wired (all 3 modules)
  - BLE + ESB (wireless master + slaves)
  - Daisy-chain (power + data)
  - Mixed (left wired + right wireless)
- [ ] Stress test: 100+ hours continuous use
- [ ] Edge cases: Disconnection recovery, re-pairing, firmware reset

**Deliverables:**
- Integration test report
- Any bugs found (prioritize by severity)

---

### Week 33–34: Firmware Bug Fixes & Optimization

**Tasks:**
- [ ] Fix reported issues
- [ ] Performance tuning (CPU utilization, latency)
- [ ] Code cleanup & documentation
- [ ] Prepare for DFU (firmware update over BLE)

**Deliverables:**
- v0.1 stable firmware binary
- Release notes

---

### Week 35–36: Documentation & Manufacturing Prep

**Tasks:**
- [ ] Write user manual (assembly, troubleshooting)
- [ ] Create firmware flashing guide (for end users)
- [ ] Prepare design files for community (CAD, schematics, firmware open-source)
- [ ] Create GitHub repository with full project

**Deliverables:**
- GitHub project (firmware + CAD + docs)
- User manual (PDF)
- Assembly video (optional, highly recommended)

---

## Phase 5: Soft Launch (Week 37+)

### Week 37–40: Beta Release

**Tasks:**
- [ ] Release v0.1 design files publicly (GitHub)
- [ ] Create build guide for DIY community
- [ ] Collect feedback from beta testers (50–100 interested users)
- [ ] Document common issues & fixes
- [ ] Plan v0.2 improvements

**Launch Strategy:**
- Announcement: r/mechanicalkeyboards, Discord (keyboard communities)
- Showcase: Demo photos, typing test video, wireless range test
- Pricing: Open-source (free designs), community-supported

---

## Detailed Week-by-Week Schedule

| Week | Phase | Focus | Deliverable |
|------|-------|-------|-------------|
| 1–2 | Design | Arch finalization | Firmware spec ✅ |
| 3–4 | Design | Schematics | KiCad project |
| 5–6 | Design | PCB layout | Gerber files |
| 7–8 | Design | Mechanical | CAD + 3D print test |
| 9–10 | Proto | Fab orders | PCB + parts ordered |
| 11–12 | Proto | Firmware setup | Build system working |
| 13–14 | Proto | Case fab | Parts received |
| 15–16 | Proto | Assembly | Left half prototype |
| 17–20 | FW | Core system | Matrix + USB + RGB |
| 21–24 | FW | Wireless | ESB + BLE working |
| 25–27 | FW | Advanced | Animations + layers |
| 28–30 | FW | Power mgmt | Sleep modes |
| 31–32 | Test | Full integration | All modules together |
| 33–34 | Test | Bug fixes | v0.1 stable |
| 35–36 | Test | Docs | GitHub ready |
| 37–40 | Launch | Beta | Public release |

---

## Critical Path Items (Blockers)

1. **nRF5 SDK Integration** (Week 11–12)
   - Delay impact: All wireless features blocked
   - Mitigation: Start ASAP, use documentation + examples

2. **PCB Fabrication Lead Time** (Week 9–10)
   - Order immediately when layout complete
   - Parallel work: Firmware, case design

3. **ESB Protocol Validation** (Week 21–24)
   - Must achieve <5ms latency for acceptable feel
   - Risk: Protocol redesign if latency exceeds 10ms

4. **Mechanical Assembly Fit** (Week 15–16)
   - Case dimensions must match PCB exactly
   - Risk: Iterate on 3D print if tolerance issues

---

## Resource Requirements

### Hardware & Tools
- [ ] SWD debugger (J-Link, $30–100)
- [ ] Oscilloscope (optional, for RF/ESB debugging)
- [ ] 3D printer or printing service
- [ ] CNC machine or machining service
- [ ] Soldering station (for hand-assembly testing)

### Software
- [ ] KiCad (free, open-source)
- [ ] Fusion 360 (free for personal use)
- [ ] ARM GCC toolchain (free)
- [ ] nRF5 SDK (free, from Nordic)
- [ ] GitHub (free)

### Estimated Time Investment
- **Design phase:** 60–80 hours (you)
- **Prototyping:** 40–60 hours (assembly, testing)
- **Firmware development:** 200–250 hours (you)
- **Testing & refinement:** 80–100 hours (you + testers)
- **Total:** ~400–500 hours over 10 weeks (full-time)

---

## Budget Estimate

| Category | Unit Cost | Qty | Total |
|----------|-----------|-----|-------|
| **Design Tools** | — | — | $0 (all free) |
| **PCB (JLC fab)** | $5 | 1 | $5 |
| **Components (BOM)** | $35 | 1 | $35 |
| **Case 3D printing** | $18 | 1 | $18 |
| **Plate CNC** | $12 | 1 | $12 |
| **Switches** | $1 | 58 | $58 |
| **Keycaps** | $1.40 | 58 | $81 |
| **Battery** | $5 | 1 | $5 |
| **Misc hardware** | — | — | $10 |
| **Tenkey module** (add) | — | 1 | $90 |
| **Enclosure/packaging** | — | 1 | $5 |
| **SWD debugger** | $50 | 1 | $50 |
| **Oscilloscope** (optional) | $200 | 0.5 | $100 |
| **Filament/tools** | — | — | $30 |
| **Shipping/misc** | — | — | $25 |
| **Total (Full System)** | — | — | **$522–622** |

---

## Success Criteria

### v0.1 Acceptance
- [ ] All 116 keys (58L + 58R) register via USB + BLE
- [ ] Wireless latency <5ms (ESB + BLE)
- [ ] Battery life: 10+ hours (RGB on), 20+ hours (RGB off)
- [ ] RGB: All 116 LEDs light smoothly, no flickering
- [ ] Hot-swap: Switches seat firmly, no wobble
- [ ] Firmware: Compiles without warnings, boots without errors
- [ ] Documentation: Complete assembly guide + API docs

### Non-Goals (v0.2 or later)
- Wireless charging (Qi)
- Injection-molded case
- Official keycap design
- Wireless-only operation (no USB fallback)
- Daisy-chain daisy-chain (third module)

---

## Risk Assessment

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **nRF52840 shortage** | Medium | High | Order 5+ units, lock in supplier now |
| **ESB latency >5ms** | Medium | High | Prototype early, test on breadboard first |
| **3D printed case brittleness** | Low | Medium | Use nylon (vs. PLA), post-process with care |
| **Firmware complexity** | Medium | High | Modular design (state machine), unit tests |
| **RF interference** | Low | Medium | Test with WiFi 2.4GHz nearby |
| **PCB design error** | Low | Medium | Get 2–3 peer reviews before fab |

---

## Post-v0.1 Roadmap

### v0.2 (Q4 2026)
- [ ] Soft-touch case coating
- [ ] Integrated wireless charging
- [ ] Better OLED display (larger or color)
- [ ] Adjustable tent angle (kickstand)
- [ ] Encoder RGB mode selector

### v0.3 (2027)
- [ ] Desktop config tool (Electron app)
- [ ] RGB animation editor with preview
- [ ] Keymap remapper (visual UI)
- [ ] Injection-molded production case
- [ ] Premium aluminum case variant

---

## How to Track Progress

**GitHub Issues:** Create one issue per major task, assign to self, track completion

**Milestones:**
- Design Complete (Week 8)
- Prototyping Complete (Week 16)
- Firmware Alpha (Week 30)
- Beta Release (Week 40)

**Weekly Standup:** Every Friday, update progress doc (time spent, blockers, next week plan)

---

## Conclusion

This project is ambitious but achievable over 10 weeks with focused effort. The key is to parallelize work (firmware ↔ hardware), order components early, and test continuously. Start with a single left-half prototype, get it working, then scale to full system.

**First action:** Submit PCB & case designs to fabricators **this week** to minimize lead time delays.

Good luck! 🚀

