"""Palette and pixel check for the prologue set (observations, not verdicts):
size, alpha values, off-palette pixels (master 32 plus H), accent ramps
used, the d20 trio (F5, F6 and N8 together), isolated single pixels."""
import os, sys, glob
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pal import census, isolated, isolated_wrap

TILE = ("bg_prologue-road-near_640x64.png", "bg_prologue-road-near-wet_640x64.png", "fg_prologue-grass_640x48.png",
        "fg_prologue-grass-wet_640x48.png", "bg_prologue-road-far_640x120.png", "bg_prologue-road-far-wet_640x120.png")


def check(path):
    a = np.asarray(Image.open(path).convert("RGBA"))
    name = os.path.basename(path)
    al = set(np.unique(a[..., 3]).tolist())
    c, off = census(a)
    ramps = sorted({k[0] for k in c if k[0] in "HMTV"})
    trio = all(k in c for k in ("F5", "F6", "N8"))
    iso = (isolated_wrap(a) if name in TILE else isolated(a)).sum()
    line = "%-52s %4dx%-4d alpha %-10s off-palette %d  accent %-4s trio %-5s orphans %d  colours %d" % (
        name, a.shape[1], a.shape[0], "binary" if al <= {0, 255} else str(sorted(al)), off,
        ",".join(ramps) or "-", trio, iso, len(c))
    if name in TILE:
        seam = int(np.any(a[:, 0] != a[:, -1], -1).sum())
        inner = np.mean([np.any(a[:, x] != a[:, x + 1], -1).sum() for x in range(a.shape[1] - 1)])
        line += "  wrap seam: %d rows change across it (mean between neighbouring columns %.1f)" % (seam, inner)
    return line, c


if __name__ == "__main__":
    files = sys.argv[1:] or sorted(glob.glob(os.path.join(os.path.dirname(__file__), "..", "..", "..", "scenes", "prologue", "*.png")))
    for f in files:
        print(check(f)[0])
