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


def metrics(A):
    bg = backdrop()
    L = []
    allf = [f for fr in A.values() for f in fr]
    bad, abad, keys = palette_check(allf)
    L.append("# Drowned Choirmaster v2: metrics\n")
    L.append("Round 5. Observations from `assets/art/_wip/choirmaster_v2/build.py`, not verdicts. Cell %d x %d, anchor (%d, %d)."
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
    L.append("| Attack | f0 to f1 | f1 to f2 | f2 to f3 | f1 to f3 | f1 against idle f0 |")
    L.append("|:-|-:|-:|-:|-:|-:|")
    for a, base in (("attack", "idle"), ("attack_baton_wave", "idle_p1"), ("attack_crescendo_slam", "idle")):
        bo = [body_only(q) for q in anims.ATTACK_PARAMS[a]]
        ib = body_only(anims.IDLE_PARAMS[base][0])
        L.append("| %s | %.1f%% | %.1f%% | %.1f%% | %.1f%% | %.1f%% |" % (
            a, residual(bo[0], bo[1]), residual(bo[1], bo[2]), residual(bo[2], bo[3]), residual(bo[1], bo[3]),
            residual(ib, bo[1])))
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
    # round 5: hem contact and the outer rim down the cope's sides
    L.append("\n## Hem contact with the water (round 5)\n")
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
    L.append("\n## Outer rim down the cope's sides (round 5, 4.6.3)\n")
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
    L.append(NOTES)
    return "\n".join(L) + "\n"


NOTES = """
## Notes for the critics

- Sources: `assets/art/_wip/choirmaster_v2/cm.py` (figure and effects), `anims.py` (poses and timings), `build.py`
  (strips, sprite.json, this file). They import the shared acts23 `pix.py` and `enemies/rig.py` unchanged.
  `v1_reference/` holds the version 1 strips, `r1_reference/` the round 1 strips and sprite.json.
- Cell 320 x 224, anchor (160, 223), art bible 5.1. Poses are drawn on a 352 x 256 working grid and cropped by
  (16, 32). Round 5 stands the figure 2 px lower so the hem reaches the water; figure height is unchanged.
- Materials (5.4), four in all, each 3 tones plus a highlight under the top key (4.6.2): teal cope (sleeves, hood,
  lining, bands and weed hair belong to it), linen alb (N4 shadow, N5 body, N6 lit chest and fold lips, N7
  highlight), bone (mask, hands, baton), steel pipes on the C ramp. Mid values: bone N7, linen N5, pipes C4.
- Round 5 sleeves (critic A fix 1): each sleeve is an upper arm tapering from the shoulder into the elbow, a cloth
  point that breaks the outline on the outer side of the elbow, a narrow forearm, and a bell cuff that opens to
  about 2.5 times the forearm's width at the wrist (a heavy lower lip droops when the forearm is level). The base
  is flat T4; a T3 band and then a T2 band run along each part's hanging side, and the T1 cuff mouth shows where
  the hand comes out. The sleeve's underside edge pixel takes T5, light bounced up off the water, instead of the
  T6 rim, so the underside reads as shadow and still stands off the room (4.5).
- Round 5 hands: the fist round the baton is a knuckled bone block (three knuckle bumps along its top) and the
  open hand is a palm with three chunky 2 to 3 px fingers fanned so Ink shows between their tips, plus a thumb.
  Both are flat N7 with an N6 shadow side (the side facing down) and 2 px N8 highlights on the knuckles.
- Round 5 cloth (critic A fix 2): the linen is flat N5; the per-column tone steps that made parallel vertical
  N4/N5 strips in the lower third are gone. Below the knee the centre fold splits into one broad N4 wedge that
  sweeps to the left drip (with a short N6 lit lip) and one short narrow wedge low on the right, both widening to
  the hem. Cope folds now range from a 9 px trough to a 2 px pleat, and only the broad folds carry a T5 ridge.
  The collar and lining open in a short V under the chin, where the linen takes the chin's N4 cast shadow. The
  soft N8 patch beside the eye is replaced by one 2 px N8 cheekbone highlight on N7 and a 2 px nose ridge.
- Round 5 water (critic B fix 1): he wades in a shallow T3 pool whose top passes behind the hem and whose T4 front
  lip curves under it, with T4 foam where the hem's points dip; the hem contact table above shows no gap in any
  hem column of idle, idle_p1 or move. The hem's underside is not lit: its edge pixel is T4, the cope's body
  tone, and the C6 foam band and foam clusters are gone. Ripple rings are 1.7 px so they stay unbroken lines.
  When he hovers (idle_p3, tells) the pool stays on the water and the gap under the hem is meant.
- Rim (4.6.3): T6 is 2 px thick on top- and side-facing cloth edges above the shoulder line; round 5 adds a 1 px
  T6 outer rim down both side edges of the cope from the shoulder line to the hem (critic B fix 2, table above).
- Round 5 motion (critic A fix 3, critic B fix 3): the plain idle's baton hand beats two beats to the bar, a 3 px
  downbeat and rebound one frame behind the breath, and the baton tip swings 9 to 12 degrees a frame behind the
  hand. Tells move the cope: summon wisps draws it in tight, crescendo slam sweeps it out to the strike side,
  final verse flares it wide; the lowest pair between special tells rises from 32.3% to the value above. The
  crescendo slam's cope swings through the blow between impact and overshoot (f1 to f2 body change in the attack
  table).
- Tells (4.3): the full Candle flash covers f0 and f1 of every tell; the 2 to 4 px counter-move happens on f1
  under the flash; f2 rises into the pose; f3 holds it with the Ember glint. Tell totals are unchanged.
- Attacks (5.5): every frame 60 to 80 ms; round 5 brings the last (recovery) frame from 100 ms to 80 ms. Totals:
  attack 300 ms, baton wave 300 ms, crescendo slam 300 ms. Smears carry the Ember F3 rim inside their Ink ring.
- Hazards drawn into the sprite (baton-wave crest, crescendo splash crown, undertow geysers) have a jagged edge, an
  Ember F3 rim inside the Ink ring and F3 tick marks on the waterline (4.3). The splash when the dropped baton lands
  in death is room water and carries no red.
- The rune circle and halo use sung marks (notes, a rest, a fermata, a bell), not letters, with 2 px strokes.
- Cleanliness: effect fragments under 4 px grow to 2 x 2 clusters; ripple fragments under 8 px beside the figure
  are dropped; a last pass recolours any non-Ink pixel with no same-colour 4-neighbour. Fold wedges start at least
  2 px wide so they no longer break into 1 px dashes.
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
    open(os.path.join(EVID, "metrics.md"), "w").write(metrics(A))


if __name__ == "__main__":
    main()
