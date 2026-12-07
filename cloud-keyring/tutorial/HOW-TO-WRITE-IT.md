# Write the cloud keyring yourself in OpenSCAD

Build it one step at a time. After each step press **F5** to see it.
The finished file is `my_keyring.scad` in this folder.

## Rules to know
- Every line ends with `;`  (except lines ending in `{` or `}`)
- Sizes are in mm. `[x, y]` is a position: x = left/right, y = up/down.
- `//` starts a note that OpenSCAD ignores.
- Shapes that come *after* `difference()` are cut out of the first one.

## Step 1 - Set up
Make a folder with `MintLemonSerif.ttf` and `MintLemonSignature.ttf`.
In OpenSCAD: File > New, then File > Save As `my_keyring.scad` in that folder.

```
use <MintLemonSerif.ttf>
use <MintLemonSignature.ttf>
```

## Step 2 - The big word
```
text("Jasmine", size = 14, font = "Mint Lemon Serif",
     halign = "center", valign = "center");
```

## Step 3 - Make it bold
`offset(r = 0.6)` grows the shape by 0.6 mm all round.
```
offset(r = 0.6)
    text("Jasmine", size = 14, font = "Mint Lemon Serif",
         halign = "center", valign = "center");
```

## Step 4 - The script with swashes
Swash letters are typed as codes: `\uE0..`. First letter = tail left, last letter = tail right.

| letter | start (tail left) | end (tail right) |
|---|---|---|
| a | E000 | E001 |
| b | E002 | E003 |
| c | E004 | E005 |
| d | E006 | E007 |
| e | E008 | E009 |
| f | E00A | E00B |
| g | E00C | E00D |
| h | E00E | E00F |
| i | E010 | E011 |
| j | E012 | E013 |
| k | E014 | E015 |
| l | E016 | E017 |
| m | E018 | E019 |
| n | E01A | E01B |
| o | E01C | E01D |
| p | E01E | E01F |
| q | E020 | E021 |
| r | E022 | E023 |
| s | E024 | E025 |
| t | E026 | E027 |
| u | E028 | E029 |
| v | E02A | E02B |
| w | E02C | E02D |
| x | E02E | E02F |
| y | E030 | E031 |
| z | E032 | E033 |

jasmine = j start + `asmin` + e end = `"asmin"`
mia = `"i"`

```
translate([0, -0.5])
    offset(r = 0.3)
        text("asmin", size = 10.5, font = "Mint Lemon Signature",
             halign = "center", valign = "center");
```
`translate([0, -0.5])` moves it 0.5 mm down.

## Step 5 - Name the shapes (modules) and use settings (variables)
Put settings at the top so you only change them in one place:
```
name        = "Jasmine";
script_text = "asmin";
big_size    = 14;
script_size = 10.5;
boldness    = 0.6;
script_up   = -0.5;
```
Wrap each shape in a `module` so you can reuse it:
```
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
```
Modules don't show anything by themselves. Type `name2d();` on its own line to see them (delete it again after).

## Step 6 - The cloud
A list of circles: `[x, y, radius]`. `hull()` fills the middle, `offset(r = -2) offset(r = 2)` smooths the dips.
```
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
```
Change the numbers to change the cloud: move a puff (x, y) or make it bigger (radius).
Type `cloud2d(); name2d();` to check the words fit inside.

## Step 7 - Make it 3D
`linear_extrude(4)` lifts a flat shape 4 mm high. The pocket is cut 1 mm into the top:
```
cloud_h  = 4;
pocket   = 1;
letter_h = 2.2;
gap      = 0.15;

module cloud3d()
    difference() {
        linear_extrude(cloud_h) cloud2d();
        translate([0, 0, cloud_h - pocket])
            linear_extrude(pocket + 1) offset(delta = gap) name2d();
    }
```

## Step 8 - The two-colour name piece
The big letters have the script cut out, the script fills the gap exactly:
```
module big3d()    linear_extrude(letter_h) difference() { big2d(); script2d(); }
module script3d() linear_extrude(letter_h) script2d();
```

## Step 9 - Choose what to show / export
```
part = "all"; // [all, cloud, big letters, script]
$fn = 64;     // smooth circles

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
```

## Step 10 - Customizer
Comments after a setting make a dropdown or slider in Window > Customizer:
- `part = "all"; // [all, cloud, big letters, script]` -> dropdown
- `big_size = 14; // [8:0.5:25]` -> slider from 8 to 25 in steps of 0.5
- `/* [Words] */` above settings -> a group heading

## Step 11 - Export and print
1. Set `part`, press **F6**, File > Export > STL. Do cloud, big letters, script.
2. Bambu Studio: drag **big letters + script** in together > Yes (one object), give each a colour.
3. Glue the name into the cloud's pocket.

## For a new name
1. Change `name`.
2. Build `script_text` from the table (first letter start code, last letter end code).
3. Press F5. If the words poke out of the cloud, move or grow the puffs, or add a puff.
