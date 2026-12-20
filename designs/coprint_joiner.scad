// coprint_joiner.scad
// CoPrint KCM 8-color back-plate joiner: holds 2x 4-extruder holder blocks side-by-side.
// The holder BACK FLANGE faces this plate / the bar; the holder FRONT/assembly/bore face
// stays fully clear (no features project past the back-flange footprint).
//
// Source of hole pattern: measured from 4x-cx1holder.stl (CoPrint 4-extruder holder block).
// Block-local coords (origin = block left/bottom min corner, mounting math):
//   hole X from block left edge = [66.427, 132.827, 199.227] mm  (3 stations)
//   hole Z from block bottom    = [5.0, 25.0] mm                  (2 levels) => 6 holes/block
//   block width (X) = 265.654 mm, block height (Z) = 37.5 mm
//
// Layout: block1 left edge at X=0, block2 left edge at X = block_w + block_gap.
// Total span = 534.308 mm (exceeds 250mm bed) -> split into 3 interlocking segments.
//
// Print flat, largest face (XZ) on bed, no supports.
// Render:
//   for s in left middle right; do
//     openscad -o stl/coprint_joiner_$s.stl -D "segment=\"$s\"" designs/coprint_joiner.scad
//   done
//
// Hardware: M3x10-12 through joiner into block back flange (6 per block), M3x12 for joint bolts.
$fn = 80;

// =====================================================
// CONFIGURATION
// =====================================================

// which piece to render: "left", "middle", "right"
segment = "left";

// two 4-extruder blocks side-by-side
block_w = 265.654;   // mm, holder block width (X)
block_h = 37.5;      // mm, holder block height (Z)
block_gap = 3;       // mm, gap between blocks (minimum non-fused clearance)

// joiner plate
joiner_t = 6;        // mm, plate thickness (Y)
joiner_h = 44;       // mm, plate height (Z) covers hole Z 5..25 plus margin
joiner_z0 = 0;       // mm, plate bottom aligned with block bottom (holes at +5..+25, arm pad Z 0..50 matches)

// M3 mounting holes (through joiner, into block back flange)
hole_d = 3.4;        // mm, M3 clearance
hole_xs = [66.427, 132.827, 199.227]; // mm from block left edge
hole_zs = [5.0, 25.0];                 // mm from block bottom

// optional nut/head pocket on outer face of joiner (opposite block)
nut_pocket = true;
nut_d = 7.0;         // mm, M3 nut across-corners/clearance pocket (hex)
nut_depth = 2.8;     // mm, pocket depth from outer face

// arm mount holes (bolt coprint_bar_arm pad to joiner) - slotted for adjustment
arm_hole_d = 3.4;    // mm
arm_hole_xs = [130, 404]; // mm global, near 1/4 and 3/4 of total span
arm_hole_zs = [10, 38];   // mm from block bottom (matches arm pad holes)
arm_slot = 4;        // mm, slot length in X for adjustment (0 = round hole)

// segment split (total span 534.308mm, bed-safe)
// Joint is a tongue-and-groove at split lines; each side has a small bolt flange.
// Left covers block1, right covers block2, middle spans the gap (joins both blocks).
seg_left_end    = 178;   // mm, left segment nominal end (split line)
seg_mid_start   = 178;   // mm, middle segment nominal start
seg_mid_end     = 356;   // mm, middle segment nominal end (split line)
seg_right_start = 356;   // mm, right segment nominal start
total_span = block_w * 2 + block_gap; // 534.308

// interlocking joint
joint_tol = 0.25;    // mm, clearance for print fit (0.2-0.3)
joint_depth = 5;     // mm, tongue depth along X (keeps rendered segments <= 200 mm)
joint_h = 16;        // mm, tongue height (Z) centered on joiner
joint_taper = 1.2;   // mm, dovetail taper: tongue is wider at the tip than the base
joint_bolt_d = 3.4;  // mm, M3 through joint flange
joint_bolt_z = [10, 34]; // mm from block bottom, two bolts per joint
joint_flange_w = 10; // mm, flange width (X) around joint; keeps segments <= 200 mm

// bottom rib (L-channel flange) — stiffens the 6mm plate against X-bending
rib_depth = 12;      // mm, rib Y depth (extends -Y, toward the bar / away from holder)
rib_t = 6;           // mm, rib Z thickness (hangs below the plate bottom, z<0)

// =====================================================
// DERIVED
// =====================================================

block1_x = 0;
block2_x = block_w + block_gap; // 268.654

function seg_x0(s) = (s == "left") ? 0 : (s == "middle") ? seg_mid_start : seg_right_start;
function seg_x1(s) = (s == "left") ? seg_left_end : (s == "middle") ? seg_mid_end : total_span;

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

module m3_slot_y(x, z, d=arm_hole_d, slot=arm_slot) {
    // slotted hole along Y for arm adjustment
    zpos = joiner_z0 + z;
    if (slot <= 0) {
        m3_hole_y(x, z, d);
    } else {
        hull() {
            translate([x - slot/2, -0.5, zpos])
                rotate([-90, 0, 0]) cylinder(h = joiner_t + 1, d = d, $fn = 48);
            translate([x + slot/2, -0.5, zpos])
                rotate([-90, 0, 0]) cylinder(h = joiner_t + 1, d = d, $fn = 48);
        }
    }
}

module nut_pocket_y(x, z) {
    // Hex pocket on the OUTER face opposite the holder block (bar side, y=0 face).
    // The joiner's +Y face (y=joiner_t) contacts the holder back flange; the
    // screw head/nut is recessed into the bar-side face.
    if (nut_pocket) {
        translate([x, -0.1, joiner_z0 + z])
            rotate([-90, 0, 0])
                cylinder(h = nut_depth + 0.1, d = nut_d, $fn = 6);
    }
}

module block_holes(block_left_x) {
    for (x = hole_xs)
        for (z = hole_zs) {
            gx = block_left_x + x;
            // only cut if inside this segment
            if (gx >= seg_x - 1 && gx <= seg_x + seg_w + 1) {
                m3_hole_y(gx, z);
                nut_pocket_y(gx, z);
            }
        }
}

module arm_mount_holes() {
    // Arm pad bolts into the joiner from the bar side. Only cut holes that land
    // inside this segment's X range (flanges extend beyond nominal seg range).
    for (x = arm_hole_xs)
        for (z = arm_hole_zs) {
            if (x >= seg_x - 1 && x <= seg_x + seg_w + 1) {
                m3_slot_y(x, z);
            }
        }
}

module joint_tongue(at_x, side) {
    // Trapezoid/dovetail tongue in the XZ plane, extruded through Y.
    // Narrower at the base, wider at the tip: resists pull-apart without supports.
    // side="right": tongue protrudes +X starting at at_x (base).
    // side="left":  tongue protrudes -X starting at at_x (base).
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
    // side="right": pocket opens at at_x and goes +X into this segment.
    // side="left":  pocket opens at at_x and goes -X into this segment.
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
    // placed at middle of overlap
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

module bottom_rib() {
    // L-channel flange fused along the bottom edge of the plate, full segment
    // span. Extends -Y (toward the bar, away from the holder blocks at +Y) and
    // hangs below the plate bottom (z<0) so it clears the block/arm holes
    // (z>=5) and the joint tongue (z 0..6.2). Its Y (0..joiner_t) overlaps the
    // plate at z=0 so the union stays one solid.
    translate([seg_x, -rib_depth, joiner_z0 - rib_t])
        cube([seg_w, rib_depth + joiner_t, rib_t]);
}

module joint_flange(at_x) {
    // rectangular flange around joint for bolt bearing (centered on at_x)
    translate([at_x - joint_flange_w/2, 0, joiner_z0])
        cube([joint_flange_w, joiner_t, joiner_h]);
}

module segment_solid() {
    union() {
        base_plate();
        bottom_rib();

        // joint flanges / tongues
        if (segment == "left") {
            joint_flange(seg_left_end);
            joint_tongue(seg_left_end + joint_flange_w/2, "right"); // tongue protrudes past right flange face
        }
        if (segment == "middle") {
            joint_flange(seg_mid_start);
            joint_flange(seg_mid_end);
            joint_tongue(seg_mid_end + joint_flange_w/2, "right");
        }
        if (segment == "right") {
            joint_flange(seg_right_start);
        }
    }
}

module segment_cuts() {
    // block mounting holes
    block_holes(block1_x);
    block_holes(block2_x);

    // arm mount holes
    arm_mount_holes();

    // Joint pockets/bolts
    if (segment == "left") {
        // bolt holes through right-end flange
        joint_bolts(seg_left_end);
    }
    if (segment == "middle") {
        // Left end: pocket receives left segment tongue at the RIGHT face of the middle flange.
        joint_tongue_cut(seg_mid_start + joint_flange_w/2, "right");
        joint_bolts(seg_mid_start);
        // Right end: bolts for tongue that goes into right segment
        joint_bolts(seg_mid_end);
    }
    if (segment == "right") {
        // Left end: pocket receives middle segment tongue at the RIGHT face of the right flange.
        joint_tongue_cut(seg_right_start + joint_flange_w/2, "right");
        joint_bolts(seg_right_start);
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
echo("total_span=", total_span, "gap_region=", block_w, "to", block2_x);
