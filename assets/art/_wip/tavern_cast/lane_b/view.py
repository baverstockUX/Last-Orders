#!/usr/bin/env python3
"""Working view: cells (96 x 80 PNGs, or strip:frame) side by side at a
zoom on Umbra N3, with Tobin's idle frame 0 and the Newcomer for scale.
view.py OUT ZOOM CELL [CELL ...]   (CELL = path or path@frame)"""
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "../../../../.."))
N3 = (0x2E, 0x25, 0x36, 255)


def cell(spec, cw=96):
    path, _, fr = spec.partition("@")
    im = Image.open(path).convert("RGBA")
    if im.width > cw or fr:
        i = int(fr or 0)
        im = im.crop((i * cw, 0, i * cw + cw, im.height))
    return im


def tobin():
    return cell(os.path.join(ROOT, "assets/art/sprites/lute_player/patron_lute-player_idle-play_strip08.png") + "@0")


def newcomer():
    im = Image.open(os.path.join(ROOT, "assets/art/sprites/newcomer/char_newcomer_idle_strip06.png")).convert("RGBA")
    return im.crop((16, 0, 112, 80))


if __name__ == "__main__":
    out, z = sys.argv[1], int(sys.argv[2])
    cells = [newcomer(), tobin()] + [cell(s) for s in sys.argv[3:]]
    crop = (20, 18, 76, 80)
    w, h = crop[2] - crop[0], crop[3] - crop[1]
    sheet = Image.new("RGBA", (len(cells) * (w * z + 4), h * z + 4 + h * 2 + 4), (0x1C, 0x16, 0x22, 255))
    for i, c in enumerate(cells):
        b = Image.new("RGBA", (w, h), N3)
        b.alpha_composite(c.crop(crop))
        sheet.paste(b.resize((w * z, h * z), Image.NEAREST), (i * (w * z + 4), 0))
        sheet.paste(b.resize((w * 2, h * 2), Image.NEAREST), (i * (w * 2 + 4), h * z + 4))
    sheet.save(out)
