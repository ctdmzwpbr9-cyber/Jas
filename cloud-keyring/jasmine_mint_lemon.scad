// Jasmine cloud keyring - Mint Lemon duo style
// Big word: Mint Lemon Serif.  On top: Mint Lemon Signature with swashes.
//
// Put MintLemonSerif.ttf and MintLemonSignature.ttf in the SAME folder
// as this file. Press F6 to render, then File > Export > STL.
//
// It prints as 3 parts. Change "part" to export each one:
//   0 = everything laid out (to look at)
//   1 = cloud      2 = big letters      3 = script (Jasmine with swashes)
//   4 = how it looks put together

part = 0;

use <MintLemonSerif.ttf>
use <MintLemonSignature.ttf>

$fn = 48;

// ---- fixed sizes (mm) ----
big_size    = 13;      // Mint Lemon Serif "Jasmine"
script_size = 9.1;     // Mint Lemon Signature "jasmine"
script_up   = -0.5;    // script position against the big word
cloud_h     = 4;       // cloud thickness
pocket      = 1;       // pocket depth
big_h       = 2.2;     // big letters height (1.2 mm stands proud of the cloud)
script_h    = 2.2;     // script height (sits on the cloud, 1 mm above the big letters)
gap         = 0.15;    // fit gap per side
hole_d      = 5;

// "jasmine" with the swash j (tail left) and swash e (tail right)
script_text = "\uE012asmin\uE009";

module big2d()
    offset(r = 0.6)   // boldness: bigger = bolder (0.15 = normal)
        text("Jasmine", size = big_size, font = "Mint Lemon Serif", spacing = 1.06,
             halign = "center", valign = "center");

module script2d()
    translate([0, script_up]) offset(r = 0.3)
        text(script_text, size = script_size, font = "Mint Lemon Signature",
             halign = "center", valign = "center");

// ---- cloud outline (worked out for Jasmine) ----
puffs = [
    [-25.92, 6.21, 12.39],
    [-8.59, 5.58, 13.74],
    [10.07, 8.30, 14.41],
    [25.27, 5.46, 13.69],
    [-33.59, -4.67, 10.05],
    [-16.44, -5.52, 8.69],
    [0.37, -5.75, 8.32],
    [14.21, -4.50, 10.32],
    [31.21, -4.49, 10.34],
    [-30.49, -2.34, 12.07],
    [30.29, 0.03, 11.96],
    [-36.95, -1.82, 8.06]
];
hole_pos = [-33.89, -1.82];

module cloud2d()
    difference() {
        offset(r = -2) offset(r = 2) {
            polygon([[-36.95, -1.82], [-33.59, -4.67], [-16.44, -5.52], [0.37, -5.75], [31.21, -4.49], [30.29, 0.03], [25.27, 5.46], [10.07, 8.30], [-25.92, 6.21]]);
            for (c = puffs) translate([c[0], c[1]]) circle(r = c[2]);
        }
        translate(hole_pos) circle(d = hole_d);
    }

module rounded_slab(h, r = 1.2, steps = 6) {
    linear_extrude(h - r) children();
    for (i = [0 : steps - 1]) {
        a0 = 90 * i / steps;
        a1 = 90 * (i + 1) / steps;
        translate([0, 0, h - r + r * sin(a0) - 0.01])
            linear_extrude(r * (sin(a1) - sin(a0)) + 0.01)
                offset(delta = -r * (1 - cos(a1))) children();
    }
}

module cloud3d()
    difference() {
        rounded_slab(cloud_h) cloud2d();
        translate([0, 0, cloud_h - pocket])
            linear_extrude(pocket + 1)
                offset(delta = gap) big2d();
    }

// big letters, each one whole, with a script-shaped groove in the top.
// The groove floor is level with the cloud's top, so the script lies flat
// on the cloud between the letters and drops into the grooves over them.
module big3d()
    difference() {
        linear_extrude(big_h) big2d();
        translate([0, 0, pocket])
            linear_extrude(big_h) offset(delta = gap) script2d();
    }

module script3d() linear_extrude(script_h) script2d();

// ---- output ----
low = -14.83;
if (part == 0) {
    color("skyblue") cloud3d();
    color("white")  translate([0, low - 14, 0]) big3d();
    color("hotpink") translate([0, low - 34, 0]) script3d();
}
if (part == 1) cloud3d();
if (part == 2) big3d();
if (part == 3) script3d();
if (part == 4) {
    color("skyblue") cloud3d();
    color("white") translate([0, 0, cloud_h - pocket]) big3d();
    color("hotpink") translate([0, 0, cloud_h]) script3d();
}
