#!/usr/bin/env python3
"""Build step for the Veteran Nights enemies of Acts 1 and 2 (keg_hound,
tallow_moth, bilge_crab, bell_ringer).

Reuses the Acts 2 and 3 rig (../acts23/pix.py, ../acts23/enemies/rig.py).
Each module here (<id>.py) exposes SPEC (cell, anchor, ramp, rim, prefix,
act, glint, timing) and frames() -> {anim: [PIL images]}.

  python3 build_a12.py <id> [<id> ...]

Writes the strips and sprite.json to assets/art/sprites/<id>/ and the
evidence to production/qa/evidence/art/veteran/<id>/: every strip at 4x
nearest neighbour, a 4x contact sheet, a 4x GIF per animation at its
frame_ms, the windup glint frame at 4x with the data glint point boxed,
an in-context shot at 1x and 3x (the act's far and mid layers, the
Newcomer's idle frame 0, an existing enemy of the same act, then the new
enemy in idle, windup glint and move) and check.md (observations only:
sizes, palette, alpha, 1 px clusters).
"""
from __future__ import annotations

import importlib
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
LIB = os.path.abspath(os.path.join(HERE, "..", "acts23"))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, HERE)
sys.path.insert(1, LIB)
import pix  # noqa: E402

SPRITES = os.path.join(ROOT, "assets", "art", "sprites")
BG = os.path.join(ROOT, "assets", "art", "backgrounds")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "art", "veteran")
ORDER = ["idle", "move", "windup", "attack", "hurt", "death"]
LOOP = {"idle": True, "move": True}
FLOOR = 328
SIBLING = {1: "cellar_grunt", 2: "drowned_thrall"}


def build(eid: str) -> dict:
    mod = importlib.import_module(eid)
    spec = mod.SPEC
    anims = mod.frames()
    cw, ch = spec["cell"]
    out_dir = os.path.join(SPRITES, eid)
    ev_dir = os.path.join(EVID, eid)
    os.makedirs(out_dir, exist_ok=True)
    os.makedirs(ev_dir, exist_ok=True)
    js = {"cell": [cw, ch], "anchor": spec["anchor"], "anims": {}}
    strips = {}
    for a in ORDER:
        frs = anims[a]
        ms = spec["timing"][a]
        assert len(ms) == len(frs), (eid, a, len(ms), len(frs))
        for f in frs:
            assert f.size == (cw, ch), (eid, a, f.size)
        st = pix.strip(frs)
        fname = "%s_%s_strip%02d.png" % (spec["prefix"], a, len(frs))
        st.save(os.path.join(out_dir, fname))
        strips[a] = (st, frs, ms)
        js["anims"][a] = {"file": fname, "frames": len(frs), "fps": pix.fps_for(ms), "loop": LOOP.get(a, False),
                          "frame_ms": ms}
    with open(os.path.join(out_dir, "sprite.json"), "w") as fh:
        json.dump(js, fh, indent=2)
        fh.write("\n")
    evidence(eid, spec, strips, ev_dir)
    return js


def up(im, k):
    return im.resize((im.width * k, im.height * k), Image.NEAREST)


def on(key, im):
    b = Image.new("RGBA", im.size, pix.RGB[key] + (255,))
    b.alpha_composite(im)
    return b


def backdrop(act):
    far = Image.open(os.path.join(BG, "act%d" % act, "far.png")).convert("RGBA")
    mid = Image.open(os.path.join(BG, "act%d" % act, "mid.png")).convert("RGBA")
    out = Image.new("RGBA", far.size, (0, 0, 0, 255))
    out.alpha_composite(far)
    out.alpha_composite(mid)
    return out


def sprite_frame(eid, anim="idle", i=0):
    js = json.load(open(os.path.join(SPRITES, eid, "sprite.json")))
    cw, ch = js["cell"]
    st = Image.open(os.path.join(SPRITES, eid, js["anims"][anim]["file"])).convert("RGBA")
    return st.crop((i * cw, 0, (i + 1) * cw, ch)), js["anchor"]


def evidence(eid, spec, strips, ev_dir):
    cw, ch = spec["cell"]
    ax, ay = spec["anchor"]
    for a in ORDER:
        st, frs, ms = strips[a]
        big = up(on("N3", st), 4)
        d = ImageDraw.Draw(big)
        for i in range(1, len(frs)):
            d.line([(i * cw * 4, 0), (i * cw * 4, big.height)], fill=pix.RGB["N4"])
        big.save(os.path.join(ev_dir, "%s_strip_4x.png" % a))
        imgs = [up(on("N3", f), 4).convert("RGB") for f in frs]
        imgs[0].save(os.path.join(ev_dir, "%s_4x.gif" % a), save_all=True, append_images=imgs[1:], duration=ms, loop=0)
    maxf = max(len(strips[a][1]) for a in ORDER)
    lab = 64
    sheet = Image.new("RGBA", (lab + maxf * cw * 4, len(ORDER) * ch * 4), pix.RGB["N3"] + (255,))
    d = ImageDraw.Draw(sheet)
    for r, a in enumerate(ORDER):
        st = strips[a][0]
        sheet.alpha_composite(up(st, 4), (lab, r * ch * 4))
        d.text((4, r * ch * 4 + 4), a, fill=pix.RGB["N7"])
        for i in range(len(strips[a][1]) + 1):
            x = lab + i * cw * 4
            d.line([(x, r * ch * 4), (x, (r + 1) * ch * 4 - 1)], fill=pix.RGB["N4"])
    sheet.save(os.path.join(ev_dir, "contact_4x.png"))
    gx, gy = spec["glint"]
    f = up(on("N3", strips["windup"][1][-1]), 4)
    d = ImageDraw.Draw(f)
    px, py = (ax + gx) * 4, (ay + gy) * 4
    d.rectangle([px - 10, py - 10, px + 13, py + 13], outline=(0, 255, 255))
    f.save(os.path.join(ev_dir, "windup_glint_check_4x.png"))
    context(eid, spec, strips, ev_dir)
    check(eid, spec, strips, ev_dir)


def context(eid, spec, strips, ev_dir):
    act = spec["act"]
    scene = backdrop(act)
    hero, (hax, hay) = sprite_frame("newcomer")
    sib = SIBLING[act]
    sf, (sax, say) = sprite_frame(sib)
    ax, ay = spec["anchor"]
    fly = spec.get("hover", 0)
    scene.alpha_composite(hero, (150 - hax, FLOOR - hay))
    scene.alpha_composite(sf, (230 - sax, FLOOR - say))
    scene.alpha_composite(strips["idle"][1][0], (330 - ax, FLOOR - fly - ay))
    scene.alpha_composite(strips["windup"][1][-1], (430 - ax, FLOOR - fly - ay))
    scene.alpha_composite(strips["move"][1][2], (520 - ax, FLOOR - fly - ay))
    crop = scene.crop((100, FLOOR - 140, 580, FLOOR + 20))
    crop.save(os.path.join(ev_dir, "context_act%d_1x.png" % act))
    up(crop, 3).save(os.path.join(ev_dir, "context_act%d_3x.png" % act))


def check(eid, spec, strips, ev_dir):
    ok = pix.allowed(spec.get("ramp"))
    inv = {v: k for k, v in pix.RGB.items()}
    lines = ["# %s: strip observations" % eid, "",
             "Generated by assets/art/_wip/veteran_a12/build_a12.py. Observations only.", "",
             "Cell %s, anchor %s, glint offset %s (data/enemies.json params.glint), accent ramp %s, rim %s." % (
                 list(spec["cell"]), spec["anchor"], spec["glint"], spec.get("ramp"), spec["rim"]), "",
             "| anim | frame | ms | width px | height px | bottom row | off-palette | semi-alpha | 1 px clusters |",
             "|:-|-:|-:|-:|-:|-:|-:|-:|-:|"]
    used = set()
    for a in ORDER:
        st, frs, ms = strips[a]
        for i, f in enumerate(frs):
            arr = np.array(f)
            al = arr[..., 3]
            semi = int(((al > 0) & (al < 255)).sum())
            op = al == 255
            cols = {tuple(c) for c in arr[op][:, :3].tolist()}
            used |= cols
            off = sum(int((np.all(arr[..., :3] == c, axis=-1) & op).sum()) for c in cols if c not in ok)
            ys = np.where(op.any(axis=1))[0]
            xs = np.where(op.any(axis=0))[0]
            hgt = int(ys[-1] - ys[0] + 1) if len(ys) else 0
            wid = int(xs[-1] - xs[0] + 1) if len(xs) else 0
            bottom = int(ys[-1]) if len(ys) else -1
            lines.append("| %s | %d | %d | %d | %d | %d | %d | %d | %d |" % (a, i, ms[i], wid, hgt, bottom, off, semi,
                                                                       count_singles(arr)))
    lines += ["", "Colours used (%d): %s" % (len(used), " ".join(sorted(inv.get(c, "?") for c in used))), ""]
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
