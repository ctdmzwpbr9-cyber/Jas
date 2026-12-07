// =====================================================================
//  Name keyring with an offset border  -  customisable
//
//  Put RetroScript.ttf (your font file) in the SAME folder as this file.
//  If your file has a different name, change the "use <...>" line below.
//  Change settings in the Customizer (Window > Customizer), press F6,
//  then File > Export > STL.  Export "border" and "letters" separately
//  for two colours, or "all" for one piece.
// =====================================================================

use <RetroScript.ttf>

/* [Name] */
// The name
name = "Mia";
// Font name exactly as in Help > Font List
font = "Retro Script";
// Letter size in mm
letter_size = 16; // [6:0.5:40]
// Space between letters (1 = normal)
letter_spacing = 1.0; // [0.8:0.01:1.5]
// Thicken thin script letters so they print (mm added around each letter)
letter_bolden = 0.3; // [0:0.05:1]

/* [Border] */
// How far the border sticks out around the letters (mm)
border = 3; // [1:0.25:8]
// Fill gaps and round off inside corners of the border (0 = off)
border_smoothing = 1.5; // [0:0.25:5]

/* [Thickness] */
// Thickness of the border base (mm)
base_height = 3; // [1:0.2:8]
// How much the letters stand up above the base (mm). 0 = flat.
letter_height = 1.2; // [0:0.2:5]

/* [Keyring hole] */
// Add a keyring loop on the left
add_hole = true;
// Hole diameter (mm)
hole_diameter = 5; // [3:0.5:10]
// Plastic around the hole (mm)
hole_wall = 2.5; // [1.5:0.25:5]

/* [Output] */
// What to show / export
part = "all"; // [all, border, letters]
border_colour = "white"; // color
letter_colour = "hotpink"; // color

/* [Hidden] */
$fn = 64;

// The text starts at x = 0, so the keyring hole can sit just left of it
// without needing to measure the name.
module letters2d()
    offset(r = letter_bolden) text(name, size = letter_size, font = font, spacing = letter_spacing,
         halign = "left", valign = "center");

hole_r  = hole_diameter / 2;
ring_r  = hole_r + hole_wall;
hole_x  = -border - ring_r + hole_wall;     // hole edge meets the border edge

module border2d()
    difference() {
        union() {
            offset(r = -border_smoothing) offset(r = border + border_smoothing)
                letters2d();
            if (add_hole) translate([hole_x, 0]) circle(r = ring_r);
        }
        if (add_hole) translate([hole_x, 0]) circle(r = hole_r);
    }

module border3d()  linear_extrude(base_height) border2d();
module letters3d() linear_extrude(base_height + letter_height) letters2d();

// border with the letter shapes cut out, so the two colours don't overlap
module border_only3d()
    difference() { border3d(); translate([0, 0, -1]) linear_extrude(base_height + 2) letters2d(); }

if (part == "all") {
    color(border_colour) border_only3d();
    color(letter_colour) letters3d();
}
if (part == "border")  border_only3d();
if (part == "letters") letters3d();
