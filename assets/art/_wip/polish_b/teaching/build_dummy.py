"""build_dummy.py: Mara's straw man for the teaching room (polish B item 7.1).

A code-drawn prop on the shared pixel rig (../../acts23/pix.py): half a keg
for a foot, an oak post, a burlap sack body stuffed with straw on a crossbar,
a sack head under a dented pot, and a red rag at the neck. Master palette
plus one accent ramp, Hearthlight, for the candle rim (H5) along the top
edges; 1 px Ink outline; a bullseye with a 2 x 2 Candle centre.

Strips (64 x 64 cell, feet at [32, 63]), all drawn leaning to the right (the
game mirrors them for a blow from the right):
  idle  1 frame
  hit   6 frames: knocked back, overshoot, rock forward, settle
  heavy 7 frames: knocked further, the pot jumps, a longer settle

Every frame is the same parts re-posed about the keg top (shapes are
re-rasterised, never rotated bitmaps), the head and the arm tufts lag the
body for follow-through.

Run: python3 build_dummy.py   (writes ../../../sprites/training_dummy/ and
contact sheets to production/qa/evidence/polish-b/p7-tavern/teaching/)
"""
from __future__ import annotations

import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "acts23"))
import pix  # noqa: E402

W, H = 64, 64
AX, AY = 32, 63
OUT = os.path.join(HERE, "..", "..", "..", "sprites", "training_dummy")
EVID = os.path.join(HERE, "..", "..", "..", "..", "..", "production", "qa", "evidence", "polish-b", "p7-tavern", "teaching")

BURLAP = pix.Mat(["W2", "W3", "W4", "W5"], light=0.2, shadow=0.36, hl=False)
HEAD = pix.Mat(["W3", "W4", "W5", "W6"], light=0.5, shadow=0.16, hl=False)
STRAW = pix.Mat(["W4", "W5", "W6", "W6"], light=0.45, shadow=0.2, side=False, hl=False)
OAK = pix.Mat(["W1", "W2", "W3", "W4"], light=0.2, shadow=0.36)
POST = pix.Mat(["W1", "W2", "W3"], light=0.3, shadow=0.3, hl=False)
IRON = pix.Mat(["N4", "N5", "N6"], light=0.5, shadow=0.0, side=False, hl=False)
POT = pix.Mat(["N4", "N5", "N6", "N7"], light=0.26, shadow=0.3)
RAG = pix.Mat(["F1", "F2", "F3", "F4"], light=0.3, shadow=0.3, side=False)

PIVOT = (AX, 46.0)
UP = -4.0


def frame(body=0.0, head=0.0, arms=0.0, pot=0.0, rag=0.0, squash=0.0):
    """One pose. Angles in degrees, positive leans right. body: the whole
    upper figure about the keg top; head, arms: extra lag on top of it; pot:
    px the pot lifts off the head; rag: extra swing of the rag tails."""
    f = pix.Frame(W, H)
    c = f.c

    def R(p, extra=0.0, about=None):
        q = pix.rot((p[0], p[1] + UP), PIVOT, body)
        if extra and about is not None:
            q = pix.rot(q, pix.rot((about[0], about[1] + UP), PIVOT, body), extra)
        return q

    # --- the foot: half a keg, standing on its cut end -------------------
    keg = c.poly([(24, 64), (23, 46), (41, 46), (40, 64)])
    keg |= c.ellipse(AX, 55.0, 11.6, 9.5) & c.rect(0, 46, W, 64)
    keg_m = f.add(keg, OAK, shadow=3, rim=False)
    # two iron hoops on clean oak: no stave lines, which read as streaks
    for y in (49, 60):
        f.add(c.rect(20, y, 44, y + 2) & keg_m, IRON, shadow=0, rim=False, clean=False, line=False)
    # the bung
    f.over(c.rect(31, 54, 33, 56) & keg_m, "W1")

    # --- the post --------------------------------------------------------
    p0, p1 = R((AX, 51)), R((AX, 22))
    f.add(c.capsule(p0, p1, 2.0, 1.8), POST, shadow=1, rim=False)

    # --- crossbar and straw hands ---------------------------------------
    sh = (AX, 30.5)
    la, ra = R((AX - 15, 31.5), arms, sh), R((AX + 15, 29.5), arms, sh)
    f.add(c.capsule(la, ra, 1.6, 1.6), POST, shadow=1)
    for end, sgn in ((la, -1), (ra, 1)):
        tuft = c.empty()
        for k, (dx, dy) in enumerate(((3.5, -2.0), (4.0, 1.5))):
            tip = (end[0] + sgn * dx + arms * 0.04, end[1] + dy + abs(arms) * 0.03)
            tuft |= c.capsule(end, tip, 1.7, 1.1)
        f.add(tuft, STRAW, shadow=0, clean=True, rim=False)
        # the twine that binds the tuft
        b = (end[0] - sgn * 1.0, end[1])
        f.over(c.capsule((b[0], b[1] - 1.6), (b[0], b[1] + 1.6), 0.6), "W2")

    # --- straw skirt under the sack --------------------------------------
    hem = R((AX, 46.5))
    # (four fat clumps, each 2 px or more at the tip, so the straw reads as
    # bundles at 1x rather than a fringe of single pixels)
    skirt = c.empty()
    for dx in (-5.5, -2.0, 2.0, 5.5):
        a = R((AX + dx * 0.9, 44.0))
        tip = (hem[0] + dx * 1.2 - body * 0.05, hem[1] + 3.0 - abs(dx) * 0.15)
        skirt |= c.capsule(a, tip, 2.2, 1.3)
    f.add(skirt, STRAW, shadow=0, rim=False)

    # --- the sack body ----------------------------------------------------
    tc = R((AX, 37.5))
    torso = c.ellipse(tc[0], tc[1], 8.6 + squash, 9.2 - squash, rot=body)
    sh_l, sh_r = R((AX - 8, 31.5)), R((AX + 8, 31.5))
    torso |= c.capsule(sh_l, sh_r, 2.6, 2.6)
    torso_m = f.add(torso, BURLAP, shadow=2)
    # rope belt
    b0, b1 = R((AX - 9, 42.0)), R((AX + 9, 42.0))
    # (a dark W1 row with lit twists, so it splits the sack's browns in two)
    belt = c.capsule(b0, b1, 1.0, 1.0) & torso_m
    f.over(belt, "W1")
    for k in range(-8, 9, 3):
        q = R((AX + k, 41.6))
        f.px(int(q[0]), int(q[1]), "W3")
    # painted target: a bullseye, Ember ring, Bone ring, Ember ring and a
    # 2 x 2 Candle centre (centred on a pixel corner so the centre is square)
    t = R((AX, 36.5))
    tc0 = (round(t[0]), round(t[1]))
    for r, key in ((4.6, "F3"), (3.5, "N7"), (2.3, "F3"), (1.1, "N8")):
        f.over(c.ellipse(tc0[0], tc0[1], r, r) & torso_m, key)

    # --- straw at the neck -------------------------------------------------
    neck = R((AX, 28.5))
    ruff = c.empty()
    for dx in (-5, -2.5, 0, 2.5, 5):
        tip = R((AX + dx * 1.3, 31.5 + abs(dx) * 0.2), head * 0.4, (AX, 28.5))
        ruff |= c.capsule(neck, tip, 1.5, 0.8)
    f.add(ruff, STRAW, shadow=0, rim=False)

    # --- the rag -----------------------------------------------------------
    k0 = R((AX - 4.5, 28.5))
    k1 = R((AX + 4.5, 28.5))
    f.add(c.capsule(k0, k1, 1.5, 1.5), RAG, shadow=0, rim=False)
    tail_a = (k0[0] - 3.0 - rag * 0.08, k0[1] + 5.5 - abs(rag) * 0.03)
    tail_b = (k0[0] - 0.5 - rag * 0.10, k0[1] + 7.5 - abs(rag) * 0.04)
    f.add(c.capsule(k0, tail_a, 1.4, 0.8) | c.capsule(k0, tail_b, 1.3, 0.8), RAG, shadow=0, rim=False)

    # --- the head ------------------------------------------------------------
    hp = (AX, 28.0)
    hc = R((AX, 21.5), head, hp)
    ang = body + head
    hm = f.add(c.ellipse(hc[0], hc[1], 6.2, 6.4, rot=ang), HEAD, shadow=1, rim=False)
    # stitched cross eyes and a seam mouth
    # (a 3 px stitched X each: it reads as a sewn straw man, not a face)
    for ex in (-3.0, 3.0):
        e = pix.rot((hc[0] + ex, hc[1] + 0.4), hc, ang)
        ex0, ey0 = int(round(e[0])) - 1, int(round(e[1])) - 1
        for dx, dy in ((0, 0), (2, 0), (1, 1), (0, 2), (2, 2)):
            f.px(ex0 + dx, ey0 + dy, "W1")
    m0 = pix.rot((hc[0] - 2.2, hc[1] + 3.8), hc, ang)
    m1 = pix.rot((hc[0] + 2.4, hc[1] + 3.8), hc, ang)
    f.over(c.line(m0, m1, 1.0) & hm, "W1")
    # the pot helmet, dented, with a handle stub at the back
    pc = pix.rot((hc[0], hc[1] - 4.8 - pot), hc, ang + pot * 2.0)
    dome = c.ellipse(pc[0], pc[1], 6.6, 4.6, rot=ang) & ~c.ellipse(pc[0], pc[1] + 5.0, 9.0, 3.4, rot=ang)
    brim0 = pix.rot((pc[0] - 7.4, pc[1] + 1.8), pc, ang)
    brim1 = pix.rot((pc[0] + 7.4, pc[1] + 1.8), pc, ang)
    f.add(dome | c.capsule(brim0, brim1, 1.1, 1.1), POT, shadow=1, cast=False)
    d = pix.rot((pc[0] + 2.6, pc[1] - 1.2), pc, ang)
    f.over(c.ellipse(d[0], d[1], 1.4, 1.0), "N4")
    g = pix.rot((pc[0] - 2.6, pc[1] - 2.2), pc, ang)
    f.px(int(g[0]), int(g[1]), "N8")
    f.px(int(g[0]) + 1, int(g[1]), "N8")
    return f


def render(**kw):
    # Hearthlight H5 rim: the room's candles catch the pot helmet, the
    # shoulders and the crossbar from above (the one accent ramp).
    return frame(**kw).render(rim_key="H5", rim_top=0.6, rim_side=0.0)


# A slow breath of cellar draught: only the rag tails and the hand tufts stir.
IDLE = [dict(), dict(rag=12, arms=1), dict(rag=22, arms=2), dict(rag=12, arms=1)]
IDLE_MS = [420, 260, 420, 260]
HIT = [
    dict(body=9, head=-7, arms=-8, rag=-30, squash=0.6),
    dict(body=15, head=4, arms=6, rag=10, pot=0.5),
    dict(body=8, head=9, arms=10, rag=40),
    dict(body=-5, head=5, arms=4, rag=30),
    dict(body=3, head=-3, arms=-3, rag=-10),
    dict(body=-1, head=1, arms=0, rag=5),
]
HIT_MS = [40, 60, 70, 80, 80, 90]
HEAVY = [
    dict(body=13, head=-10, arms=-12, rag=-40, squash=0.9),
    dict(body=24, head=3, arms=8, rag=0, pot=2.0),
    dict(body=18, head=13, arms=14, rag=50, pot=1.0),
    dict(body=3, head=10, arms=8, rag=45),
    dict(body=-9, head=2, arms=-4, rag=10),
    dict(body=5, head=-5, arms=-4, rag=-20),
    dict(body=-2, head=2, arms=1, rag=5),
]
HEAVY_MS = [40, 70, 80, 80, 80, 80, 90]


def check(img, name):
    a = np.array(img)
    ok = pix.allowed("H")
    cols = {tuple(px[:3]) for px in a.reshape(-1, 4) if px[3] == 255}
    bad = cols - ok
    assert not bad, (name, bad)
    assert set(np.unique(a[..., 3])) <= {0, 255}, name


def sheet(strips, bg=(0x2E, 0x25, 0x36), scale=4):
    w = max(s.size[0] for s in strips)
    h = sum(s.size[1] for s in strips)
    out = Image.new("RGBA", (w, h), bg + (255,))
    y = 0
    for s in strips:
        out.alpha_composite(s, (0, y))
        y += s.size[1]
    return out.resize((w * scale, h * scale), Image.NEAREST)


def main():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(EVID, exist_ok=True)
    js = {"cell": [W, H], "anchor": [AX, AY], "anims": {}}
    strips = []
    for name, poses, ms, loop in (("idle", IDLE, IDLE_MS, True), ("hit", HIT, HIT_MS, False), ("heavy", HEAVY, HEAVY_MS, False)):
        frames = [render(**p) for p in poses]
        st = pix.strip(frames)
        check(st, name)
        fn = "prop_training-dummy_%s_strip%02d.png" % (name, len(frames))
        st.save(os.path.join(OUT, fn))
        js["anims"][name] = {"file": fn, "frames": len(frames), "fps": pix.fps_for(ms), "loop": loop, "frame_ms": ms}
        strips.append(st)
    with open(os.path.join(OUT, "sprite.json"), "w") as fh:
        json.dump(js, fh, indent=2)
        fh.write("\n")
    sheet(strips).save(os.path.join(EVID, "dummy_contact_4x.png"))
    sheet(strips, scale=1).save(os.path.join(EVID, "dummy_contact_1x.png"))
    print("ok", [s.size for s in strips])


if __name__ == "__main__":
    main()
