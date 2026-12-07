"""Shared build step for the Acts 2 and 3 enemy sprites.

Each enemy module (enemies/<id>.py) exposes SPEC (cell, anchor, tier, ramp,
file prefix) and frames() -> {anim: [PIL images]}. build(id) writes the strips
and sprite.json to assets/art/sprites/<id>/ and the evidence to
production/qa/evidence/art/acts23/<id>/ (contact sheets at 1x and 4x, a 4x
GIF per animation at the frame_ms timings, strip_check-style numbers).
"""
from __future__ import annotations

import importlib
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, HERE)
import pix  # noqa: E402

SPRITES = os.path.join(ROOT, "assets", "art", "sprites")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "art", "acts23", "round2")

TIMING = {
    "normal": {
        "idle": ([150] * 4, True), "move": ([100] * 6, True), "windup": ([60, 100, 100, 300], False),
        "attack": ([70, 70, 80, 80], False), "hurt": ([80, 80], False), "death": ([80] * 6 + [400], False),
    },
    "boss": {
        "idle": ([120] * 8, True), "move": ([100] * 6, True), "windup": ([60, 120, 140, 300], False),
        "attack": ([70, 70, 80, 120], False), "hurt": ([80, 80], False), "death": ([80] * 7 + [500], False),
    },
}
ORDER = ["idle", "move", "windup", "attack", "hurt", "death"]


def build(eid: str, only_evidence: bool = False) -> dict:
    mod = importlib.import_module("enemies." + eid)
    spec = mod.SPEC
    anims = mod.frames()
    cw, ch = spec["cell"]
    tier = spec.get("tier", "normal")
    timing = dict(TIMING["boss" if tier == "boss" else "normal"])
    timing.update(spec.get("timing", {}))
    out_dir = os.path.join(SPRITES, eid)
    ev_dir = os.path.join(EVID, eid)
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(ev_dir, exist_ok=True)
    js = {"cell": [cw, ch], "anchor": spec["anchor"], "anims": {}}
    strips = {}
    names = list(ORDER) + [a for a in anims if a not in ORDER]
    for a in names:
        if a not in anims:
            continue
        frs = anims[a]
        if spec.get("ground") and a != "death":
            frs = [shift_down(f, ground_offset(anims, spec)) for f in frs]
        ms, loop = timing.get(a, ([100] * len(frs), True))
        assert len(ms) == len(frs), (eid, a, len(ms), len(frs))
        for f in frs:
            assert f.size == (cw, ch), (eid, a, f.size)
        st = pix.strip(frs)
        fname = "%s_%s_strip%02d.png" % (spec["prefix"], a.replace("_", "-"), len(frs))
        if not only_evidence:
            st.save(os.path.join(out_dir, fname))
        strips[a] = (st, frs, ms)
        js["anims"][a] = {"file": fname, "frames": len(frs), "fps": pix.fps_for(ms), "loop": loop, "frame_ms": ms}
    if not only_evidence:
        with open(os.path.join(out_dir, "sprite.json"), "w") as fh:
            json.dump(js, fh, indent=2)
            fh.write("\n")
    evidence(eid, spec, strips, ev_dir)
    return js


def ground_offset(anims, spec):
    """Rows to move every non-death frame down so the idle pose stands on
    its anchor row (the lowest opaque row of idle frame 0 = anchor y)."""
    arr = np.array(anims["idle"][0])
    ys = np.where((arr[..., 3] == 255).any(axis=1))[0]
    return max(0, int(spec["anchor"][1]) - int(ys[-1])) if len(ys) else 0


def shift_down(img, n):
    if n <= 0:
        return img
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img.crop((0, 0, img.width, img.height - n)), (0, n))
    return out


def _bg(size, key="N3"):
    return Image.new("RGBA", size, pix.RGB[key] + (255,))


def evidence(eid, spec, strips, ev_dir):
    cw, ch = spec["cell"]
    rows = [a for a in ORDER if a in strips] + [a for a in strips if a not in ORDER]
    maxf = max(len(strips[a][1]) for a in rows)
    lab = 70
    for scale in (1, 4):
        W = lab + maxf * cw * scale
        H = len(rows) * ch * scale
        sheet = _bg((W, H))
        d = ImageDraw.Draw(sheet)
        for r, a in enumerate(rows):
            st = strips[a][0]
            big = st.resize((st.width * scale, st.height * scale), Image.NEAREST)
            sheet.alpha_composite(big, (lab, r * ch * scale))
            d.text((4, r * ch * scale + 4), a, fill=pix.RGB["N7"])
            for i in range(len(strips[a][1]) + 1):
                x = lab + i * cw * scale
                d.line([(x, r * ch * scale), (x, (r + 1) * ch * scale - 1)], fill=pix.RGB["N4"])
            # baseline guide
            y = r * ch * scale + (spec["anchor"][1] + 1) * scale
            d.line([(lab, y), (W, y)], fill=pix.RGB["N4"])
        sheet.save(os.path.join(ev_dir, "contact_%dx.png" % scale))
    for a in rows:
        st, frs, ms = strips[a]
        imgs = []
        for f in frs:
            b = _bg((cw * 4, ch * 4))
            b.alpha_composite(f.resize((cw * 4, ch * 4), Image.NEAREST))
            imgs.append(b.convert("RGB"))
        imgs[0].save(os.path.join(ev_dir, "%s_4x.gif" % a), save_all=True, append_images=imgs[1:], duration=ms, loop=0)
    # numbers
    lines = ["# %s: strip observations" % eid, "", "| anim | frame | height px | bottom row | off-palette | semi-alpha | 1 px clusters |", "|:-|-:|-:|-:|-:|-:|-:|"]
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
            singles = count_singles(arr)
            lines.append("| %s | %d | %d | %d | %d | %d | %d |" % (a, i, hgt, bottom, off, semi, singles))
    with open(os.path.join(ev_dir, "check.md"), "w") as fh:
        fh.write("\n".join(lines) + "\n")


def count_singles(arr):
    from scipy import ndimage as ndi
    op = arr[..., 3] == 255
    rgb = arr[..., :3].astype(np.int32)
    key = (rgb[..., 0] << 16) | (rgb[..., 1] << 8) | rgb[..., 2]
    ink = 0x0E0A12
    n = 0
    for k in np.unique(key[op]):
        if k == ink:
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
