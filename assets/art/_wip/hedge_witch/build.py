"""Builds the Hedge Witch strips and sprite.json into
assets/art/sprites/hedge_witch/ (same schema, cell, anchor, counts and
frame_ms as the Newcomer), plus raw evidence in
production/qa/evidence/art/veteran/hedge_witch/.

Usage: python3 build.py [--evidence-only]
"""
from __future__ import annotations

import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import anims  # noqa: E402
import witch  # noqa: E402
from witch import pix  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "art", "sprites", "hedge_witch")
NEWCOMER = os.path.join(ROOT, "assets", "art", "sprites", "newcomer", "sprite.json")
ORDER = ["idle", "run", "jump", "fall", "land", "double_jump", "air_dash", "roll", "attack_1", "attack_2",
         "attack_3", "heavy", "cast", "hurt", "death"]


def to_floor(img: Image.Image, row: int = 79) -> Image.Image:
    """Moves a frame vertically so its lowest opaque row is `row`."""
    a = np.array(img)[..., 3] > 0
    ys = np.where(a.any(axis=1))[0]
    if not len(ys):
        return img
    d = row - int(ys[-1])
    if d == 0:
        return img
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img, (0, d))
    return out


PROTECT = {pix.RGB[k] for k in ("N1", "F5", "F6", "N8", "A3")}


def merge_singles(img: Image.Image) -> Image.Image:
    """Art bible 8.2 (no orphan pixels): a pixel whose colour appears in
    none of its 8 neighbours takes the most common colour among its 4
    opaque, non-Ink neighbours. Ink, lantern light and spell sparks are
    left alone."""
    a = np.array(img)
    h, w = a.shape[:2]
    out = a.copy()
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if a[y, x, 3] == 0:
                continue
            col = tuple(int(v) for v in a[y, x, :3])
            if col in PROTECT:
                continue
            same = False
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if (dx or dy) and a[y + dy, x + dx, 3] and tuple(int(v) for v in a[y + dy, x + dx, :3]) == col:
                        same = True
            if same:
                continue
            votes = {}
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = a[y + dy, x + dx]
                qc = tuple(int(v) for v in q[:3])
                if q[3] and qc != pix.RGB["N1"]:
                    votes[qc] = votes.get(qc, 0) + 1
            if votes:
                out[y, x, :3] = max(votes, key=votes.get)
    return Image.fromarray(out, "RGBA")


def frames():
    res = {}
    for a in ORDER:
        imgs = anims.render_all(a)
        # every frame rests on the anchor row, as the Newcomer's do
        imgs = [merge_singles(to_floor(im)) for im in imgs]
        res[a] = imgs
    return res


def build():
    ref = json.load(open(NEWCOMER))
    os.makedirs(OUT, exist_ok=True)
    js = {"cell": [128, 80], "anchor": [64, 79], "anims": {}}
    all_frames = frames()
    for a in ORDER:
        imgs = all_frames[a]
        ms, loop = anims.TIMING[a]
        r = ref["anims"][a]
        assert len(imgs) == r["frames"] == len(ms), a
        assert ms == r["frame_ms"] and loop == r["loop"], a
        label = anims.FILES.get(a, a.replace("_", "-"))
        fname = "char_hedge-witch_%s_strip%02d.png" % (label, len(imgs))
        pix.strip(imgs).save(os.path.join(OUT, fname))
        js["anims"][a] = {"file": fname, "frames": len(imgs), "fps": r["fps"], "loop": loop, "frame_ms": ms}
    with open(os.path.join(OUT, "sprite.json"), "w") as fh:
        json.dump(js, fh, indent=2)
        fh.write("\n")
    return js, all_frames


if __name__ == "__main__":
    js, _ = build()
    for a, v in js["anims"].items():
        print(a, v["file"], v["frames"])
