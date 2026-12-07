# Cloud name keyring (parametric)

![Cloud name keyrings](images/cover.png)

A cloud-shaped keyring with a name inlay, made in OpenSCAD for MakerWorld's
**Parametric Model Maker** (or desktop OpenSCAD's Customizer).

- **The cloud grows with the name.** A longer name gives a longer cloud with
  *more* puffs. It is not stretched: puff size and cloud height always follow
  the letter size, so every name stays in proportion.
- **Natural, lopsided clouds.** Each cloud has one big puff set off-centre,
  puffs of uneven size and height, a gently lumpy base and different ends.
  `cloud_style` picks a different random cloud. The name always keeps at least
  1 mm of cloud around it (tested over 500 name, style and font combinations).
- **The name is a separate print.** It drops into a shallow pocket in the cloud
  and is glued in, standing slightly proud of the surface. Print it in a
  different colour without needing an AMS.
- **One file, no extra files.** Everything is in `cloud_name_keyring.scad`.

## Autodesk Fusion version

`fusion/CloudNameKeyring/` is a Fusion Python script that does the same thing with any font installed on your computer (it measures the real text, so no width tables). See `fusion/FUSION-STEPS.txt`.

## Settings

| Group | Setting | What it does |
| --- | --- | --- |
| Name | `name`, `font`, `letter_size` | Text, one of 18 Google Fonts, size in mm. The whole cloud scales with `letter_size`. Sacramento, Licorice and Send Flowers look like Mint Lemon Signature. Delicious Handrawn, Amatic SC and Sue Ellen Francisco look like Mint Lemon Serif. |
| | `letter_spacing`, `letter_bolden` | Spacing, and extra chunkiness. Thin fonts already get a little extra automatically. |
| | `custom_font`, `unknown_font_width` | Type any font name; set the average letter width for fonts not in the list (scripts about 0.4, chunky about 0.6). |
| Cloud | `cloud_thickness` | Body thickness (default 4 mm). |
| | `bump_size`, `bump_density` | How big the puffs are and how many there are. |
| | `cloud_padding` | Space between the name and the edge. |
| | `natural` | How lopsided and natural the cloud is: 0 is neat and even, 1 is wild (default 0.75). |
| | `cloud_style` | Change the number (1 to 50) to get a differently shaped cloud. |
| | `flip_cloud` | Mirror the cloud shape left to right. The name and hole stay where they are. |
| | `length_adjust` | Fine-tune the length if a name looks tight or loose. |
| | `edge_round` | Rounded top edge. |
| Name inlay | `pocket_depth` | How deep the name sits in the cloud (default 1 mm). |
| | `letter_thickness` | Total letter height (default 2.2 mm, so 1.2 mm stands proud). |
| | `fit_clearance` | Gap per side so the letters drop in (default 0.15 mm). |
| | `one_piece_name` | Joins the letters on a thin outline so the name is a single piece (no loose i-dots). |
| Keyring hole | `hole_side`, `hole_diameter`, `hole_wall` | Left, right or none. |
| Output | `part` | `both` (cloud and letters side by side), `cloud`, `letters`, or `assembled` (preview only). |

## Upload to MakerWorld

1. On MakerWorld choose **Upload**, then the **Parametric Model Maker** option,
   and upload `cloud_name_keyring.scad`.
2. Use `images/cover.png` as the cover image.
3. Leave `part = both` as the default so buyers get the cloud and the name on
   one plate. In the Customizer preview, check that the font you pick renders
   (all 12 are standard Google Fonts).

The `// [ ... ]` comments after each setting become sliders and drop-downs in
MakerWorld's Customizer. `/* [Group] */` headings become the setting tabs.

## Printing

- Print both parts flat side down. No supports needed.
- 0.2 mm layers, 2 to 3 walls and 15% infill are fine.
- If the letters are tight, raise `fit_clearance` to 0.2 or 0.25. If they're
  loose, lower it.
- Glue with a small dot of superglue (CA) in the pocket, then press the letters in.
  The pocket shows where every letter goes, including i-dots.

## How the length works

MakerWorld's OpenSCAD (2021.01) cannot measure text. The file contains a table
of each font's character widths (`FONT_WIDTHS`), so it adds up the widths of
the letters in the name. The estimate is within 1 to 2 mm across all 12 fonts.
The cloud also always covers the real letters, so the name can never hang off
the edge. To add a font, put its `.ttf` in a folder, add it to
`tools/make_width_table.py`, and paste the output over the table.

`out/` has example STLs for "Olivia".

## Using your own fonts (desktop OpenSCAD)

`cloud_name_keyring_mint_lemon.scad` is a desktop copy. It loads the six free
look-alike fonts from the `fonts` folder (included, SIL Open Font License, see
the `OFL-*.txt` files) and your Mint Lemon fonts, which go in the same folder
as the `.scad` file. The `use <...>` lines at the top load them without
installing anything. For any other font, add
a `use <YourFont.ttf>` line and type the font's name in `custom_font`. Keep that
copy on your computer: MakerWorld can't use fonts you supply, and font files
must not be shared or uploaded.
