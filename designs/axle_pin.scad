// axle_pin.scad — Printed retaining pin ("pasador") for the 1kg light axle
// Print lying flat, no supports. Metric mm.
// If the fit is loose or tight, scale the shaft +-1% in the slicer.
$fn=160;

// --- Parameters ---
pin_off = 12;          // mm, MUST match axle pin_off
span = 2*sqrt((55.6/2)^2 - pin_off^2); // mm, chord length (~50.2)
shaft = 4.6;           // mm, pin shaft diameter (must stay < axle pin_hole 5.0)
shaft_len = span + 10; // mm, shaft length: chord span + ~5 mm protrudes per side
head_d = 10;           // mm, head diameter (stops the pin against the axle face)
head_h = 3;            // mm, head height
tip_len = 2;           // mm, tip chamfer length
tip_d = 2;             // mm, tip chamfer end diameter

union() {
  // Head (butts against the axle outer face)
  cylinder(h=head_h, d=head_d);

  // Shaft
  translate([0,0,head_h])
    cylinder(h=shaft_len-tip_len, d=shaft);

  // Tip chamfer (lead-in taper, shaft -> 2 mm over the last 2 mm)
  translate([0,0,head_h+shaft_len-tip_len])
    cylinder(h=tip_len, d1=shaft, d2=tip_d);
}
