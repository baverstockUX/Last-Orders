"""Renders weapons_veteran.py with the icon lane's renderer
(assets/art/icons/_wip/scripts/pix.py, read only) into
assets/art/icons/weapons/ and writes evidence to
production/qa/evidence/art/veteran/icons/. Usage: python3 build_icons.py [--preview-only]"""
import importlib.util
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "art", "icons", "_wip", "scripts"))
from pix import render, check  # noqa: E402
from common import HEX, rgb  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "icons", "weapons")
EV = os.path.join(ROOT, "production", "qa", "evidence", "art", "veteran", "icons")


def load():
    spec = importlib.util.spec_from_file_location("weapons_veteran", os.path.join(HERE, "weapons_veteran.py"))
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m.SPECS


def main(preview_only=False):
    os.makedirs(EV, exist_ok=True)
    specs = load()
    imgs = {}
    lines = ["# Veteran weapon icons: observations (not verdicts)", "",
             "| file | size | off-palette px | partial alpha px | ramps | colours |", "|:-|:-|-:|-:|:-|-:|"]
    for key, spec in specs.items():
        kind, id_ = key.split("/")
        im = render(spec)
        name = "icon_%s-%s_24x24.png" % (kind, id_.replace("_", "-"))
        imgs[name] = im
        if not preview_only:
            Image.fromarray(im, "RGBA").save(os.path.join(OUT, name))
        ck = check(im)
        cols = len({tuple(p[:3]) for p in im.reshape(-1, 4) if p[3]})
        lines.append("| %s | %dx%d | %d | %d | %s | %d |" % (name, im.shape[1], im.shape[0], ck["off"], ck["alpha_bad"],
                                                            ",".join(sorted(ck["ramps"])) or "master only", cols))
    # lineup: existing weapon icons then the new ones, on three grounds, 1x and 8x
    names = ["icon_weapon-%s_24x24.png" % n for n in ("shortsword", "warhammer", "twin-daggers", "spear", "oak-staff")]
    row = [np.array(Image.open(os.path.join(OUT, n)).convert("RGBA")) for n in names] + list(imgs.values())
    grounds = [rgb(HEX["N3"]), rgb(HEX["W1"]), rgb(HEX["N2"])]
    for k in (1, 8):
        W = len(row) * 28 * k
        sheet = Image.new("RGBA", (W, len(grounds) * 28 * k), (0, 0, 0, 255))
        for gi, g in enumerate(grounds):
            ImageDraw.Draw(sheet).rectangle([0, gi * 28 * k, W, (gi + 1) * 28 * k], fill=tuple(g) + (255,))
            for i, im in enumerate(row):
                p = Image.fromarray(im, "RGBA").resize((24 * k, 24 * k), Image.NEAREST)
                sheet.alpha_composite(p, (i * 28 * k + 2 * k, gi * 28 * k + 2 * k))
        sheet.save(os.path.join(EV, "weapons_lineup_%dx.png" % k))
    for name, im in imgs.items():
        b = Image.new("RGBA", (24, 24), tuple(rgb(HEX["N3"])) + (255,))
        b.alpha_composite(Image.fromarray(im, "RGBA"))
        b.resize((96, 96), Image.NEAREST).save(os.path.join(EV, name.replace(".png", "_4x.png")))
    # round 2 (critic B): the eight weapon icons on the shipped card frames
    # at 1x and 3x, and the three new ones at 12x
    frames = [os.path.join(ROOT, "assets", "art", "ui", "frames", "ui_card-%s_normal_56x56.png" % k) for k in ("common", "oak")]
    for k in (1, 3):
        sheet = Image.new("RGBA", (len(row) * 60 * k, len(frames) * 60 * k), tuple(rgb(HEX["N2"])) + (255,))
        for fi, fp in enumerate(frames):
            card = Image.open(fp).convert("RGBA")
            for i, im in enumerate(row):
                c = card.copy()
                c.alpha_composite(Image.fromarray(im, "RGBA"), (16, 16))
                sheet.alpha_composite(c.resize((56 * k, 56 * k), Image.NEAREST), (i * 60 * k + 2 * k, fi * 60 * k + 2 * k))
        sheet.save(os.path.join(EV, "weapons_cards_%dx.png" % k))
    big = Image.new("RGBA", (len(imgs) * 26 * 12, 26 * 12), tuple(rgb(HEX["N3"])) + (255,))
    for i, im in enumerate(imgs.values()):
        big.alpha_composite(Image.fromarray(im, "RGBA").resize((288, 288), Image.NEAREST), (i * 312 + 12, 12))
    big.save(os.path.join(EV, "weapons_new_12x.png"))
    # the art rules of tests/unit/icons/icon_art_rules_test.gd, mirrored
    ink, trio, ember = HEX["N1"], {HEX["F5"], HEX["F6"], HEX["N8"]}, HEX["F3"]
    lines += ["", "Art rules (mirror of icon_art_rules_test.gd; observations):", "",
              "| file | colours with Ink (cap 10) | non-Ink px on the canvas edge | Gold + Spark + Candle | Ember red px |",
              "|:-|-:|-:|:-|-:|"]
    for name, im in imgs.items():
        hexes = ["%02X%02X%02X" % tuple(int(v) for v in p[:3]) for p in im.reshape(-1, 4) if p[3]]
        n = im.shape[0]
        edge = sum(1 for y in range(n) for x in range(n) if (x in (0, n - 1) or y in (0, n - 1)) and im[y, x, 3]
                   and "%02X%02X%02X" % tuple(int(v) for v in im[y, x, :3]) != ink)
        lines.append("| %s | %d | %d | %s | %d |" % (name, len(set(hexes)), edge, "yes" if trio <= set(hexes) else "no",
                                                    hexes.count(ember)))
    with open(os.path.join(EV, "check.md"), "w") as fh:
        fh.write("\n".join(lines) + "\n")
    print("\n".join(lines))


if __name__ == "__main__":
    main("--preview-only" in sys.argv)
