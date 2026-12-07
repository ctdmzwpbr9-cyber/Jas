// =====================================================================
//  Name keyring with an offset border  -  customisable
//
//  Put RetroScript.ttf (your font file) in the SAME folder as this file.
//  If your file has a different name, change the "use <...>" line below.
//  Change settings in the Customizer (Window > Customizer), press F6,
//  then File > Export > STL.  Export "border", "letters", "petals" and "centre"
//  separately for separate colours, or "all" for one piece.
//
//  Retro daisy: drawn by the code, no extra files. Petals and centre can
//  be different colours.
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

/* [Daisy] */
// Add a retro daisy next to the name
add_daisy = true;
// Put the daisy before or after the name (the keyring loop goes on that end)
daisy_side = "left"; // [left, right]
// Daisy size across (mm)
daisy_size = 16; // [6:0.5:40]
// Number of petals
petals = 8; // [5:1:12]
// Petal width (bigger = chunkier, rounder petals)
petal_width = 0.5; // [0.3:0.05:0.9]
// Size of the middle
centre_size = 0.36; // [0.2:0.02:0.6]
// Gap between daisy and name (mm)
daisy_gap = 1.5; // [-5:0.25:10]
// Move the daisy up (+) or down (-) (mm)
daisy_up = 0; // [-20:0.25:20]
// Turn the daisy (degrees)
daisy_rotate = 0; // [0:5:90]

/* [Keyring hole] */
// Add a keyring loop on the left
add_hole = true;
// Hole diameter (mm)
hole_diameter = 5; // [3:0.5:10]
// Plastic around the hole (mm)
hole_wall = 2.5; // [1.5:0.25:5]

/* [Output] */
// What to show / export
part = "all"; // [all, border, letters, petals, centre]
border_colour = "#c9b6ff"; // color
letter_colour = "hotpink"; // color
petal_colour = "white"; // color
centre_colour = "gold"; // color

/* [Hidden] */
$fn = 64;

has_icon = add_daisy;
right    = has_icon && daisy_side == "right";

// OpenSCAD can't measure the name, so it is anchored at x = 0: the name
// starts at 0 (daisy/loop to the left) or ends at 0 (daisy/loop to the right).
module letters2d()
    offset(r = letter_bolden)
        text(name, size = letter_size, font = font, spacing = letter_spacing,
             halign = right ? "right" : "left", valign = "center");

// ---- retro daisy: round-ended petals around a circle ----
icon_x = (right ? 1 : -1) * (daisy_gap + daisy_size / 2);   // daisy centre
module petals2d() {
    R  = daisy_size / 2;
    pw = R * petal_width;                   // petal width
    for (i = [0 : petals - 1])
        rotate(daisy_rotate + i * 360 / petals)
            hull() {
                translate([0, R * 0.35]) circle(d = pw * 0.8);
                translate([0, R - pw / 2]) circle(d = pw);
            }
}
module centre2d() circle(d = daisy_size * centre_size);

module icon2d()
    if (has_icon) translate([icon_x, daisy_up]) { petals2d(); centre2d(); }

module words2d() { letters2d(); icon2d(); }

hole_r  = hole_diameter / 2;
ring_r  = hole_r + hole_wall;
// the loop sits just beyond the daisy (or the name if there is no daisy)
edge    = has_icon ? daisy_gap + daisy_size : 0;
hole_x  = (right ? 1 : -1) * (edge + border + ring_r - hole_wall);

module border2d()
    difference() {
        union() {
            offset(r = -border_smoothing) offset(r = border + border_smoothing)
                words2d();
            if (add_hole) translate([hole_x, 0]) circle(r = ring_r);
        }
        if (add_hole) translate([hole_x, 0]) circle(r = hole_r);
    }

top = base_height + letter_height;
module border3d()  linear_extrude(base_height) border2d();
module letters3d() linear_extrude(top) letters2d();
module centre3d()
    if (has_icon) linear_extrude(top)
        difference() { translate([icon_x, daisy_up]) centre2d(); letters2d(); }
module petals3d()
    if (has_icon) linear_extrude(top)
        difference() { translate([icon_x, daisy_up]) petals2d();
                       translate([icon_x, daisy_up]) centre2d(); letters2d(); }

// border with the letter and daisy shapes cut out, so the colours don't overlap
module border_only3d()
    difference() { border3d(); translate([0, 0, -1]) linear_extrude(base_height + 2) words2d(); }

if (part == "all") {
    color(border_colour) border_only3d();
    color(letter_colour) letters3d();
    color(petal_colour)  petals3d();
    color(centre_colour) centre3d();
}
if (part == "border")  border_only3d();
if (part == "letters") letters3d();
if (part == "petals")  petals3d();
if (part == "centre")  centre3d();
