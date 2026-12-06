"""Work previews: render spec keys from the spec files at 8x on Soot, with
1x and 3x copies on Soot, Dark oak and Parchment, plus census notes.
Usage: prev.py out.png key [key ...]   (keys like relic/hals_lantern or
hud/hals_lantern for the 16 px map)."""
import sys, os, glob
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(__file__))
from pix import render
from build import load
from census import census
SPEC_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "specs")
SOOT, OAK, PARCH = (0x1C, 0x16, 0x22, 255), (0x5C, 0x33, 0x24, 255), (0xF2, 0xCF, 0x8C, 255)


def all_specs():
    specs = {}
    for f in sorted(glob.glob(os.path.join(SPEC_DIR, "*.py"))):
        b = os.path.basename(f)
        if b in ("test_specs.py", "fix16.py"):
            continue
        for k, v in load(f).items():
            if b == "hud16.py":
                specs["hud/" + k.split("/")[1]] = dict(v, size=16)
            else:
                specs[k] = v
    return specs


def tile(img, keyname, S=8):
    n = img.shape[0]
    pil = Image.fromarray(img)
    W = n * S + 8 + n * 3 * 3 + 40
    H = max(n * S, n * 3 + n + 40) + 30
    t = Image.new("RGBA", (W, H), (40, 40, 40, 255))
    big = Image.new("RGBA", (n * S, n * S), SOOT)
    big.alpha_composite(pil.resize((n * S, n * S), Image.NEAREST))
    t.alpha_composite(big, (0, 0))
    x0 = n * S + 8
    for i, bg in enumerate((SOOT, OAK, PARCH)):
        b = Image.new("RGBA", (n * 3 + 4, n * 3 + 4), bg)
        b.alpha_composite(pil.resize((n * 3, n * 3), Image.NEAREST), (2, 2))
        t.alpha_composite(b, (x0 + i * (n * 3 + 6), 0))
        b1 = Image.new("RGBA", (n + 4, n + 4), bg)
        b1.alpha_composite(pil, (2, 2))
        t.alpha_composite(b1, (x0 + i * (n + 6), n * 3 + 8))
    c = census(img)
    d = ImageDraw.Draw(t)
    d.text((2, n * S + 2), "%s  col=%d trio=%s f3=%d edge=%d specks=%d" % (keyname, c["colours"], "Y" if c["trio"] else "n", c["f3"], len(c["edge"]), c["specks"]), fill=(255, 255, 255, 255))
    return t


def main(out, keys, S=8, extra=()):
    specs = all_specs()
    for f in extra:
        for k, v in load(f).items():
            specs[("hud/" + k.split("/")[1]) if os.path.basename(f).startswith("hud") else k] = dict(v, size=16) if os.path.basename(f).startswith("hud") else v
    tiles = []
    for k in keys:
        if k not in specs:
            print("missing", k); continue
        tiles.append(tile(render(specs[k]), k, S))
    cols = 3 if tiles and tiles[0].width < 500 else 2
    W = max(t.width for t in tiles) + 6
    H = max(t.height for t in tiles) + 6
    rows = (len(tiles) + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * W, rows * H), (20, 20, 20, 255))
    for i, t in enumerate(tiles):
        sheet.alpha_composite(t, ((i % cols) * W, (i // cols) * H))
    sheet.save(out)


if __name__ == "__main__":
    S = 8
    args = sys.argv[1:]
    if args and args[0].startswith("-s"):
        S = int(args[0][2:]); args = args[1:]
    extra = [a for a in args[1:] if a.endswith(".py")]
    keys = [a for a in args[1:] if not a.endswith(".py")]
    main(args[0], keys, S, extra)
