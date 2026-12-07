// =====================================================================
//  DESKTOP COPY  (for OpenSCAD on your own computer only - upload
//  cloud_name_keyring.scad to MakerWorld, not this file)
//
//  This copy loads the fonts itself, so nothing needs installing:
//   - the six free look-alike fonts from the "fonts" folder next to
//     this file (they come with it in the download)
//   - your Mint Lemon fonts, which must sit in the SAME folder as this
//     file. The names inside < > must match the font FILE names exactly
//     (right-click the font > Properties). Change them if yours differ.
//  A missing font only gives a warning; the others still work.
// =====================================================================
use <MintLemonSignature.ttf>
use <MintLemonSerif.ttf>
use <fonts/Sacramento-Regular.ttf>
use <fonts/Licorice-Regular.ttf>
use <fonts/SendFlowers-Regular.ttf>
use <fonts/DeliciousHandrawn-Regular.ttf>
use <fonts/AmaticSC-Bold.ttf>
use <fonts/SueEllenFrancisco-Regular.ttf>

// =====================================================================
//  Cloud name keyring  -  parametric, for MakerWorld's Parametric Model
//  Maker (Customizer) or desktop OpenSCAD.
//
//  The cloud grows with the name: a longer name gives a longer cloud
//  with MORE cloud bumps (not a stretched one), and the height always
//  follows the letter size, so every name stays in proportion.
//  Puffs vary in size and height around one big off-centre puff, so
//  the cloud looks natural rather than symmetrical.
//
//  The name prints as separate pieces that drop into a shallow pocket
//  in the cloud and are glued in, standing slightly proud of the top.
// =====================================================================

/* [Name] */
// The name on the keyring
name = "Olivia";
// Font. Mint Lemon needs its own font files (see the top). The rest are free Google Fonts. Sacramento, Licorice and Send Flowers look like Mint Lemon Signature; Delicious Handrawn, Amatic SC and Sue Ellen Francisco look like Mint Lemon Serif.
font = "Mint Lemon Signature"; // [Mint Lemon Signature, Mint Lemon Serif, Sacramento, Licorice, Send Flowers, Delicious Handrawn, Amatic SC:style=Bold, Sue Ellen Francisco, Lilita One, Titan One, Fredoka:style=SemiBold, Baloo 2:style=Bold, Chewy, Bubblegum Sans, Luckiest Guy, Sniglet:style=ExtraBold, DynaPuff:style=SemiBold, Pacifico, Poppins:style=Bold, Comfortaa:style=Bold]
// Or type the exact name of a font installed on your computer (desktop OpenSCAD: Help > Font List). Leave blank to use the list above.
custom_font = "";
// Average letter width for fonts NOT in the list above (script fonts about 0.4, chunky fonts about 0.6)
unknown_font_width = 0.43; // [0.3:0.01:0.8]
// Letter size in mm (roughly the height of a capital letter). The whole cloud scales with it.
letter_size = 15; // [6:0.5:30]
// Space between letters (1 = font default)
letter_spacing = 1.0; // [0.8:0.02:1.5]
// Make letters chunkier (mm added around each letter). Thin fonts already get a little extra automatically.
letter_bolden = 0; // [0:0.1:1.5]

/* [Cloud] */
// Thickness of the cloud body in mm
cloud_thickness = 4; // [2:0.2:10]
// How puffy the top bumps are
bump_size = 1.0; // [0.6:0.05:1.5]
// How close together the bumps are (bigger = more, smaller bumps)
bump_density = 1.0; // [0.6:0.05:1.6]
// Space between the name and the edge of the cloud
cloud_padding = 1.0; // [0.6:0.05:2]
// How natural / lopsided the cloud is (0 = neat and even, 1 = wild)
natural = 0.75; // [0:0.05:1]
// Change this number for a differently shaped cloud
cloud_style = 1; // [1:1:50]
// Mirror the cloud shape left-to-right (the name and hole stay put)
flip_cloud = false;
// Fine-tune the cloud length in mm if your name looks too tight or loose
length_adjust = 0; // [-20:0.5:20]
// Roundness of the cloud's top edge in mm
edge_round = 1.2; // [0:0.1:3]

/* [Name inlay] */
// How deep the name sinks into the cloud (mm)
pocket_depth = 1.0; // [0.4:0.1:3]
// Total thickness of the printed letters (mm). Above pocket depth = stands proud.
letter_thickness = 2.2; // [0.8:0.1:6]
// Gap around each letter so it drops in easily (mm per side)
fit_clearance = 0.15; // [0:0.05:0.5]
// Join the letters on a thin outlined backing so the name is ONE piece to glue (no loose i-dots)
one_piece_name = false;
// Width of the outline around the letters in one-piece mode (mm)
outline_width = 1.2; // [0.6:0.1:3]

/* [Keyring hole] */
// Which end gets the keyring hole
hole_side = "left"; // [left, right, none]
// Hole diameter (mm)
hole_diameter = 5; // [3:0.5:10]
// Plastic around the hole (mm)
hole_wall = 2.5; // [1.5:0.25:5]

/* [Output] */
// What to make. "both" lays the cloud and letters side by side on the plate.
part = "both"; // [both, cloud, letters, assembled]
// Cloud colour (for preview / multicolour export)
cloud_colour = "#8fd3ff"; // color
// Letter colour (for preview / multicolour export)
letter_colour = "#ffffff"; // color

/* [Hidden] */
$fn = 64;
assert(letter_thickness > pocket_depth,
       "letter_thickness must be more than pocket_depth so the name stands proud");
eps = 0.01;

// ---------------------------------------------------------------------
//  Name length estimate.
//  OpenSCAD 2021 can't measure text, so we add up each glyph's advance
//  width (from the font files, see tools/make_width_table.py).
// ---------------------------------------------------------------------
FONT_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 &'-.!?ÄÖÜäöüÉéÈèÀàÇçÑñ";
FONT_WIDTHS = [
  ["Lilita One", [0.655,0.594,0.561,0.616,0.493,0.472,0.621,0.644,0.429,0.462,0.62,0.435,0.907,0.648,0.696,0.57,0.706,0.59,0.531,0.502,0.628,0.661,0.953,0.683,0.615,0.563,0.517,0.52,0.424,0.565,0.486,0.375,0.516,0.501,0.273,0.271,0.531,0.272,0.788,0.551,0.513,0.555,0.511,0.396,0.45,0.368,0.544,0.521,0.752,0.557,0.537,0.454,0.639,0.406,0.525,0.528,0.598,0.524,0.575,0.5,0.57,0.565,0.188,0.667,0.301,0.525,0.229,0.287,0.584,0.655,0.696,0.628,0.517,0.513,0.544,0.488,0.486,0.488,0.486,0.655,0.517,0.546,0.424,0.657,0.551]],
  ["Titan One", [0.738,0.705,0.656,0.731,0.61,0.586,0.674,0.727,0.359,0.41,0.709,0.544,0.88,0.734,0.756,0.707,0.746,0.716,0.654,0.651,0.726,0.727,1.016,0.721,0.698,0.627,0.664,0.668,0.55,0.664,0.64,0.559,0.659,0.665,0.35,0.4,0.636,0.34,0.981,0.673,0.685,0.663,0.663,0.586,0.611,0.482,0.678,0.679,0.983,0.679,0.661,0.576,0.726,0.453,0.614,0.609,0.618,0.611,0.662,0.539,0.659,0.662,0.225,0.776,0.261,0.553,0.293,0.332,0.599,0.748,0.776,0.736,0.659,0.685,0.678,0.615,0.64,0.615,0.64,0.748,0.659,0.661,0.545,0.734,0.673]],
  ["Fredoka:style=SemiBold", [0.709,0.619,0.643,0.667,0.61,0.619,0.715,0.662,0.232,0.536,0.595,0.565,0.814,0.683,0.725,0.597,0.792,0.611,0.546,0.648,0.688,0.727,0.953,0.691,0.638,0.59,0.563,0.563,0.505,0.565,0.537,0.405,0.552,0.554,0.242,0.236,0.504,0.301,0.803,0.563,0.559,0.552,0.551,0.423,0.458,0.411,0.56,0.564,0.746,0.523,0.559,0.54,0.572,0.383,0.577,0.572,0.549,0.501,0.526,0.533,0.547,0.526,0.241,0.702,0.189,0.411,0.217,0.242,0.481,0.709,0.725,0.688,0.563,0.559,0.56,0.61,0.537,0.61,0.537,0.709,0.563,0.643,0.496,0.683,0.563]],
  ["Baloo 2:style=Bold", [0.619,0.614,0.575,0.663,0.544,0.528,0.658,0.668,0.295,0.406,0.603,0.51,0.793,0.674,0.7,0.578,0.701,0.604,0.544,0.548,0.66,0.622,0.849,0.599,0.568,0.559,0.533,0.58,0.486,0.577,0.542,0.423,0.558,0.577,0.272,0.276,0.539,0.275,0.84,0.575,0.578,0.576,0.577,0.404,0.481,0.391,0.574,0.533,0.776,0.513,0.536,0.478,0.6,0.384,0.519,0.515,0.589,0.526,0.556,0.476,0.562,0.557,0.2,0.664,0.2,0.362,0.215,0.286,0.489,0.619,0.7,0.66,0.533,0.578,0.574,0.547,0.542,0.547,0.542,0.619,0.533,0.575,0.486,0.674,0.577]],
  ["Chewy", [0.557,0.476,0.471,0.547,0.47,0.403,0.521,0.533,0.352,0.426,0.525,0.49,0.745,0.633,0.525,0.477,0.532,0.511,0.354,0.372,0.588,0.485,0.64,0.479,0.435,0.429,0.474,0.521,0.417,0.485,0.448,0.373,0.512,0.513,0.238,0.264,0.468,0.257,0.657,0.467,0.447,0.507,0.501,0.422,0.325,0.375,0.487,0.486,0.723,0.441,0.518,0.458,0.617,0.27,0.507,0.487,0.531,0.514,0.528,0.522,0.592,0.52,0.235,0.695,0.156,0.449,0.181,0.242,0.488,0.557,0.525,0.588,0.474,0.447,0.487,0.47,0.448,0.47,0.448,0.557,0.474,0.471,0.399,0.633,0.467]],
  ["Bubblegum Sans", [0.616,0.579,0.6,0.625,0.53,0.507,0.631,0.628,0.307,0.506,0.568,0.547,0.729,0.613,0.664,0.575,0.664,0.587,0.519,0.471,0.591,0.599,0.784,0.626,0.624,0.574,0.459,0.466,0.386,0.484,0.423,0.3,0.458,0.457,0.22,0.291,0.431,0.223,0.669,0.465,0.484,0.458,0.482,0.326,0.356,0.232,0.457,0.441,0.656,0.445,0.457,0.438,0.629,0.335,0.527,0.543,0.572,0.518,0.559,0.496,0.582,0.558,0.2,0.619,0.17,0.574,0.187,0.215,0.396,0.616,0.664,0.591,0.459,0.484,0.457,0.53,0.423,0.53,0.423,0.616,0.459,0.6,0.386,0.613,0.465]],
  ["Luckiest Guy", [0.626,0.594,0.515,0.583,0.479,0.487,0.626,0.626,0.297,0.51,0.614,0.452,0.791,0.704,0.638,0.596,0.691,0.606,0.531,0.543,0.623,0.613,0.908,0.588,0.607,0.487,0.626,0.594,0.513,0.583,0.577,0.488,0.627,0.626,0.294,0.51,0.603,0.451,0.898,0.652,0.638,0.597,0.691,0.606,0.532,0.545,0.611,0.614,0.91,0.595,0.605,0.496,0.633,0.388,0.509,0.528,0.539,0.531,0.573,0.506,0.571,0.555,0.195,0.63,0.232,0.382,0.222,0.279,0.554,0.626,0.638,0.623,0.626,0.638,0.611,0.479,0.577,0.479,0.577,0.626,0.626,0.516,0.513,0.704,0.652]],
  ["Sniglet:style=ExtraBold", [0.746,0.668,0.695,0.684,0.668,0.622,0.754,0.766,0.42,0.547,0.732,0.651,0.987,0.823,0.748,0.737,0.833,0.687,0.625,0.717,0.767,0.806,0.996,0.833,0.74,0.727,0.704,0.68,0.57,0.748,0.585,0.571,0.68,0.731,0.389,0.405,0.721,0.394,0.994,0.716,0.586,0.686,0.727,0.598,0.561,0.673,0.68,0.635,0.842,0.624,0.711,0.592,0.592,0.492,0.582,0.618,0.649,0.591,0.614,0.6,0.625,0.609,0.428,0.798,0.224,0.526,0.352,0.446,0.646,0.746,0.748,0.767,0.704,0.586,0.68,0.668,0.585,0.668,0.585,0.746,0.704,0.695,0.57,0.823,0.716]],
  ["DynaPuff:style=SemiBold", [0.64,0.64,0.656,0.708,0.577,0.536,0.711,0.684,0.321,0.634,0.631,0.563,0.751,0.697,0.766,0.608,0.781,0.667,0.584,0.605,0.653,0.642,0.813,0.736,0.658,0.604,0.636,0.627,0.561,0.631,0.641,0.534,0.631,0.657,0.285,0.278,0.614,0.349,0.928,0.642,0.64,0.625,0.652,0.484,0.545,0.548,0.645,0.59,0.783,0.645,0.621,0.588,0.678,0.386,0.536,0.543,0.599,0.536,0.586,0.511,0.626,0.591,0.2,0.691,0.214,0.429,0.26,0.246,0.47,0.64,0.766,0.653,0.636,0.64,0.645,0.577,0.641,0.577,0.641,0.64,0.636,0.656,0.561,0.697,0.642]],
  ["Pacifico", [0.786,0.827,0.686,0.836,0.686,0.712,0.811,0.873,0.495,0.743,0.937,0.673,1.232,0.884,0.816,0.805,0.816,0.88,0.693,0.697,0.89,0.763,1.217,0.712,0.851,0.721,0.47,0.473,0.368,0.515,0.393,0.371,0.479,0.502,0.246,0.254,0.525,0.326,0.744,0.496,0.451,0.481,0.5,0.455,0.427,0.393,0.462,0.449,0.7,0.529,0.479,0.445,0.543,0.376,0.56,0.52,0.577,0.518,0.541,0.497,0.512,0.541,0.265,0.851,0.29,0.403,0.257,0.34,0.476,0.786,0.816,0.89,0.47,0.451,0.462,0.686,0.393,0.686,0.393,0.786,0.47,0.686,0.368,0.884,0.496]],
  ["Poppins:style=Bold", [0.737,0.659,0.762,0.727,0.541,0.547,0.762,0.731,0.295,0.578,0.697,0.477,0.918,0.752,0.786,0.624,0.788,0.652,0.615,0.591,0.705,0.73,1.052,0.715,0.671,0.596,0.679,0.679,0.605,0.679,0.616,0.36,0.679,0.674,0.295,0.294,0.618,0.295,1.059,0.674,0.637,0.679,0.679,0.428,0.558,0.406,0.674,0.626,0.866,0.588,0.632,0.496,0.652,0.376,0.571,0.605,0.677,0.65,0.637,0.535,0.648,0.615,0.212,0.798,0.221,0.58,0.282,0.392,0.538,0.737,0.786,0.705,0.679,0.637,0.674,0.541,0.616,0.541,0.616,0.737,0.679,0.762,0.605,0.752,0.674]],
  ["Comfortaa:style=Bold", [0.703,0.723,0.777,0.783,0.7,0.625,0.777,0.871,0.304,0.626,0.667,0.642,0.982,0.83,0.921,0.623,0.921,0.632,0.688,0.661,0.845,0.737,0.938,0.716,0.67,0.742,0.675,0.703,0.601,0.703,0.621,0.367,0.675,0.683,0.302,0.287,0.569,0.3,0.938,0.682,0.675,0.703,0.703,0.486,0.543,0.401,0.682,0.548,0.728,0.557,0.539,0.54,0.578,0.393,0.588,0.599,0.653,0.629,0.581,0.547,0.581,0.581,0.293,0.731,0.156,0.391,0.238,0.288,0.547,0.703,0.921,0.845,0.675,0.675,0.682,0.7,0.621,0.7,0.621,0.703,0.675,0.777,0.601,0.83,0.682]],
  ["Sacramento", [1.057,1.152,0.849,1.022,0.829,1.082,0.867,1.184,0.635,0.565,1.154,0.901,1.329,1.128,0.773,0.934,0.854,1.012,0.821,0.877,0.993,1.035,1.392,0.982,1.014,0.911,0.344,0.378,0.286,0.365,0.255,0.222,0.304,0.375,0.21,0.166,0.349,0.245,0.639,0.445,0.316,0.353,0.304,0.303,0.254,0.233,0.35,0.331,0.463,0.368,0.307,0.359,0.769,0.33,0.792,0.599,0.801,0.647,0.722,0.646,0.657,0.722,0.22,0.543,0.122,0.366,0.18,0.261,0.775,1.057,0.773,0.993,0.344,0.316,0.35,0.829,0.255,0.829,0.255,1.057,0.344,0.849,0.286,1.128,0.445]],
  ["Licorice", [0.932,0.624,0.638,0.626,0.666,0.512,0.607,0.917,0.499,0.489,0.935,0.567,1.135,0.902,0.624,0.542,0.599,0.53,0.595,0.454,0.75,0.576,1.005,0.524,0.668,0.59,0.337,0.299,0.249,0.343,0.225,0.237,0.31,0.337,0.187,0.186,0.299,0.212,0.494,0.286,0.297,0.26,0.26,0.25,0.246,0.237,0.296,0.214,0.315,0.206,0.283,0.285,0.559,0.269,0.516,0.575,0.664,0.578,0.579,0.431,0.582,0.539,0.241,0.57,0.185,0.397,0.166,0.279,0.609,0.932,0.624,0.75,0.337,0.297,0.296,0.666,0.225,0.666,0.225,0.932,0.337,0.638,0.249,0.902,0.286]],
  ["Send Flowers", [0.94,0.682,0.651,0.943,0.553,0.674,0.731,0.936,0.477,0.601,0.848,0.832,0.993,0.694,0.829,0.672,0.829,0.672,0.538,0.435,0.849,0.782,1.174,0.593,0.654,0.585,0.477,0.301,0.336,0.52,0.333,0.291,0.418,0.459,0.217,0.19,0.367,0.256,0.613,0.432,0.36,0.374,0.383,0.379,0.365,0.218,0.478,0.34,0.582,0.443,0.443,0.368,0.703,0.261,0.576,0.553,0.499,0.573,0.567,0.393,0.574,0.561,0.25,0.733,0.222,0.354,0.212,0.269,0.468,0.94,0.829,0.849,0.477,0.36,0.478,0.553,0.333,0.553,0.333,0.94,0.477,0.651,0.336,0.694,0.432]],
  ["Delicious Handrawn", [0.422,0.489,0.39,0.494,0.398,0.422,0.524,0.417,0.18,0.387,0.416,0.512,0.575,0.471,0.479,0.447,0.54,0.51,0.468,0.488,0.6,0.486,0.779,0.549,0.411,0.566,0.396,0.383,0.323,0.416,0.339,0.293,0.371,0.359,0.177,0.228,0.392,0.171,0.587,0.423,0.374,0.383,0.398,0.351,0.375,0.329,0.417,0.333,0.575,0.36,0.38,0.377,0.41,0.153,0.398,0.413,0.36,0.348,0.36,0.368,0.323,0.39,0.225,0.513,0.15,0.311,0.15,0.197,0.458,0.422,0.479,0.6,0.396,0.374,0.417,0.398,0.339,0.398,0.339,0.422,0.396,0.39,0.323,0.471,0.423]],
  ["Amatic SC:style=Bold", [0.35,0.314,0.337,0.379,0.278,0.265,0.371,0.33,0.257,0.268,0.356,0.25,0.453,0.412,0.355,0.288,0.398,0.289,0.307,0.262,0.401,0.35,0.494,0.304,0.265,0.261,0.299,0.285,0.279,0.346,0.284,0.247,0.346,0.331,0.226,0.254,0.35,0.268,0.561,0.479,0.36,0.281,0.358,0.295,0.247,0.256,0.361,0.352,0.429,0.243,0.283,0.292,0.321,0.269,0.343,0.334,0.303,0.33,0.283,0.3,0.314,0.281,0.183,0.483,0.263,0.377,0.289,0.207,0.266,0.35,0.355,0.401,0.299,0.36,0.361,0.278,0.284,0.278,0.284,0.35,0.299,0.337,0.279,0.412,0.479]],
  ["Sue Ellen Francisco", [0.479,0.373,0.43,0.479,0.398,0.332,0.422,0.4,0.373,0.332,0.45,0.356,0.531,0.425,0.414,0.332,0.479,0.408,0.387,0.375,0.455,0.383,0.529,0.436,0.37,0.406,0.314,0.318,0.312,0.316,0.314,0.264,0.293,0.294,0.156,0.178,0.335,0.167,0.427,0.312,0.254,0.382,0.345,0.244,0.254,0.25,0.31,0.263,0.376,0.279,0.259,0.37,0.395,0.162,0.346,0.32,0.302,0.326,0.346,0.276,0.335,0.335,0.25,0.307,0.172,0.3,0.25,0.159,0.304,0.479,0.414,0.455,0.314,0.254,0.31,0.398,0.314,0.398,0.31,0.479,0.314,0.43,0.312,0.425,0.312]],
];

EM = 1.37;   // OpenSCAD: text size s -> em square of about 1.37*s mm

// the font actually used: the typed-in one wins over the list
use_font = custom_font != "" ? custom_font : font;

function font_row(f) =
    let (i = search([f], FONT_WIDTHS, 1, 0)[0])
    is_undef(i) || i == [] ? undef : FONT_WIDTHS[i][1];

function char_w(row, c) =
    let (i = search(c, FONT_CHARS)[0])
    (is_undef(row) || is_undef(i) || i == []) ? unknown_font_width : row[i];

function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);

function name_width() =
    let (row = font_row(use_font),
         adv = sum([for (c = name) char_w(row, c)]))
    max(letter_size, adv * EM * letter_size * letter_spacing
                     - 0.08 * letter_size + 2 * bolden + 2 * outline()
                     + length_adjust);

function outline() = one_piece_name ? outline_width : 0;

// thin fonts get a little automatic extra thickness so they print and glue well
THIN_FONTS = [["Mint Lemon Signature", 0.4], ["Sacramento", 0.35], ["Licorice", 0.35], ["Send Flowers", 0.3],
              ["Amatic SC:style=Bold", 0.3], ["Sue Ellen Francisco", 0.3]];
function auto_bolden(f) = let (i = search([f], THIN_FONTS, 1, 0)[0])
                          (is_undef(i) || i == []) ? 0 : THIN_FONTS[i][1];
bolden = letter_bolden + auto_bolden(use_font);

// ---------------------------------------------------------------------
//  Cloud layout (everything scales with letter_size, so the cloud is
//  always the same shape for its height; only its length and number of
//  bumps change with the name)
// ---------------------------------------------------------------------
s     = letter_size;
tw    = name_width();                   // estimated name width
half  = tw / 2;
// letters that hang below the line (g, j, p, q, y) make the name taller
has_desc = len([for (c = name) if (search(c, "gjpqyQ") != []) c]) > 0;
// some fonts are taller than others for the same size:
// [font, factor for names without descenders, factor with g/j/p/q/y]
TALL_FONTS = [["Pacifico", 1.25, 1.25], ["Titan One", 1.08, 1.08], ["Chewy", 1.06, 1.06],
              ["Sniglet:style=ExtraBold", 1.06, 1.06], ["DynaPuff:style=SemiBold", 1.06, 1.06],
              ["Comfortaa:style=Bold", 1.06, 1.06], ["Poppins:style=Bold", 1.04, 1.04],
              ["Sacramento", 1.05, 1.38], ["Licorice", 1.1, 1.17],
              ["Send Flowers", 1.06, 1.14], ["Delicious Handrawn", 1.1, 1.15],
              ["Amatic SC:style=Bold", 1.12, 1.12], ["Sue Ellen Francisco", 1.34, 1.62]];
// fonts we haven't measured get a little extra headroom to be safe
function tall(f) = let (i = search([f], TALL_FONTS, 1, 0)[0])
                   (is_undef(i) || i == []) ? (is_undef(font_row(f)) ? 1.15 : 1)
                                            : TALL_FONTS[i][has_desc ? 2 : 1];
th    = s * (has_desc ? 0.64 : 0.52) * tall(use_font)   // half height of the letters
        + outline();
clear = s * 0.30 * cloud_padding;       // space between name and edge
inner = th + clear;                     // the outline never comes closer than this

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
               half + gap + hlobe_r - hole_wall);
hole_dx  = hlobe_dx - hlobe_r + hole_wall + hole_r;
hlobe_y  = end_y[hk] + s * 0.04;

module puff(x, y, r) translate([x, y]) circle(r = r);

module cloud_raw2d() {
    // fill the middle (hull of the puff centres sits inside the outline)
    hull() {
        for (i = [0 : n_top - 1]) puff(top_x[i], top_y[i], s * 0.1);
        for (i = [0 : n_bot - 1]) puff(bot_x[i], bot_y[i], s * 0.1);
        for (k = [0, 1]) translate(end_pos(k)) circle(r = s * 0.1);
    }
    for (i = [0 : n_top - 1]) puff(top_x[i], top_y[i], top_r[i]);
    for (i = [0 : n_bot - 1]) puff(bot_x[i], bot_y[i], bot_r[i]);
    for (k = [0, 1])          translate(end_pos(k)) circle(r = end_r[k]);
    if (hole_side != "none")  puff(hole_sgn * hlobe_dx, hlobe_y, hlobe_r);
    // safety net: always cover the real letters even if the estimate is off
    offset(r = clear * 0.6) hull() inlay2d();
}

fillet = s * 0.16;   // softens the dips between bumps
module cloud2d() {
    difference() {
        offset(r = -fillet) offset(r = fillet) cloud_raw2d();
        if (hole_side != "none")
            translate([hole_sgn * hole_dx, hlobe_y]) circle(r = hole_r);
    }
}

// ---------------------------------------------------------------------
//  Name
// ---------------------------------------------------------------------
module name2d() {
    offset(delta = bolden)
        text(name, size = s, font = use_font, spacing = letter_spacing,
             halign = "center", valign = "center", $fn = 48);
}

// one-piece mode: letters joined by a rounded outline that fills the gaps
module backing2d() {
    g = s * 0.12;
    offset(r = -g) offset(r = g + outline_width) name2d();
}

// the shape that sits in the cloud's pocket
module inlay2d() {
    if (one_piece_name) backing2d(); else name2d();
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

module cloud3d() {
    difference() {
        rounded_slab(cloud_thickness, edge_round) cloud2d();
        translate([0, 0, cloud_thickness - pocket_depth])
            linear_extrude(pocket_depth + 1)
                offset(delta = fit_clearance) inlay2d();
    }
}

module letters3d() {
    linear_extrude(letter_thickness) name2d();
    // backing fills the pocket exactly, letters stand proud on top of it
    if (one_piece_name) linear_extrude(pocket_depth) backing2d();
}

// lowest point of the cloud, used to lay the letters out beside it
cloud_bottom = min(concat([for (i = [0 : n_bot - 1]) bot_y[i] - bot_r[i]],
                          [for (k = [0, 1]) end_y[k] - end_r[k]]));

// ---------------------------------------------------------------------
//  Output
// ---------------------------------------------------------------------
if (part == "cloud" || part == "both")
    color(cloud_colour) cloud3d();

if (part == "letters")
    color(letter_colour) letters3d();

if (part == "both")
    color(letter_colour)
        translate([0, cloud_bottom - s * 1.2, 0]) letters3d();

if (part == "assembled") {
    color(cloud_colour) cloud3d();
    color(letter_colour)
        translate([0, 0, cloud_thickness - pocket_depth]) letters3d();
}

echo(str("Cloud name keyring: estimated name width ", tw, " mm, ",
         n_top, " top bumps"));
