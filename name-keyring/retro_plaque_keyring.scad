// =====================================================================
//  RETRO PLAQUE name keyring  -  customisable
//
//  Wavy plaque with a raised rim, a cream panel with a raised ridge,
//  the name raised in a retro script, flower-power daisies and a
//  keyring hole on the side.
//
//  Put RetroScript.ttf in the SAME folder as this file (or change the
//  "use <...>" line). Change settings in Window > Customizer.
//
//  PRINTS IN ONE GO IN 3 COLOURS (AMS):
//    set part = "colour 1" / "colour 2" / "colour 3", F6, File > Export
//    > STL for each. Drag all 3 into Bambu Studio at once, click YES
//    (one object, multiple parts) and give each part its filament.
//    colour 1 = rim, name, pink flower     (pink)
//    colour 2 = panel, ridge, cream flowers (cream)
//    colour 3 = flower centres             (yellow)
// =====================================================================

use <RetroScript.ttf>

/* [Name] */
name = "Harper";
// Font name exactly as in Help > Font List
font = "Retro Script";
// Letter size in mm
letter_size = 16; // [6:0.5:40]
// Space between letters (1 = normal)
letter_spacing = 1.0; // [0.8:0.01:1.5]
// Thicken the letters (mm)
letter_bolden = 0.4; // [0:0.05:1.2]
// Move the name up (+) or down (-) (mm)
name_up = 0; // [-10:0.25:10]

/* [Plaque size] */
// Average letter width (raise if the name runs off the panel, lower if too much space)
letter_width = 0.55; // [0.3:0.01:1]
// Make the plaque longer (+) or shorter (-) (mm)
length_adjust = 0; // [-40:0.5:40]
// Plaque height compared with the letters
plaque_height = 2.5; // [1.4:0.05:3.5]
// Corner roundness (0 = squarer, 1 = very round)
roundness = 0.7; // [0.2:0.05:1]

/* [Waves] */
// How deep the waves are (mm)
wave_depth = 2.4; // [0:0.1:5]
// Distance from one wave to the next (mm)
wave_length = 26; // [10:0.5:50]

/* [Rim and ridge] */
// Width of the pink rim (mm)
rim_width = 3.2; // [1.5:0.1:8]
// Gap between rim and the cream ridge line (mm)
ridge_inset = 2.2; // [0.5:0.1:6]
// Width of the cream ridge line (mm)
ridge_width = 1.4; // [0:0.1:4]

/* [Flowers] */
// Big cream flower, top corner
big_flower = true;
// Small flowers, bottom corner (cream + pink)
small_flowers = true;
// Flower size (x plaque height)
flower_scale = 1.0; // [0.5:0.05:1.6]
// Mirror the flower corners left-to-right
flip_flowers = false;

/* [Keyring hole] */
hole_side = "left"; // [left, right]
hole_diameter = 5; // [3:0.5:10]
hole_wall = 2.6; // [1.5:0.25:5]

/* [Heights] */
// Base / cream panel height (mm)
panel_h = 2.6; // [1.2:0.2:6]
// Each raised layer adds this much (mm)
step = 0.6; // [0.2:0.1:2]

/* [Output] */
part = "all"; // [all, colour 1, colour 2, colour 3]
colour_1 = "#e57a8c"; // color
colour_2 = "#fff3df"; // color
colour_3 = "#f6c445"; // color

/* [Hidden] */
$fn = 64;

// ---------------------------------------------------------------------
//  Sizes
// ---------------------------------------------------------------------
text_w = len(name) * letter_size * letter_width * letter_spacing;
H  = letter_size * plaque_height;                 // plaque height
W  = max(H * 1.3, text_w + H * 0.75 + length_adjust);  // plaque length
a  = W / 2;
b  = H / 2;
rc = min(a, b) * roundness;                       // corner radius
fl = flip_flowers ? -1 : 1;

rim_h    = panel_h + step;          // rim and ridge stand above the panel
ridge_h  = panel_h + step;
name_h   = panel_h + 2 * step;
flower_h = panel_h + 3 * step;

// ---------------------------------------------------------------------
//  Wavy outline: a rounded rectangle with a wave running round it
// ---------------------------------------------------------------------
L_side = 2 * (b - rc);
L_top  = 2 * (a - rc);
L_arc  = PI * rc / 2;
perim  = 2 * L_side + 2 * L_top + 4 * L_arc;
waves  = max(4, round(perim / wave_length));

// [point, outward normal] at distance s round the outline, starting at
// the middle of the right side and going anticlockwise
function corner(c, a0, t) = let (ang = a0 + 90 * t)
    [[c[0] + rc * cos(ang), c[1] + rc * sin(ang)], [cos(ang), sin(ang)]];
function pn(s) =
    let (s1 = L_side / 2, s2 = s1 + L_arc, s3 = s2 + L_top, s4 = s3 + L_arc,
         s5 = s4 + L_side, s6 = s5 + L_arc, s7 = s6 + L_top, s8 = s7 + L_arc)
    s < s1 ? [[a, s], [1, 0]]
  : s < s2 ? corner([a - rc, b - rc], 0, (s - s1) / L_arc)
  : s < s3 ? [[a - rc - (s - s2), b], [0, 1]]
  : s < s4 ? corner([-a + rc, b - rc], 90, (s - s3) / L_arc)
  : s < s5 ? [[-a, b - rc - (s - s4)], [-1, 0]]
  : s < s6 ? corner([-a + rc, -b + rc], 180, (s - s5) / L_arc)
  : s < s7 ? [[-a + rc + (s - s6), -b], [0, -1]]
  : s < s8 ? corner([a - rc, -b + rc], 270, (s - s7) / L_arc)
  :          [[a, -b + rc + (s - s8)], [1, 0]];

N = 360;
outline = [for (i = [0 : N - 1])
    let (s = perim * i / N, q = pn(s),
         w = wave_depth * cos(360 * waves * s / perim))
    q[0] + w * q[1]];

module plaque2d() polygon(outline);
module inner2d()  offset(delta = -rim_width) plaque2d();
module ridge2d()
    difference() {
        offset(delta = -(rim_width + ridge_inset)) plaque2d();
        offset(delta = -(rim_width + ridge_inset + ridge_width)) plaque2d();
    }

// ---------------------------------------------------------------------
//  Keyring hole on a tab at the side
// ---------------------------------------------------------------------
hs     = hole_side == "right" ? 1 : -1;
hole_r = hole_diameter / 2;
ring_r = hole_r + hole_wall;
hole_x = hs * (a + wave_depth + hole_r + hole_wall * 0.4);
module tab2d()  translate([hole_x, 0]) circle(r = ring_r);
module hole2d() translate([hole_x, 0]) circle(r = hole_r);

// ---------------------------------------------------------------------
//  Name
// ---------------------------------------------------------------------
module name2d()
    translate([0, name_up]) offset(r = letter_bolden)
        text(name, size = letter_size, font = font, spacing = letter_spacing,
             halign = "center", valign = "center");

// ---------------------------------------------------------------------
//  Flowers: 5 round petals and a round middle
// ---------------------------------------------------------------------
module petals2d(d) {
    R = d / 2;
    pd = R * 0.98;                       // petal size
    for (i = [0 : 4]) rotate(90 + i * 72) translate([R - pd / 2, 0]) circle(d = pd);
    circle(r = R * 0.45);
}
module centre2d(d) circle(d = d * 0.3);

fs = H * flower_scale;
flowers = [   // [x, y, size, rotate, colour (1 = pink, 2 = cream)]
    if (big_flower)    [fl * -(a - rc * 0.3), b - rc * 0.2, fs * 0.5, 10, 2],
    if (small_flowers) [fl * (a - rc * 0.35), -(b - rc * 0.4), fs * 0.38, -8, 1],
    if (small_flowers) [fl * (a - rc * 0.35 - fs * 0.3), -(b - rc * 0.05), fs * 0.24, 20, 2]
];
module flower_petals2d(c) translate([c[0], c[1]]) rotate(c[3]) petals2d(c[2]);
module flower_centre2d(c) translate([c[0], c[1]]) centre2d(c[2]);
module all_flowers2d() for (c = flowers) flower_petals2d(c);

// ---------------------------------------------------------------------
//  Parts. Each stands on the plate and none overlap, so everything
//  prints together as one multi-colour object.
// ---------------------------------------------------------------------
module body2d() difference() { union() { plaque2d(); tab2d(); } hole2d(); }

// colour 1: rim + tab, name, pink flower petals
module colour1() {
    linear_extrude(rim_h)
        difference() { body2d(); inner2d(); all_flowers2d(); }
    linear_extrude(name_h)
        difference() { intersection() { name2d(); inner2d(); } all_flowers2d(); }
    for (c = flowers) if (c[4] == 1) linear_extrude(flower_h)
        difference() { flower_petals2d(c); flower_centre2d(c); hole2d(); }
}
// colour 2: panel, ridge line, cream flower petals
module colour2() {
    linear_extrude(panel_h)
        difference() { inner2d(); ridge2d(); name2d(); all_flowers2d(); }
    linear_extrude(ridge_h)
        difference() { ridge2d(); name2d(); all_flowers2d(); }
    for (c = flowers) if (c[4] == 2) linear_extrude(flower_h)
        difference() { flower_petals2d(c); flower_centre2d(c); hole2d();
                       for (d = flowers) if (d[4] == 1) flower_petals2d(d); }
}
// colour 3: flower middles
module colour3()
    for (c = flowers) linear_extrude(flower_h) flower_centre2d(c);

if (part == "all" || part == "colour 1") color(colour_1) colour1();
if (part == "all" || part == "colour 2") color(colour_2) colour2();
if (part == "all" || part == "colour 3") color(colour_3) colour3();
