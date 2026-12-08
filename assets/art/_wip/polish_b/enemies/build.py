"""Build step for the polish B enemy sheets (lane 6B): Dice Imp, Card Knight,
Cinder Guest.

Each rig module exposes SPEC (cell, anchor, ramp, prefix, act, timing) and
frames() -> {anim: [PIL images]}. build(id) writes the strips and sprite.json
to assets/art/sprites/<id>/ and the evidence (contact sheets at 1x and 4x on
the act's room backdrop, a 4x GIF per animation, check.md) to
production/qa/evidence/polish-b/p6-art/enemies/<id>/.

Run: python3 assets/art/_wip/polish_b/enemies/build.py dice_imp card_knight cinder_guest
Reuses the Acts 2 and 3 lane's pix.py (palette, canvas, renderer) and rig.py.
"""
from __future__ import annotations

import importlib
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "art", "_wip", "acts23"))
sys.path.insert(0, HERE)
import pix  # noqa: E402

SPRITES = os.path.join(ROOT, "assets", "art", "sprites")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "polish-b", "p6-art", "enemies")
ORDER = ["idle", "move", "windup", "attack", "hurt", "death"]
# Room tints the in-game plane puts behind each act's enemies (wall, floor lip).
BACK = {1: ("act1", "N3", "W6"), 3: ("act3", "V1", "V6")}


def backdrop(act: int, size) -> Image.Image:
    """A crop of the act's mid parallax layer, darkened as in a room, tiled
    to size, so the sheet shows the sprite on what it will stand on."""
    name, wall, _lip = BACK[act]
    path = os.path.join(ROOT, "assets", "art", "backgrounds", name, "mid.png")
    out = Image.new("RGBA", size, pix.RGB[wall] + (255,))
    if os.path.exists(path):
        mid = Image.open(path).convert("RGBA")
        shade = Image.new("RGBA", mid.size, (0, 0, 0, 51))  # parallax.mid_shade 0.8
        base = Image.new("RGBA", mid.size, pix.RGB[wall] + (255,))
        base.alpha_composite(mid)
        base.alpha_composite(shade)
        for x in range(0, size[0], base.width):
            for y in range(0, size[1], base.height):
                out.paste(base, (x, y))
    return out


def build(eid: str) -> dict:
    mod = importlib.import_module(eid)
    spec = mod.SPEC
    anims = mod.frames()
    cw, ch = spec["cell"]
    timing = spec["timing"]
    out_dir = os.path.join(SPRITES, eid)
    ev_dir = os.path.join(EVID, eid)
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(ev_dir, exist_ok=True)
    js = {"cell": [cw, ch], "anchor": spec["anchor"], "anims": {}}
    strips = {}
    names = [a for a in ORDER if a in anims] + [a for a in anims if a not in ORDER]
    keep = set()
    for a in names:
        frs = anims[a]
        base = a.split("_")[0]
        ms, loop = timing.get(a, timing[base])
        assert len(ms) == len(frs), (eid, a, len(ms), len(frs))
        for f in frs:
            assert f.size == (cw, ch), (eid, a, f.size)
        st = pix.strip(frs)
        fname = "%s_%s_strip%02d.png" % (spec["prefix"], a.replace("_", "-"), len(frs))
        st.save(os.path.join(out_dir, fname))
        keep.add(fname)
        strips[a] = (st, frs, ms)
        js["anims"][a] = {"file": fname, "frames": len(frs), "fps": pix.fps_for(ms), "loop": loop, "frame_ms": ms}
    for old in os.listdir(out_dir):
        if old.endswith(".png") and old not in keep:
            os.remove(os.path.join(out_dir, old))
            if os.path.exists(os.path.join(out_dir, old + ".import")):
                os.remove(os.path.join(out_dir, old + ".import"))
    target = "sprite.json" if spec.get("ship", True) else "sprite.pending.json"
    with open(os.path.join(out_dir, target), "w") as fh:
        json.dump(js, fh, indent=2)
        fh.write("\n")
    evidence(eid, spec, strips, ev_dir)
    return js


def evidence(eid, spec, strips, ev_dir):
    cw, ch = spec["cell"]
    act = spec.get("act", 3)
    rows = list(strips)
    maxf = max(len(strips[a][1]) for a in rows)
    lab = 0
    for scale in (1, 4):
        W = maxf * cw
        H = len(rows) * ch
        sheet = backdrop(act, (W, H))
        d = ImageDraw.Draw(sheet)
        lip = pix.RGB[BACK[act][2]]
        for r, a in enumerate(rows):
            y = r * ch + spec["anchor"][1] + 1
            # the floor the sprite stands on: lit lip, then the plane
            d.rectangle([0, y, W, (r + 1) * ch], fill=pix.RGB["N2"])
            d.line([(0, y), (W, y)], fill=lip)
            sheet.alpha_composite(strips[a][0], (0, r * ch))
        if scale > 1:
            sheet = sheet.resize((W * scale, H * scale), Image.NEAREST)
            d = ImageDraw.Draw(sheet)
            for r, a in enumerate(rows):
                d.text((3, r * ch * scale + 2), a, fill=pix.RGB["N7"])
        sheet.save(os.path.join(ev_dir, "contact_%dx.png" % scale))
    for a in rows:
        st, frs, ms = strips[a]
        imgs = []
        for f in frs:
            b = backdrop(act, (cw, ch))
            b.alpha_composite(f)
            imgs.append(b.resize((cw * 4, ch * 4), Image.NEAREST).convert("RGB"))
        imgs[0].save(os.path.join(ev_dir, "%s_4x.gif" % a), save_all=True, append_images=imgs[1:], duration=ms, loop=0)
    lines = ["# %s: strip observations" % eid, "",
             "| anim | frame | height px | bottom row | off-palette | semi-alpha | 1 px clusters |", "|:-|-:|-:|-:|-:|-:|-:|"]
    ok = pix.allowed(spec.get("ramp"))
    for a in rows:
        for i, f in enumerate(strips[a][1]):
            arr = np.array(f)
            al = arr[..., 3]
            semi = int(((al > 0) & (al < 255)).sum())
            op = al == 255
            cols = {tuple(c) for c in arr[op][:, :3].tolist()}
            off = sum(int((np.all(arr[..., :3] == c, axis=-1) & op).sum()) for c in cols if c not in ok)
            ys = np.where(op.any(axis=1))[0]
            hgt = int(ys[-1] - ys[0] + 1) if len(ys) else 0
            bottom = int(ys[-1]) if len(ys) else -1
            lines.append("| %s | %d | %d | %d | %d | %d | %d |" % (a, i, hgt, bottom, off, semi, count_singles(arr)))
    with open(os.path.join(ev_dir, "check.md"), "w") as fh:
        fh.write("\n".join(lines) + "\n")


def count_singles(arr):
    from scipy import ndimage as ndi
    op = arr[..., 3] == 255
    rgb = arr[..., :3].astype(np.int32)
    key = (rgb[..., 0] << 16) | (rgb[..., 1] << 8) | rgb[..., 2]
    n = 0
    for k in np.unique(key[op]):
        if k == 0x0E0A12:
            continue
        lab, cnt = ndi.label(op & (key == k), structure=np.ones((3, 3)))
        if cnt:
            sizes = ndi.sum(np.ones_like(lab), lab, range(1, cnt + 1))
            n += int((np.array(sizes) == 1).sum())
    return n


if __name__ == "__main__":
    for e in sys.argv[1:]:
        build(e)
        print("built", e)
