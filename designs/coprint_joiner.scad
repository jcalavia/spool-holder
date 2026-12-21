// coprint_joiner.scad
// CoPrint KCM8 joiner: single plate bolting the 4 INNER carriage mounting holes
// (2 per holder block), crossing the gap between the two blocks so they move as one.
//
// Carriage (4x-cx1holder.stl) mounting face hole pattern (block-local X, Z):
//   3 columns/block X=[66.427, 132.827, 199.227], 2 rows Z=[5,25].
//   - OUTER columns (block1 X=66.427, block2 X=467.881 global) -> C support pad.
//   - INNER 4 columns -> this joiner:
//       global X = [132.827, 199.227, 335.081, 401.481]
//       (block1 inner [132.827,199.227]; block2 inner [335.081,401.481]).
//
// Single piece (278.7 mm long) — fits the 300x300 mm Ender 3 V3 Plus bed.
// Print flat (XZ face on bed), no supports.
// Render:
//   openscad -o stl/coprint_joiner.stl designs/coprint_joiner.scad
//
// Hardware: M3x10-12 through joiner into block front flange (2 per block, 2 rows).
$fn = 80;

// =====================================================
// CONFIGURATION
// =====================================================

// joiner plate
joiner_t = 6;        // mm, plate thickness (Y)
joiner_h = 44;       // mm, plate height (Z) covers hole Z 5..25 plus margin
joiner_z0 = 0;       // mm, plate bottom aligned with block bottom

// INNER mounting holes (global X, from block1 left edge), Z from block bottom
hole_xs = [132.827, 199.227, 335.081, 401.481];
hole_zs = [5.0, 25.0];
hole_d = 3.4;        // mm, M3 clearance

// plate span (global X) = inner columns + margin each side
edge_margin = 5.0;   // mm, material beyond the outermost holes
joiner_x0 = 132.827 - edge_margin;
joiner_x1 = 401.481 + edge_margin;

// optional nut/head pocket on the outer face (opposite the block)
nut_pocket = true;
nut_d = 7.0;         // mm, M3 nut across-corners/clearance pocket (hex)
nut_depth = 2.8;     // mm, pocket depth from outer face

// =====================================================
// MODEL
// =====================================================

module m3_hole_y(x, z) {
    // through hole along Y at global (x,z) (z is block-bottom referenced)
    translate([x, -0.5, joiner_z0 + z])
        rotate([-90, 0, 0])
            cylinder(h = joiner_t + 1, d = hole_d, $fn = 48);
}

module nut_pocket_y(x, z) {
    // Hex pocket on the OUTER face opposite the block (y=0 face).
    if (nut_pocket) {
        translate([x, -0.1, joiner_z0 + z])
            rotate([-90, 0, 0])
                cylinder(h = nut_depth + 0.1, d = nut_d, $fn = 6);
    }
}

difference() {
    // plate
    translate([joiner_x0, 0, joiner_z0])
        cube([joiner_x1 - joiner_x0, joiner_t, joiner_h]);

    // holes + nut pockets
    for (x = hole_xs)
        for (z = hole_zs) {
            m3_hole_y(x, z);
            nut_pocket_y(x, z);
        }
}

echo("joiner span X=[", joiner_x0, ",", joiner_x1, "] len=", joiner_x1 - joiner_x0);
