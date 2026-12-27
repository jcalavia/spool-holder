# CoPrint KCM 8-color mount — assembly

The mount carries two CoPrint 4-extruder holder blocks (8-color KCM) on a 19.2 mm bar.

## Parts (3 printed)

| Part | Qty | File |
|------|-----|------|
| C support | 4 | `designs/coprint_bar_arm.scad` |
| Joiner | 1 | `designs/coprint_joiner.scad` |

## Assembly order (back → front)

1. **19.2 mm bar** (silver) — top, back, aligned with the carriage top.
2. **C support** (blue) — clamps the bar, drops on a 30° sloped down-leg, wraps under the carriage, rises at the front.
3. **Carriage** (orange, `4x-cx1holder.stl`) — clear/assembly face toward the bar.
4. **Joiner** (green, 12 mm thick) — bolts the 2 center mounting holes and the 2 inner arm pads (recesses + through-holes).
5. **C support pads** (4) — bolt the carriage's non-center mounting columns.

## Hole assignment (front view)

The carriage has 6 M3 holes per block (3 columns × 2 rows). The **4 C-support pads** bolt the 4 non-center columns; the **joiner** bolts the 2 center columns.

![Hole assignment](images/coprint_holes_front.png)

## Layering (side view)

Back → front: bar → C support → carriage → arm pad → thick joiner (outer).

![Layering](images/coprint_layering_side.png)

## Assembly views

![Front](images/coprint_assembly_front.png)

![Isometric](images/coprint_assembly_iso.png)

![Side](images/coprint_assembly_side.png)
