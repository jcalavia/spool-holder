// coprint_bar_arm.scad
// CoPrint KCM bar-mount C-support: 19.2mm extrusion clamp + C-shaped support
// that wraps the extruder carriage + joiner pad.
//
// The C profile lives in the Y-Z (side) plane. The bar runs along X (so two
// C-supports at X ~130 / ~404 clamp the same bar and bolt to the joiner).
//   Y = forward (toward the holder / joiner), Z = up.
//
// Side view (back = -Y, front = +Y):
//   bar (top-back)  -> clamp
//      \                down-leg (sloped >= slope_deg from horizontal)
//       \_______ bottom wall (under the carriage) ______
//                |                                  |
//      diagonal  |  (carriage hosted inside the C)   |  front leg (up)
//      brace     |                                  |
//                |___________________ joiner pad (top-front)
//
// The carriage box (carriage_depth x carriage_height) sits inside the C cavity;
// its top stays open (bar-facing side) for cables, and the diagonal brace lands
// BEHIND it so the carriage is never crossed.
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

// Single variant (izquierda hardware), printed twice — like triangle_clamp.scad.
// No left/right: the two C supports are identical, placed at the two outer columns.
lado_tuerca = "izquierda";

// offset_front (bar front surface -> holder back-flange mounting face) is
// DERIVED below from slope_deg + carriage depth, so the down-leg actually fits.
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

// placa base (legacy width, still sizes the oreja span)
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
// ARM / PAD PARAMETERS (interface — UNCHANGED datums)
// =====================================================

// Bar outer/front surface (away from base) at y = barra/2 + holgura/2.
// (arm_end_y and offset_front are DERIVED below from slope + carriage size.)
bar_front_y = barra/2 + holgura/2;

// Pad (vertical mounting plate at arm end)
pad_t = 6;                 // mm, pad thickness (matches joiner_t)
pad_h = placa_alto;        // mm, same height as clamp base for stiffness
pad_w = placa_ancho;       // mm, same width as clamp base

// Arm-to-joiner M3 holes (vertical spacing, matches coprint_joiner.scad arm mount holes)
arm_hole_z = [5, 25];      // mm from bottom (carriage mounting holes Z=5,25)
arm_hole_d = d_m3 + clearance; // 3.4mm M3 clearance

// =====================================================
// C-SHAPE / CARRIAGE PARAMETERS (new)
// =====================================================

// Down-leg slope measured from horizontal (deg), >= 30. The leg's forward run
// is DERIVED from this so the parameter is honored exactly.
slope_deg = 30;            // deg, >= 30

carriage_depth = 50.3;     // mm, carriage Y extent (4x-cx1holder.stl Y=50.3)
carriage_height = 37.5;    // mm, carriage Z extent (4x-cx1holder.stl Z=37.5)

// Forward reach from the bar front surface to the pad end (mm). User range
// 85..110: extend to clear the extruder parts and stiffen the arm. Minimum
// ~86 mm so the carriage clears the 30-deg down-leg.
offset_front = 110;

wall_t = 8;                // mm, bottom-wall thickness (Z) and down-leg depth (Y)
arm_w = 20;                // mm, X width of the C legs/wall/brace (was 20 in old arm)
carriage_clear = 2;        // mm, clearance between carriage box and C inner faces

// Horizontal (X-Y) triangular gussets flaring the bottom wall from arm_w to
// pad_w at the pad junction. Stays within the bottom wall's Z height — no
// added vertical height, carriage cavity untouched.
pad_gusset_len = 30;       // mm, Y length of the horizontal pad gussets

// down-leg / back wall cross-section thicknesses (Y)
leg_t = 6;                 // mm, down-leg Y thickness (main back member)
brace_t = 6;               // mm, vertical back-wall Y thickness (matches leg_t)

// =====================================================
// DERIVED C GEOMETRY
// =====================================================

// Clamp outer radius around the bar (bar + 2*grosor + holgura over 2)
clamp_r = (barra + 2*grosor + holgura)/2;      // 17.75

// Bar CENTER aligned with the TOP of the carriage (user requirement).
// The clamp hangs down beside/behind the carriage's upper back.
bar_z = carriage_height;                        // 37.5 (bar center = carriage top)
clamp_bottom_z = bar_z - clamp_r;               // 19.75

// Down-leg drops from the clamp bottom to the bottom wall (z=0), sloping
// down-forward at slope_deg (>= 30 deg from horizontal). Forward run is DERIVED
// from the slope so the parameter is actually honored.
leg_drop = clamp_bottom_z;                      // 19.75
leg_land_y = leg_drop / tan(slope_deg);         // 34.2 at 30 deg

// Vertical back wall center Y so its back face is flush with bottom_back_y (=0).
brace_land_y = brace_t/2;

// Carriage box hosted INSIDE the C, in FRONT of the down-leg. Its position is
// DERIVED from offset_front: the pad end is at bar_front_y + offset_front, and
// the pad bolts the carriage front (mounting face).
arm_end_y  = bar_front_y + offset_front;               // 119.75
pad_back_y = arm_end_y - pad_t;                        // 113.75
carriage_front_y = pad_back_y;                         // 113.75 (mounting face)
carriage_back_y  = carriage_front_y - carriage_depth;  // 63.45
carriage_bottom_z = 0;                                   // sits on the bottom wall
carriage_top_z    = carriage_bottom_z + carriage_height; // 37.5

// Bottom wall spans from under the clamp to the carriage front (mounting face).
bottom_back_y  = 0;
bottom_front_y = carriage_front_y;                     // 113.75

leg_angle = atan(leg_drop / leg_land_y);               // == slope_deg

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

// Clamp body in its native frame (bar along Z, same as clamp.scad, base plate
// omitted — it was the old triangle-brace interface and would sit inside the
// down-leg/brace region). Grip geometry (bore, orejas, bolt/hex) is unchanged.
module clamp_body() {
    // cuerpo abrazadera
    cylinder(h = ancho, d = barra + 2*grosor + holgura);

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
}

// Clamp placed in the part frame: rotate so the bar runs along X, centered on
// X and lifted to bar_z.
module clamp_placed() {
    translate([-ancho/2, 0, bar_z])
        rotate([0, 90, 0])
            clamp_body();
}

module clamp_placed_cuts() {
    translate([-ancho/2, 0, bar_z])
        rotate([0, 90, 0])
            clamp_cuts();
}

// Pad (vertical mounting plate) + its two M3 holes — unchanged interface.
module pad_solid() {
    translate([-pad_w/2, arm_end_y - pad_t, 0])
        cube([pad_w, pad_t, pad_h]);
}

module pad_cuts() {
    for (z = arm_hole_z) {
        translate([0, arm_end_y + 0.1, z])
        rotate([90, 0, 0])
            cylinder(h = pad_t + 0.2, d = arm_hole_d, $fn = 64);
    }
}

// Sloped rectangular beam from (y1,z1) to (y2,z2), Y-thickness t, X-width w.
module sloped_beam(y1, z1, y2, z2, t, w) {
    hull() {
        translate([0, y1, z1]) cube([w, t, t], center = true);
        translate([0, y2, z2]) cube([w, t, t], center = true);
    }
}

// C-shaped support solid: down-leg + diagonal brace + bottom wall + front leg.
// Fuses into the clamp (top) and the pad (front).
module c_solid() {
    // down-leg: clamp bottom -> bottom wall back, sloped down-forward
    sloped_beam(0, clamp_bottom_z, leg_land_y, 0, leg_t, arm_w);

    // back wall / brace: flush with bottom wall back face and underside,
    // clamp bottom -> bottom wall, behind carriage
    sloped_beam(brace_land_y, clamp_bottom_z,
                brace_land_y, -wall_t + brace_t/2, brace_t, arm_w);

    // bottom wall under the carriage
    translate([-arm_w/2, bottom_back_y, -wall_t])
        cube([arm_w, bottom_front_y - bottom_back_y, wall_t]);

    // front leg: full pad-width base under the pad (fuses bottom wall and pad)
    translate([-pad_w/2, bottom_front_y, -wall_t])
        cube([pad_w, pad_t, wall_t]);

    // horizontal triangular gussets: flare bottom wall from arm_w to pad_w
    // (X-Y plane only, within the bottom wall's Z height)
    for (s = [-1, 1]) {
        translate([0, 0, -wall_t])
            linear_extrude(height = wall_t)
                polygon([
                    [s*arm_w/2, bottom_front_y - pad_gusset_len],
                    [s*arm_w/2, bottom_front_y],
                    [s*pad_w/2, bottom_front_y]
                ]);
    }
}

// =====================================================
// MODEL
// =====================================================

difference() {
    union() {
        clamp_placed();
        c_solid();
        pad_solid();
    }
    clamp_placed_cuts();
    pad_cuts();
}

// =====================================================
// INFO (echo)
// =====================================================
echo("lado_tuerca=", lado_tuerca);
echo("bar_z=", bar_z, "clamp_bottom_z=", clamp_bottom_z);
echo("carriage Y=[", carriage_back_y, ",", carriage_front_y, "] Z=[", carriage_bottom_z, ",", carriage_top_z, "]");
echo("leg_land_y=", leg_land_y, "brace_land_y=", brace_land_y,
     "leg_drop=", leg_drop, "leg_angle(deg)=", leg_angle, "slope_deg=", slope_deg);
