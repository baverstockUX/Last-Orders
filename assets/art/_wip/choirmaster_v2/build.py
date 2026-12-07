#!/usr/bin/env python3
"""Build the Drowned Choirmaster v2 strips, sprite.json and evidence.

  python3 build.py preview <dir>   contact sheet and metrics into <dir> only
  python3 build.py write           strips + sprite.json into the sprite folder
                                   (old strips and their .import files removed),
                                   evidence into production/qa/evidence/art/choirmaster_v2/

Metrics are observations, not verdicts.
"""
from __future__ import annotations

import glob
import json
import os
import sys

import numpy as np
from scipy import ndimage as ndi
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import cm  # noqa: E402
import pix  # noqa: E402
import anims  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "art", "sprites", "drowned_choirmaster")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "art", "choirmaster_v2")
BG = os.path.join(ROOT, "assets", "art", "backgrounds", "act2")
PREFIX = "boss_drowned-choirmaster"
FLOOR = 328  # screen row of the floor line, as in acts23/metrics_r3.py
BGCOL = pix.RGB["N2"]
INV = {tuple(v): k for k, v in pix.RGB.items()}


def fname(a, n):
    return "%s_%s_strip%02d.png" % (PREFIX, a.replace("_", "-"), n)


# --------------------------------------------------------------------------- metrics
def lin(c):
    c = c / 255.0
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def rel(rgb):
    rgb = rgb.astype(float)
    return 0.2126 * lin(rgb[..., 0]) + 0.7152 * lin(rgb[..., 1]) + 0.0722 * lin(rgb[..., 2])


def backdrop():
    far = Image.open(os.path.join(BG, "far.png")).convert("RGBA")
    mid = Image.open(os.path.join(BG, "mid.png")).convert("RGBA")
    out = Image.new("RGBA", far.size, (0, 0, 0, 255))
    out.alpha_composite(far)
    out.alpha_composite(mid)
    return out


def streaks(a, minlen=3):
    op = a[..., 3] == 255
    code = (a[..., 0].astype(np.int64) << 16) | (a[..., 1].astype(np.int64) << 8) | a[..., 2]
    code[~op] = -1
    n1 = (pix.RGB["N1"][0] << 16) | (pix.RGB["N1"][1] << 8) | pix.RGB["N1"][2]
    p = np.pad(code, 1, constant_values=-1)
    tot = 0
    for A_, B_, ax in ((p[1:-1, :-2], p[1:-1, 2:], 0), (p[:-2, 1:-1], p[2:, 1:-1], 1)):
        thin = op & (code != n1) & (A_ != code) & (B_ != code) & (A_ >= 0) & (B_ >= 0) & (A_ != n1) & (B_ != n1)
        T, C = (thin, code) if ax == 0 else (thin.T, code.T)
        for x in range(T.shape[1]):
            y = 0
            while y < T.shape[0]:
                if not T[y, x]:
                    y += 1
                    continue
                y0 = y
                while y < T.shape[0] and T[y, x] and C[y, x] == C[y0, x]:
                    y += 1
                if y - y0 >= minlen:
                    tot += y - y0
    return tot


def palette_check(frames):
    ok = pix.allowed("T")
    bad, alpha_bad, used = 0, 0, set()
    for im in frames:
        a = np.array(im)
        al = a[..., 3]
        alpha_bad += int(((al != 0) & (al != 255)).sum())
        op = al == 255
        cols = {tuple(int(v) for v in x) for x in a[op][:, :3]}
        used |= cols
        bad += sum(1 for c in cols if c not in ok)
    inv = {v: k for k, v in pix.RGB.items()}
    keys = sorted(inv[c] for c in used if c in inv)
    return bad, alpha_bad, keys


def bbox_h(im):
    a = np.array(im)[..., 3] == 255
    ys = np.where(a.any(1))[0]
    return (int(ys[-1] - ys[0] + 1), int(ys[0]), int(ys[-1])) if len(ys) else (0, -1, -1)


def change(p, q):
    p, q = np.array(p), np.array(q)
    union = (p[..., 3] == 255) | (q[..., 3] == 255)
    diff = union & (p != q).any(-1)
    return round(100.0 * diff.sum() / max(union.sum(), 1), 1), int(diff.sum())


def sil_change(p, q):
    a = np.array(p)[..., 3] == 255
    b = np.array(q)[..., 3] == 255
    return round(100.0 * (a ^ b).sum() / max((a | b).sum(), 1), 1)


def residual(p, q, r=4):
    a = np.array(p)[..., 3] == 255
    b = np.array(q)[..., 3] == 255
    best = 1.0
    for dy in range(-r, r + 1):
        for dx in range(-r, r + 1):
            s = np.roll(np.roll(b, dy, 0), dx, 1)
            best = min(best, (a ^ s).sum() / max((a | s).sum(), 1))
    return round(100.0 * best, 1)


def edge_contrast(im, bg):
    """Share of the figure's edge pixels (first non-Ink pixel inside the
    outer Ink outline) at 3:1 or better against the background pixel behind
    them, at stage x 160, 320, 480 with the feet on the floor line."""
    a = np.array(im)
    op = a[..., 3] == 255
    ink = op & (a[..., :3] == np.array(pix.RGB["N1"])).all(-1)
    pb = np.pad(op, 1)
    outer = ink & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
    po = np.pad(outer, 1)
    edge = op & ~ink & (po[:-2, 1:-1] | po[2:, 1:-1] | po[1:-1, :-2] | po[1:-1, 2:])
    ys, xs = np.where(edge)
    L = rel(a[ys, xs, :3])
    bga = np.array(bg)
    res = []
    for sx in (160, 320, 480):
        X = xs + sx - cm.ANCHOR[0]
        Y = ys + FLOOR - cm.ANCHOR[1]
        ok = (X >= 0) & (X < bga.shape[1]) & (Y >= 0) & (Y < bga.shape[0])
        Lg = rel(bga[Y[ok], X[ok], :3])
        Le = L[ok]
        r = (np.maximum(Le, Lg) + 0.05) / (np.minimum(Le, Lg) + 0.05)
        res.append((float((r >= 3.0).mean()), float(np.median(r)), float(np.percentile(r, 10))))
    return res


def body_contrast(im, bg):
    a = np.array(im)
    op = a[..., 3] == 255
    ink = op & (a[..., :3] == np.array(pix.RGB["N1"])).all(-1)
    body = op & ~ink
    Lb = float(np.median(rel(a[body][:, :3])))
    ys, xs = np.where(op)
    bga = np.array(bg)
    out = []
    for sx in (160, 320, 480):
        X = xs + sx - cm.ANCHOR[0]
        Y = ys + FLOOR - cm.ANCHOR[1]
        ok = (X >= 0) & (X < bga.shape[1]) & (Y >= 0) & (Y < bga.shape[0])
        Lg = float(np.median(rel(bga[Y[ok], X[ok], :3])))
        out.append((max(Lb, Lg) + 0.05) / (min(Lb, Lg) + 0.05))
    return Lb, float(np.mean(out))


def iso_px(im):
    """Critic B's measure: opaque pixels with no same-colour 4-neighbour,
    Ink included, as a share of opaque pixels. Returns (count, opaque)."""
    a = np.array(im)
    op = a[..., 3] == 255
    code = (a[..., 0].astype(np.int64) << 16) | (a[..., 1].astype(np.int64) << 8) | a[..., 2]
    code[~op] = -1
    p = np.pad(code, 1, constant_values=-2)
    same = (p[:-2, 1:-1] == code) | (p[2:, 1:-1] == code) | (p[1:-1, :-2] == code) | (p[1:-1, 2:] == code)
    m = op & ~same
    ink = code == ((pix.RGB["N1"][0] << 16) | (pix.RGB["N1"][1] << 8) | pix.RGB["N1"][2])
    return int(m.sum()), int((m & ~ink).sum()), int(op.sum())


# round 6: the real game. basin_p1 (2x) halved to 1x; the wall plate is a capture of the same
# camera with the boss elsewhere (ingame_basin_wall_plate_1x.png); the sprite takes the Act 2
# boss CanvasModulate (data/balance/rooms.json: #6f97a6 x boss_modulate_scale 0.82), checked
# against the round 5 shot (T4 shows as 12,58,65, T6 as 59,109,109), flipped to face the hero
# and stood where the boss stands in basin_p1 (cell at 375, 104).
PLATE = os.path.join(EVID, "ingame_basin_wall_plate_1x.png")
TINT0 = np.array([0x6F, 0x97, 0xA6]) / 255.0 * 0.82
# round 7: the Act 2 boss room now lifts the boss towards white (rooms.json ambience "2".boss_lift 0.65;
# combat_room.gd boss_lift_colour), so on screen the sprite shows at lerp(room tint, white, 0.65)
TINT = TINT0 + (1.0 - TINT0) * 0.8     # round 8: boss_lift 0.8
SPOT = (375, 104)


def tint(im):
    a = np.array(im.transpose(Image.FLIP_LEFT_RIGHT)).copy()
    a[..., :3] = np.round(a[..., :3] * TINT).astype(np.uint8)
    return a


def ingame(im, plate):
    raw = np.array(im.transpose(Image.FLIP_LEFT_RIGHT))
    a = tint(im)
    op = a[..., 3] == 255
    ink = op & (raw[..., :3] == np.array(pix.RGB["N1"])).all(-1)
    pb = np.pad(op, 1)
    outer = ink & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
    po = np.pad(outer, 1)
    edge = op & ~ink & (po[:-2, 1:-1] | po[2:, 1:-1] | po[1:-1, :-2] | po[1:-1, 2:])
    body = op & ~ink
    x0, y0 = SPOT
    inside = np.zeros_like(op)
    inside[max(-y0, 0):plate.shape[0] - y0, max(-x0, 0):plate.shape[1] - x0] = True
    ys, xs = np.where(edge & inside)
    Le, Lg = rel(a[ys, xs, :3]), rel(plate[ys + y0, xs + x0])
    r = (np.maximum(Le, Lg) + .05) / (np.minimum(Le, Lg) + .05)
    ys2, xs2 = np.where(op & inside)
    Lw = float(np.median(rel(plate[ys2 + y0, xs2 + x0])))
    Lb = float(np.median(rel(a[body][:, :3])))
    Lm = float(rel(a[body][:, :3]).mean())
    return (float((r >= 3).mean()), float(np.median(r)), float(np.percentile(r, 10)), Lb, Lm, Lw,
            (max(Lb, Lw) + .05) / (min(Lb, Lw) + .05), (max(Lm, Lw) + .05) / (min(Lm, Lw) + .05))


def ingame_sheet(A, path):
    plate = np.array(Image.open(PLATE).convert("RGB"))
    old = Image.open(os.path.join(HERE, "..", "..", "..", "..", "production", "qa", "evidence", "art",
                                  "choirmaster_v2", "ingame_basin_p1_r5_1x.png")).convert("RGB")
    panels = [old.crop((330, 60, 640, 340))]
    for a_, i in (("idle_p1", 0), ("idle", 2), ("idle_p3", 2)):
        bg = Image.fromarray(plate).convert("RGBA")
        bg.alpha_composite(Image.fromarray(tint(A[a_][i])), SPOT)
        panels.append(bg.convert("RGB").crop((330, 60, 640, 340)))
    w, h = panels[0].size
    out = Image.new("RGB", (w * 4 + 12, h + 14), (0, 0, 0))
    d = ImageDraw.Draw(out)
    for k, (pn, lab) in enumerate(zip(panels, ("round 5, real shot", "round 8 idle_p1 f0", "round 8 idle f2",
                                               "round 8 idle_p3 f2"))):
        out.paste(pn, (k * (w + 4), 14))
        d.text((k * (w + 4) + 2, 1), lab + " (1x)", fill=pix.RGB["N7"])
    out.save(path)
    out.resize((out.width * 2, out.height * 2), Image.NEAREST).save(path.replace("_1x", "_2x"))


def warden_idle():
    p = os.path.join(ROOT, "assets", "art", "sprites", "cellar_warden", "boss_cellar-warden_idle_strip08.png")
    st = Image.open(p).convert("RGBA")
    return [st.crop((i * 320, 0, i * 320 + 320, 224)) for i in range(st.width // 320)]


def body_only(q):
    return cm.draw(dict(q, fx=[], smear=None, flat_smear=None, wedge=None, ripple=False, glint=False, wake=None))


def glint_px(im):
    a = np.array(im)
    op = a[..., 3] == 255
    n = 0
    for k in ("F3", "F6"):
        n += int((op & (a[..., :3] == np.array(pix.RGB[k])).all(-1)).sum())
    return n


def old_frame():
    """Idle frame 0 of the version-1 strip, if a copy exists (for comparison)."""
    p = os.path.join(HERE, "v1_reference", "boss_drowned-choirmaster_idle_strip08.png")
    if not os.path.exists(p):
        return None
    st = Image.open(p).convert("RGBA")
    f = st.crop((0, 0, 320, 224))
    out = Image.new("RGBA", (cm.W, cm.H), (0, 0, 0, 0))
    out.alpha_composite(f, (cm.ANCHOR[0] - 160, cm.ANCHOR[1] - 223))
    return out


R6REF = os.path.join(HERE, "r6_reference")


def r6_strip(a, n):
    p = os.path.join(R6REF, fname(a, n))
    if not os.path.exists(p):
        return None
    st = Image.open(p).convert("RGBA")
    return [st.crop((i * cm.W, 0, i * cm.W + cm.W, cm.H)) for i in range(st.width // cm.W)]


def _is(a, k):
    return (a[..., 3] == 255) & (a[..., :3] == np.array(pix.RGB[k])).all(-1)


def outer_ink(im, y_max=None):
    """Share of the outer boundary pixels (opaque, 4-next to open air or the cell edge) that are Ink."""
    a = np.array(im)
    op = a[..., 3] == 255
    pb = np.pad(op, 1)
    bd = op & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
    if y_max is not None:
        bd[y_max:] = False
    return float(_is(a, "N1")[bd].mean()) if bd.any() else 0.0


def band_ink(im, y0=205):
    a = np.array(im)
    op = a[..., 3] == 255
    pb = np.pad(op, 1)
    bd = op & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
    bd[:y0] = False
    return float(_is(a, "N1")[bd].mean()) if bd.any() else 0.0


def crown_tones(im):
    """Colours of the crown: opaque non-Ink pixels in the figure's top 40 rows outside the hood/cope teal and face."""
    a = np.array(im)
    op = a[..., 3] == 255
    y0 = int(np.where(op.any(axis=1))[0][0])
    out = {}
    for k in ("N2", "N4", "N5", "N6", "N7", "T6", "C2", "C3", "C4", "C5", "C6"):
        out[k] = int(_is(a[y0:y0 + 40], k).sum())
    return out


def side_planes(im):
    """Skirt rows 170 to 215: colour counts in the outer 13 px of each side of the figure (Ink and open air left out)."""
    a = np.array(im)
    op = a[..., 3] == 255
    ink = _is(a, "N1")
    body = op & ~ink
    cnt = {}
    for y in range(170, 216):
        xs = np.where(body[y])[0]
        if not len(xs):
            continue
        for x in list(range(xs[0], xs[0] + 13)) + list(range(xs[-1] - 12, xs[-1] + 1)):
            if body[y, x]:
                k = INV.get(tuple(int(v) for v in a[y, x, :3]), "?")
                cnt[k] = cnt.get(k, 0) + 1
    tot = sum(cnt.values()) or 1
    return {k: 100.0 * v / tot for k, v in cnt.items()}


def linen_thirds(im):
    """Mean relative luminance of the linen (N3 to N7 pixels between the cope's front bands) by thirds, top to bottom."""
    a = np.array(im)
    m = np.zeros(a.shape[:2], bool)
    for k in ("N3", "N4", "N5", "N6", "N7"):
        m |= _is(a, k)
    m[:120] = False
    m[:, :140] = False
    m[:, 215:] = False
    ys = np.where(m.any(axis=1))[0]
    if not len(ys):
        return []
    y0, y1 = ys[0], ys[-1] + 1
    out = []
    for i in range(3):
        sl = slice(y0 + (y1 - y0) * i // 3, y0 + (y1 - y0) * (i + 1) // 3)
        mm = m[sl]
        out.append(float(rel(a[sl][mm][:, :3]).mean()))
    darkest = {k: int((_is(a, k) & m).sum()) for k in ("N3",)}
    rows3 = np.where((_is(a, "N3") & m).any(axis=1))[0]
    return out, (int(rows3.min()) if len(rows3) else None), (y0, y1)


def round7(A):
    L = []
    L.append("\n## Round 7 (critic-r6-A.md, critic-r6-B.md)\n")
    L.append("Round 6 figures come from the round 6 strips kept in `assets/art/_wip/choirmaster_v2/r6_reference/`.\n")
    L.append("### Isolated pixels (no same-colour 4-neighbour, Ink included, share of opaque, whole strip)\n")
    L.append("| Animation | Round 6 | Round 7 |")
    L.append("|:-|-:|-:|")
    for a, fr in A.items():
        old = r6_strip(a, len(fr))
        def share(frs):
            c = o = 0
            for f in frs:
                x, _, y = iso_px(f)
                c += x
                o += y
            return 100.0 * c / max(o, 1)
        L.append("| %s | %s | %.2f%% |" % (a, ("%.2f%%" % share(old)) if old else "n/a", share(fr)))
    L.append("\nRound 7 joins every 45 degree step of the Ink outline into a 4-connected stair by filling its outside "
             "corner (cm.ink_stairs); lone Ink pixels on diagonal outlines were most of the isolated count.\n")
    L.append("### Outer boundary Ink share, whole strip minimum (critic B fix 1)\n")
    L.append("| Animation | Round 6 whole | Round 7 whole | Round 6 rows 205 to 223 | Round 7 rows 205 to 223 |")
    L.append("|:-|-:|-:|-:|-:|")
    for a in ("idle_p1", "idle", "idle_p3", "move"):
        old = r6_strip(a, len(A[a])) or []
        f = lambda frs, fn: ("%.1f%%" % (100 * min(fn(x) for x in frs))) if frs else "n/a"
        L.append("| %s | %s | %s | %s | %s |" % (a, f(old, outer_ink), f(A[a], outer_ink), f(old, band_ink),
                                                f(A[a], band_ink)))
    L.append("\n### Crown colours, top 40 rows of the figure, frame 0 (critic A fix 1)\n")
    L.append("Round 7 pipes: Pewter N6 on the outer half, Ash N5 body, Dusk N4 on the inner (shadow) side, a 2 px "
             "Soot N2 mouth notch with an N7 lip under it about a third of the way down what shows, T6 only on the "
             "2 px top lip and the outer edge. The C (Frost, Ice) metal of round 6 is gone. The count includes the "
             "hood and face pixels in those rows (the T6 there is mostly the hood's rim).\n")
    keys = ("N2", "N4", "N5", "N6", "N7", "T6", "C2", "C3", "C4", "C5", "C6")
    L.append("| Frame | " + " | ".join(keys) + " |")
    L.append("|:-|" + "-:|" * len(keys))
    for a in ("idle_p1", "idle", "idle_p3"):
        old = r6_strip(a, len(A[a]))
        for lab, im in (("round 6 " + a, old[0] if old else None), ("round 7 " + a, A[a][0])):
            if im is None:
                continue
            c = crown_tones(im)
            L.append("| %s f0 | " % lab + " | ".join(str(c[k]) for k in keys) + " |")
    L.append("\n### Skirt side planes, rows 170 to 215, outer 13 px each side (critic A fix 2)\n")
    L.append("Share of the body pixels there by colour.\n")
    L.append("| Frame | T2 | T3 | T4 | T5 | T6 |")
    L.append("|:-|-:|-:|-:|-:|-:|")
    for a, i in (("idle_p1", 0), ("idle", 0), ("move", 0)):
        old = r6_strip(a, len(A[a]))
        for lab, im in (("round 6", old[i] if old else None), ("round 7", A[a][i])):
            if im is None:
                continue
            c = side_planes(im)
            L.append("| %s %s f%d | %s |" % (lab, a, i, " | ".join("%.0f%%" % c.get(k, 0.0) for k in ("T2", "T3", "T4", "T5", "T6"))))
    L.append("\n### Linen lit from the top (critic A fix 2)\n")
    L.append("Mean relative luminance of the linen by thirds, top to bottom, and the first row where its darkest "
             "value (N3, the hem shadow) appears. Round 7 has no N6 hairline: every linen shade starts 2 px wide.\n")
    L.append("| Frame | Upper third | Middle third | Lower third | First N3 row (linen rows) |")
    L.append("|:-|-:|-:|-:|:-|")
    for a in ("idle_p1", "idle"):
        old = r6_strip(a, len(A[a]))
        for lab, im in (("round 6", old[0] if old else None), ("round 7", A[a][0])):
            if im is None:
                continue
            r = linen_thirds(im)
            if not r:
                continue
            th, n3, (y0, y1) = r
            L.append("| %s %s f0 | %.3f | %.3f | %.3f | %s (%d to %d) |" % (lab, a, th[0], th[1], th[2],
                                                                          n3 if n3 is not None else "none", y0, y1 - 1))
    L.append("\n### Crescendo slam follow-through (critic B fix 3)\n")
    sl = A["attack_crescendo_slam"]
    old = r6_strip("attack_crescendo_slam", len(sl))
    r7 = [residual(sl[i], sl[i + 1]) for i in range(len(sl) - 1)]
    txt = "Shape residual per step, best shift up to 4 px: round 7 %s" % " ".join("%.1f" % x for x in r7)
    if old:
        txt += "; round 6 %s" % " ".join("%.1f" % residual(old[i], old[i + 1]) for i in range(len(old) - 1))
    L.append(txt + ". On f3 the hem stays 3 px out to the strike side (hdx 0 instead of -3, flare_r 3).")
    return L

R7REF = os.path.join(HERE, "r7_reference")


def r7_strip(a, n):
    p = os.path.join(R7REF, fname(a, n))
    if not os.path.exists(p):
        return None
    st = Image.open(p).convert("RGBA")
    return [st.crop((i * cm.W, 0, i * cm.W + cm.W, cm.H)) for i in range(st.width // cm.W)]


def ink_stats(im):
    """Critic B's outline measures: Ink 2 x 2 blocks; Ink pixels not on the edge (no open 4-neighbour) that touch
    edge Ink (doubled); Ink pixels neither on the edge nor touching edge Ink (interior)."""
    a = np.array(im)
    op = a[..., 3] == 255
    ink = _is(a, "N1")
    p = np.pad(op, 1)
    edge = op & ~(p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:])
    blk = ink[:-1, :-1] & ink[1:, :-1] & ink[:-1, 1:] & ink[1:, 1:]
    pe = np.pad(edge & ink, 1)
    beh = ink & ~edge & (pe[:-2, 1:-1] | pe[2:, 1:-1] | pe[1:-1, :-2] | pe[1:-1, 2:])
    return int(blk.sum()), int(beh.sum()), int((ink & ~edge & ~beh).sum())


def tone_share(im, keys, rows=(0, 224), cols=(0, 320)):
    a = np.array(im)[rows[0]:rows[1], cols[0]:cols[1]]
    cnt = {k: int(_is(a, k).sum()) for k in keys}
    tot = sum(cnt.values()) or 1
    return {k: 100.0 * v / tot for k, v in cnt.items()}


def f3_singles(im):
    m = _is(np.array(im), "F3")
    lab, n = ndi.label(m)
    if not n:
        return 0
    return int((ndi.sum(m, lab, range(1, n + 1)) < 2).sum())


CAPTURES = (
    # (file, anim, frame, flipped, cell x, cell y at 1x, water row or None): the frame the game showed, found by
    # matching the tinted strips against the capture (best of every frame, both facings, 1 px steps)
    ("ingame_r8_basin_p1.png", "windup_undertow", 3, True, 376, 104, None),
    ("ingame_r8_basin_p3.png", "move", 0, True, 245, 104, 304),
)


def capture_contrast(path, fr, flip, ox, oy, water_y):
    """Contrast from a real capture (2x, halved). The boss's pixels are the sprite frame's opaque pixels that the
    capture shows in their tinted colour (so the pulpit and effects in front are left out; under the flood every
    sprite pixel counts). Wall = capture pixels 2 to 6 px outside the silhouette. Edge = first non-Ink pixels
    inside the outline, each against the nearest wall pixel; 'figure' leaves out Ember (hazard rim, eyes)."""
    cap = np.array(Image.open(path).convert("RGB"))[::2, ::2].astype(int)
    H0, W0 = cap.shape[:2]
    cap = np.pad(cap, ((0, cm.H), (0, cm.W), (0, 0)))
    g = np.array(fr)
    if flip:
        g = g[:, ::-1]
    full = np.zeros(cap.shape[:2], bool)
    spr = np.zeros_like(cap)
    full[oy:oy + cm.H, ox:ox + cm.W] = g[..., 3] == 255
    spr[oy:oy + cm.H, ox:ox + cm.W] = np.round(g[..., :3] * TINT).astype(int)
    ink = np.zeros_like(full)
    ink[oy:oy + cm.H, ox:ox + cm.W] = _is(g, "N1")
    full[H0:] = False
    full[:, W0:] = False
    vis = full & (np.abs(cap - spr).max(-1) <= 2)
    yy = np.arange(cap.shape[0])[:, None]
    if water_y is not None:
        vis |= full & (yy >= water_y)
    body = vis & ~ink
    Lc = rel(cap)
    d = ndi.distance_transform_edt(~full)
    ring = (d >= 2) & (d <= 6)
    ring[H0:] = False
    ring[:, W0:] = False
    di = ndi.distance_transform_edt(full)
    _, (iy, ix) = ndi.distance_transform_edt(~ring, return_indices=True)
    out = []
    parts = [("all", np.ones_like(full))] if water_y is None else [("above the water", yy < water_y),
                                                                     ("under the water", yy >= water_y)]
    for tag, sel in parts:
        b, r = body & sel, ring & sel
        Lw = float(np.median(Lc[r]))
        Lb = Lc[b]
        ey, ex = np.where(b & (di <= 2.0))
        rr = (np.maximum(Lc[ey, ex], Lc[iy[ey, ex], ix[ey, ex]]) + .05) / (np.minimum(Lc[ey, ex], Lc[iy[ey, ex], ix[ey, ex]]) + .05)
        emb = np.zeros(len(ey), bool)
        for k in ("F3", "F6"):
            emb |= np.abs(cap[ey, ex] - np.round(np.array(pix.RGB[k]) * TINT)).max(-1) <= 2
        rf = rr[~emb]
        q = lambda v: (max(v, Lw) + .05) / (min(v, Lw) + .05)
        out.append((tag, Lw, q(float(np.median(Lb))), q(float(np.percentile(Lb, 10))), float((rr >= 3).mean()),
                    float((rf >= 3).mean()), float(np.median(rf)), float(np.percentile(rf, 10))))
    return out


def round8(A):
    L = []
    L.append("\n## Round 8 (critic-r7-A.md, critic-r7-B.md)\n")
    L.append("Round 7 figures come from the round 7 strips kept in `assets/art/_wip/choirmaster_v2/r7_reference/`. "
             "The round 7 section of this file is kept below this one.\n")
    L.append("### Outline: Ink 2 x 2 blocks, doubled and interior Ink (critic B fix 3)\n")
    L.append("Blocks: whole strip. Doubled: Ink with no open 4-neighbour touching edge Ink, per frame (min to max). "
             "Interior: Ink neither on the edge nor touching it, per frame (in round 8 only the eye sockets, plus effect "
             "rings drawn over the body).\n")
    L.append("| Strip | Blocks r7 | Blocks r8 | Doubled r7 | Doubled r8 | Interior r7 | Interior r8 |")
    L.append("|:-|-:|-:|:-|:-|:-|:-|")
    rng = lambda v: "%d to %d" % (min(v), max(v))
    for a, fr in list(A.items()) + [("Warden idle", warden_idle())]:
        old = r7_strip(a, len(fr)) if a in A else None
        new = [ink_stats(f) for f in fr]
        o = [ink_stats(f) for f in old] if old else None
        L.append("| %s | %s | %d | %s | %s | %s | %s |" % (
            a, sum(x[0] for x in o) if o else "", sum(x[0] for x in new), rng([x[1] for x in o]) if o else "",
            rng([x[1] for x in new]), rng([x[2] for x in o]) if o else "", rng([x[2] for x in new])))
    L.append("\nInterior Ink that is not an eye socket became the darkest tone of the material it sits in (T1 on "
             "cloth and water, N2 on linen and pipes, N5 between bone); Ink filling an inside corner of the outline "
             "took the colour beside it, so diagonal outlines step 1 px (cm.thin_ink). The round 7 corner stairs "
             "(ink_stairs) are gone.\n")
    L.append("### Isolated pixels, share of opaque, whole strip\n")
    L.append("| Animation | Round 7 | Round 8 |")
    L.append("|:-|-:|-:|")
    def share(frs):
        c = o = 0
        for f in frs:
            x, _, y = iso_px(f)
            c += x
            o += y
        return 100.0 * c / max(o, 1)
    for a, fr in A.items():
        old = r7_strip(a, len(fr))
        L.append("| %s | %s | %.2f%% |" % (a, ("%.2f%%" % share(old)) if old else "n/a", share(fr)))
    L.append("| Warden idle | | %.2f%% |" % share(warden_idle()))
    L.append("\nThinning the outline to 1 px first raised this to 0.64 to 1.32% (lone Ink pixels on every 45 degree step). "
             "cm.join_steps then joins each lone edge step to its diagonal neighbour through the open outside corner, "
             "which joins that neighbour too, so a 45 degree run becomes 2 px runs on every other step rather than a "
             "full stair; a corner is skipped where it would make a 2 x 2 Ink block or close an Ink pixel's last open "
             "side, so the outline stays 1 px (blocks and doubled Ink in the table above are measured after it). "
             "Lead target: under 0.5% in every strip.\n")
    L.append("### Cloak tones, frame 0 (critic A fix 1)\n")
    L.append("Share of teal pixels (T1 to T6) in each frame. T3 carries the shadow clusters (armpit wedge, the "
             "front arm's cast shadow, the fold troughs from the knee line), T5 the lit planes (hood crown and "
             "shoulders under the T6 rim, sleeve tops). Across the knee line each knee is a 2 to 3 px T3 sag crescent "
             "under a T5 ridge, and the hem folds drop from it.\n")
    keys = ("T1", "T2", "T3", "T4", "T5", "T6")
    L.append("| Frame | " + " | ".join(keys) + " |")
    L.append("|:-|" + "-:|" * len(keys))
    for a in ("idle_p1", "idle", "move"):
        old = r7_strip(a, len(A[a]))
        for lab, im in (("round 7", old[0] if old else None), ("round 8", A[a][0])):
            if im is None:
                continue
            t = tone_share(im, keys)
            L.append("| %s %s f0 | %s |" % (lab, a, " | ".join("%.0f%%" % t[k] for k in keys)))
    L.append("\n### Linen planes (critic A fix 1, critic B fix 4)\n")
    L.append("Mean relative luminance of the linen by thirds, top to bottom, and its colour shares (N7 highlight, N6 "
             "chest, N5 ribs to knees, N4 knees to hem, N3 fold shadows below the knee only).\n")
    keys = ("N3", "N4", "N5", "N6", "N7")
    L.append("| Frame | Upper | Middle | Lower | " + " | ".join(keys) + " |")
    L.append("|:-|-:|-:|-:|" + "-:|" * len(keys))
    for a in ("idle_p1", "idle"):
        old = r7_strip(a, len(A[a]))
        for lab, im in (("round 7", old[0] if old else None), ("round 8", A[a][0])):
            if im is None:
                continue
            r = linen_thirds(im)
            t = tone_share(im, keys, rows=(95, 224), cols=(140, 215))
            L.append("| %s %s f0 | %.3f | %.3f | %.3f | %s |" % (lab, a, r[0][0], r[0][1], r[0][2],
                                                               " | ".join("%.0f%%" % t[k] for k in keys)))
    L.append("\n### Crown metal, top 40 rows, frame 0 (critic A fix 2, critic B fix 4)\n")
    L.append("Round 8 pipes: N4 shadow band, N5 body, N6 lit half, a 2 px N7 highlight run under the T6 outer edge, "
             "and a 1 px N6 edge on the inner flank wherever it meets open air (round 7: Ink against N4 there). The "
             "count includes the hood and face in those rows.\n")
    keys = ("N2", "N4", "N5", "N6", "N7", "T6")
    L.append("| Frame | " + " | ".join(keys) + " |")
    L.append("|:-|" + "-:|" * len(keys))
    for a in ("idle_p1", "idle", "idle_p3"):
        old = r7_strip(a, len(A[a]))
        for lab, im in (("round 7 " + a, old[0] if old else None), ("round 8 " + a, A[a][0])):
            if im is None:
                continue
            c = crown_tones(im)
            L.append("| %s f0 | " % lab + " | ".join(str(c[k]) for k in keys) + " |")
    L.append("\n### Figure height (critic A fix 4)\n")
    L.append("Figure redrawn without the floor ripples, top of the centre pipe to the hem's Ink edge.\n")
    L.append("| Animation | Round 7 | Round 8 |")
    L.append("|:-|:-|:-|")
    r7h = {"idle_p1": "174 174 175 171 173 174 173 176", "idle": "175 175 177 172 173 174 173 175"}
    for a in ("idle_p1", "idle"):
        fh = [bbox_h(cm.draw(dict(q, ripple=False)))[0] for q in anims.IDLE_PARAMS[a]]
        L.append("| %s | %s | %s |" % (a, r7h[a], " ".join(str(h) for h in fh)))
    L.append("\nThe idles keep the hem's lowest point on one row (hem_floor), so only the head and crown bob, on twos.\n")
    L.append("### Effects and motion (critic A fix 5, critic B fix 5)\n")
    L.append("| Measure | Round 7 | Round 8 |")
    L.append("|:-|:-|:-|")
    sl = A["attack_crescendo_slam"]
    o = r7_strip("attack_crescendo_slam", 4)
    L.append("| Single-pixel Ember clusters, attack_crescendo_slam per frame | %s | %s |" % (
        " ".join(str(f3_singles(f)) for f in o) if o else "n/a", " ".join(str(f3_singles(f)) for f in sl)))
    o = r7_strip("windup_undertow", 4)
    L.append("| Single-pixel Ember clusters, windup_undertow per frame | %s | %s |" % (
        " ".join(str(f3_singles(f)) for f in o) if o else "n/a", " ".join(str(f3_singles(f)) for f in A["windup_undertow"])))
    L.append("| Final-verse notation strokes, smallest stroke | 1 px tall rows | 2 x 2 px (every cell of a mark doubled) |")
    for a in ("idle", "idle_p3"):
        o = r7_strip(a, 8)
        f = lambda fr: [residual(fr[i], fr[(i + 1) % 8]) for i in range(8)]
        vo, vn = (f(o) if o else None), f(A[a])
        L.append("| %s shape residual per step, range (mean) | %s | %.1f to %.1f (%.1f) |" % (
            a, ("%.1f to %.1f (%.1f)" % (min(vo), max(vo), sum(vo) / 8)) if vo else "n/a", min(vn), max(vn), sum(vn) / 8))
    o = r7_strip("attack_crescendo_slam", 4)
    L.append("| attack_crescendo_slam shape residual f2 to f3 | %s | %.1f |" % (
        ("%.1f" % residual(o[2], o[3])) if o else "n/a", residual(sl[2], sl[3])))
    L.append("\n### Contrast from the round 8 captures (boss lift 0.8, pulpit 56 px in front)\n")
    L.append("Measured on `ingame_r8_basin_p1.png` and `ingame_r8_basin_p3.png` (2x, halved). See capture_contrast() "
             "for the method. WCAG ratios.\n")
    L.append("| Capture | Frame shown | Part | Wall median L | Body median vs wall | Body 10th pct vs wall | Edge at 3:1, all | Edge at 3:1, figure | Figure edge median | Figure edge 10th pct |")
    L.append("|:-|:-|:-|-:|-:|-:|-:|-:|-:|-:|")
    for fn, a, k, flip, ox, oy, wy in CAPTURES:
        p = os.path.join(EVID, fn)
        if not os.path.exists(p):
            continue
        for row in capture_contrast(p, A[a][k], flip, ox, oy, wy):
            L.append("| %s | %s f%d | %s | %.4f | %.2f:1 | %.2f:1 | %.0f%% | %.0f%% | %.2f | %.2f |" % (
                (fn, a, k, row[0], row[1], row[2], row[3], 100 * row[4], 100 * row[5], row[6], row[7])))
    L.append("\nSame method on a capture of the round 7 art under the round 8 lighting (same seed, same frame), basin_p1: "
             "body median 3.26:1, edge at 3:1 50% all and 67% figure. Under the flood in p3 the overlay, not the sprite, "
             "sets the hem's value (a room-side setting). "
             "The body median is a threshold reading: under the boss tint T4 shows at 3.28:1 and N5 at 2.78:1 against "
             "this wall, and the visible body is split almost exactly in half at 3:1 (53% of body pixels at 3:1 or "
             "better in basin_p1, 50% above the water in basin_p3, measured on these captures), so a 1% shift in "
             "tone share moves the median between those two values. The round 8 finish (knee sag crescents, a T5 "
             "ridge in place of the knee dash) put p3 on the N5 side; the edges, which carry the silhouette, are "
             "unchanged at 98% figure edge at 3:1 above the water.")
    return L


def metrics(A):
    bg = backdrop()
    L = []
    allf = [f for fr in A.values() for f in fr]
    bad, abad, keys = palette_check(allf)
    L.append("# Drowned Choirmaster v2: metrics\n")
    L.append("Round 8. Observations from `assets/art/_wip/choirmaster_v2/build.py`, not verdicts. Cell %d x %d, anchor (%d, %d)."
             % (cm.W, cm.H, cm.ANCHOR[0], cm.ANCHOR[1]))
    L.append("\n## Palette and alpha\n")
    L.append("- Off-palette colours (master 32 plus Drowned Teal T): **%d** across %d frames." % (bad, len(allf)))
    L.append("- Pixels with alpha other than 0 or 255: **%d**." % abad)
    L.append("- Accent ramps used: %s (one allowed)." % (sorted({k[0] for k in keys if k[0] in 'HMTV'}) or "none"))
    L.append("- Colours used (%d): %s." % (len(keys), ", ".join(keys)))
    warm = [k for k in keys if k[0] in "WFH"]
    L.append("- Warm colours present: %s (eyes F3 per art bible 5.3, glint F3/F6 per 4.3)." % (", ".join(warm) or "none"))
    L.append("\n## Height\n")
    L.append("Figure height is measured on the loop frames redrawn without the floor ripples (the hem bottom row "
             "to the top of the centre pipe). Bounding height includes the ripples and, in idle_p3, the hover and halo.\n")
    for a in ("idle_p1", "idle", "idle_p3"):
        fh = [bbox_h(cm.draw(dict(q, ripple=False))) for q in anims.IDLE_PARAMS[a]]
        hs = [bbox_h(f) for f in A[a]]
        L.append("- %s: figure heights %s (frame 0 rows %d to %d); bounding heights %s." % (
            a, " ".join(str(h[0]) for h in fh), fh[0][1], fh[0][2], " ".join(str(h[0]) for h in hs)))
    edge = []
    for a, fr in A.items():
        for i, f in enumerate(fr):
            al = np.array(f)[..., 3] == 255
            n = int(al[0].sum() + al[:, 0].sum() + al[:, -1].sum())
            if n:
                edge.append("%s f%d (%d px)" % (a, i, n))
    L.append("\nOpaque pixels on the top, left or right border of the 320 x 224 cell (clipped effects): %s."
             % (", ".join(edge) if edge else "**none** in any frame"))
    L.append("\n## Tell pose change (silhouette, idle against the held tell frame)\n")
    L.append("Share of pixels in the union of the two silhouettes that are in only one of them (effects included).\n")
    L.append("| Tell | Compared with | Change | Glint pixels (F3 + F6) on the held frame | Total ms |")
    L.append("|:-|:-|-:|-:|-:|")
    for w, base in (("windup", "idle"), ("windup_baton_wave", "idle_p1"), ("windup_summon_wisps", "idle_p1"),
                    ("windup_undertow", "idle_p1"), ("windup_crescendo_slam", "idle"),
                    ("windup_final_verse", "idle_p3")):
        L.append("| %s | %s f0 | %.1f%% | %d | %d |" % (w, base, sil_change(A[base][0], A[w][-1]), glint_px(A[w][-1]),
                                                     sum(anims.TIMING[w][0])))
    L.append("\nVersion 1 measured 23% (critic-acts23-r1-B.md); round 1 45 to 47%; the shipped Warden 49%.")
    L.append("\n## Silhouette difference between special tells (held frames)\n")
    L.append("Same measure, held tell frame against held tell frame, both on the same anchor. Lead target: 30% or more "
             "for every pair.\n")
    T = anims.SPECIAL_TELLS
    L.append("| | " + " | ".join(x.replace("windup_", "") for x in T) + " |")
    L.append("|:-|" + "-:|" * len(T))
    low = 100.0
    for x in T:
        row = []
        for y in T:
            if x == y:
                row.append("")
            else:
                v = sil_change(A[x][-1], A[y][-1])
                low = min(low, v)
                row.append("%.1f%%" % v)
        L.append("| %s | %s |" % (x.replace("windup_", ""), " | ".join(row)))
    L.append("\nLowest pair: **%.1f%%**." % low)
    L.append("\n## Outline change per step (shape residual)\n")
    L.append("Critic B's measure: share of the silhouette union that differs between consecutive frames once the best "
             "whole-figure shift of up to 4 px is removed, so a rigid bob scores near 0. Loops include last to first. "
             "Lead target for the idles: 8 to 12% per step.\n")
    L.append("| Animation | Per step (%) | Mean |")
    L.append("|:-|:-|-:|")
    for a in ("idle_p1", "idle", "idle_p3", "move", "attack", "attack_baton_wave", "attack_crescendo_slam", "hurt",
              "death"):
        fr = A[a]
        loop = anims.TIMING[a][1]
        n = len(fr)
        v = [residual(fr[i], fr[(i + 1) % n]) for i in range(n if loop else n - 1)]
        L.append("| %s | %s | %.1f |" % (a, " ".join("%.1f" % x for x in v), sum(v) / len(v)))
    L.append("\n## Attack body change (effects removed)\n")
    L.append("Each attack frame redrawn without its smear, hazard, ripples and glint, so only the body is measured. "
             "Shape residual as above (best shift of up to 4 px removed). Target: above 20% across frames 1 to 3.\n")
    L.append("| Attack | f0 to f1 | f1 to f2 | f2 to f3 | f1 to f3 | f1 against idle f0 | f1 to f2 silhouette, shipped frames |")
    L.append("|:-|-:|-:|-:|-:|-:|-:|")
    for a, base in (("attack", "idle"), ("attack_baton_wave", "idle_p1"), ("attack_crescendo_slam", "idle")):
        bo = [body_only(q) for q in anims.ATTACK_PARAMS[a]]
        ib = body_only(anims.IDLE_PARAMS[base][0])
        L.append("| %s | %.1f%% | %.1f%% | %.1f%% | %.1f%% | %.1f%% | %.1f%% |" % (
            a, residual(bo[0], bo[1]), residual(bo[1], bo[2]), residual(bo[2], bo[3]), residual(bo[1], bo[3]),
            residual(ib, bo[1]), sil_change(A[a][1], A[a][2])))
    L.append("\n## Isolated pixels per strip\n")
    L.append("Opaque pixels with no same-colour 4-neighbour, as a share of opaque pixels (critic B's measure, Ink "
             "outline included). The shipped Cellar Warden idle measures 0.76%, the Croupier's Champion idle 2.24%. "
             "Target: 1.0% or under per strip.\n")
    L.append("| Strip | Isolated, all colours | Isolated, Ink excluded |")
    L.append("|:-|-:|-:|")
    for a, fr in A.items():
        t = [iso_px(f) for f in fr]
        n, ni, o = sum(x[0] for x in t), sum(x[1] for x in t), sum(x[2] for x in t)
        L.append("| %s | %.2f%% | %.2f%% |" % (a, 100.0 * n / o, 100.0 * ni / o))
    L.append("\n## Per-frame pixel change\n")
    L.append("Percentage of pixels in the union of two consecutive frames that differ (loops include last to first). "
             "0 to 5% would be a duplicated frame. Death also lists the changed pixel count per step.\n")
    L.append("| Animation | Frames | frame_ms | Changes (%) |")
    L.append("|:-|-:|:-|:-|")
    for a, fr in A.items():
        ms, loop = anims.TIMING[a]
        n = len(fr)
        ds = [change(fr[i], fr[(i + 1) % n])[0] for i in range(n if loop else n - 1)]
        L.append("| %s | %d | %s | %s |" % (a, n, ",".join(map(str, ms)), " ".join("%.1f" % d for d in ds)))
    dd = [change(A["death"][i], A["death"][i + 1])[1] for i in range(len(A["death"]) - 1)]
    L.append("\nDeath changed pixels per step: %s." % ", ".join(map(str, dd)))
    L.append("\n## Contrast against the Act 2 background\n")
    L.append("Method as critic-acts23-r1-B.md: the frame stands with its feet on the floor line (row %d) of far + mid at "
             "stage x 160, 320 and 480. Edge pixels are the first non-Ink pixels inside the outer Ink outline; "
             "each is compared with the background pixel behind it (WCAG ratio).\n" % FLOOR)
    L.append("| Frame | Edge pixels at 3:1 or better (x 160 / 320 / 480) | Median edge ratio | 10th percentile | Body median L | Body vs background |")
    L.append("|:-|:-|-:|-:|-:|-:|")
    rows = [("idle_p1 f0", A["idle_p1"][0]), ("idle f0", A["idle"][0]), ("idle_p3 f0", A["idle_p3"][0]),
            ("move f0", A["move"][0]), ("windup_final_verse f5", A["windup_final_verse"][-1])]
    of = old_frame()
    if of is not None:
        rows.append(("version 1 idle f0", of))
    for name, im in rows:
        r = edge_contrast(im, bg)
        Lb, bc = body_contrast(im, bg)
        L.append("| %s | %s | %.2f | %.2f | %.3f | %.2f:1 |" % (
            name, " / ".join("%.0f%%" % (100 * x[0]) for x in r), np.mean([x[1] for x in r]),
            np.mean([x[2] for x in r]), Lb, bc))
    if os.path.exists(PLATE):
        plate = np.array(Image.open(PLATE).convert("RGB"))
        L.append("\n## Contrast in the real game, simulated on the wall plate (round 8: boss lift 0.8)\n")
        L.append("The Basin as the game draws it: `/tmp/shots/basin_p1.png` (2x) halved to 1x. The wall behind the boss "
                 "is `ingame_basin_wall_plate_1x.png`, a capture of the same room and camera with the boss elsewhere "
                 "(it matches basin_p1 on 99.8% of the pixels above the boss). Round 8: the frame takes the Act 2 boss "
                 "room's tint with the boss lift the game now applies, lerp(#6f97a6 x 0.82, white, 0.8) = 0.871 / "
                 "0.897 / 0.907 per channel (rooms.json ambience 2 boss_lift), faces the hero and stands where the boss stands in basin_p1. Edge "
                 "pixels as above, each against the real wall pixel behind it; body = all non-Ink pixels.\n")
        L.append("| Frame | Edge at 3:1 or better | Median edge | 10th pct | Body median L | Body mean L | Wall median L | Body median vs wall | Body mean vs wall |")
        L.append("|:-|-:|-:|-:|-:|-:|-:|-:|-:|")
        rows_ = [("idle_p1 f0", A["idle_p1"][0]), ("idle f0", A["idle"][0]), ("idle_p3 f0", A["idle_p3"][0]),
                 ("move f0", A["move"][0])]
        for nm, im in rows_:
            v = ingame(im, plate)
            v = (100 * v[0],) + v[1:]
            L.append("| %s | %.0f%% | %.2f | %.2f | %.4f | %.4f | %.4f | %.2f:1 | %.2f:1 |" % ((nm,) + v))
        for nm, fn in (("idle_p1 f0", "idle-p1"), ("idle f0", "idle")):
            st = Image.open(os.path.join(HERE, "r5_reference", "%s_%s_strip08.png" % (PREFIX, fn))).convert("RGBA")
            v = ingame(st.crop((0, 0, 320, 224)), plate)
            v = (100 * v[0],) + v[1:]
            L.append("| round 5 %s | %.0f%% | %.2f | %.2f | %.4f | %.4f | %.4f | %.2f:1 | %.2f:1 |" % ((nm,) + v))
        L.append("\nThe round 5 rows are the round 5 art under today's lighting. The wall plate itself was captured "
                 "before the lift and is unchanged by it (the lift only touches the boss sprite). Real captures with the "
                 "lift: `ingame_r8_basin_p1.png`, `ingame_r8_basin_p3.png`; measured from those captures in the round 8 section.")
    L.append("\n## Idle change against the Cellar Warden (round 6)\n")
    L.append("Same two measures on the shipped Warden idle (`assets/art/sprites/cellar_warden/`): pixel change "
             "(share of the union of two consecutive frames that differs in any colour) and silhouette change (share "
             "of the union in only one silhouette), loops including last to first.\n")
    L.append("| Idle | Pixel change per step (%) | Mean pixel | Mean silhouette |")
    L.append("|:-|:-|-:|-:|")
    for nm, fr in (("Cellar Warden idle", warden_idle()), ("idle_p1", A["idle_p1"]), ("idle", A["idle"]),
                   ("idle_p3", A["idle_p3"])):
        n = len(fr)
        cs = [change(fr[i], fr[(i + 1) % n])[0] for i in range(n)]
        ss = [sil_change(fr[i], fr[(i + 1) % n]) for i in range(n)]
        L.append("| %s | %s | %.1f | %.1f |" % (nm, " ".join("%.1f" % x for x in cs), np.mean(cs), np.mean(ss)))
    L.append("\nRound 5 measured 31.5 (idle_p1), 33.1 (idle) and 35.6 (idle_p3) mean pixel change.")
    L.append("\n## 1 px streaks and hairlines (round 6)\n")
    L.append("Runs of 3 px or more of one colour that are 1 px wide across, with another non-Ink colour on both "
             "sides (vertical streaks and horizontal hairlines), frame 0. Round 5 idle_p1 f0 had 721 such pixels; the "
             "Warden idle f0 has 38. What remains sits in the face (lip lines, kept on purpose) and the hood lining.\n")
    L.append("| Frame | Streak pixels |")
    L.append("|:-|-:|")
    for nm, im in (("Cellar Warden idle f0", warden_idle()[0]), ("idle_p1 f0", A["idle_p1"][0]),
                   ("idle f0", A["idle"][0]), ("idle_p3 f0", A["idle_p3"][0]), ("move f0", A["move"][0])):
        L.append("| %s | %d |" % (nm, streaks(np.array(im))))
    L.append("\n## Boss rim thickness (4.6.3)\n")
    L.append("Every T6 pixel in the top 60 rows of the figure (pipes, hood, shoulders) whose pixel above is not T6 "
             "starts a top edge; the table gives the T6 run down from it. Edges against open air and against the "
             "pipes behind both count. Side edges are not in this count.\n")
    L.append("| Frame | Top edges | T6 run 2 px or more | Median run |")
    L.append("|:-|-:|-:|-:|")
    for name, im in (("idle_p1 f0", A["idle_p1"][0]), ("idle f0", A["idle"][0]), ("idle_p3 f0", A["idle_p3"][0])):
        a_ = np.array(im)
        op = a_[..., 3] == 255
        t6 = (a_[..., :3] == np.array(pix.RGB["T6"])).all(-1) & op
        y0 = int(np.where(op.any(axis=1))[0][0])
        runs = []
        for x in range(a_.shape[1]):
            for y in range(max(y0, 1), y0 + 60):
                if t6[y, x] and not t6[y - 1, x]:
                    n = 0
                    while t6[y + n, x]:
                        n += 1
                    runs.append(n)
        if runs:
            L.append("| %s | %d | %.0f%% | %d |" % (name, len(runs), 100.0 * np.mean(np.array(runs) >= 2),
                                                    int(np.median(runs))))
    L.append("\n## Rim continuity on crown, hood and shoulders (round 6)\n")
    L.append("Outer edge pixels (first non-Ink pixel inside the outer Ink outline) in the top 60 rows of the figure, "
             "by colour. Round 6 gives the pipes the T6 act rim, so the crown's edge is T6 as well as the hood's and "
             "the shoulders'. Bone = the hands, baton and face where they reach the outline.\n")
    L.append("| Frame | Edge pixels | T6 | Bone | Other |")
    L.append("|:-|-:|-:|-:|:-|")
    for name, im in (("idle_p1 f0", A["idle_p1"][0]), ("idle f0", A["idle"][0]), ("idle_p3 f0", A["idle_p3"][0]),
                     ("move f0", A["move"][0])):
        a_ = np.array(im)
        op = a_[..., 3] == 255
        ink = op & (a_[..., :3] == np.array(pix.RGB["N1"])).all(-1)
        pb = np.pad(op, 1)
        outer = ink & ~(pb[:-2, 1:-1] & pb[2:, 1:-1] & pb[1:-1, :-2] & pb[1:-1, 2:])
        po = np.pad(outer, 1)
        edge = op & ~ink & (po[:-2, 1:-1] | po[2:, 1:-1] | po[1:-1, :-2] | po[1:-1, 2:])
        y0 = int(np.where(op.any(axis=1))[0][0])
        edge[y0 + 60:] = False
        ks = [INV.get(tuple(int(v) for v in a_[y, x, :3]), "?") for y, x in zip(*np.where(edge))]
        n = len(ks)
        t6 = sum(k == "T6" for k in ks)
        bone = sum(k in ("N5", "N6", "N7", "N8") for k in ks)
        oth = {}
        for k in ks:
            if k != "T6" and k not in ("N5", "N6", "N7", "N8"):
                oth[k] = oth.get(k, 0) + 1
        L.append("| %s | %d | %.0f%% | %.0f%% | %s |" % (name, n, 100.0 * t6 / n, 100.0 * bone / n,
                                                        ", ".join("%s %d" % kv for kv in sorted(oth.items())) or "none"))
    # round 5: hem contact and the outer rim down the cope's sides
    L.append("\n## Hem contact with the water\n")
    L.append("Each frame is redrawn without its water (figure only) to find the hem: every column whose lowest "
             "figure pixel lies in the figure's bottom 12 rows is a hem column. Gap = transparent rows between that "
             "pixel and the water below it in the shipped frame. Target: 0 in every column of idle, idle_p1 and move.\n")
    L.append("| Animation | Hem columns per frame | Columns with a gap | Largest gap (px) |")
    L.append("|:-|:-|-:|-:|")
    for a in ("idle_p1", "idle", "move"):
        cols, gaps, big = [], 0, 0
        for q, full in zip(anims.IDLE_PARAMS[a], A[a]):
            fo = np.array(cm.draw(dict(q, ripple=False, wake=None)))[..., 3] == 255
            fu = np.array(full)[..., 3] == 255
            ys = np.where(fo.any(1))[0]
            bot = ys[-1]
            n = 0
            for x in range(fo.shape[1]):
                col = np.where(fo[:, x])[0]
                if not len(col) or col[-1] < bot - 11:
                    continue
                n += 1
                y = col[-1] + 1
                g = 0
                while y < fu.shape[0] and not fu[y, x]:
                    g += 1
                    y += 1
                if y >= fu.shape[0]:
                    continue        # the cell's bottom edge, nothing below to meet
                if g:
                    gaps += 1
                    big = max(big, g)
            cols.append(n)
        L.append("| %s | %s | %d | %d |" % (a, " ".join(map(str, cols)), gaps, big))
    L.append("\n## Outer rim down the cope's sides (4.6.3)\n")
    L.append("Rows 140 to 200 of the cell (elbow to hem): the first non-Ink pixel inside the outer Ink outline on "
             "the left and on the right edge of the figure. Share of rows where it is T6.\n")
    L.append("Rows where the edge is not T6 are listed by what stands there instead: bone (a hand or the "
             "baton passing the edge) or T5 (the bounce light on a sleeve's underside).\n")
    L.append("| Frame | Left edge T6 | Right edge T6 | Other rows (left / right) |")
    L.append("|:-|-:|-:|:-|")
    for a, i in (("idle_p1", 0), ("idle", 0), ("move", 0), ("idle", 4)):
        arr = np.array(A[a][i])
        op = arr[..., 3] == 255
        ink = op & (arr[..., :3] == np.array(pix.RGB["N1"])).all(-1)
        t6 = op & (arr[..., :3] == np.array(pix.RGB["T6"])).all(-1)
        hl = hr = n = 0
        other = ({}, {})
        for y in range(140, 201):
            xs = np.where(op[y])[0]
            if not len(xs):
                continue
            n += 1
            xl = xs[0]
            while xl < cm.W - 1 and ink[y, xl]:
                xl += 1
            xr = xs[-1]
            while xr > 0 and ink[y, xr]:
                xr -= 1
            hl += int(t6[y, xl])
            hr += int(t6[y, xr])
            for side, xx in ((0, xl), (1, xr)):
                if not t6[y, xx]:
                    k = INV.get(tuple(int(v) for v in arr[y, xx, :3]), "open") if op[y, xx] else "open"
                    k = "bone" if k[0] == "N" else k
                    other[side][k] = other[side].get(k, 0) + 1
        L.append("| %s f%d | %.0f%% | %.0f%% | %s / %s |" % (
            a, i, 100.0 * hl / max(n, 1), 100.0 * hr / max(n, 1),
            ", ".join("%s %d" % kv for kv in sorted(other[0].items())) or "none",
            ", ".join("%s %d" % kv for kv in sorted(other[1].items())) or "none"))
    L.extend(round8(A))
    L.append("")
    L.append(open(os.path.join(HERE, "r7_reference", "metrics_r7_section.md")).read().rstrip())
    L.append(NOTES)
    return "\n".join(L) + "\n"


NOTES = """
## Notes for the critics

- Sources: `assets/art/_wip/choirmaster_v2/cm.py` (figure and effects), `anims.py` (poses and timings), `build.py`
  (strips, sprite.json, this file). They import the shared acts23 `pix.py` and `enemies/rig.py` unchanged.
  `v1_reference/` holds the version 1 strips, `r1_reference/` the round 1 strips, `r5_reference/` the round 5 idles,
  `r6_reference/` the round 6 strips, `r7_reference/` the round 7 strips.
- Round 8 cloak (critic A fix 1): the 1 px fold lines are gone. A 2 to 3 px T3 wedge sits under the rear arm, the
  front arm casts a 3 px T3 shadow on the cope under it (it follows the arm), and across the knee line each knee
  carries a 2 px T5 cap with the folds breaking from under it: T3 troughs that start 2 px wide on the knee line and
  open to 6 to 8 px at the hem drips, with a 2 px T2 crease only in the lowest part of the widest. Every fold ends
  at the hem. The hood crown has a T5 plane under the 2 px T6 rim. The round 7 lift of the skirt's side planes now
  takes T2 to T3 only, so the T3 troughs keep their value.
- Round 8 linen (critic A fix 1, critic B fix 4): three tones plus a highlight in planes that fall from the light:
  an N7 highlight on the chest, N6 chest plane, N5 from the ribs to the knees, N4 from the knees to the hem; each
  boundary curves up at the sides. The full-height cast-shadow stripe and centre crease are gone: the cope's cast
  shadow stops at the ribs and the only folds start below the knee.
- Round 8 pipes (critic A fix 2, critic B fix 4): N4 / N5 / N6 plus a 2 px N7 highlight run, T6 on the top lip and
  outer edge, and a 1 px N6 edge on the inner flank against open air (round 7 had Ink against N4 there).
- Round 8 outline (critic B fix 3): one 1 px Ink outer line. Interior Ink takes the local material's darkest tone
  (T1, N2, N5); Ink is kept only for the eye sockets (the hood opening is T1 lining, the mouth N2). Inside corners
  of the outline are filled with the neighbouring colour, so diagonals step 1 px; the round 7 corner stairs are
  removed. The generic idle's rear arm now hangs wholly behind the cope, so no sleeve fragments notch its flank.
- Round 8 height (critic A fix 4): idle_p1 and idle hold the hem's lowest point on one row and bob only the
  upper body on twos: 176 at frame 0, 175 to 177 through the loop.
- Round 8 small fixes: notation marks on the final-verse ring are drawn in 2 x 2 cells; a hazard's Ember rim has no
  lone pixel (one takes a neighbour with it); idle and idle_p3 carry an even sideways hem drift and a fuller hem
  wave; attack_crescendo_slam f3 lets the cope swing back past centre and the baton keep falling.
- Round 7 pipes (critic A fix 1): organ metal, not ice. Each pipe is Pewter N6 on its outer half, Ash N5 in the
  middle and Dusk N4 on the inner (shadow) side, with a 2 px Soot N2 mouth notch and a 2 px N7 lip under it about a
  third of the way down the part that shows above the hood. T6 sits only on the 2 px top lip and a 1 px outer edge;
  the inner edge was Ink against N4 (round 8: N6). The sunk pipes in the death remains use the same metal.
- Round 7 lower half (critic A fix 2): below the knee the outer 13 px of each side of the skirt go up a step (T2 to
  T3, T3 to T4) on a slanted line, so the folds further in keep their depth; on the narrow right panel that
  takes in the lower front band as well. The linen is lit from the top: N6 on
  the upper third (its lower edge curves down at the centre), N5 in the middle, N4 only in a band at the hem; the
  cope's cast shadow and the creases are one step under the zone they cross, so N3 appears only at the hem. The
  1 px N6 ridge lines are gone; the creases start 3 px wide.
- Round 7 waterline (critic B fix 1): the water layer sits one row higher on its 2 x 2 grid and every open pixel
  next to it takes Ink: the band's ends, its lower edge on row 223 and any top edge in the open. The wake's loose
  clusters in move are left without Ink.
- Round 7 clean-up (critic A fix 3 and 5, critic B fix 3): the left back-panel fold and knee pleat start 2 px
  wide with 3 px creases (no 1 px spurs); 45 degree Ink steps are joined into stairs (isolated table); the open
  hands are flat bone with no T6 rim, three 3 px fingers with 2 px tips and an Ink gap between them past the
  knuckles; attack_crescendo_slam f3 keeps the cope 3 px out to the strike side.
- Cell 320 x 224, anchor (160, 223), art bible 5.1; keys, file names, frame counts and timings are unchanged from
  round 5. Poses are drawn on a 352 x 256 working grid and cropped by (16, 32).
- Round 6 value (critic A fix 1, critic B fix 3): the cope's lit planes go up a step. The cope body is flat T4
  (no T3 bottom band and no per-column light band); a T5 plane runs under every top-facing edge of the hood and
  shoulders with the 2 px T6 rim above it, the front panel's lit face is T5 from shoulder to knee, and each sleeve
  part carries a T5 top side, T4 body and T3 then T2 only on its hanging third. The crown pipes now take the T6 act
  rim (1 px on every edge against open air, 2 px on top edges) instead of the C5 metal highlight, so crown, hood
  and shoulders carry one unbroken T6 rim (rim continuity table). The 1 px outer rim down the cope's sides now
  runs to the hem, and the outer edge of the weed hair takes T6 rather than T5. The real-game table gives the
  numbers on the Basin's own wall under its tint; body 3:1 is out of reach of the palette there (see the note
  under that table).
- Round 6 eyes: each socket is Ink with a 2 x 2 Ember F3 eye (2 x 3 when he blazes in phase 3 and the phase shift).
- Round 6 face (critic A watch item, critic B fix 1): a drowned choirmaster's own face, not a long mask. Shorter and
  broader (a skull 21 px across over a broad jaw), in three clear planes under the top key: the brow in the hood's
  shadow (N6, N5 under the brim), the cheek facing the light (N7) with a 2 px N8 cheekbone highlight directly under
  the near eye and a sunken N5 hollow beneath it, and the jaw turning down (N6); the far side turns away in N6.
  The mouth is a wide singing oval (N2) with an N6 upper lip line and an N5 lower lip line, N7 teeth along its top
  when it opens, and two 2 px strands of T4 weed hanging from the lower lip over the chin. A small N4 nasal notch
  sits beside the nose; the soft patch right of the eye is gone.
- Round 6 cloth (critic A fix 2): the cope's front bands are one flat T2 strip; every fold wedge, crease and lit
  ridge on the cope and the linen starts at least 2 px wide; a last pass turns any remaining run of 3 px or more
  that is 1 px across into a 2 px fold (when darker or lighter than both sides) or merges it into the closer side
  (when it is a step between them). The face is left out of that pass. Streak table above.
- Round 6 idle (critic A fix 3): the cope and linen are flat fills with shaped planes that ride on the cloth (the
  T5 band follows the top edge, folds hang from points on the hem), so nothing is reshaded per column each frame.
  The idles bob on twos: the upper body holds for two frames, the hem (and in idle_p3 the hover) steps on the other
  frames, the pipes rock at 40% of round 5's swing, the weed hair sways about half as far and the ripples spread
  less, while the hands, baton and cloth outline still move every frame. Pixel change now sits at the Warden's
  level (table above).
- Round 6 attacks (critic B fix 2): on the crescendo slam's overshoot (f2) the torso rebounds 3 px while the cope
  keeps swinging 2 to 4 px further to the strike side (flare_r 8 to 12, hem shift 6 to 9), and the baton hand lifts
  with the rebound; f3 settles. The water (pool, ripples, wake, and the waterline in intro and death) is drawn on
  its own layer snapped to 2 x 2 blocks, so the waterline band is made of 2 px clusters with no 1 px dashes.
- Tells (4.3): the full Candle flash covers f0 and f1 of every tell; the counter-move happens on f1 under the
  flash; f2 rises into the pose; f3 holds it with the Ember glint. Attacks (5.5): every frame 60 to 80 ms.
- Hazards drawn into the sprite (baton-wave crest, crescendo splash crown, undertow geysers) keep the jagged edge,
  Ember F3 rim inside the Ink ring and F3 tick marks (4.3). The death splash is room water and carries no red.
- Death f6 in the Act 2 composite: the dark-then-teal block behind the sinking figure is the base of the
  background portcullis, not the sprite.
"""


# --------------------------------------------------------------------------- sheets
def union_box(frames, pad=4):
    x0, y0, x1, y1 = cm.W, cm.H, 0, 0
    for f in frames:
        bb = f.getbbox()
        if bb:
            x0, y0, x1, y1 = min(x0, bb[0]), min(y0, bb[1]), max(x1, bb[2]), max(y1, bb[3])
    return (max(x0 - pad, 0), max(y0 - pad, 0), min(x1 + pad, cm.W), min(y1 + pad, cm.H))


def contact(A, scale=2):
    rows = []
    for a, fr in A.items():
        box = union_box(fr)
        bw, bh = box[2] - box[0], box[3] - box[1]
        ms = anims.TIMING[a][0]
        row = Image.new("RGBA", (len(fr) * (bw + 2) * scale, bh * scale + 16), BGCOL + (255,))
        for i, f in enumerate(fr):
            cell = Image.new("RGBA", (bw, bh), pix.RGB["N3"] + (255,))
            cell.alpha_composite(f.crop(box))
            row.paste(cell.resize((bw * scale, bh * scale), Image.NEAREST), (i * (bw + 2) * scale, 16))
        ImageDraw.Draw(row).text((4, 2), "%s  %d frames  %s ms = %d ms" % (a, len(fr), ",".join(map(str, ms)), sum(ms)),
                                 fill=pix.RGB["N7"])
        rows.append(row)
    W = max(r.width for r in rows)
    H = sum(r.height + 6 for r in rows)
    out = Image.new("RGBA", (W, H), BGCOL + (255,))
    y = 0
    for r in rows:
        out.alpha_composite(r, (0, y))
        y += r.height + 6
    return out


def on_bg(f, sx=320):
    bg = backdrop()
    bg.alpha_composite(f, (sx - cm.ANCHOR[0], FLOOR - cm.ANCHOR[1]))
    return bg


def keyframes(A):
    keys = [("idle_p1", 0), ("idle", 2), ("idle_p3", 2), ("move", 1), ("windup_baton_wave", 3),
            ("windup_crescendo_slam", 3), ("attack_crescendo_slam", 1), ("windup_final_verse", 5),
            ("phase_shift", 4), ("intro", 3), ("death", 3), ("death", 6)]
    panels = []
    for a, i in keys:
        im = on_bg(A[a][i])
        d = ImageDraw.Draw(im)
        d.rectangle((0, 0, 200, 12), fill=pix.RGB["N1"])
        d.text((3, 1), "%s f%d (1x)" % (a, i), fill=pix.RGB["N7"])
        panels.append(im)
    cols = 3
    rows = (len(panels) + cols - 1) // cols
    out = Image.new("RGBA", (640 * cols + 4 * (cols - 1), 360 * rows + 4 * (rows - 1)), (0, 0, 0, 255))
    for k, p in enumerate(panels):
        out.alpha_composite(p, ((k % cols) * 644, (k // cols) * 364))
    return out


def gif(frames, ms, path, scale=2, loop=True):
    box = union_box(frames, pad=10)
    x0 = 320 - cm.ANCHOR[0]
    y0 = FLOOR - cm.ANCHOR[1]
    outs = []
    for f in frames:
        im = on_bg(f).crop((x0 + box[0], y0 + box[1], x0 + box[2], y0 + box[3])).convert("RGB")
        outs.append(im.resize((im.width * scale, im.height * scale), Image.NEAREST))
    outs[0].save(path, save_all=True, append_images=outs[1:], duration=ms, loop=0, disposal=1, optimize=False)


# --------------------------------------------------------------------------- main
def main():
    A = anims.frames()
    for a, fr in A.items():
        assert len(fr) == len(anims.TIMING[a][0]), a
        for f in fr:
            assert f.size == (cm.W, cm.H)
    mode = sys.argv[1]
    if mode == "preview":
        d = sys.argv[2]
        os.makedirs(d, exist_ok=True)
        contact(A).save(os.path.join(d, "contact.png"))
        keyframes(A).save(os.path.join(d, "keys.png"))
        open(os.path.join(d, "metrics.md"), "w").write(metrics(A))
        for a, fr in A.items():
            pix.strip(fr).save(os.path.join(d, fname(a, len(fr))))
        for a in A:
            gif(A[a], anims.TIMING[a][0], os.path.join(d, "%s.gif" % a))
        return
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(EVID, exist_ok=True)
    for p in glob.glob(os.path.join(OUT, "*.png")) + glob.glob(os.path.join(OUT, "*.png.import")):
        os.remove(p)
    js = {"cell": [cm.W, cm.H], "anchor": [cm.ANCHOR[0], cm.ANCHOR[1]], "anims": {}}
    for a, fr in A.items():
        ms, loop = anims.TIMING[a]
        fn = fname(a, len(fr))
        pix.strip(fr).save(os.path.join(OUT, fn))
        js["anims"][a] = {"file": fn, "frames": len(fr), "fps": pix.fps_for(ms), "loop": loop, "frame_ms": ms}
    with open(os.path.join(OUT, "sprite.json"), "w") as fh:
        json.dump(js, fh, indent=2)
        fh.write("\n")
    contact(A).save(os.path.join(EVID, "contact_sheet_2x.png"))
    keyframes(A).save(os.path.join(EVID, "keyframes_1x_act2.png"))
    for a in A:
        gif(A[a], anims.TIMING[a][0], os.path.join(EVID, "anim_%s_2x.gif" % a))
    if os.path.exists(PLATE):
        ingame_sheet(A, os.path.join(EVID, "ingame_value_basin_1x.png"))
    open(os.path.join(EVID, "metrics.md"), "w").write(metrics(A))


if __name__ == "__main__":
    main()
