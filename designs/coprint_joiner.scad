// coprint_joiner.scad
// CoPrint KCM8 joiner: a thick (12 mm) OUTER plate bolting the 2 CENTER carriage
// holes AND the 2 INNER arm pads (through-holes + recesses hold the C arms too).
//
// Carriage (4x-cx1holder.stl) mounting face, 3 columns/block, 2 rows:
//   block-local X=[66.427, 132.827, 199.227], Z=[5,25].
//   - 4 NON-center columns -> the 4 C-support pads (block1 X=66.4/199.2,
//     block2 X=335.0/467.9 global).
//   - 2 CENTER columns     -> this joiner (global X=132.827 and 401.481).
// The joiner spans only the center columns (X 127.8..406.5), so the 2 outer
// arms (X=66.4 and 467.9) stay exposed; its 2 through-slots let the 2 inner
// pads (X=199.2 and 335.1) pass through to bolt the carriage.
//
// Single piece (278.7 mm) — fits the 300x300 mm Ender 3 V3 Plus bed.
// Print flat (XZ face on bed), no supports.
// Render:
//   openscad -o stl/coprint_joiner.stl designs/coprint_joiner.scad
//
// Hardware: M3x12-16 through joiner into block center flange (1 per block, 2 rows).
$fn = 80;

// =====================================================
// CONFIGURATION
// =====================================================

// joiner plate (thick, the outer structural piece)
joiner_t = 12;       // mm, plate thickness (Y) — thicker to carry the 8-extruder load
joiner_h = 44;       // mm, plate height (Z) covers hole Z 5..25 plus margin
joiner_z0 = 0;       // mm, plate bottom aligned with block bottom

// CENTER mounting holes (global X), Z from block bottom
hole_xs = [132.827, 401.481];
hole_zs = [5.0, 25.0];
hole_d = 3.4;        // mm, M3 clearance

// INNER arm pads (global X) that sit in recesses on the joiner's inner face
slot_xs = [199.227, 335.081];
slot_w = 44;         // mm, recess X width (arm pad 42 mm + 2 mm clearance)
slot_h = 44;         // mm, recess Z height (full joiner height)
pad_t = 6;           // mm, arm pad thickness (matches coprint_bar_arm.scad pad_t)

// plate span (global X) = center columns + margin each side
edge_margin = 5.0;
joiner_x0 = 132.827 - edge_margin;
joiner_x1 = 401.481 + edge_margin;

// optional nut/head pocket on the outer face (y=0)
nut_pocket = true;
nut_d = 7.0;
nut_depth = 2.8;

// =====================================================
// MODEL
// =====================================================

module m3_hole_y(x, z) {
    translate([x, -0.5, joiner_z0 + z])
        rotate([-90, 0, 0])
            cylinder(h = joiner_t + 1, d = hole_d, $fn = 48);
}

module nut_pocket_y(x, z) {
    if (nut_pocket) {
        translate([x, -0.1, joiner_z0 + z])
            rotate([-90, 0, 0])
                cylinder(h = nut_depth + 0.1, d = nut_d, $fn = 6);
    }
}

module pad_pocket(x) {
    // 6mm-deep recess on the inner face (block side, y=joiner_t-pad_t..joiner_t)
    // so the arm pad sits flush; the outer 6 mm stays solid, keeping the joiner
    // one piece. The pad's M3 bolts thread into the carriage from inside the pocket.
    translate([x - slot_w/2, joiner_t - pad_t, joiner_z0])
        cube([slot_w, pad_t + 0.5, slot_h]);
}

difference() {
    // plate
    translate([joiner_x0, 0, joiner_z0])
        cube([joiner_x1 - joiner_x0, joiner_t, joiner_h]);

    // center mounting holes + nut pockets
    for (x = hole_xs)
        for (z = hole_zs) {
            m3_hole_y(x, z);
            nut_pocket_y(x, z);
        }

    // recesses for the 2 inner arm pads
    for (x = slot_xs)
        pad_pocket(x);

    // through-holes so the joiner also bolts the 2 inner C arms (through the
    // outer face + the pad into the carriage)
    for (x = slot_xs)
        for (z = hole_zs)
            m3_hole_y(x, z);
}

echo("joiner span X=[", joiner_x0, ",", joiner_x1, "] len=", joiner_x1 - joiner_x0);
