#!/usr/bin/env python3
"""Build the polish B boss sheets.

  python3 build.py lantern_keeper croupier rat_throne [--no-evidence]

Each module exposes SPEC (cell, anchor, ramp, prefix, optional id/json),
frames() -> ({anim: [frames]}, {anim: [points]}) and TIMING; optional
ALIASES (generic anim name -> authored anim sharing its strip), PROPS()
-> {name: ([frames], frame_ms, loop)} and EXTRA (dict merged into the
sidecar). Writes the strips and the sidecar to assets/art/sprites/<id>/ and
the evidence (contact sheets at 1x and 4x on the act's room backdrop, a
check.md with palette, alpha, height, bottom-row and single-pixel numbers)
to production/qa/evidence/polish-b/p6-art/bosses/<id>/.
"""
from __future__ import annotations

import importlib
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi

import bosslib
from bosslib import pix, ROOT

SPRITES = os.path.join(ROOT, "assets", "art", "sprites")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "polish-b", "p6-art", "bosses")
BG = os.path.join(ROOT, "assets", "art", "backgrounds")
ACT = {"M": 1, "T": 2, "V": 3}


def room_tile(act, w, h):
    """A w x h patch of the act's room backdrop (far + mid), darkened like a
    boss arena, for contact sheets."""
    out = Image.new("RGBA", (w, h), pix.RGB["N2"] + (255,))
    for name in ("far", "mid"):
        path = os.path.join(BG, "act%d" % act, name + ".png")
        if os.path.exists(path):
            im = Image.open(path).convert("RGBA")
            for x in range(0, w, im.width):
                out.alpha_composite(im.crop((0, max(0, im.height - h - 24), min(im.width, w - x), max(0, im.height - h - 24) + min(h, im.height))), (x, 0))
    return out


def count_singles(arr):
    op = arr[..., 3] == 255
    rgb = arr[..., :3].astype(np.int32)
    key = (rgb[..., 0] << 16) | (rgb[..., 1] << 8) | rgb[..., 2]
    n = 0
    for k in np.unique(key[op]):
        if k == 0x0E0A12:
            continue
        lab, cnt = ndi.label(op & (key == k), structure=np.ones((3, 3)))
        if cnt:
            n += int((np.array(ndi.sum(np.ones_like(lab), lab, range(1, cnt + 1))) == 1).sum())
    return n


KEEP = {pix.RGB[k] for k in ("F3", "F5", "F6", "N8")}
INK = pix.RGB["N1"]


def despeckle(img, passes=4):
    """Merges single-pixel colour clusters (8-connected) into the commonest
    opaque neighbour colour. Ink and the emissive accents (Ember eye, spark
    and glint pixels: F3, F5, F6, N8) are left alone."""
    a = np.array(img)
    h, w = a.shape[:2]
    for _ in range(passes):
        op = a[..., 3] == 255
        rgb = a[..., :3].astype(np.int32)
        key = np.where(op, (rgb[..., 0] << 16) | (rgb[..., 1] << 8) | rgb[..., 2], -1)
        p = np.pad(key, 1, constant_values=-2)
        same = np.zeros((h, w), bool)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx or dy:
                    same |= p[1 + dy:1 + dy + h, 1 + dx:1 + dx + w] == key
        lone = op & ~same
        ys, xs = np.where(lone)
        changed = 0
        for y, x in zip(ys, xs):
            c = tuple(int(v) for v in a[y, x, :3])
            if c == INK or c in KEEP:
                continue
            votes = {}
            for dy, dx, wgt in ((-1, 0, 2), (1, 0, 2), (0, -1, 2), (0, 1, 2), (-1, -1, 1), (-1, 1, 1), (1, -1, 1), (1, 1, 1)):
                yy, xx = y + dy, x + dx
                if 0 <= yy < h and 0 <= xx < w and a[yy, xx, 3] == 255:
                    n = tuple(int(v) for v in a[yy, xx, :3])
                    if n != INK:
                        votes[n] = votes.get(n, 0) + wgt
            if votes:
                a[y, x, :3] = max(votes, key=votes.get)
                changed += 1
        if not changed:
            break
    return Image.fromarray(a, "RGBA")


def ground(img, anchor_y, limit=3):
    """Moves a frame down so its lowest opaque row is the anchor row (only
    when it is within `limit` px above it). Returns (image, dy)."""
    b = bosslib.bottom_row(img)
    dy = anchor_y - b
    if b < 0 or dy <= 0 or dy > limit:
        return img, 0
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img.crop((0, 0, img.width, img.height - dy)), (0, dy))
    return out, dy


def build(name, evidence=True):
    mod = importlib.import_module(name)
    spec = mod.SPEC
    eid = spec.get("id", name)
    cw, ch = spec["cell"]
    res = mod.frames()
    anims, points = res if isinstance(res, tuple) else (res, {})
    out_dir = os.path.join(SPRITES, eid)
    os.makedirs(out_dir, exist_ok=True)
    js_name = spec.get("json", "sprite.json")
    js_path = os.path.join(out_dir, js_name)
    js = {"cell": [cw, ch], "anchor": spec["anchor"], "anims": {}}
    if spec.get("merge") and os.path.exists(os.path.join(out_dir, spec["merge"])):
        js = json.load(open(os.path.join(out_dir, spec["merge"])))
    rows = []
    for a in list(anims):
        frs = [despeckle(fr) for fr in anims[a]]
        if spec.get("ground_each"):
            done = [ground(fr, spec["anchor"][1]) for fr in frs]
            frs = [d[0] for d in done]
            if a in points:
                points[a] = [(p[0], p[1] + d[1]) for p, d in zip(points[a], done)]
        anims[a] = frs
    for a, frs in anims.items():
        ms, loop = mod.TIMING[a]
        assert len(ms) == len(frs), (a, len(ms), len(frs))
        for fr in frs:
            assert fr.size == (cw, ch), (a, fr.size)
        fname = "%s_%s_strip%02d.png" % (spec["prefix"], a.replace("_", "-"), len(frs))
        pix.strip(frs).save(os.path.join(out_dir, fname))
        js["anims"][a] = {"file": fname, "frames": len(frs), "fps": pix.fps_for(ms), "loop": loop, "frame_ms": ms}
        if a in points:
            js["anims"][a]["points"] = [list(p) for p in points[a]]
        rows.append((a, frs, ms))
    for alias, src in getattr(mod, "ALIASES", {}).items():
        js["anims"][alias] = dict(js["anims"][src])
    props = mod.PROPS() if hasattr(mod, "PROPS") else {}
    if props:
        js["props"] = {}
    props = {k: ([despeckle(fr) for fr in v[0]], v[1], v[2], v[3]) for k, v in props.items()}
    for pname, (frs, ms, loop, anchor) in props.items():
        fname = "prop_%s_%s_strip%02d.png" % (spec["prefix"].split("_", 1)[1], pname.replace("_", "-"), len(frs))
        pix.strip(frs).save(os.path.join(out_dir, fname))
        js["props"][pname] = {"file": fname, "frames": len(frs), "cell": list(frs[0].size), "anchor": list(anchor), "frame_ms": ms, "loop": loop}
    js.update(getattr(mod, "EXTRA", {}))
    with open(js_path, "w") as fh:
        json.dump(js, fh, indent=2)
        fh.write("\n")
    if evidence:
        write_evidence(eid, spec, rows, props)
    return js


def write_evidence(eid, spec, rows, props):
    cw, ch = spec["cell"]
    ev = os.path.join(EVID, eid)
    os.makedirs(ev, exist_ok=True)
    act = ACT.get(spec.get("ramp"), 1)
    maxf = max(len(r[1]) for r in rows)
    lab = 0
    for scale in (1, 4):
        W, H = maxf * cw * scale, len(rows) * ch * scale
        if scale == 4:
            # 4x sheets are split per animation so each file stays viewable
            for a, frs, ms in rows:
                tile = room_tile(act, cw * len(frs), ch)
                tile.alpha_composite(pix.strip(frs))
                big = tile.resize((tile.width * 4, tile.height * 4), Image.NEAREST)
                d = ImageDraw.Draw(big)
                d.text((6, 4), "%s %s  frame_ms %s" % (eid, a, ms), fill=pix.RGB["N8"])
                big.save(os.path.join(ev, "sheet_%s_4x.png" % a))
            continue
        sheet = Image.new("RGBA", (W, H), pix.RGB["N2"] + (255,))
        d = ImageDraw.Draw(sheet)
        for r, (a, frs, ms) in enumerate(rows):
            tile = room_tile(act, cw * len(frs), ch)
            tile.alpha_composite(pix.strip(frs))
            sheet.alpha_composite(tile, (lab, r * ch))
            d.text((4, r * ch + 4), a, fill=pix.RGB["N8"])
        sheet.save(os.path.join(ev, "contact_1x.png"))
    for a, frs, ms in rows:
        imgs = []
        for fr in frs:
            b = room_tile(act, cw, ch)
            b.alpha_composite(fr)
            imgs.append(b.resize((cw * 3, ch * 3), Image.NEAREST).convert("RGB"))
        imgs[0].save(os.path.join(ev, "%s_3x.gif" % a), save_all=True, append_images=imgs[1:], duration=ms, loop=0)
    if props:
        cells = []
        for pname, (frs, ms, loop, anchor) in props.items():
            tile = room_tile(act, frs[0].width * len(frs), frs[0].height)
            tile.alpha_composite(pix.strip(frs))
            cells.append(tile.resize((tile.width * 4, tile.height * 4), Image.NEAREST))
        W = max(c.width for c in cells)
        sheet = Image.new("RGBA", (W, sum(c.height for c in cells)), pix.RGB["N2"] + (255,))
        y = 0
        for cimg in cells:
            sheet.alpha_composite(cimg, (0, y))
            y += cimg.height
        sheet.save(os.path.join(ev, "props_4x.png"))
    ok = pix.allowed(spec.get("ramp"))
    lines = ["# %s: strip observations" % eid, "", "Allowed: the 32 master colours plus the %s ramp." % spec.get("ramp"), "",
             "| anim | frame | height px | bottom row | off-palette | semi-alpha | 1 px clusters |", "|:-|-:|-:|-:|-:|-:|-:|"]
    allrows = list(rows) + [("prop " + n, v[0], v[1]) for n, v in props.items()]
    for a, frs, ms in allrows:
        for i, fr in enumerate(frs):
            arr = np.array(fr)
            al = arr[..., 3]
            semi = int(((al > 0) & (al < 255)).sum())
            op = al == 255
            cols = {tuple(c) for c in arr[op][:, :3].tolist()}
            off = sum(int((np.all(arr[..., :3] == c, axis=-1) & op).sum()) for c in cols if c not in ok)
            ys = np.where(op.any(axis=1))[0]
            lines.append("| %s | %d | %d | %d | %d | %d | %d |" % (a, i, (ys[-1] - ys[0] + 1) if len(ys) else 0, ys[-1] if len(ys) else -1, off, semi, count_singles(arr)))
    with open(os.path.join(ev, "check.md"), "w") as fh:
        fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    names = [a for a in sys.argv[1:] if not a.startswith("--")]
    for n in names:
        build(n, evidence="--no-evidence" not in sys.argv)
        print("built", n)
