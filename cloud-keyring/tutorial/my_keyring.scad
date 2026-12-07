// ===== My cloud keyring =====

use <MintLemonSerif.ttf>
use <MintLemonSignature.ttf>

/* [Words] */
name        = "Jasmine";
script_text = "asmin";   // swash j ... swash e
big_size    = 14;
script_size = 10.5;
boldness    = 0.6;
script_up   = -0.5;

/* [Thickness] */
cloud_h  = 4;
pocket   = 1;
letter_h = 2.2;
gap      = 0.15;

/* [Output] */
part = "all"; // [all, cloud, big letters, script]

/* [Hidden] */
$fn = 64;

// ---------- 2D shapes ----------
module big2d()
    offset(r = boldness)
        text(name, size = big_size, font = "Mint Lemon Serif",
             halign = "center", valign = "center");

module script2d()
    translate([0, script_up])
        offset(r = 0.3)
            text(script_text, size = script_size, font = "Mint Lemon Signature",
                 halign = "center", valign = "center");

module name2d() { big2d(); script2d(); }

// [x, y, radius] for each puff
puffs = [
    [-30,  0, 12], [-15,  5, 13], [  3,  7, 15], [ 20,  4, 13], [ 34,  0, 12],
    [-18,-10, 10], [  0,-11, 10], [ 18,-10, 10],
    [-42,  0,  8]          // little puff for the keyring hole
];

module cloud2d()
    difference() {
        offset(r = -2) offset(r = 2) {
            hull() for (p = puffs) translate([p[0], p[1]]) circle(r = 1);
            for (p = puffs) translate([p[0], p[1]]) circle(r = p[2]);
        }
        translate([-44, 0]) circle(d = 5);      // keyring hole
    }

// ---------- 3D parts ----------
module cloud3d()
    difference() {
        linear_extrude(cloud_h) cloud2d();
        translate([0, 0, cloud_h - pocket])
            linear_extrude(pocket + 1) offset(delta = gap) name2d();
    }

module big3d()    linear_extrude(letter_h) difference() { big2d(); script2d(); }
module script3d() linear_extrude(letter_h) script2d();

// ---------- what to show ----------
if (part == "all") {
    color("white") cloud3d();
    translate([0, -40, 0]) {
        color("pink")    big3d();
        color("hotpink") script3d();
    }
}
if (part == "cloud")       cloud3d();
if (part == "big letters") big3d();
if (part == "script")      script3d();
