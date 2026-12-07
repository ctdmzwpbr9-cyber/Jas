"""Build the per-font character width table used by cloud_name_keyring.scad.

OpenSCAD 2021 (which MakerWorld's Parametric Model Maker runs) cannot measure
text, so the .scad file estimates the name's length from each glyph's advance
width. This script reads those widths from the font files and prints the SCAD
table. Paste its output over the FONT_WIDTHS block in the .scad file.

    pip install fonttools
    python3 make_width_table.py ~/.fonts   # folder holding the .ttf files
"""
import os
import sys

from fontTools.ttLib import TTFont

# OpenSCAD font name -> file name in the font folder
FONTS = [
    ("Lilita One", "Lilita_One.ttf"),
    ("Titan One", "Titan_One.ttf"),
    ("Fredoka:style=SemiBold", "Fredoka_wght_600.ttf"),
    ("Baloo 2:style=Bold", "Baloo_2_wght_700.ttf"),
    ("Chewy", "Chewy.ttf"),
    ("Bubblegum Sans", "Bubblegum_Sans.ttf"),
    ("Luckiest Guy", "Luckiest_Guy.ttf"),
    ("Sniglet:style=ExtraBold", "Sniglet_wght_800.ttf"),
    ("DynaPuff:style=SemiBold", "DynaPuff_wght_600.ttf"),
    ("Pacifico", "Pacifico.ttf"),
    ("Poppins:style=Bold", "Poppins_wght_700.ttf"),
    ("Comfortaa:style=Bold", "Comfortaa_wght_700.ttf"),
    # look-alikes for the Mint Lemon font duo
    ("Sacramento", "Sacramento.ttf"),
    ("Licorice", "Licorice.ttf"),
    ("Send Flowers", "Send_Flowers.ttf"),
    ("Delicious Handrawn", "Delicious_Handrawn.ttf"),
    ("Amatic SC:style=Bold", "Amatic_SC_wght_700.ttf"),
    ("Sue Ellen Francisco", "Sue_Ellen_Francisco.ttf"),
]

CHARS = ("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
         " &'-.!?ÄÖÜäöüÉéÈèÀàÇçÑñ")


def main(folder):
    print("FONT_CHARS = \"%s\";" % CHARS.replace('"', '\\"'))
    print("FONT_WIDTHS = [")
    for name, fn in FONTS:
        font = TTFont(os.path.join(folder, fn))
        upm = font["head"].unitsPerEm
        cmap = font.getBestCmap()
        hmtx = font["hmtx"]
        widths = []
        for ch in CHARS:
            g = cmap.get(ord(ch))
            widths.append(round(hmtx[g][0] / upm, 3) if g else 0.6)
        print('  ["%s", [%s]],' % (name, ",".join("%g" % w for w in widths)))
    print("];")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/.fonts"))
