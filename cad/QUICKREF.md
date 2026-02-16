# OpenSCAD CAD Models - Quick Reference

**Location:** `/home/ethan/.openclaw/workspace/ModularSplitKeyboard/cad/`

## 📂 Files at a Glance

| File | What It Is | Use For |
|------|-----------|---------|
| **Parameters.scad** | Master config | Edit to customize entire design |
| **Utilities.scad** | Helper functions | Common modules (auto-included) |
| **case_left_half.scad** | Left keyboard half | 3D printing (export as STL) |
| **case_right_half.scad** | Right keyboard half | 3D printing (export as STL) |
| **case_tenkey.scad** | Tenkey/numpad | 3D printing (export as STL) |
| **plate_left.scad** | Aluminum switch plate | CNC aluminum (export as DXF/SVG) |
| **assembly_reference.scad** | Complete keyboard | Visualization only (don't print) |
| **README.md** | Full guide | Read for setup & usage |
| **COMPLETION_REPORT.md** | Technical details | Specs verification & checklists |

---

## ⚡ 60-Second Getting Started

1. **Install OpenSCAD:** https://openscad.org/ (v2021.01+)
2. **Open file:** `case_left_half.scad`
3. **Preview:** Press **F6**
4. **Export:** File → Export as STL
5. **Send to vendor:** Upload to Protolabs or Xometry

---

## 🎯 Common Tasks

### Change Case Width
```scad
# Edit Parameters.scad:
CASE_WIDTH = 100  # was 95
# Save → All models update automatically
```

### Change Tent Angle
```scad
# Edit Parameters.scad:
TENT_ANGLE = 20  # was 15 (steeper angle)
# Save → All cases reangle automatically
```

### Change Battery Size
```scad
# Edit Parameters.scad:
BATTERY_WIDTH = 80    # was 70
BATTERY_DEPTH = 50    # was 45
BATTERY_HEIGHT = 10   # was 8
# Save → Battery pocket updates automatically
```

### Export for 3D Printing
```
File → Export as STL
Save as: case_left_half.stl
(Repeat for case_right_half.scad and case_tenkey.scad)
```

### Export for CNC Aluminum Plate
```
1. Open plate_left.scad
2. View → View as 2D Projection (optional, for 2D reference)
3. File → Export as DXF (or SVG)
4. Send to CNC vendor (Xometry, OnlineMetals, local shop)
```

---

## 📐 Key Dimensions (All Editable)

| Parameter | Current Value | In Code | To Change |
|-----------|--------------|---------|-----------|
| Case width | 95mm | `CASE_WIDTH = 95` | Edit Parameters.scad |
| Case depth | 85mm | `CASE_DEPTH = 85` | Edit Parameters.scad |
| Rear height | 40mm | `CASE_HEIGHT_REAR = 40` | Edit Parameters.scad |
| Front height | 25mm | `CASE_HEIGHT_FRONT = 25` | Edit Parameters.scad |
| Tent angle | 15° | `TENT_ANGLE = 15` | Edit Parameters.scad |
| Key spacing | 19.05mm | `KEY_SPACING = 19.05` | Edit Parameters.scad |
| Battery size | 70×45×8mm | `BATTERY_POCKET = [70,45,8]` | Edit Parameters.scad |
| Wall thickness | 2mm | `CASE_WALL_THICKNESS = 2` | Edit Parameters.scad |

---

## 🔍 File Hierarchy

```
Parameters.scad (master constants)
    ↓
    ├→ Utilities.scad (common functions)
    │
    ├→ case_left_half.scad (imports both)
    ├→ case_right_half.scad (imports both)
    ├→ case_tenkey.scad (imports both)
    ├→ plate_left.scad (imports both)
    │
    └→ assembly_reference.scad (imports all case files)
```

**All files depend on Parameters.scad.** Edit it once, all designs update.

---

## ✅ Pre-Export Checklist

Before sending files to manufacturers:

- [ ] Press **F5** to fully render
- [ ] Check geometry looks correct (no weird holes/bumps)
- [ ] Verify dimensions in Parameters.scad match your spec
- [ ] Export as STL (for 3D print) or DXF (for CNC)
- [ ] Open exported file in slicer/CAM to verify
- [ ] Send to vendor with manufacturing notes

---

## 🛠️ Editing Parameters.scad

### Safe to Edit:
- ✅ Dimensions (CASE_WIDTH, CASE_HEIGHT, etc.)
- ✅ Spacings (KEY_SPACING, RIB_SPACING, etc.)
- ✅ Pocket sizes (BATTERY_POCKET, MAGNET_DIA, etc.)
- ✅ Material specs (comments for anodize, etc.)

### Don't Edit (Unless You Know What You're Doing):
- ⚠️ Function definitions (below "HELPER VARIABLES")
- ⚠️ Calculated values (like CASE_ANGLE_RAD)
- ⚠️ Rendering settings ($fn value) — only if you know the impact

---

## 💡 Tips

1. **Preview is faster:** Press F6 (preview) for quick edits, F5 (render) before export
2. **Lower $fn for speed:** In Parameters.scad, reduce `$fn = 32` to `$fn = 16` for faster previews
3. **Test dimensions first:** Print small sample of battery pocket before committing to full print
4. **Check fit:** Verify switch pocket size (4.6mm) with actual switches before full print
5. **Save backups:** Copy Parameters.scad before major changes
6. **Use 2D projection:** For CNC plate reference, use View → 2D Projection before exporting

---

## 📞 If Something Breaks

**Error: "module not found"**
- Check all `.scad` files are in same folder
- Verify file names have `.scad` extension
- Ensure OpenSCAD v2021.01+ (older versions have issues)

**Rendering is super slow:**
- Reduce `$fn` value in Parameters.scad (from 32 to 16)
- Use F6 (preview) instead of F5 (render)
- Close other applications

**Dimensions wrong:**
- Check Parameters.scad wasn't accidentally edited
- Verify you saved the file after editing
- Reload file in OpenSCAD (Ctrl+R)

**Export file huge:**
- Lower $fn before exporting
- Use STL format (smaller than STEP)
- Split models if needed (don't export assembly with all parts)

---

## 🚀 Next: Manufacturing

### For 3D Printing (Cases)
1. Export: case_left_half.stl, case_right_half.stl, case_tenkey.stl
2. Send to: Protolabs, Xometry, Shapeways, or local FDM printer
3. Material: Nylon PA11/PA12 (SLS) preferred, or CF Nylon (FDM)
4. Lead time: 1–2 weeks
5. Cost: $15–25 per half

### For CNC Aluminum (Plate)
1. Export: plate_left.dxf or plate_left.svg
2. Send to: Xometry, OnlineMetals, or local CNC shop
3. Material: Aluminum 6061-T6, 1.5mm thick
4. Finish: Black anodize
5. Lead time: 1–2 weeks
6. Cost: $12–18 per plate

### Assembly
- Follow instructions in MECHANICAL_DESIGN.md
- Brass inserts, M2 screws, hotswap sockets, battery, switches, keycaps
- Estimated assembly time: 2–3 hours per half

---

## 📖 Documentation

- **README.md** — Full usage guide (in this folder)
- **COMPLETION_REPORT.md** — Technical details & verification (in this folder)
- **MECHANICAL_DESIGN.md** — Case design specs (parent folder)
- **PCB_SPECIFICATION.md** — Electrical specs (parent folder)
- **BOM.md** — Parts list & costs (parent folder)

---

## 🎨 File Sizes & Render Times

| File | Size | Preview (F6) | Render (F5) |
|------|------|--------------|------------|
| case_left_half.scad | 14 KB | ~2 sec | ~10 sec |
| case_right_half.scad | 14 KB | ~2 sec | ~10 sec |
| case_tenkey.scad | 12 KB | ~1 sec | ~8 sec |
| plate_left.scad | 11 KB | ~1 sec | ~5 sec |
| assembly_reference.scad | 9.9 KB | ~3 sec | ~30 sec |

*(Times depend on system; increase $fn for slower rendering)*

---

## 🔗 Links

- **OpenSCAD:** https://openscad.org/
- **OpenSCAD Docs:** https://en.wikibooks.org/wiki/OpenSCAD_User_Manual
- **OpenSCAD Forum:** https://forum.openscad.org/
- **Protolabs:** https://www.protolabs.com/ (3D printing)
- **Xometry:** https://www.xometry.com/ (CNC & 3D printing)
- **OnlineMetals:** https://www.onlinemetals.com/ (Aluminum & CNC)

---

**Status:** ✅ Ready to Use | **Version:** 0.1 | **Date:** 2026-02-16
