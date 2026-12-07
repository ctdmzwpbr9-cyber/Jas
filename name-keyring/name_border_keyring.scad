// =====================================================================
//  Name keyring with an offset border  -  customisable
//
//  Put RetroScript.ttf (your font file) in the SAME folder as this file.
//  If your file has a different name, change the "use <...>" line below.
//  Change settings in the Customizer (Window > Customizer), press F6,
//  then File > Export > STL.  Export "border", "letters" and "icon"
//  separately for separate colours, or "all" for one piece.
//
//  Icon: put an SVG file (filled shape, e.g. heart.svg) in the same
//  folder and type its name in svg_file. Leave svg_file blank for none.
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

/* [Icon (SVG)] */
// SVG file, e.g. heart.svg, or y2k-icons/smiley.svg from the icons folder (blank = no icon)
svg_file = "y2k-icons/sparkle.svg";
// Put the icon before or after the name (the keyring loop goes on that end)
svg_side = "left"; // [left, right]
// Icon height (mm)
svg_size = 12; // [4:0.5:40]
// Gap between icon and name (mm)
svg_gap = 2; // [-5:0.25:10]
// Move the icon up (+) or down (-) (mm)
svg_up = 0; // [-20:0.25:20]
// Turn the icon (degrees)
svg_rotate = 0; // [-180:5:180]
// Thicken thin parts of the icon so they print (mm added around)
svg_bolden = 0.2; // [0:0.05:1]

/* [Keyring hole] */
// Add a keyring loop on the left
add_hole = true;
// Hole diameter (mm)
hole_diameter = 5; // [3:0.5:10]
// Plastic around the hole (mm)
hole_wall = 2.5; // [1.5:0.25:5]

/* [Output] */
// What to show / export
part = "all"; // [all, border, letters, icon]
border_colour = "white"; // color
letter_colour = "hotpink"; // color
icon_colour = "gold"; // color

/* [Hidden] */
$fn = 64;

has_icon = svg_file != "";
right    = has_icon && svg_side == "right";

// OpenSCAD can't measure the name, so it is anchored at x = 0: the name
// starts at 0 (icon/loop to the left) or ends at 0 (icon/loop to the right).
module letters2d()
    offset(r = letter_bolden)
        text(name, size = letter_size, font = font, spacing = letter_spacing,
             halign = right ? "right" : "left", valign = "center");

icon_x = (right ? 1 : -1) * (svg_gap + svg_size / 2);   // icon centre
module icon2d()
    if (has_icon)
        translate([icon_x, svg_up]) rotate(svg_rotate) offset(r = svg_bolden)
            resize([0, svg_size], auto = true) import(svg_file, center = true);

module words2d() { letters2d(); icon2d(); }

hole_r  = hole_diameter / 2;
ring_r  = hole_r + hole_wall;
// the loop sits just beyond the icon (or the name if there is no icon)
edge    = has_icon ? svg_gap + svg_size : 0;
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

module border3d()  linear_extrude(base_height) border2d();
module letters3d() linear_extrude(base_height + letter_height) letters2d();
module icon3d()    linear_extrude(base_height + letter_height) difference() { icon2d(); letters2d(); }

// border with the letter and icon shapes cut out, so the colours don't overlap
module border_only3d()
    difference() { border3d(); translate([0, 0, -1]) linear_extrude(base_height + 2) words2d(); }

if (part == "all") {
    color(border_colour) border_only3d();
    color(letter_colour) letters3d();
    color(icon_colour)   icon3d();
}
if (part == "border")  border_only3d();
if (part == "letters") letters3d();
if (part == "icon")    icon3d();
