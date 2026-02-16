# Design Intent & Philosophy — ModularSplitKeyboard v0.1

## Core Design Philosophy

> **Build a keyboard that works anywhere, in any mode, with any setup — and make it beautiful enough to be proud of.**

This isn't a toy keyboard. It's a professional tool designed for serious users: developers, writers, remote workers, and keyboard enthusiasts who demand quality, flexibility, and innovation.

---

## Design Tenets

### 1. **Modularity Over Everything**
- Left, right, and tenkey are independent, fully functional modules
- Each can work standalone (no master required)
- Scales from 1 module (left half alone) to 5+ (future expansion)
- Same firmware code across all modules (compile-time role selection)
- **Outcome:** Flexibility. Start with left half, add right/tenkey later.

### 2. **Wireless-First, Wired-Ready**
- Default: Wireless (BLE to PC, ESB between modules)
- Fallback: Fully wired (USB-C daisy-chain)
- No compromise: <5ms latency wireless, instant USB
- Battery-aware: Auto-detect power source, prioritize USB charging
- **Outcome:** True freedom. Work wireless when you want, wired when you need to charge.

### 3. **Intelligent Power Distribution**
- Left half charges right half (daisy-chain power pass-through)
- Automatic USB/battery switching (no manual toggles)
- Each module can charge independently or in series
- Smart low-power modes (5-minute auto-sleep)
- **Outcome:** Minimal cable clutter. One power source, three modules.

### 4. **Premium Materials, Accessible Price**
- Carbon-fiber nylon case (3D printable, looks like $200 keyboard)
- Aluminum plate (CNC'd, black anodize)
- Neodymium magnets (professional dock alignment)
- Kailh hotswap sockets (industry standard)
- DIY cost ~$325, production cost ~$150–200
- **Outcome:** Luxury feel at enthusiast pricing.

### 5. **Unified Firmware Architecture**
- Single codebase: No firmware fragmentation
- Automatic role detection (no user config)
- Per-module compilation (reduce binary size)
- Modular HAL (easy to swap implementations)
- **Outcome:** Maintainable, scalable, community-friendly.

### 6. **RGB as Feature, Not Gimmick**
- Per-key RGB (116 LEDs individually programmable)
- Professional animations (not just "rainbow vomit")
- Brightness control (for office vs. gaming)
- Layer indicator (visual feedback)
- Battery indicator (OLED on tenkey)
- **Outcome:** Beautiful AND functional. RGB that works, not just looks.

### 7. **Completely Serviceable**
- Battery: Replaceable, removable side panel
- Switches: Hot-swap, any 5-pin mechanical switch
- Keycaps: Standard stem, mix-and-match
- PCB: 4 screws, unplug battery, done
- Firmware: OTA updates via DFU
- **Outcome:** Keyboard that lasts 5+ years, not 1.

### 8. **Open-Source by Default**
- Firmware: GPL v3 (free to use, modify, redistribute)
- Hardware: Schematics + CAD files public (commercial use OK)
- Community-driven: GitHub issues, pull requests, contributions welcome
- No closed ecosystem: Works with any PC, any OS
- **Outcome:** Future-proof. Keyboard survives software updates, obsolescence, brand death.

---

## Design Trade-Offs

### What We Chose
- **Unified firmware** over "best-in-class per module"
  → Easier maintenance, but slightly larger binaries
  
- **ESB for sync** over I2C/SPI
  → Lower latency, but proprietary 2.4GHz (more complexity)
  
- **4-layer PCB** over 2-layer
  → Better RF, power distribution, but higher fab cost ($5 vs $2)
  
- **Hotswap sockets** over soldered switches
  → Customizability, but smaller mechanical range (9mm)
  
- **3D-printed case** over injection-molded
  → Quick iteration, no tooling, but longer assembly time
  
- **Per-key RGB** over underglow only
  → More LEDs (higher power), but looks amazing

### What We Didn't Do (v0.1)
- **Wireless charging** (v0.2) — Adds cost, complexity; USB is fine
- **Tenting/adjustable angle** — Fixed 15° tent; adjustable is complex
- **Multiple layout options** — Fixed Dactyl; community can remix CAD
- **QMK/ZMK compatibility layer** — Starting fresh with nRF52840 native
- **Embedded display on halves** — Tenkey has OLED; halves don't need it
- **Custom keycap design** — Use existing sculpted sets; community can design
- **Wireless without USB fallback** — USB required for charging, data backup

---

## User Personas

### Primary: The Remote Developer
- Works from home + coffee shops + co-working spaces
- Needs reliable wireless (BLE to laptop, ESB between halves)
- Values portability (compact when split)
- Uses hotswap for productivity (different switches for different moods)
- Appreciates RGB (underrated mood lighting)
- **Priority:** Latency < USB, battery life 8+ hours, no fiddling

### Secondary: The Mechanical Keyboard Enthusiast
- Owns 5+ keyboards
- Switches every week based on vibe
- Builds custom keycap sets
- Follows r/MechanicalKeyboards religiously
- Wants modular, hackable, open-source
- **Priority:** Aesthetics, customization, community, RGB effects

### Tertiary: The Gamer
- FPS + strategy games (latency-critical)
- Streams (cool keyboard on camera matters)
- RGB-forward (matches setup)
- Wants "that one mechanical switch" feeling
- Daisy-chain doesn't matter (cable is fine)
- **Priority:** <5ms latency, RGB, durability, cool factor

### Edge Case: The Minimalist
- Wants wireless only (no USB)
- Long battery life (20+ hours)
- Single color RGB (or off)
- Clean aesthetic (no underglow)
- Works but doesn't care about specs
- **Priority:** Just works, looks good, lasts long

---

## Design Success Metrics

### Functional
- [ ] All 116 keys register via USB + wireless
- [ ] Wireless latency < 5ms (ESB)
- [ ] Battery life > 8 hours (RGB on), > 20 hours (RGB off)
- [ ] Hotswap works (100+ insertions/removals)
- [ ] RGB all 116 LEDs, smooth animations
- [ ] Firmware boots, no crashes after 100 hours

### User Experience
- [ ] "It just works" (auto-detect, no configuration)
- [ ] Feels premium (case finish, materials, weight)
- [ ] Sounds nice (switch + case + plate resonance)
- [ ] Looks beautiful (RGB, alignment, cable management)
- [ ] Lasts (replaceable battery, switches, serviceable PCB)

### Community
- [ ] 50+ DIY builders attempt it
- [ ] 10+ forks/remixes on GitHub
- [ ] 100+ keyboard enthusiasts interested
- [ ] Positive feedback on r/MechanicalKeyboards

### Open-Source
- [ ] Fully documented (README, schematics, CAD, assembly guide)
- [ ] Buildable by non-engineers (clear instructions)
- [ ] Fixable by community (no black boxes)
- [ ] Licensable (GPL v3, no proprietary lock-in)

---

## Feature Roadmap

### v0.1 (Q2 2026) — CURRENT
✅ USB + BLE + ESB connectivity  
✅ 116 keys, per-key RGB  
✅ 2×2000mAh batteries  
✅ Hotswap switches  
✅ Dactyl-style case  
✅ Tenkey module (optional)  
✅ Open-source firmware + hardware  

### v0.2 (Q4 2026) — POLISH
🔧 Soft-touch case coating  
🔧 Wireless charging (Qi coil)  
🔧 Adjustable tent angle (magnetic kickstand)  
🔧 Better OLED display (larger or color)  
🔧 Encoder RGB mode selector  
🔧 Desktop config tool (electron app)  

### v0.3 (2027) — CONFIG APP
⚙️ RGB animation editor (visual preview)  
⚙️ Keymap remapper (visual UI)  
⚙️ Firmware upload via GUI (no SWD needed)  
⚙️ Layer mixer (create custom layers)  
⚙️ Macro recorder  

### v1.0 (2027) — PRODUCTION
🎯 Injection-molded case (white, black, colors)  
🎯 Wireless charging standard  
🎯 Premium aluminum case variant  
🎯 Custom keycap sculpting  
🎯 Official vendor support (case, switches, keycaps)  
🎯 Production ready (100+ units/month)  

---

## Inspiration & References

### Keyboards That Inspired This Design
- **ZMK firmware** — How to structure keyboard firmware
- **Ergodox** — Split keyboard pioneer
- **Dactyl** — Sculpted, ergonomic case design
- **Corne** — Compact split with clean design
- **Let's Split** — Firmware modularity lessons
- **Redox** — Professional split design
- **Kinesis Advantage** — Ergonomic philosophy

### Technical Inspiration
- **nRF52840** — Nordic's excellent BLE + ESB support
- **SK6812** — Reliable RGB LEDs, WS2812B compatible
- **KiCad** — Open-source PCB tool that inspired design-in-public philosophy
- **Fusion 360** — CAD accessibility (free for makers)

### Design Philosophy Inspiration
- **Fairphone** — Repairable by design, open supply chain
- **Framework** — Modular laptop, right to repair
- **Apple Magic Keyboard** — Attention to detail, industrial design
- **Das Keyboard** — Professional mechanical keyboard aesthetic
- **Space Cadet Keyboard** — Customizable, programmable keys

---

## If This Project Were a Book

**Title:** "The Modular Keyboard: Building the Future of Input Devices"

**Chapters:**
1. Why Split Keyboards Matter
2. Wireless Isn't a Luxury Anymore
3. Open-Source Hardware: Philosophy & Practice
4. The State Machine: Firmware Architecture for Modularity
5. RF Design on a Budget (nRF52840 + ESB)
6. 3D Printing Meets CNC: Manufacturing Trade-Offs
7. Hot-Swap, Not Hot-Mess: Mechanical Engineering
8. RGB as Language: Color, Animation, Meaning
9. Community-Driven Development: GitHub, Feedback, Iteration
10. Appendix: Full BOM, Schematics, CAD Files

---

## One Sentence

**ModularSplitKeyboard is the first truly modular, open-source, wireless-first split mechanical keyboard — built for professionals, customizable by enthusiasts, and designed to outlast trends.**

---

## Vision Statement

We believe keyboards should:
- Work seamlessly (any connectivity, any device)
- Look beautiful (premium materials, intentional design)
- Last forever (replaceable parts, serviceable)
- Belong to you (open-source, no lock-in)
- Evolve with you (firmware updates, community mods)

This keyboard embodies that vision.

---

## Thank You

This project exists because of:
- **Nordic Semiconductor** — Excellent nRF5 SDK
- **Open-source community** — ZMK, QMK, Corne, Dactyl, Ergodox designers
- **Maker movement** — 3D printing, CNC, accessible fabrication
- **Mechanical keyboard enthusiasts** — Passion that drives innovation
- **You** — Reading this, thinking about building it, joining the journey

---

**Let's make keyboards fun again.** 🚀⌨️

