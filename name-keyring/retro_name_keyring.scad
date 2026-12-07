// =====================================================================
//  RETRO name keyring  -  customisable
//
//  70s sticker style: the name with a drop shadow, a cream inner border,
//  a coloured outer border, stepped heights, and a flower-power daisy.
//
//  Put RetroScript.ttf in the SAME folder as this file (or change the
//  "use <...>" line to your font file). Change settings in the
//  Customizer (Window > Customizer).
//
//  TO PRINT IN COLOUR: set "part" to each colour in turn, press F6 and
//  File > Export > STL. Drag ALL the STLs into Bambu Studio at once and
//  click YES (one object with multiple parts), then give each part its
//  colour. Parts you want the same colour just get the same filament.
// =====================================================================

use <RetroScript.ttf>

/* [Name] */
name = "Mia";
// Font name exactly as in Help > Font List
font = "Retro Script";
// Letter size in mm
letter_size = 16; // [6:0.5:40]
// Space between letters (1 = normal)
letter_spacing = 1.0; // [0.8:0.01:1.5]
// Thicken thin script letters so they print (mm)
letter_bolden = 0.35; // [0:0.05:1]

/* [Drop shadow] */
add_shadow = true;
// Shadow offset right (mm)
shadow_x = 1.2; // [-4:0.1:4]
// Shadow offset down (mm)
shadow_down = 1.4; // [-4:0.1:4]

/* [Borders] */
// Inner (cream) border width (mm)
inner_border = 2.2; // [0.5:0.25:6]
// Outer (coloured) border width (mm)
outer_border = 2.2; // [0:0.25:6]
// Smooth the borders between letters (0 = follow every letter)
smoothing = 2; // [0:0.25:6]

/* [Retro daisy] */
add_daisy = true;
// Before or after the name (the keyring loop goes on that end)
daisy_side = "left"; // [left, right]
// Daisy size across (mm)
daisy_size = 17; // [6:0.5:40]
// Number of petals
petals = 8; // [5:1:12]
// Petal shape: round = flower power, long = classic daisy
petal_shape = "round"; // [round, long]
// Size of the middle
centre_size = 0.45; // [0.2:0.02:0.7]
// Gap between daisy and name (mm)
daisy_gap = 1.0; // [-6:0.25:10]
// Move the daisy up (+) or down (-) (mm)
daisy_up = 0; // [-20:0.25:20]
// Turn the daisy (degrees)
daisy_rotate = 0; // [0:5:90]

/* [Heights] */
// Outer border height (mm)
outer_h = 2.4; // [1:0.2:6]
// Each layer stands this much higher than the one behind it (mm)
step = 0.6; // [0:0.2:2]

/* [Keyring hole] */
add_hole = true;
hole_diameter = 5; // [3:0.5:10]
hole_wall = 2.5; // [1.5:0.25:5]

/* [Output] */
part = "all"; // [all, outer border, inner border, shadow, letters, petals, centre]
outer_colour  = "#f28c28"; // color
inner_colour  = "#fff1d6"; // color
shadow_colour = "#c2185b"; // color
letter_colour = "#ff5fa2"; // color
petal_colour  = "#ffffff"; // color
centre_colour = "#ffc72c"; // color

/* [Hidden] */
$fn = 64;
right = add_daisy && daisy_side == "right";
sh    = add_shadow ? [shadow_x, -shadow_down] : [0, 0];

// heights: outer < inner < shadow < letters/daisy
inner_h  = outer_h + step;
shadow_h = inner_h + step;
top_h    = shadow_h + step;

// ---------------------------------------------------------------------
//  Shapes (2D)
// ---------------------------------------------------------------------
// OpenSCAD can't measure the name, so it is anchored at x = 0 and the
// daisy and keyring loop go on the side it grows away from.
module letters2d()
    offset(r = letter_bolden)
        text(name, size = letter_size, font = font, spacing = letter_spacing,
             halign = right ? "right" : "left", valign = "center");

daisy_x = (right ? 1 : -1) * (daisy_gap + daisy_size / 2);

module petals2d() {
    R = daisy_size / 2;
    if (petal_shape == "round") {
        // fat round petals that just overlap: 70s flower power
        pd = min(R, 2.3 * R * sin(180 / petals));
        for (i = [0 : petals - 1])
            rotate(daisy_rotate + i * 360 / petals)
                translate([0, R - pd / 2]) circle(d = pd);
        circle(r = R - pd / 2 + 0.5);
    } else {
        pw = R * 0.5;
        for (i = [0 : petals - 1])
            rotate(daisy_rotate + i * 360 / petals)
                hull() {
                    translate([0, R * 0.3]) circle(d = pw * 0.8);
                    translate([0, R - pw / 2]) circle(d = pw);
                }
    }
}
module centre2d() circle(d = daisy_size * centre_size);
module daisy2d() if (add_daisy) translate([daisy_x, daisy_up]) { petals2d(); centre2d(); }

module front2d() { letters2d(); daisy2d(); }               // the top layer
module shadow_full2d() if (add_shadow) translate(sh) front2d();
module shadow2d() difference() { shadow_full2d(); front2d(); }
module art2d() { front2d(); shadow_full2d(); }

module smooth_grow(d) offset(r = -smoothing) offset(r = d + smoothing) children();

module inner_full2d() smooth_grow(inner_border) art2d();

hole_r = hole_diameter / 2;
ring_r = hole_r + hole_wall;
edge   = add_daisy ? daisy_gap + daisy_size : 0;
hole_x = (right ? 1 : -1) * (edge + inner_border + outer_border + ring_r - hole_wall);

module outer_full2d()
    difference() {
        union() {
            smooth_grow(outer_border) inner_full2d();
            if (add_hole) translate([hole_x, 0]) circle(r = ring_r);
        }
        if (add_hole) translate([hole_x, 0]) circle(r = hole_r);
    }

// ---------------------------------------------------------------------
//  Parts (3D). Every part stands on the plate and none overlap, so they
//  print together as one multi-colour object.
// ---------------------------------------------------------------------
module outer3d()  linear_extrude(outer_h)  difference() { outer_full2d(); inner_full2d(); }
module inner3d()  linear_extrude(inner_h)  difference() { inner_full2d(); art2d(); }
module shadow3d() linear_extrude(shadow_h) shadow2d();
module letters3d() linear_extrude(top_h) difference() { letters2d(); daisy2d(); }
module petals3d()
    if (add_daisy) linear_extrude(top_h)
        difference() { translate([daisy_x, daisy_up]) petals2d();
                       translate([daisy_x, daisy_up]) centre2d(); }
module centre3d()
    if (add_daisy) linear_extrude(top_h) translate([daisy_x, daisy_up]) centre2d();

// ---------------------------------------------------------------------
//  Output
// ---------------------------------------------------------------------
if (part == "all" || part == "outer border") color(outer_colour)  outer3d();
if (part == "all" || part == "inner border") color(inner_colour)  inner3d();
if (part == "all" || part == "shadow")       color(shadow_colour) shadow3d();
if (part == "all" || part == "letters")      color(letter_colour) letters3d();
if (part == "all" || part == "petals")       color(petal_colour)  petals3d();
if (part == "all" || part == "centre")       color(centre_colour) centre3d();
