// coprint_bar_arm.scad
// CoPrint KCM bar-mount arm: 19.2mm extrusion clamp + forward arm + joiner pad.
// Holds the coprint_joiner.scad back plate (which carries 2x 4-extruder holder blocks).
// Orientation: holder back flange faces the bar (+Y side of this part = toward holder);
// the holder front/assembly/bore face stays clear on the far side of the joiner.
//
// Print flat on its side (same as clamp.scad), no supports.
// Render (examples):
//   openscad -o stl/coprint_bar_arm_izquierda.stl -D 'lado_tuerca="izquierda"' designs/coprint_bar_arm.scad
//   openscad -o stl/coprint_bar_arm_derecha.stl   -D 'lado_tuerca="derecha"'   designs/coprint_bar_arm.scad
//
// Hardware: M3x20-25 clamp bolt+nut, M3x10-12 arm-to-joiner bolt+nut.
$fn = 120;

// =====================================================
// CONFIGURACIÓN
// =====================================================

// "derecha" o "izquierda" (nut-capture side, same convention as clamp.scad)
lado_tuerca = "izquierda";

// mm from bar outer/front surface to holder back-flange mounting face
offset_front = 60;

// Joiner plate thickness (mm) — arm pad matches this for a flush bolt interface
joiner_t = 6;

// =====================================================
// PARÁMETROS (clamp — same as clamp.scad)
// =====================================================

// barra
barra = 19.2;
holgura = 0.3;

// cuerpo
grosor = 8;
ancho = 24;

// placa base
placa_ancho = 42;
placa_espesor = 8;
placa_alto = 50;

// ranura
gap = 3;

// tornillería
d_m3 = 3.2;
clearance = 0.2;

// tuerca M3
tuerca_m3 = 5.3;
tuerca_h  = 2.6;
clearance_hex = 0.25;

// hexágono
hex_af = tuerca_m3 + clearance_hex;
hex_d  = 2 * hex_af / sqrt(3);

// posiciones
z_bolts = [ancho*0.33, ancho*0.66];
y_tornillo = barra/2 + grosor + 3;

// orejas
oreja_offset = 12;

// =====================================================
// ARM / PAD PARAMETERS
// =====================================================

// Arm extends in +Y from bar center reference to the joiner mounting face.
// Bar outer/front surface (away from base) is at y = barra/2 + holgura/2.
// Holder back-flange mounting face = bar_front_y + offset_front. The 6mm joiner
// sits against that face, so the arm pad ends at the joiner back face.
bar_front_y = barra/2 + holgura/2;
mount_face_y = bar_front_y + offset_front;   // holder back-flange mounting face
arm_end_y = mount_face_y - joiner_t;          // pad front face contacts joiner back face

// Pad (vertical mounting plate at arm end)
pad_t = 6;                 // mm, pad thickness (matches joiner_t)
pad_h = placa_alto;        // mm, same height as clamp base for stiffness
pad_w = placa_ancho;       // mm, same width as clamp base

// Arm beam (connects clamp body to pad)
arm_w = 20;                // mm, beam width (X)
arm_z = ancho;             // mm, beam height (Z) = clamp body height
arm_start_y = barra/2;     // starts at bar bore front edge (inside clamp body) for solid fusion
arm_len = arm_end_y - arm_start_y;

// Arm-to-joiner M3 holes (vertical spacing, matches coprint_joiner.scad arm mount holes)
arm_hole_z = [10, 38];     // mm from bottom
arm_hole_d = d_m3 + clearance; // 3.4mm M3 clearance

// Gusset
gusset_h = placa_alto - ancho; // fills above arm beam up to pad top

// =====================================================
// CONFIGURACIÓN VARIABLE IZQ / DER
// =====================================================

hex_ext_x = (lado_tuerca == "izquierda")
    ? +oreja_offset
    : -oreja_offset;

hex_int_x = (lado_tuerca == "izquierda")
    ? -oreja_offset
    : +oreja_offset;

// =====================================================
// MODULES
// =====================================================

module clamp_body() {
    // cuerpo abrazadera
    cylinder(h = ancho, d = barra + 2*grosor + holgura);

    // placa base
    translate([-placa_ancho/2, -(barra/2 + grosor + placa_espesor), 0])
        cube([placa_ancho, placa_espesor, placa_alto]);

    // oreja izquierda
    hull() {
        translate([-placa_ancho/2, -(barra/2 + grosor), 0])
            cube([4, 2, ancho]);
        translate([-6, 0, 0])
            cylinder(h=ancho, d=12);
    }

    // oreja derecha
    hull() {
        translate([placa_ancho/2-4, -(barra/2 + grosor), 0])
            cube([4, 2, ancho]);
        translate([6, 0, 0])
            cylinder(h=ancho, d=12);
    }

    // unión orejas
    for (z = z_bolts) {
        translate([-10, y_tornillo-4, z-6])
            cube([20, 8, 12]);
    }
}

module clamp_cuts() {
    // interior barra
    translate([0,0,-1])
        cylinder(h = ancho+2, d = barra + holgura);

    // ranura
    translate([-gap/2, barra/2, 0])
        cube([gap, 20, ancho]);

    // orejas + hex
    for (z = z_bolts) {
        // paso tornillo
        translate([0, y_tornillo, z])
        rotate([0,90,0])
            cylinder(h = 200, d = d_m3 + clearance, center = true);

        // hex exterior
        translate([hex_ext_x - 4, y_tornillo, z])
        rotate([0,90,0])
            cylinder(h = 8, d = hex_d, $fn = 6);

        // captura interior
        translate([hex_int_x, y_tornillo, z])
        rotate([0,90,0])
            cylinder(h = tuerca_h + 1, d = hex_d, $fn = 6);
    }

    // base hexagonal (mounting to frame/plate)
    for (z=[15,35]) {
        // hex pasante visible
        translate([0, -(barra/2 + grosor + 0.01), z])
        rotate([90,0,0])
            cylinder(h = placa_espesor + 1, d = hex_d, $fn = 6);

        // captura trasera
        translate([0, -(barra/2 + grosor + placa_espesor + 0.01), z])
        rotate([90,0,0])
            cylinder(h = tuerca_h + 0.2, d = hex_d, $fn = 6);
    }
}

module arm_solid() {
    // main forward beam (from clamp front into the pad)
    translate([-arm_w/2, arm_start_y, 0])
        cube([arm_w, arm_len, arm_z]);

    // vertical mounting pad at arm end
    translate([-pad_w/2, arm_end_y - pad_t, 0])
        cube([pad_w, pad_t, pad_h]);

    // triangular gusset above beam for stiffness (prints on side, no supports)
    hull() {
        // base of gusset on top of beam near clamp
        translate([-arm_w/2, arm_start_y + 2, arm_z])
            cube([arm_w, 10, 0.01]);
        // top of gusset at pad
        translate([-arm_w/2, arm_end_y - pad_t - 0.01, arm_z])
            cube([arm_w, pad_t + 0.01, gusset_h]);
        // tie into pad top back edge
        translate([-arm_w/2, arm_end_y - pad_t, pad_h - 0.01])
            cube([arm_w, pad_t, 0.01]);
    }
}

module arm_cuts() {
    // 2x M3 through holes in pad for bolting to joiner (along Y, through pad thickness)
    for (z = arm_hole_z) {
        translate([0, arm_end_y + 0.1, z])
        rotate([90, 0, 0])
            cylinder(h = pad_t + 0.2, d = arm_hole_d, $fn = 64);
    }
}

// =====================================================
// MODEL
// =====================================================

difference() {
    union() {
        clamp_body();
        arm_solid();
    }
    clamp_cuts();
    arm_cuts();

    // Re-cut bar bore and slot through the full union (arm starts inside clamp body)
    translate([0,0,-1])
        cylinder(h = ancho+2, d = barra + holgura);
    translate([-gap/2, barra/2, -1])
        cube([gap, 20, ancho+2]);
}
