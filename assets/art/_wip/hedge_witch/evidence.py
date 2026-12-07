"""Evidence for the Hedge Witch sprite set (production/qa/evidence/art/veteran/hedge_witch/).

Reads the built strips in assets/art/sprites/hedge_witch/ and writes:
  strips/<anim>_4x.png       each strip at 4x nearest neighbour over Umbra N3
  gif/<anim>_4x.gif          4x, at the frame_ms timings
  contact_1x.png, contact_4x.png   every animation, one row each
  lineup_tavern_3x.png, lineup_act1_3x.png, lineup_act1-ingame_3x.png
                             idle beside the Newcomer, 3x crops of the scenes
  scene_tavern_1x.png, scene_act1_1x.png    the full 640 x 360 composites
  silhouette_1x_50pct.png    Ink silhouettes of both heroes at 1x and 50%
  check.md                   observations: palette, alpha, height, bottom row,
                             1 px clusters (not verdicts)
Usage: python3 evidence.py [round-label]
"""
from __future__ import annotations

import json
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from witch import pix  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
ART = os.path.join(ROOT, "assets", "art")
SPR = os.path.join(ART, "sprites")
EV = os.path.join(ROOT, "production", "qa", "evidence", "art", "veteran", "hedge_witch")


def load(eid):
    d = os.path.join(SPR, eid)
    js = json.load(open(os.path.join(d, "sprite.json")))
    return d, js


def frames_of(eid, anim):
    d, js = load(eid)
    a = js["anims"][anim]
    st = Image.open(os.path.join(d, a["file"])).convert("RGBA")
    cw, ch = js["cell"]
    return [st.crop((i * cw, 0, (i + 1) * cw, ch)) for i in range(a["frames"])], a["frame_ms"]


def bg(size, key="N3"):
    return Image.new("RGBA", size, pix.RGB[key] + (255,))


def up(img, k):
    return img.resize((img.width * k, img.height * k), Image.NEAREST)


def tile(atlas, c, r):
    return atlas.crop((c * 16, r * 16, c * 16 + 16, r * 16 + 16))


def shade(img, k):
    a = np.array(img.convert("RGBA")).astype(float)
    a[..., :3] *= k
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def modulate(img, hexcol):
    c = np.array([int(hexcol[i:i + 2], 16) for i in (0, 2, 4)], float) / 255
    a = np.array(img.convert("RGBA")).astype(float)
    a[..., :3] *= c
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


def place(canvas, spr, x, floor, flip=False):
    if flip:
        spr = spr.transpose(Image.FLIP_LEFT_RIGHT)
    canvas.alpha_composite(spr, (x - 64, floor - 80))


def tavern_scene(pairs):
    far = Image.open(os.path.join(ART, "backgrounds/tavern/far.png")).convert("RGBA")
    near = Image.open(os.path.join(ART, "backgrounds/tavern/near.png")).convert("RGBA")
    fgl = Image.open(os.path.join(ART, "backgrounds/tavern/mid.png")).convert("RGBA").crop((0, 0, 640, 120))
    c = Image.new("RGBA", (640, 360), (0, 0, 0, 255))
    c.alpha_composite(far)
    c.alpha_composite(Image.new("RGBA", (640, 98), pix.RGB["W1"] + (255,)), (0, 262))
    c.alpha_composite(near)
    atlas = Image.open(os.path.join(ART, "tiles/tavern/tiles.png")).convert("RGBA")
    rng = random.Random(3)
    for x in range(0, 640, 16):
        c.alpha_composite(tile(atlas, rng.randrange(8), 0), (x, 304))
        for y in range(320, 360, 16):
            c.alpha_composite(tile(atlas, rng.randrange(8), 1), (x, y))
    c.alpha_composite(tile(atlas, 7, 2), (560, 288))
    for spr, x, flip in pairs:
        place(c, spr, x, 304, flip)
    c.alpha_composite(fgl)
    return c


def act1_scene(pairs, ingame=False):
    far = Image.open(os.path.join(ART, "backgrounds/act1/far.png")).convert("RGBA")
    mid = Image.open(os.path.join(ART, "backgrounds/act1/mid.png")).convert("RGBA")
    atlas = Image.open(os.path.join(ART, "tiles/act1/tiles.png")).convert("RGBA")
    rng = random.Random(4)
    fg = Image.new("RGBA", (640, 360), (0, 0, 0, 0))
    floor = 312
    for x in range(0, 640, 16):
        fg.alpha_composite(tile(atlas, rng.randrange(8), 0), (x, floor))
        for y in range(floor + 16, 360, 16):
            fg.alpha_composite(tile(atlas, rng.randrange(8), 1), (x, y))
    fg.alpha_composite(tile(atlas, 5, 2), (128, floor - 16))
    fg.alpha_composite(tile(atlas, 7, 2), (96, floor - 16))
    for spr, x, flip in pairs:
        place(fg, spr, x, floor, flip)
    fk, mk, tint = (0.6, 0.72, "8a7fa6") if ingame else (1.0, 1.0, None)
    c = Image.new("RGBA", (640, 360), pix.RGB["N1"] + (255,))
    c.alpha_composite(shade(far, fk), (0, -8))
    c.alpha_composite(shade(mid, mk), (0, -8))
    c.alpha_composite(fg)
    if tint:
        c = modulate(c, tint)
    return c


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


def _lin(v):
    v = v / 255.0
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4


def value_stats(f):
    """Opaque px, share of non-Ink px at L1 or A1, mean linear luminance of
    non-Ink px (the measures critic A used in round 1)."""
    names = {v: k for k, v in pix.RGB.items()}
    a = np.array(f)
    cols = [tuple(int(v) for v in c) for c in a[a[..., 3] > 0][:, :3]]
    ni = [c for c in cols if names.get(c) != "N1"]
    dark = sum(1 for c in ni if names.get(c) in ("L1", "A1"))
    lum = np.mean([0.2126 * _lin(c[0]) + 0.7152 * _lin(c[1]) + 0.0722 * _lin(c[2]) for c in ni])
    return len(cols), dark / max(len(ni), 1), lum


def motion_and_value(order):
    """Round 2 observations: frame-to-frame changed px per animation (the
    last entry is the wrap to frame 0 for loops), Gold + Spark + Candle per
    frame, and value measures of idle frame 0 against the Newcomer."""
    names = {v: k for k, v in pix.RGB.items()}
    out = ["", "## Motion and reserved colours", "",
           "| anim | changed px frame to frame | frames with Gold + Spark + Candle |", "|:-|:-|:-|"]
    _, js = load("hedge_witch")
    for a in order:
        frs, ms = frames_of("hedge_witch", a)
        arr = [np.array(f).astype(int) for f in frs]
        n = len(arr) if js["anims"][a]["loop"] else len(arr) - 1
        d = [int((np.abs(arr[i] - arr[(i + 1) % len(arr)]).sum(-1) > 0).sum()) for i in range(n)]
        trio = []
        for i, f in enumerate(frs):
            q = np.array(f)
            cs = {names.get(tuple(int(v) for v in c)) for c in q[q[..., 3] > 0][:, :3]}
            if {"F5", "F6", "N8"} <= cs:
                trio.append(i)
        out.append("| %s | %s | %s |" % (a, ", ".join(map(str, d)), ", ".join(map(str, trio)) or "none"))
    out += ["", "## Value (idle frame 0)", "", "| sprite | opaque px | L1 + A1 share of non-Ink px | mean linear luminance of non-Ink px |",
            "|:-|-:|-:|-:|"]
    for eid in ("hedge_witch", "newcomer"):
        px_, share, lum = value_stats(frames_of(eid, "idle")[0][0])
        out.append("| %s | %d | %.2f | %.3f |" % (eid, px_, share, lum))
    return out


def main(label=""):
    d, js = load("hedge_witch")
    os.makedirs(os.path.join(EV, "strips"), exist_ok=True)
    os.makedirs(os.path.join(EV, "gif"), exist_ok=True)
    cw, ch = js["cell"]
    order = list(js["anims"])
    # strips and gifs
    for a in order:
        frs, ms = frames_of("hedge_witch", a)
        st = pix.strip(frs)
        b = bg(st.size)
        b.alpha_composite(st)
        up(b, 4).save(os.path.join(EV, "strips", "%s_4x.png" % a))
        imgs = []
        for f in frs:
            g = bg((cw, ch))
            g.alpha_composite(f)
            imgs.append(up(g, 4).convert("RGB"))
        imgs[0].save(os.path.join(EV, "gif", "%s_4x.gif" % a), save_all=True, append_images=imgs[1:],
                     duration=ms, loop=0)
    # contact sheets
    maxf = max(js["anims"][a]["frames"] for a in order)
    lab = 80
    for k in (1, 4):
        W, H = lab + maxf * cw * k, len(order) * ch * k
        sheet = bg((W, H))
        dr = ImageDraw.Draw(sheet)
        for r, a in enumerate(order):
            frs, ms = frames_of("hedge_witch", a)
            sheet.alpha_composite(up(pix.strip(frs), k), (lab, r * ch * k))
            dr.text((4, r * ch * k + 4), a, fill=pix.RGB["N7"])
            for i in range(len(frs) + 1):
                x = lab + i * cw * k
                dr.line([(x, r * ch * k), (x, (r + 1) * ch * k - 1)], fill=pix.RGB["N4"])
            y = r * ch * k + 80 * k - 1
            dr.line([(lab, y), (W, y)], fill=pix.RGB["N4"])
        sheet.save(os.path.join(EV, "contact_%dx.png" % k))
    # lineups
    nc = frames_of("newcomer", "idle")[0][0]
    hw = frames_of("hedge_witch", "idle")[0][0]
    hw_cast = frames_of("hedge_witch", "cast")[0][2]
    hw_run = frames_of("hedge_witch", "run")[0][2]
    pairs = [(nc, 260, False), (hw, 310, False), (hw_run, 370, False), (hw_cast, 430, False)]
    tav = tavern_scene(pairs)
    # round 2 (critic B): the Act 1 scenes carry the Mould Caster, her
    # nearest neighbour (green, hooded, a caster), facing her
    mc = frames_of("mould_caster", "idle")[0][0]
    a1_pairs = pairs + [(mc, 490, True)]
    a1 = act1_scene(a1_pairs)
    a1g = act1_scene(a1_pairs, ingame=True)
    tav.save(os.path.join(EV, "scene_tavern_1x.png"))
    a1.save(os.path.join(EV, "scene_act1_1x.png"))
    up(tav.crop((200, 200, 500, 320)), 3).save(os.path.join(EV, "lineup_tavern_3x.png"))
    up(a1.crop((200, 208, 560, 328)), 3).save(os.path.join(EV, "lineup_act1_3x.png"))
    up(a1g.crop((200, 208, 560, 328)), 3).save(os.path.join(EV, "lineup_act1-ingame_3x.png"))
    # silhouettes
    sil = Image.new("RGBA", (300, 90), pix.RGB["N7"] + (255,))
    for i, s in enumerate((nc, hw)):
        a = np.array(s)
        m = a[..., 3] > 0
        b = np.zeros_like(a)
        b[m] = list(pix.RGB["N1"]) + [255]
        si = Image.fromarray(b, "RGBA")
        sil.alpha_composite(si, (i * 70 - 20, 5))
        half = si.resize((64, 40), Image.NEAREST)
        sil.alpha_composite(half, (150 + i * 40, 45))
    up(sil, 3).save(os.path.join(EV, "silhouette_1x_50pct.png"))
    # observations
    ok = pix.allowed(None)
    lines = ["# Hedge Witch strip observations %s" % label, "",
             "Master palette only (hero rule, bible 4.2). Observations, not verdicts.", "",
             "| anim | frame | height px | bottom row | off-palette px | semi-alpha px | 1 px clusters | non-Ink px on row 79 | colours |",
             "|:-|-:|-:|-:|-:|-:|-:|-:|-:|"]
    for a in order:
        frs, ms = frames_of("hedge_witch", a)
        for i, f in enumerate(frs):
            arr = np.array(f)
            al = arr[..., 3]
            semi = int(((al > 0) & (al < 255)).sum())
            op = al == 255
            cols = {tuple(c) for c in arr[op][:, :3].tolist()}
            off = sum(int((np.all(arr[..., :3] == c, axis=-1) & op).sum()) for c in cols if c not in ok)
            ys = np.where(op.any(axis=1))[0]
            hgt = int(ys[-1] - ys[0] + 1) if len(ys) else 0
            bottom = int(ys[-1]) if len(ys) else -1
            row = arr[79]
            cut = int(((row[:, 3] == 255) & ~np.all(row[:, :3] == pix.RGB["N1"], axis=-1)).sum())
            lines.append("| %s | %d | %d | %d | %d | %d | %d | %d | %d |" % (a, i, hgt, bottom, off, semi,
                                                                     count_singles(arr), cut, len(cols)))
    lines += motion_and_value(order)
    with open(os.path.join(EV, "check.md"), "w") as fh:
        fh.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "")
