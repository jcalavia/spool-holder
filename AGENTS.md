# spool-holder — AGENTS.md

Repo-specific rules and design decisions for the Creality Ender 3 V3 Plus spool holder.
Applies on top of the parent [`/Users/jcalavia/Development/Github/3d-design/AGENTS.md`](../AGENTS.md) conventions.

## Purpose

Functional parts (not toys): a 608ZZ-bearing axle, extrusion clamps, and a triangular brace
for a roller-style filament spool holder. Parts are printed on an Ender 3 V3 Plus
(300 × 300 mm bed; keep parts within ~250 × 250 mm usable footprint, no supports).

## Repo Layout

```
designs/                 # OpenSCAD sources (one file per model/variant)
  axle.scad              # Parametric solid axle (width via -D override)
  axle_1kg_light.scad    # Thin-tube light axle (see Design Decisions)
  axle_1kg_light_v2.scad # Previous light variant, kept for reference
  axle_test.scad         # 608ZZ press-fit test piece
  clamp.scad             # Extrusion clamp (side via -D override)
  triangle.scad          # Triangular brace (variant via -D override)
stl/                     # Generated STLs (gitignored — NEVER commit)
Makefile                 # `make all` renders every STL; `make clean` removes them
.github/workflows/render.yml  # CI renders STLs on pushes touching designs/*.scad
```

STL naming: lowercase with underscores; parametric variants append the override value
(e.g. `triangle_8.2.stl`, `axle_1kg.stl`, `clamp_izquierda.stl`).

## Design Decisions (read before changing geometry)

### Bearing system (must never regress)

- 608ZZ bearing: 22 mm OD × 7 mm width. The axle pockets use **22.5 mm diameter × 7.5 mm depth**
  (0.5 mm press-fit tolerance; 7.5 mm leaves clearance for the bearing shield).
- Pockets must be **open at both faces** — through to the outside. If a chamfer or feature
  closes the opening, the bearing cannot be pressed in. See `axle_test.scad`.
- M8 rod passes through an **8.2 mm bore** (0.2 mm clearance) along the full length.
- 2021-09 lesson: a chamfer floor previously sealed both pockets; the fix pierces the
  chamfer by extending the pocket cylinders 0.02 mm past the face (z=−0.02 / z=width+0.02).

### Rod lock in the integrated support (must not regress)

- A horizontal M3 screw at the rod centerline **cams the rod up and out** of the open-top
  U-slot; flat metal-on-metal contact also slips under spool load. The lock bore must enter
  the block face **above** the rod center (`lock_rise = 7 mm`, angle ≈26.6°) and aim at the
  rod center, so the tip presses the rod **down** into the semicircular seat.
- Hardware: **M3x12 cone-point set screw (DIN 914) + captured M3 nut** per support (use one
  face; the other is a spare). Face-to-rod distance ≈11.65 mm, so a flush nut gives ≈0.35 mm
  of bite. A center-punch dimple in the rod at each seat is optional but makes it positive.
- Both faces carry the mirrored angled pocket; the bore must open into the slot so the tip
  reaches the rod. Verify both angled passages and hex pockets in the STL, plus unchanged
  seat height (106.15 bottom / 110.4 center) and 179.000 mm bore spacing.

### Lightening philosophy (the important one)

- **Printed weight at 15–20 % infill ≈ CAD volume × 1.24 × ~0.30.** Removing *interior*
  volume only saves infill-% of that mass — cuts that stay inside the walls barely move
  the scale. Only removing **shell/wall material** shows up.
- Therefore: to make a part genuinely lighter, make the *walls* thinner or remove solid
  bands — not add internal voids. (Measured: deep interior grooves + hex bore only saved 3 g.)

### Axle light variants

| File | Design | CAD volume | Why it exists |
|------|--------|-----------|---------------|
| `axle_1kg_light.scad` | Thin-tube middle: 2 mm wall, 6 tangent grooves (d=8), chamfer 2.5, **no internal ring** | 50,420 mm³ (~35 g printed) | Prints as walls → real saving at any infill. **Print standing on end (bearing face down)** — flat would need unbridgeable 50 mm bridging |
| `axle_1kg_light_v2.scad` | Deep grooves (d=10) + hexagonal bore (16.4 mm diagonal) + chamfer 2.5 | 143,214 mm³ (~54 g printed) | Previous variant; user printed and tested it — kept for reference |

- The thin-tube middle length = `width − 2×bearing_depth − 3` (1.5 mm margin on each side):
  grooves must never intersect the bearing pockets.
- The old internal `refuerzo` ring was removed from the light axle: it floated inside the
  tube void and contributed nothing structural.

### Axle retaining pins (pasadores — must not regress)

- The 1 kg light axle is 92 mm total for pins fully outboard of a 65 mm spool
  (spool edge at 13.5 from each face). Each side carries a transverse 3.2 mm hole
  (`pin_z = 10.1` from the face) for the printed pin (`axle_pin.scad`: 2.8 mm shaft
  + 6 mm head, 0.4 clearance). Printed pins are fragile — spares expected.
- The tube void (`mid_len = width − 2×void_margin`, stays 52, spans z=20..72) must
  NEVER extend toward the pin holes. Keep 1.0 mm wall between each hole and its
  bearing pocket; keep the head (spans z=7.1..13.1) clear of the spool edge.
- Holes are offset `pin_off = 12` in Y (chord, NOT centered): a centered hole
  crosses the 8.2 bore where the steel M8 rod sits. Hole edge nearest the axis is
  10.4 mm > bore 4.1 mm. `axle_pin.scad` derives its shaft from the same offset
  (`span = 2×sqrt(27.8² − 12²)`); keep both `pin_off` values in sync.
- Verification additions: hole-presence scan (hole-wall vertices near both pin
  planes, well above zero; none near the bore) plus the unchanged pocket-ring
  check (≈ 11.25, never 0).

### Verification before committing geometry changes

1. Render the STL: `make stl/<target>.stl`.
2. Compute the CAD volume from STL facets (signed tetrahedron sum) and check it against
   the expected value above.
3. Verify pocket openings: scan facet vertices at face planes (z=0.01 / z=width−0.01);
   the opening ring's min radius must be ≈ 11.25 (bearing 22.5/2), not 0 (sealed).
4. Flat-facet cylinder meshes have NO mid-span vertices on longitudinal surfaces:
   check volume + face bands, never z-band minimums, when verifying tube/groove features.

### CoPrint KCM 8-color bar mount (author invariants)

- Two holder blocks are side-by-side along global X with `block_gap = 3` mm; total span 534.308 mm.
- Carriage (holder block) size from `4x-cx1holder.stl`: depth (Y) 50.3 mm, height (Z) 37.5 mm. The C support wraps the carriage on the OUTSIDE; the 19.2 mm bar is aligned with the carriage TOP (bar center = carriage top).
- Each C support = bar clamp + 30° sloped down-leg (parameter `slope_deg`, >= 30) + bottom wall + front leg + a vertical back-leg / diagonal brace triangulating the back corner. The brace lands BEHIND the carriage (never crossing it); the bar-facing carriage side stays open for cables.
- Mount pattern source: measured from `4x-cx1holder.stl`; per block X=[66.427,132.827,199.227] mm from block left edge, Z=[5,25] mm from block bottom (6 M3 holes/block).
- `offset_front` (bar front surface -> holder back-flange mounting face) is DERIVED from `slope_deg` + `carriage_depth` (~88 mm at defaults); it is no longer a fixed 60 mm datum.
- The joiner is split into `left|middle|right` because the full span exceeds the usable bed; `middle` must bridge the 3 mm gap between blocks. Keep joints printable (`joint_tol` 0.2–0.3 mm, trapezoid/dovetail tongue, no supports). A bottom rib (L-channel) stiffens the plate against X-bending.
- Maker-facing parts/assembly/hardware notes live in README.md (see its Print Settings); do not duplicate them here.

## Working Rules for Agents

- All changes go through the Makefile workflow; never hand-craft STL paths.
- Declare tunable parameters at the top of each `.scad` with `//` comments; metric mm only.
- `$fn` ≥ 64 for renders; 160 for round parts in final designs (keep as-is on light axles).
- Comments: Spanish or English both fine in `.scad`; docs and commits in English.
- After ANY geometry edit: re-render, re-volume, re-check pockets (see above) — then report numbers to the user.
- Docs split: **README.md** holds maker-facing facts (parts table notes, expected printed
  weights, orientation, slicer settings); **AGENTS.md** holds author-facing knowledge
  (design decisions, invariants, verification). Do not state the same fact in both —
  cross-reference instead (README points to AGENTS; AGENTS points at README's Print Settings).
- `.scad` sources live in `designs/`; render outputs land in `stl/` (gitignored).
- CI trigger pattern is `designs/*.scad` — keep it in sync if paths change.
- Commits: semantic English messages (`feat:`/`fix:`/`chore:`/`test:`), one concern per commit;
  use the git-master skill workflow for anything beyond a plain commit+push.
- The bearer of truth for printed-weight expectations is the **scale**, not the slicer:
  when a claimed improvement is based on CAD volume alone, say so and flag the ~0.30 factor.

## Print Settings Live in README.md

Slicer settings (infill, perimeters, orientation) are canonical in **README.md → Print
Settings** — do not duplicate them here. Keep that table in sync whenever a geometry
change affects how a part prints (notably: thin-tube parts must stand on end —
the light axle orientations are per-variant and documented there).
