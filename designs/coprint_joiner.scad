// coprint_joiner.scad
// CoPrint KCM8 joiner: 2-segment plate bolting the 4 INNER carriage mounting holes
// (2 per holder block), crossing the gap between the two blocks so they move as one.
//
// Carriage (4x-cx1holder.stl) mounting face hole pattern (block-local X, Z):
//   3 columns/block X=[66.427, 132.827, 199.227], 2 rows Z=[5,25].
//   - OUTER columns (block1 X=66.427, block2 X=467.881 global) -> C support pad.
//   - INNER 4 columns -> this joiner:
//       global X = [132.827, 199.227, 335.081, 401.481]
//       (block1 inner [132.827,199.227]; block2 inner [335.081,401.481]).
//
// Two segments (~134 mm each, bed-safe) with a dovetail joint at the gap center.
//
// Print flat (XZ face on bed), no supports.
// Render:
//   openscad -o stl/coprint_joiner_left.stl  -D 'segment="left"'  designs/coprint_joiner.scad
//   openscad -o stl/coprint_joiner_right.stl -D 'segment="right"' designs/coprint_joiner.scad
//
// Hardware: M3x10-12 through joiner into block front flange (2 per block, 2 rows),
//           M3x12 for the joint bolts.
$fn = 80;

// =====================================================
// CONFIGURATION
// =====================================================

// which piece to render: "left" | "right"
segment = "left";

// joiner plate
joiner_t = 6;        // mm, plate thickness (Y)
joiner_h = 44;       // mm, plate height (Z) covers hole Z 5..25 plus margin
joiner_z0 = 0;       // mm, plate bottom aligned with block bottom

// INNER mounting holes (global X, from block1 left edge), Z from block bottom
hole_xs = [132.827, 199.227, 335.081, 401.481];
hole_zs = [5.0, 25.0];
hole_d = 3.4;        // mm, M3 clearance

// joiner span (global X) = the 4 inner columns
joiner_x0 = 132.827;
joiner_x1 = 401.481;

// split line (gap center between the two blocks)
split_x = 267.154;

// optional nut/head pocket on the outer face (opposite the block)
nut_pocket = true;
nut_d = 7.0;         // mm, M3 nut across-corners/clearance pocket (hex)
nut_depth = 2.8;     // mm, pocket depth from outer face

// interlocking joint (tongue-and-groove at the split line)
joint_tol = 0.25;    // mm, clearance for print fit (0.2-0.3)
joint_depth = 5;     // mm, tongue depth along X
joint_h = 16;        // mm, tongue height (Z) centered on joiner
joint_taper = 1.2;   // mm, dovetail taper (wider at tip than base)
joint_bolt_d = 3.4;  // mm, M3 through joint flange
joint_bolt_z = [10, 34]; // mm from block bottom, two bolts per joint
joint_flange_w = 10; // mm, flange width (X) around joint

// =====================================================
// DERIVED
// =====================================================

function seg_x0(s) = (s == "left") ? joiner_x0 : split_x;
function seg_x1(s) = (s == "left") ? split_x : joiner_x1;

seg_x = seg_x0(segment);
seg_w = seg_x1(segment) - seg_x0(segment);

// =====================================================
// HELPERS
// =====================================================

module m3_hole_y(x, z, d=hole_d, len=joiner_t + 1) {
    // through hole along Y at global (x,z) (z is block-bottom referenced)
    translate([x, -0.5, joiner_z0 + z])
        rotate([-90, 0, 0])
            cylinder(h = len, d = d, $fn = 48);
}

module nut_pocket_y(x, z) {
    // Hex pocket on the OUTER face opposite the block (y=0 face).
    if (nut_pocket) {
        translate([x, -0.1, joiner_z0 + z])
            rotate([-90, 0, 0])
                cylinder(h = nut_depth + 0.1, d = nut_d, $fn = 6);
    }
}

module block_holes() {
    for (x = hole_xs)
        for (z = hole_zs) {
            if (x >= seg_x - 1 && x <= seg_x + seg_w + 1) {
                m3_hole_y(x, z);
                nut_pocket_y(x, z);
            }
        }
}

module joint_tongue(at_x, side) {
    // Trapezoid/dovetail tongue in the XZ plane, extruded through Y.
    // side="right": tongue protrudes +X starting at at_x (base).
    zc = joiner_z0 + joiner_h/2;
    zb = zc - joint_h/2;
    zt = zc + joint_h/2;
    if (side == "right") {
        translate([0, joiner_t + 0.1, 0])
            rotate([90, 0, 0])
                linear_extrude(height = joiner_t + 0.2)
                    polygon(points=[
                        [at_x - 0.01, zb + joint_taper],
                        [at_x + joint_depth, zb],
                        [at_x + joint_depth, zt],
                        [at_x - 0.01, zt - joint_taper]
                    ]);
    } else {
        translate([0, joiner_t + 0.1, 0])
            rotate([90, 0, 0])
                linear_extrude(height = joiner_t + 0.2)
                    polygon(points=[
                        [at_x + 0.01, zb + joint_taper],
                        [at_x - joint_depth, zb],
                        [at_x - joint_depth, zt],
                        [at_x + 0.01, zt - joint_taper]
                    ]);
    }
}

module joint_tongue_cut(at_x, side) {
    // Clearance pocket for the trapezoid/dovetail tongue.
    zc = joiner_z0 + joiner_h/2;
    zb = zc - joint_h/2;
    zt = zc + joint_h/2;
    tol = joint_tol;
    if (side == "right") {
        translate([0, joiner_t + 0.1, 0])
            rotate([90, 0, 0])
                linear_extrude(height = joiner_t + 0.2)
                    polygon(points=[
                        [at_x - 0.01, zb + joint_taper - tol],
                        [at_x + joint_depth + tol, zb - tol],
                        [at_x + joint_depth + tol, zt + tol],
                        [at_x - 0.01, zt - joint_taper + tol]
                    ]);
    } else {
        translate([0, joiner_t + 0.1, 0])
            rotate([90, 0, 0])
                linear_extrude(height = joiner_t + 0.2)
                    polygon(points=[
                        [at_x + 0.01, zb + joint_taper - tol],
                        [at_x - joint_depth - tol, zb - tol],
                        [at_x - joint_depth - tol, zt + tol],
                        [at_x + 0.01, zt - joint_taper + tol]
                    ]);
    }
}

module joint_bolts(at_x) {
    // vertical bolt holes through the overlap flange area near joint boundary
    for (z = joint_bolt_z) {
        if (z + joiner_z0 >= joiner_z0 && z + joiner_z0 <= joiner_z0 + joiner_h) {
            m3_hole_y(at_x, z, joint_bolt_d);
        }
    }
}

// =====================================================
// SEGMENT SOLIDS
// =====================================================

module base_plate() {
    translate([seg_x, 0, joiner_z0])
        cube([seg_w, joiner_t, joiner_h]);
}

module joint_flange(at_x) {
    translate([at_x - joint_flange_w/2, 0, joiner_z0])
        cube([joint_flange_w, joiner_t, joiner_h]);
}

module segment_solid() {
    union() {
        base_plate();

        if (segment == "left") {
            joint_flange(split_x);
            joint_tongue(split_x + joint_flange_w/2, "right");
        }
        if (segment == "right") {
            joint_flange(split_x);
        }
    }
}

module segment_cuts() {
    block_holes();

    if (segment == "left") {
        joint_bolts(split_x);
    }
    if (segment == "right") {
        joint_tongue_cut(split_x + joint_flange_w/2, "right");
        joint_bolts(split_x);
    }
}

// =====================================================
// MODEL
// =====================================================

difference() {
    segment_solid();
    segment_cuts();
}

// =====================================================
// INFO (echo)
// =====================================================
echo("segment=", segment, "x0=", seg_x0(segment), "x1=", seg_x1(segment), "w=", seg_w);
