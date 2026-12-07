// =====================================================================
//  Mint Lemon duo cloud keyring  -  customisable (desktop OpenSCAD)
//
//  Big word in Mint Lemon Serif, with the name over the top in
//  Mint Lemon Signature, using the font's own swash letters on the
//  first and last letter. The cloud sizes itself to the name.
//
//  Put MintLemonSerif.ttf and MintLemonSignature.ttf in the SAME folder
//  as this file. Change the settings in the Customizer panel
//  (Window > Customizer if you can't see it), press F6, then
//  File > Export > STL. Export each part separately (see "part").
//
//  Prints as 2 pieces: the cloud, and the name. The name is ONE
//  two-colour print: the big letters and the script are separate parts
//  that fit together exactly, so in Bambu Studio each gets its own
//  colour and they print fused together. Glue the name into the cloud.
//
//  To print the name in 2 colours: export "big letters" and "script"
//  as two STLs, drag BOTH into Bambu Studio at once and click YES when
//  it asks to load them as a single object with multiple parts. Then
//  give each part its colour (Objects list > right-click part > Change
//  filament).
// =====================================================================

use <MintLemonSerif.ttf>
use <MintLemonSignature.ttf>

/* [Name] */
// The big word (Mint Lemon Serif)
name = "Jasmine";
// The script word on top (Mint Lemon Signature). Leave blank to use the name.
script_word = "";
// Write the script in lower case, like the Mint Lemon sample
script_lower_case = true;
// Swash tails on the first and last letter of the script
swashes = true;

/* [Look] */
// Size of the big word in mm. The whole keyring scales with it.
big_size = 16; // [8:0.5:25]
// How bold the big word is (mm added around each letter). 0.15 = normal font.
boldness = 0.6; // [0:0.05:1.2]
// Space between the big letters (raise it if bold letters run together)
big_spacing = 1.06; // [0.9:0.01:1.3]
// Size of the script compared with the big word
script_scale = 0.75; // [0.4:0.05:1.2]
// Move the script up (+) or down (-) in mm
script_up = -0.5; // [-8:0.25:8]
// Move both words up (+) or down (-) in the cloud, in mm. 0 = middle of the cloud.
words_nudge = 0; // [-10:0.5:10]
// Thicken the script so the thin pen lines print (mm added around)
script_bolden = 0.3; // [0.1:0.05:0.8]

/* [Cloud] */
// How puffy the cloud is around the words. Smaller = words fill more of the cloud.
cloud_puffiness = 0.7; // [0.4:0.05:1.2]
// Thickness of the cloud in mm
cloud_thickness = 4; // [2:0.2:10]
// Change this number for a different cloud shape
cloud_style = 4; // [1:1:50]
// How natural / lopsided the cloud is (0 = neat, 1 = wild)
natural = 0.75; // [0:0.05:1]
// Mirror the cloud shape left-to-right
flip_cloud = false;
// How puffy the top bumps are
bump_size = 1.0; // [0.6:0.05:1.5]
// How close together the bumps are (bigger = more, smaller bumps)
bump_density = 1.0; // [0.6:0.05:1.6]
// Space between the words and the edge of the cloud
cloud_padding = 1.0; // [0.6:0.05:2]
// Make the cloud longer (+) or shorter (-) in mm
length_adjust = 0; // [-20:0.5:20]
// Roundness of the cloud's top edge in mm
edge_round = 1.2; // [0:0.1:3]

/* [Inlay] */
// How deep the name sinks into the cloud (mm)
pocket_depth = 1.0; // [0.4:0.1:3]
// Height of the big letters (mm). Above pocket depth = stands proud.
big_height = 2.2; // [1:0.1:5]
// How much higher the script stands than the big letters (mm). 0 = flat top.
script_raise = 1.0; // [0:0.1:3]
// Gap around the name so it drops into the cloud (mm per side)
fit_gap = 0.15; // [0:0.05:0.5]

/* [Keyring hole] */
hole_side = "left"; // [left, right, none]
hole_diameter = 5; // [3:0.5:10]
hole_wall = 2.5; // [1.5:0.25:5]

/* [Output] */
// What to show / export. Export cloud, big letters and script one at a time.
part = "all"; // [all, cloud, big letters, script, assembled]

/* [Hidden] */
$fn = 48;
eps = 0.01;
SERIF = "Mint Lemon Serif";
SIG   = "Mint Lemon Signature";
centre_strength = 0.8;   // how far to move the words to the cloud's middle
K = 1.389;   // OpenSCAD text size -> font em size, for these two fonts

// ---------------------------------------------------------------------
//  Glyph sizes from the two font files: [advance, xMin, xMax, yMin, yMax]
//  in em. OpenSCAD can't measure text, so the name size is added up.
// ---------------------------------------------------------------------
CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 &'-.!?";
SERIF_M = [
    [0.375,0.015,0.36,-0.001,0.69], [0.353,0.015,0.339,-0.007,0.69], [0.267,0.015,0.253,0,0.69], [0.351,0.015,0.337,-0.001,0.69], [0.318,0.015,0.304,0,0.691], [0.304,0.015,0.289,0,0.69],
    [0.323,0.014,0.308,0,0.691], [0.356,0.015,0.341,0,0.69], [0.189,0.015,0.174,0,0.691], [0.365,0.015,0.35,0,0.69], [0.324,0.015,0.309,-0.001,0.69], [0.304,0.015,0.289,0,0.69],
    [0.534,0.015,0.519,0,0.69], [0.351,0.015,0.336,0,0.69], [0.283,0.015,0.268,0,0.69], [0.337,0.015,0.321,0,0.69], [0.359,0.01,0.344,-0.027,0.69], [0.337,0.015,0.321,-0.001,0.69],
    [0.291,0.014,0.277,0,0.691], [0.311,0.015,0.296,0,0.69], [0.351,0.015,0.336,0,0.69], [0.375,0.015,0.36,-0.001,0.69], [0.557,0.015,0.542,0,0.691], [0.34,0.013,0.327,-0.003,0.693],
    [0.326,0.015,0.311,0,0.69], [0.389,0.015,0.375,0,0.69], [0.375,0.015,0.36,-0.001,0.69], [0.353,0.015,0.339,-0.007,0.69], [0.267,0.015,0.253,0,0.69], [0.351,0.015,0.337,-0.001,0.69],
    [0.318,0.015,0.304,0,0.691], [0.304,0.015,0.289,0,0.69], [0.323,0.014,0.308,0,0.691], [0.356,0.015,0.341,0,0.69], [0.189,0.015,0.174,0,0.691], [0.365,0.015,0.35,0,0.69],
    [0.324,0.015,0.309,-0.001,0.69], [0.304,0.015,0.289,0,0.69], [0.534,0.015,0.519,0,0.69], [0.351,0.015,0.336,0,0.69], [0.283,0.015,0.268,0,0.69], [0.337,0.015,0.321,0,0.69],
    [0.359,0.01,0.344,-0.027,0.69], [0.337,0.015,0.321,-0.001,0.69], [0.291,0.014,0.277,0,0.691], [0.311,0.015,0.296,0,0.69], [0.351,0.015,0.336,0,0.69], [0.375,0.015,0.36,-0.001,0.69],
    [0.557,0.015,0.542,0,0.691], [0.34,0.013,0.327,-0.003,0.693], [0.326,0.015,0.311,0,0.69], [0.388,0.015,0.374,0,0.69], [0.329,0.014,0.316,0,0.69], [0.19,0.016,0.175,0,0.69],
    [0.364,0.014,0.35,-0.001,0.689], [0.392,0.016,0.377,0,0.689], [0.453,0.025,0.438,0,0.69], [0.38,0.016,0.365,0,0.69], [0.332,0.015,0.319,0,0.691], [0.348,0.015,0.337,0,0.69],
    [0.365,0.012,0.352,0,0.691], [0.333,0.014,0.318,0,0.691], [0.25,0,0.25,0,0], [0.632,0.1,0.534,-0.006,0.691], [0.123,0.032,0.091,0.692,0.803], [0.301,0.031,0.271,0.255,0.309],
    [0.159,0.015,0.083,0,0.063], [0.102,0.015,0.087,0,0.69], [0.41,0.015,0.395,0,0.689]
];
SIG_M = [
    [0.861,0.048,0.882,-0.164,0.736], [0.821,0.05,0.842,-0.128,0.736], [0.721,0.046,0.747,-0.14,0.739], [0.791,0.05,0.812,-0.132,0.736], [0.685,0.046,0.711,-0.146,0.74], [0.56,0.05,0.795,-0.123,0.728],
    [0.742,0.05,0.763,-0.131,0.735], [1.086,0.048,1.111,-0.148,0.737], [0.552,0.049,0.573,-0.155,0.736], [0.979,0.044,1.004,-0.363,0.746], [1.082,0.05,1.109,-0.147,0.736], [0.968,0.049,0.991,-0.149,0.736],
    [1.168,0.05,1.193,-0.178,0.737], [1.009,0.05,1.034,-0.178,0.737], [0.777,0.048,0.73,-0.196,0.737], [0.596,0.046,0.605,-0.175,0.736], [0.777,0.048,0.833,-0.312,0.737], [1.061,0.048,1.089,-0.175,0.736],
    [0.697,0.04,0.719,-0.172,0.728], [0.453,0.05,0.795,-0.123,0.728], [0.997,0.05,1.023,-0.146,0.737], [0.55,0.05,0.728,-0.101,0.737], [1.06,0.05,1.238,-0.146,0.737], [0.979,0.048,1.005,-0.146,0.735],
    [0.742,0.05,0.763,-0.131,0.737], [0.811,0.05,0.833,-0.131,0.72], [0.4,-0.005,0.429,-0.003,0.375], [0.328,-0.042,0.35,0,0.758], [0.291,-0.004,0.322,0.067,0.375], [0.408,-0.006,0.438,-0.002,0.757],
    [0.249,-0.007,0.279,0.073,0.335], [0.278,-0.002,0.305,-0.158,0.757], [0.388,-0.126,0.42,-0.268,0.375], [0.384,-0.002,0.415,0.069,0.757], [0.261,-0.001,0.291,0.074,0.375], [0.179,-0.295,0.211,-0.268,0.446],
    [0.349,-0.002,0.38,0,0.757], [0.28,-0.002,0.31,-0.002,0.757], [0.516,-0.001,0.547,0.069,0.375], [0.363,-0.001,0.393,0.069,0.277], [0.276,-0.008,0.298,0.065,0.317], [0.307,-0.001,0.329,-0.269,0.375],
    [0.342,-0.005,0.366,-0.273,0.375], [0.317,-0.001,0.348,0.079,0.375], [0.259,-0.079,0.286,-0.111,0.345], [0.137,-0.271,0.405,-0.114,0.758], [0.433,-0.005,0.458,-0.003,0.352], [0.336,-0.003,0.356,0.056,0.375],
    [0.477,-0.003,0.499,0.056,0.375], [0.281,-0.076,0.31,-0.004,0.375], [0.419,-0.095,0.451,-0.268,0.374], [0.386,-0.109,0.418,-0.268,0.359], [0.479,0.049,0.431,0,0.736], [0.254,0.049,0.205,0,0.736],
    [0.518,0.05,0.472,0,0.736], [0.578,0.048,0.532,0.001,0.736], [0.477,0.047,0.428,0,0.736], [0.579,0.048,0.533,0.001,0.736], [0.508,0.047,0.462,0,0.736], [0.468,0.05,0.418,-0.001,0.738],
    [0.488,0.05,0.438,0,0.736], [0.42,0.049,0.37,0,0.74], [0.2,0,0.2,0,0], [0.677,0.147,0.578,-0.001,0.735], [0.083,0.031,0.052,0.592,0.672], [0.265,0.03,0.235,0.266,0.287],
    [0.179,0.05,0.096,0,0.046], [0.087,0.03,0.07,0.002,0.735], [0.449,0.104,0.418,0.002,0.734]
];
SWASH_START_M = [
    [1.666,0.045,1.695,-0.003,0.375], [1.619,0.045,1.641,0,0.758], [1.557,0.045,1.588,0.067,0.375], [1.676,0.045,1.706,-0.002,0.757], [1.515,0.045,1.545,0.073,0.335], [1.569,0.045,1.596,-0.158,0.757],
    [1.655,0.045,1.687,-0.268,0.375], [1.676,0.045,1.706,0.069,0.757], [1.529,0.045,1.559,0.074,0.375], [1.445,0.045,1.477,-0.268,0.446], [1.64,0.045,1.67,0,0.757], [1.571,0.045,1.601,-0.002,0.757],
    [1.788,0.045,1.818,0.069,0.375], [1.635,0.045,1.665,0.069,0.277], [1.541,0.045,1.561,0.065,0.317], [1.592,0.045,1.614,-0.269,0.375], [1.609,0.045,1.633,-0.273,0.375], [1.602,0.045,1.633,0.079,0.375],
    [1.529,0.045,1.556,-0.111,0.345], [1.419,0.045,1.687,-0.114,0.758], [1.697,0.045,1.722,-0.003,0.352], [1.616,0.045,1.636,0.056,0.375], [1.746,0.045,1.766,0.056,0.375], [1.582,0.045,1.611,-0.004,0.375],
    [1.685,0.045,1.717,-0.268,0.374], [1.625,0.045,1.657,-0.268,0.358]
];
SWASH_END_M = [
    [1.466,-0.005,1.416,0,0.375], [1.312,-0.044,1.268,0,0.758], [1.348,-0.004,1.298,-0.001,0.375], [1.467,-0.006,1.423,0,0.757], [1.348,-0.004,1.298,-0.001,0.335], [1.307,-0.002,1.263,-0.158,0.757],
    [1.313,-0.126,1.269,-0.268,0.375], [1.485,-0.002,1.435,0,0.757], [1.351,-0.001,1.301,0,0.375], [1.144,-0.295,1.1,-0.268,0.446], [1.333,-0.002,1.283,0,0.757], [1.338,-0.002,1.288,-0.003,0.757],
    [1.512,-0.001,1.462,0.068,0.375], [1.358,-0.001,1.308,0.066,0.277], [1.305,-0.008,1.26,0.065,0.317], [1.309,-0.001,1.264,-0.269,0.375], [1.486,-0.005,1.442,-0.273,0.375], [1.342,-0.001,1.298,0.079,0.375],
    [1.329,-0.079,1.284,-0.111,0.345], [1.338,-0.271,1.294,-0.003,0.758], [1.495,-0.005,1.451,0,0.352], [1.453,-0.003,1.408,0.055,0.375], [1.594,-0.003,1.549,0.055,0.375], [1.281,-0.074,1.237,-0.003,0.375],
    [1.344,-0.095,1.299,-0.268,0.374], [1.33,-0.109,1.286,-0.268,0.359]
];

function m_of(T, c) = let (i = search(c, CHARS)[0])
    (is_undef(i) || i == []) ? [0.5, 0, 0.5, 0, 0.7] : T[i];
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
// [width, yMin, yMax] in em for a list of glyph rows
function box(rows, spacing) =
    let (n = len(rows))
    n == 0 ? [0, 0, 0] :
    [spacing * sum([for (i = [0 : n - 1]) if (i < n - 1) rows[i][0]])
         + rows[n - 1][2] - rows[0][1],
     min([for (r = rows) r[3]]), max([for (r = rows) r[4]])];

// ---- the script text, with swash letters swapped in ----
function lower(o) = (o >= 65 && o <= 90) ? o + 32 : o;
function is_az(o) = o >= 97 && o <= 122;
sword  = script_word == "" ? name : script_word;
codes0 = [for (c = sword) script_lower_case ? lower(ord(c)) : ord(c)];
n_s    = len(codes0);
sw_start = swashes && n_s > 1 && is_az(codes0[0]);
sw_end   = swashes && n_s > 0 && is_az(codes0[n_s - 1]);
codes  = [for (i = [0 : n_s - 1])
            (i == 0 && sw_start) ? 57344 + 2 * (codes0[i] - 97)          // U+E000 + 2n
          : (i == n_s - 1 && sw_end) ? 57345 + 2 * (codes0[i] - 97)      // U+E001 + 2n
          : codes0[i]];
script_text = chr(codes);
script_rows = [for (i = [0 : n_s - 1])
            (i == 0 && sw_start) ? SWASH_START_M[codes0[i] - 97]
          : (i == n_s - 1 && sw_end) ? SWASH_END_M[codes0[i] - 97]
          : m_of(SIG_M, chr(codes0[i]))];

script_size = big_size * script_scale;
big_box    = box([for (c = name) m_of(SERIF_M, c)], big_spacing);
script_box = box(script_rows, 1);
big_w    = big_box[0] * K * big_size + 2 * boldness;
big_h    = (big_box[2] - big_box[1]) * K * big_size + 2 * boldness;
script_w = script_box[0] * K * script_size + 2 * script_bolden;
script_h = (script_box[2] - script_box[1]) * K * script_size + 2 * script_bolden;

// ---------------------------------------------------------------------
//  The two words (both centred; the script can be moved up or down)
// ---------------------------------------------------------------------
module big2d()
    translate([0, words_up]) offset(r = boldness)
        text(name, size = big_size, font = SERIF, spacing = big_spacing,
             halign = "center", valign = "center");

module script2d()
    translate([0, words_up + script_up]) offset(r = script_bolden)
        text(script_text, size = script_size, font = SIG,
             halign = "center", valign = "center");

// ---------------------------------------------------------------------
//  Cloud layout: the same puff maths as the main cloud keyring
// ---------------------------------------------------------------------
s     = big_size * cloud_puffiness;   // puff size (the words can be bigger than this)
tw    = max(s, big_w, script_w) + length_adjust;
half  = tw / 2;
th    = max(big_h / 2, abs(script_up) + script_h / 2);
clear = s * 0.30 * cloud_padding;
inner = th + clear;

// pseudo-random numbers, repeatable for a given cloud_style
function rnd(i) = (sin(i * 127.1 + cloud_style * 311.7) * 43758.5453) % 1;  // -1..1
function r01(i) = abs(rnd(i));                                              //  0..1

nat = natural;                          // 0 = tidy and even, 1 = wild
fl  = flip_cloud ? -1 : 1;              // mirror the puffs left/right

// --- top puffs: more of them as the name gets longer ---
top_R     = s * 0.88 * bump_size;
top_pitch = top_R * 1.55 / bump_density;
top_span  = max(0, tw - s * 0.4);
n_top     = max(2, round(top_span / top_pitch) + 1);
top_p     = top_span / (n_top - 1);

// one big "hero" puff, deliberately off-centre (left or right third)
hero_u = r01(7) < 0.5 ? 0.22 + 0.15 * r01(8) : 0.63 + 0.15 * r01(8);
// the cloud rises gently towards one end
tilt   = nat * 0.18 * rnd(9);

top_x = [for (i = [0 : n_top - 1])
            fl * (-top_span / 2 + top_p * i
                  + top_p * 0.24 * nat * rnd(i + 40)
                    * ((i == 0 || i == n_top - 1) ? 0.5 : 1))];
// hero bump strength at puff i (about one puff wide), plus a smaller
// second bump on the other side of long clouds
hero2_u = 1 - hero_u + 0.1 * rnd(10);
function hero(i) =
    let (n = max(1, n_top - 1))
    exp(-pow((i - hero_u * n) / 0.85, 2))
    + (n_top >= 4 ? 0.45 * exp(-pow((i - hero2_u * n) / 0.8, 2)) : 0);

top_r = [for (i = [0 : n_top - 1])
            let (u    = n_top == 1 ? 0.5 : i / (n_top - 1),
                 hero = hero(i))
            top_R * (1 - 0.12 * nat + 0.32 * nat * r01(i))
                  * (1 + (0.1 + 0.35 * nat) * hero)
                  * (1 + tilt * (u - 0.5))];

// each puff reaches across to meet its neighbours, sharing the gap by size
function reach(i, j, x, r) =
    abs(x[j] - x[i]) * r[i] / (r[i] + r[j]);
function top_reach(i) = max(
    i > 0         ? reach(i, i - 1, top_x, top_r) : 0,
    i < n_top - 1 ? reach(i, i + 1, top_x, top_r) : 0);
// how high the top of each puff reaches: the hero puff is tallest
function top_peak(i) = inner + s * bump_size *
    (0.42 + 0.25 * nat * r01(i + 20) + 0.6 * nat * hero(i));
// lift each puff so the dips next to it still clear the name, and so it
// reaches its peak height
top_y = [for (i = [0 : n_top - 1])
            let (u    = n_top == 1 ? 0.5 : i / (n_top - 1),
                 h    = min(top_reach(i), top_r[i] * 0.93))
            max(inner - sqrt(top_r[i] * top_r[i] - h * h) + s * 0.06,   // dips clear the name
                top_peak(i) - top_r[i])];                               // uneven tops

// --- bottom: flatter base with a few soft, uneven lumps ---
bot_R     = s * (0.55 + 0.25 * natural);
bot_pitch = bot_R * (1.5 + 0.35 * natural);
bot_span  = tw + s * 0.4;
n_bot     = max(3, round(bot_span / bot_pitch) + 1);
bot_p     = bot_span / (n_bot - 1);
bot_r = [for (i = [0 : n_bot - 1]) bot_R * (0.95 - 0.3 * nat + 0.6 * nat * r01(i + 80))];
bot_x = [for (i = [0 : n_bot - 1])
            fl * (-bot_span / 2 + bot_p * i + bot_p * 0.25 * nat * rnd(i + 60))];
function bot_reach(i) = max(
    i > 0         ? reach(i, i - 1, bot_x, bot_r) : 0,
    i < n_bot - 1 ? reach(i, i + 1, bot_x, bot_r) : 0);
// how far each lump hangs down
function bot_low(i) = -inner - s * (0.1 + 0.22 * nat * r01(i + 100));
bot_y = [for (i = [0 : n_bot - 1])
            let (h = min(bot_reach(i), bot_r[i] * (0.93 - 0.2 * nat)))
            min(-inner + sqrt(bot_r[i] * bot_r[i] - h * h) - s * 0.03,  // dips clear the name
                bot_low(i) + bot_r[i])];                                // uneven lumps

// --- round end puffs, different on each side ---
// index 0 = left, 1 = right
end_r = [for (k = [0, 1]) inner * (1 + 0.28 * nat * r01(30 + k))];
end_x = [for (k = [0, 1]) half + s * (0.12 + 0.18 * nat * r01(34 + k))];
end_y = [for (k = [0, 1]) -s * 0.08 + s * 0.14 * nat * rnd(32 + k)];
function end_pos(k) = [(k == 0 ? -1 : 1) * end_x[k], end_y[k]];

// --- keyring hole, in its own little puff at one end ---
hole_r   = hole_diameter / 2;
hole_sgn = hole_side == "right" ? 1 : -1;
hk       = hole_side == "right" ? 1 : 0;   // which end puff it joins
gap      = s * 0.25;                    // clear space between hole and name
hlobe_r  = max(s * 0.62, hole_r + hole_wall);
hlobe_dx = max(end_x[hk] + end_r[hk] * 0.45,
               max(half, max(big_w, script_w) / 2) + gap + hlobe_r - hole_wall);
hole_dx  = hlobe_dx - hlobe_r + hole_wall + hole_r;
hlobe_y  = end_y[hk] + s * 0.04;

// the words sit in the middle of the cloud as you see it (the top puffs
// are taller than the bottom ones, so the middle is a little higher)
cloud_top = max([for (i = [0 : n_top - 1]) top_y[i] + top_r[i]]);
cloud_bot = min(concat([for (i = [0 : n_bot - 1]) bot_y[i] - bot_r[i]],
                       [for (k = [0, 1]) end_y[k] - end_r[k]]));
words_up  = centre_strength * (cloud_top + cloud_bot) / 2 + words_nudge;

module puff(x, y, r) translate([x, y]) circle(r = r);

module cloud_raw2d() {
    hull() {
        for (i = [0 : n_top - 1]) puff(top_x[i], top_y[i], s * 0.1);
        for (i = [0 : n_bot - 1]) puff(bot_x[i], bot_y[i], s * 0.1);
        for (k = [0, 1]) translate(end_pos(k)) circle(r = s * 0.1);
    }
    for (i = [0 : n_top - 1]) puff(top_x[i], top_y[i], top_r[i]);
    for (i = [0 : n_bot - 1]) puff(bot_x[i], bot_y[i], bot_r[i]);
    for (k = [0, 1])          translate(end_pos(k)) circle(r = end_r[k]);
    if (hole_side != "none")  puff(hole_sgn * hlobe_dx, hlobe_y, hlobe_r);
    // safety net: always cover the real words
    offset(r = clear * 0.6) hull() { big2d(); script2d(); }
}

fillet = s * 0.16;
module cloud2d()
    difference() {
        offset(r = -fillet) offset(r = fillet) cloud_raw2d();
        if (hole_side != "none")
            translate([hole_sgn * hole_dx, hlobe_y]) circle(r = hole_r);
    }

// ---------------------------------------------------------------------
//  3D parts
// ---------------------------------------------------------------------
module rounded_slab(h, r, steps = 6) {
    r_ = min(r, h - 0.4);
    if (r_ <= 0) linear_extrude(h) children();
    else {
        linear_extrude(h - r_) children();
        for (i = [0 : steps - 1]) {
            a0 = 90 * i / steps;
            a1 = 90 * (i + 1) / steps;
            translate([0, 0, h - r_ + r_ * sin(a0) - eps])
                linear_extrude(r_ * (sin(a1) - sin(a0)) + eps)
                    offset(delta = -r_ * (1 - cos(a1))) children();
        }
    }
}

module name2d() union() { big2d(); script2d(); }

module cloud3d()
    difference() {
        rounded_slab(cloud_thickness, edge_round) cloud2d();
        translate([0, 0, cloud_thickness - pocket_depth])
            linear_extrude(pocket_depth + 1) offset(delta = fit_gap) name2d();
    }

// colour 1: the big letters, with the script's shape taken out
module big3d()
    linear_extrude(big_height) difference() { big2d(); script2d(); }

// colour 2: the script, filling that space exactly (and standing higher)
module script3d() linear_extrude(big_height + script_raise) script2d();

// ---------------------------------------------------------------------
//  Output
// ---------------------------------------------------------------------
cloud_bottom = min(concat([for (i = [0 : n_bot - 1]) bot_y[i] - bot_r[i]],
                          [for (k = [0, 1]) end_y[k] - end_r[k]]));
row1 = cloud_bottom - th - s * 0.5;

// "big letters" and "script" export in the same place, so they line up
// when loaded together in Bambu Studio
if (part == "all") {
    color("skyblue") cloud3d();
    translate([0, row1, 0]) {
        color("white")   big3d();
        color("hotpink") script3d();
    }
}
if (part == "cloud")       cloud3d();
if (part == "big letters") big3d();
if (part == "script")      script3d();
if (part == "assembled") {
    color("skyblue") cloud3d();
    translate([0, 0, cloud_thickness - pocket_depth]) {
        color("white")   big3d();
        color("hotpink") script3d();
    }
}
