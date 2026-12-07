import json, os, sys, math
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import clean, weapons as wp
from detect import frames
spec, fr = frames()
OV = {("attack_1", 1): ((72.5, 63.0), 31), ("attack_2", 1): ((78.5, 47.5), -42), ("heavy", 4): ((72.5, 64.5), 72)}
rows = []
for wid in ["rapier", "cleaver", "flail"]:
    for an in ["attack_1", "attack_2", "attack_3", "heavy"]:
        row = []
        for i, f in enumerate(fr[an]):
            bare, comp, sm = clean.strip_weapon(f, keep_smear=(wid != "rapier"))
            if (an, i) in OV:
                hand, ang = OV[(an, i)]
            else:
                hand, ang, _ = clean.geometry(f, comp)
            L = wp.Layer()
            if wid == "rapier":
                wp.rapier(L, hand, ang)
            elif wid == "cleaver":
                wp.cleaver(L, hand, ang)
            else:
                a = math.radians(ang + 25)
                wp.flail(L, hand, ang, (hand[0] + math.cos(a) * 18, hand[1] + math.sin(a) * 18))
            img, m = wp.render(L, flash=(an == "heavy" and i == 2))
            row.append(wp.composite(bare, img, m))
        rows.append(row)
Z = 3
Wd = 8 * 128 * Z
sheet = Image.new("RGBA", (Wd, len(rows) * 80 * Z), (40, 36, 44, 255))
for j, r in enumerate(rows):
    for i, f in enumerate(r):
        im = Image.fromarray(f).resize((128 * Z, 80 * Z), Image.NEAREST)
        sheet.alpha_composite(im, (i * 128 * Z, j * 80 * Z))
sheet.save(sys.argv[1])
