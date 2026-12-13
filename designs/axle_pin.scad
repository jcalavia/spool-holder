// axle_pin.scad — Printed retaining pin ("pasador") for the 1kg light axle
// Tiny fragile pin: print flat, print spares. Metric mm.
// If the fit is loose or tight, scale the shaft +-1% in the slicer.
$fn=160;

// --- Parameters ---
pin_off = 12;          // mm, MUST match axle pin_off
span = 2*sqrt((55.6/2)^2 - pin_off^2); // mm, chord length (~50.15)
shaft = 2.8;           // mm, pin shaft diameter (must stay < axle pin_hole 3.2)
shaft_len = span + 10; // mm, shaft length: chord span + ~5 mm protrudes per side
head_d = 6;            // mm, head diameter (stops the pin against the axle face)
head_h = 2.5;          // mm, head height
tip_len = 1.5;         // mm, tip chamfer length
tip_d = 1.5;           // mm, tip chamfer end diameter

union() {
  // Head (butts against the axle outer face)
  cylinder(h=head_h, d=head_d);

  // Shaft
  translate([0,0,head_h])
    cylinder(h=shaft_len-tip_len, d=shaft);

  // Tip chamfer (lead-in taper, shaft -> 1.5 mm over the last 1.5 mm)
  translate([0,0,head_h+shaft_len-tip_len])
    cylinder(h=tip_len, d1=shaft, d2=tip_d);
}
