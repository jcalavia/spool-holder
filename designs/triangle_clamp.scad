// triangle_clamp.scad
// One-piece spool-holder support: triangular brace + two extrusion clamps, with an
// open-top U-slot for the M8 axle (gravity drop-in, no cap).
//
// Spool swap workflow:
//   1. Lift the axle and spool straight up (+Y in this CAD orientation) out of the
//      U-slots of both printed supports.
//   2. Swap the spool on the axle.
//   3. Drop the axle back down into both U-slots (seat 110 mm above tube axis
//      in the natural mounting: jaws down, long base horizontal).
//   4. Lock the rod with the angled M3 cone-point set screw on either side.
//      The screw axis aims at the rod center from ABOVE, so it presses the rod
//      DOWN into the semicircular seat instead of camming it up and out.
//
// Mounting: jaws down on the tube, long base horizontal. The lengthened
// diagonals hold the seat 110 mm vertically above the tube axis and the M3
// clamp screws face straight down.
//
// Both clamps in this one-piece part share the izquierda hardware — there is
// a single variant, printed twice. No lado / lado_tuerca overrides.
//
// Print flat, no supports. Metric mm.
//
// Render:
//   openscad -o stl/triangle_clamp.stl --export-format asciistl designs/triangle_clamp.scad

$fn = 80;  // global facets (same as triangle.scad); clamp cylinders override to 120

// =====================
// CONFIGURATION
// =====================
diam_eje = 8.2;              // mm, M8 rod seat (snug; the lock screw takes the play)
holgura_eje = 0.3;         // total clearance added to the U-slot width
slot_w = diam_eje + holgura_eje;

// =====================
// TRIANGLE PARAMETERS (unchanged from triangle.scad)
// =====================
altura_objetivo = 149;     // mm, raised so the seat lands at 110 mm vertical
offset_abrazadera = 16;    // mm
prof = 179;                // mm, distance between clamp centers
espesor = 12;              // mm, plate thickness
ancho_base = 42;           // mm
alto_base = 50;            // mm
esp_base = 8;              // mm
bloque = 28;               // mm, axle block size
radio_bloque = bloque/2;
altura = (altura_objetivo - offset_abrazadera) - 25;  // apex Y = 108 mm
diam_arista = 14;          // mm
diam_nodo = 26;            // mm

// =====================
// CLAMP PARAMETERS (unchanged from clamp.scad)
// =====================
barra = 19.2;              // mm, extrusion bar nominal size
holgura = 0.3;             // mm, bar bore clearance
grosor = 8;                // mm, clamp wall
ancho = 24;                // mm, clamp body height (Z)
placa_ancho = 42;          // mm
placa_espesor = 8;         // mm
placa_alto = 50;           // mm
gap = 3;                   // mm, clamp slit
d_m3 = 3.2;                // mm
clearance = 0.2;           // mm
tuerca_m3 = 5.3;           // mm
tuerca_h = 2.6;            // mm
clearance_hex = 0.25;      // mm
hex_af = tuerca_m3 + clearance_hex;
hex_d = 2*hex_af/sqrt(3);
z_bolts = [ancho*0.33, ancho*0.66];  // mm
y_tornillo = barra/2 + grosor + 3;   // mm
oreja_offset = 12;         // mm
hex_ext_x = +oreja_offset;   // izquierda standard, single variant
hex_int_x = -oreja_offset;

// =====================
// U-SLOT PARAMETERS
// =====================
slot_largo = 40;           // mm, straight slot length above the seat center
lead_in_depth = 6;         // mm, funnel depth at the block entry
lead_in_extra = 4;         // mm, total extra width at the funnel entry
// Physical-fit compensation: the separate clamp plate (Y -25.6..-17.6) and
// triangle base (Y -20..-12) overlap 2.4 mm in CAD but meet flush face-to-face
// once printed and bolted, so the tested build holds the rod 2.4 mm higher.
// Lifting the whole triangle by fuse_lift reproduces the tested 71.4 mm seat
// (both interface plates are since deleted; the lift stays for the height).
fuse_lift = 2.4;           // mm, +Y shift of the triangle vs the clamps
seat_y = altura + fuse_lift;                       // mm, axle seat center = 110.4
slot_entry_y = seat_y - radio_bloque + bloque;     // mm, top of the axle block = 124.4
lock_rise = 7;             // mm, entry ABOVE rod center: screw presses rod down into seat
lock_ang = atan2(lock_rise, radio_bloque);  // deg above horizontal toward the rod center
lock_len = sqrt(radio_bloque*radio_bloque + lock_rise*lock_rise);  // center-to-face along screw axis

// =====================
// TRIANGLE MODULES
// =====================
module nodo(x, y) {
    translate([x, y, 0]) cylinder(h=espesor, d=diam_nodo);
}

module arista(x1, y1, x2, y2) {
    hull() {
        translate([x1, y1, 0]) cylinder(h=espesor, d=diam_arista);
        translate([x2, y2, 0]) cylinder(h=espesor, d=diam_arista);
    }
}

module triangle_solid() {
    // reinforced vertices
    nodo(0, 0);
    nodo(prof, 0);
    nodo(prof/2, altura);

    // edges
    arista(0, 0, prof, 0);
    arista(0, 0, prof/2, altura);
    arista(prof, 0, prof/2, altura);

    // Front and rear base walls DELETED (2026-11-14): they were only the old
    // bolt interface. The nodes fuse straight into the clamp cylinders
    // (531 mm2 each) and the ear roots anchor through their hulls, so the
    // walls carried no load path. Z max at the corners is now the clamp
    // cylinder top (24 mm) instead of the 50 mm walls.

    // axle block (the U-slot is cut later)
    translate([prof/2 - radio_bloque, altura - radio_bloque, 0])
        cube([bloque, bloque, espesor]);

    // ribs
    hull() {
        translate([10, 0, espesor]) cube([6, 6, 6]);
        translate([prof/2, altura, espesor]) cube([6, 6, 6]);
    }
    hull() {
        translate([prof - 15, 0, espesor]) cube([6, 6, 6]);
        translate([prof/2, altura, espesor]) cube([6, 6, 6]);
    }
}

// =====================
// CLAMP MODULES
// =====================
module clamp_solid() {
    // body around the extrusion
    cylinder(h=ancho, d=barra + 2*grosor + holgura, $fn=120);

    // NOTE: the old clamp base plate (42x8x50) is intentionally NOT built:
    // it was only the bolt interface to the triangle base, and the clamp
    // cylinder + ear roots already fuse directly into the triangle base
    // (node disc fully inside the cylinder footprint, ears embedded).
    // Base plate dimensions kept below as legacy reference.

    // ears + bridge mirrored to -Y: the screw side faces DOWN in the natural
    // mounting (jaws down, long base horizontal).
    mirror([0, 1, 0]) {
    // ears
    hull() {
        translate([-placa_ancho/2, -(barra/2 + grosor), 0])
            cube([4, 2, ancho]);
        translate([-6, 0, 0])
            cylinder(h=ancho, d=12, $fn=120);
    }
    hull() {
        translate([placa_ancho/2 - 4, -(barra/2 + grosor), 0])
            cube([4, 2, ancho]);
        translate([6, 0, 0])
            cylinder(h=ancho, d=12, $fn=120);
    }

    // ear bridge
    for (z = z_bolts)
        translate([-10, y_tornillo - 4, z - 6])
            cube([20, 8, 12]);
    }
}

module clamp_cuts() {
    // extrusion bore: also pierces the triangle node so the bar stays clear
    translate([0, 0, -1])
        cylinder(h=ancho + 2, d=barra + holgura, $fn=120);

    // clamp slit + ear hardware mirrored to -Y with the bridge (screw side
    // down). Mirror keeps X: izquierda stays izquierda.
    mirror([0, 1, 0]) {
    // clamp slit
    translate([-gap/2, barra/2, 0])
        cube([gap, 20, ancho]);

    // ear hardware: M3 through hole + hex captures
    for (z = z_bolts) {
        translate([0, y_tornillo, z])
            rotate([0, 90, 0])
                cylinder(h=200, d=d_m3 + clearance, center=true, $fn=120);

        translate([hex_ext_x - 4, y_tornillo, z])
            rotate([0, 90, 0])
                cylinder(h=8, d=hex_d, $fn=6);

        translate([hex_int_x, y_tornillo, z])
            rotate([0, 90, 0])
                cylinder(h=tuerca_h + 1, d=hex_d, $fn=6);
    }
    }

    // The old z=15/35 base hex holes (clamp plate <-> triangle base bolts) are
    // intentionally not cut: the plate and base are fused into one solid.
}

// =====================
// U-SLOT CUTS
// =====================
module slot_cuts() {
    // straight slot, open to +Y, through the full part height
    translate([prof/2 - slot_w/2, seat_y, -1])
        cube([slot_w, slot_largo, alto_base + 2]);

    // semicircular seat bottom
    translate([prof/2, seat_y, -1])
        cylinder(h=alto_base + 2, d=slot_w, $fn=120);

    // Angled rod lock: M3 cone-point set screw + captured nut on BOTH faces.
    // Axis runs from the block face ABOVE the rod center back to the center,
    // so the tip presses the rod DOWN into the semicircular seat (the old
    // horizontal hole cammed the rod up and out). Use one side; the other is
    // a spare. Face-to-rod distance ≈11.65 mm (rod radius 4.0), so an M3x12
    // cone-point (DIN 914) with a flush nut bites ≈0.35 mm (more if recessed).
    // A center-punch dimple in the rod at each seat is optional but positive.
    module lock_side(sign) {
        ang = (sign > 0) ? lock_ang : 180 - lock_ang;
        ux = cos(ang);
        uy = sin(ang);
        // hex nut pocket at the outer end of the angled bore, open at the face
        translate([prof/2 + ux*(lock_len - tuerca_h),
                   seat_y + uy*(lock_len - tuerca_h),
                   espesor/2])
            rotate([0, 0, ang])
                rotate([0, 90, 0])
                    cylinder(h=tuerca_h + 1, d=hex_d, $fn=6);
        // M3 passage: from rod center out through the face
        translate([prof/2, seat_y, espesor/2])
            rotate([0, 0, ang])
                rotate([0, 90, 0])
                    cylinder(h=lock_len + 1, d=d_m3 + clearance, $fn=120);
    }
    lock_side(+1);
    lock_side(-1);

    // lead-in funnel: slot_w + lead_in_extra at the entry, tapering to slot_w
    translate([0, 0, -1])
        linear_extrude(height=alto_base + 2)
            polygon([
                [prof/2 - slot_w/2, slot_entry_y - lead_in_depth],
                [prof/2 + slot_w/2, slot_entry_y - lead_in_depth],
                [prof/2 + (slot_w + lead_in_extra)/2, slot_entry_y + 0.5],
                [prof/2 - (slot_w + lead_in_extra)/2, slot_entry_y + 0.5]
            ]);
}

// =====================
// FINAL PART
// =====================
difference() {
    union() {
        // Whole triangle lifted by fuse_lift so the seat reproduces the
        // tested 71.4 mm height above the tube axis. The triangle meets the
        // clamps only through the node discs (fully inside the cylinder
        // footprints) plus the ear-root hulls: one continuous solid.
        translate([0, fuse_lift, 0]) triangle_solid();

        // left clamp at X=0 and right clamp at X=prof, identical hardware
        clamp_solid();
        translate([prof, 0, 0]) clamp_solid();

        // No interface plates anywhere: clamp cylinder + ear roots fuse
        // straight into the lifted triangle (node discs + ear hulls).
    }

    slot_cuts();

    clamp_cuts();
    translate([prof, 0, 0]) clamp_cuts();
}
