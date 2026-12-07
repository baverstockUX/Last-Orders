"""The Rat King's throne (rat_king phase 1) and the per-attack extras that
switch his finished sheet on.

The finished sheet (assets/art/_wip/acts23/enemies/rat_king.py, staged as
sprite.pending.json) draws him on his own feet, which is phase 2. Phase 1 he
is carried: a litter made from a cask (a lid for the platform, a fan of
broken staves bound by two hoops for the back, a wine cushion) borne on the
backs of his court, two rows of rats with their tails knotted together at
the rear. Every throne frame is the same king rig, re-posed and lifted onto
the platform, composited between the litter's back and front layers, so the
seated and dismounted king are the same drawing.

Animations added to the sidecar: throne_idle, throne_move (the court
scurries), throne_windup / throne_attack (the sceptre command),
throne_windup_plague_cough (cheeks swell, mould glow), throne_attack_crown_toss
(the crown has left his head), throne_hurt, throne_phase (phase change: he
rears, leaps down and lands in front of the litter), and for phase 2
windup_plague_cough and attack_crown_toss. PROPS: throne_empty (the litter
left where he got off, the court still shuffling under it).
"""
import math

import numpy as np
from PIL import Image

from scipy import ndimage as ndi

from bosslib import pix, glint, tube, strokes, flat
from enemies import rat_king as rk

SPEC = {"cell": (320, 224), "anchor": [160, 223], "tier": "boss", "ramp": "M", "prefix": "boss_rat-king", "id": "rat_king",
        "merge": "sprite.json"}

LIFT = 29                      # platform top above the floor, px
PLAT_Y = 222 - LIFT            # 198
WOOD = pix.Mat(["W1", "W2", "W3", "W4"], line="N1", light=0.3, shadow=0.3, side=False)
STAVE = pix.Mat(["W2", "W3", "W4"], line="N1", light=0.12, shadow=0.3, hl=False)
STAVE_D = pix.Mat(["W1", "W2", "W3"], line="N1", light=0.12, shadow=0.3, hl=False)
HOOP = pix.Mat(["N1", "N2", "N3"], line="N1", light=0.4, shadow=0.2, hl=False, side=False)
CUSHION = pix.Mat(["F1", "F2", "F3"], line="N1", light=0.4, shadow=0.3, hl=False, side=False)
RAT = [pix.Mat(["N3", "N4", "N5"], line="N2", light=0.34, shadow=0.3, hl=False, side=False),
       pix.Mat(["N2", "N3", "N4"], line="N1", light=0.34, shadow=0.3, hl=False, side=False),
       pix.Mat(["N4", "N5", "N6"], line="N3", light=0.34, shadow=0.3, hl=False, side=False)]
RAT_F = [pix.Mat(["N4", "N5", "N6"], line="N1", light=0.34, shadow=0.3, hl=False, side=False),
         pix.Mat(["N3", "N4", "N5"], line="N1", light=0.34, shadow=0.3, hl=False, side=False),
         pix.Mat(["N5", "N6", "N7"], line="N1", light=0.34, shadow=0.3, hl=False, side=False)]
PINK = rk.PINK


class FurFrame(pix.Frame):
    """The king's rig frame with a fur and head-rim pass after the render:
    saw-tooth tufts where the fur's light, mid and shadow tones meet, sparse
    3 px fur ticks in the mid tone, and the boss rim (2 px, Cellar Mould M6)
    on every up-facing edge of the crown and both ears. Flash frames (all
    Bone) are left alone because only fur and gold colours are rewritten."""
    FURS = None
    jit = (0, 0)

    def render(self, **kw):
        img = super().render(**kw)
        a = np.array(img)
        h, w = a.shape[:2]
        owner = np.full((h, w), -1, int)
        for i, (m, mat, o) in enumerate(self.parts):
            owner[m] = i
        for m, key in self.overlays:
            owner[m] = -1
        for m, key in self.after:
            owner[m] = -1

        def col(key):
            return np.all(a[..., :3] == pix.RGB[key], axis=-1) & (a[..., 3] == 255)

        def paint(mask, key):
            a[mask, :3] = pix.RGB[key]

        X, Y = np.meshgrid(np.arange(w), np.arange(h))
        jx, jy = self.jit
        U, V = X - jx, Y - jy
        def sh(m, dy, dx=0):
            """m moved dy px down and dx px right (negative: up, left), no wrap."""
            out = np.zeros_like(m)
            ys = slice(max(dy, 0), h + min(dy, 0))
            yd = slice(max(-dy, 0), h + min(-dy, 0))
            xs = slice(max(dx, 0), w + min(dx, 0))
            xd = slice(max(-dx, 0), w + min(-dx, 0))
            out[ys, xs] = m[yd, xd]
            return out

        saw_l = (U % 6) < 2
        saw_s = ((U + 3) % 6) < 2
        for mat, (S, M, L) in ((rk.FUR, ("N3", "N4", "N5")), (rk.FUR_D, ("N2", "N3", "N4"))):
            for i, (m, pm, o) in enumerate(self.parts):
                if pm is not mat:
                    continue
                vis = owner == i
                if not vis.any():
                    continue
                thick = float(ndi.distance_transform_edt(m).max())
                wl = int(np.clip(round(thick * 0.45), 2, 5)) + 2      # the rim takes the first two rows
                ws = int(np.clip(round(thick * 0.5), 2, 7))
                # key from above and a little left: a lit band under the top edge, a
                # shadow band over the lower right edge, both with saw-tooth tufts
                # (2 px wide, 2 px longer, every 6 px) so the tones meet as fur
                lit = (m & ~sh(m, wl, 1)) | (m & ~sh(m, wl + 3, 1) & saw_l)
                shade = (m & ~sh(m, -ws, -(ws // 2))) | (m & ~sh(m, -(ws + 3), -(ws // 2)) & saw_s)
                cm, cl, cs = col(M) & vis, col(L) & vis, col(S) & vis
                paint(lit & (cm | cs) & ~shade, L)
                paint(shade & ~lit & (cm | cl), S)
                cm = col(M) & vis
                room = ndi.binary_erosion(cm, structure=np.ones((5, 4)))
                seed = room & ((U % 8) == 4) & (((V + (U // 8) * 3) % 7) == 2)
                tick = seed | sh(seed, 1, 1) | sh(seed, 2, 1)
                paint(tick & cm, S)
        # head rim: crown and ears, two rows on every up-facing edge
        head = np.zeros((h, w), bool)
        for i, (m, pm, o) in enumerate(self.parts):
            if pm is rk.GOLD or (pm in (rk.FUR, rk.FUR_D) and o["shadow"] == 0 and o["rim"]):
                head |= owner == i
        op = a[..., 3] == 255
        ink = col("N1")
        air = ~op
        above_air = np.roll(air, 1, axis=0)
        outer_ink = ink & above_air
        up = head & (np.roll(air, 1, axis=0) | np.roll(outer_ink, 1, axis=0))
        rim = up | (head & np.roll(up, 1, axis=0))
        rim &= ~col("N8") & ~col("F2") & ~col("F4")
        paint(rim, "M6")
        return Image.fromarray(a, "RGBA")


def king_(p, **kw):
    """rk.draw with the fur and head-rim pass (see FurFrame)."""
    old = pix.Frame
    FurFrame.jit = (int(round(p.get("bx", 0))), int(round(p.get("by", 0))))
    pix.Frame = FurFrame
    try:
        return rk.draw(p, **kw)
    finally:
        pix.Frame = old


ROPE = pix.Mat(["W4", "W5", "W6"], line="W2", light=0.4, shadow=0.3, hl=False, side=False)
PLANK = [pix.Mat(["W2", "W3", "W4"], line="W1", light=0.1, shadow=0.0, hl=False),
         pix.Mat(["W1", "W2", "W3"], line="N1", light=0.1, shadow=0.0, hl=False),
         pix.Mat(["N3", "N4", "N5"], line="N2", light=0.1, shadow=0.0, hl=False)]
BEARER = [pix.Mat(["N4", "N5", "N6"], line="N3", light=0.3, shadow=0.34, hl=False, side=False),
          pix.Mat(["N3", "N4", "N5"], line="N2", light=0.3, shadow=0.34, hl=False, side=False),
          pix.Mat(["W2", "W3", "W4"], line="W1", light=0.3, shadow=0.34, hl=False, side=False),
          pix.Mat(["N4", "N5", "N6"], line="N3", light=0.3, shadow=0.34, hl=False, side=False)]
BEARER_X = (112, 141, 170, 199)
WALK = (((-7, 0, -2), (6, -2, 2)), ((-5, -2, 0), (4, 0, 0)), ((-3, 0, 2), (2, -2, -2)), ((-5, -2, 0), (4, 0, 0)))


def court_rat(f, c, x, gy, i, step=-1, bob=0):
    """One bearer rat, facing right, about 30 px long and 17 px tall: a
    humped body, a round head with a wedge snout, one big round ear with a
    pink inside, a 2 x 2 Ember eye, a Bone rim along the back and the ear,
    a pink tail curling up behind. step 0..3 walks the legs (fore and hind
    on opposite beats, the lifted foot 2 px up); step -1 stands. The body
    bobs with `bob`, the feet stay on the floor row gy."""
    mat = BEARER[i % 4]
    y = gy + bob
    # tail: up and back in an S
    tw = (0, 1, 0, -1)[step % 4] if step >= 0 else 0
    tm, _ = tube(c, [(x - 9, y - 8), (x - 14, y - 6 + tw), (x - 17, y - 10), (x - 15, y - 14 - tw)], 1.5, 0.9)
    f.add(tm, PINK, shadow=0, rim=False, clean=False)
    # far legs (dark), then body, then near legs
    pose = WALK[step % 4] if step >= 0 else ((-6, 0, 0), (5, 0, 0))
    for (lx, up, sw) in pose:
        fx = x + lx + 3 - sw
        flat(f, c.rect(fx, gy - 5 - up, fx + 3, gy - 1 - up), mat.line)
    body = c.ellipse(x - 1, y - 9, 10.5, 6.5) | c.ellipse(x - 5, y - 8, 7, 7)
    f.add(body, mat, shadow=0, rim=False)
    hx, hy = x + 10, y - 10
    head = c.ellipse(hx, hy, 5.6, 5.0) | c.poly([(hx + 1, hy - 4.2), (hx + 9.5, hy + 0.5), (hx + 9.5, hy + 2.5), (hx + 1, hy + 4.6)])
    f.add(head, mat, shadow=0, rim=False)
    both = body | head
    top = both & ~np.roll(both, 1, axis=0) & (c.X < hx + 5)
    flat(f, top, "N7")
    ear = c.ellipse(hx - 3, hy - 5.5, 3.6, 3.8)
    f.add(ear, mat, shadow=0, rim=False)
    flat(f, c.ellipse(hx - 2.6, hy - 5.0, 2.0, 2.3), "W4")
    flat(f, ear & ~np.roll(ear, 1, axis=0), "N7")
    ex, ey = int(hx + 2), int(hy - 2)
    flat(f, c.rect(ex, ey, ex + 2, ey + 2), "F3")
    flat(f, c.rect(int(hx + 8), int(hy), int(hx + 10), int(hy + 2)), "W5")
    for (lx, up, sw) in pose:
        fx = x + lx + sw
        leg = c.rect(fx, gy - 6 - up, fx + 3, gy - 1 - up)
        f.add(leg, mat, shadow=0, rim=False, clean=False)
        flat(f, c.rect(fx, gy - 2 - up, fx + 5, gy - up), "W4")


def throne_back(back, c, py, wob=0.0):
    """The junk throne's back: five mismatched planks (a door board, two
    cask staves, a grey crate slat, a split board) of uneven height leaning
    a little apart, a crooked cross-brace nailed over them and two rope
    lashings; a candle stub guttering on the tallest plank. Returns the
    plank mask."""
    # (x at the seat, width, top y relative to py, lean px at the top, material, top cut)
    specs = ((99, 9, -86, -7, 1, "split"), (109, 11, -104, -4, 0, "slant"), (121, 10, -121, -1, 1, "round"),
             (132, 10, -96, 2, 2, "flat"), (143, 9, -78, 6, 0, "slant2"))
    planks = c.empty()
    for k, (x0, wd, top, ln, mi, cut) in enumerate(specs):
        yb, yt = py + 2, py + top
        if cut == "slant":
            tops = [(x0 + ln, yt + 5), (x0 + ln + wd, yt)]
        elif cut == "slant2":
            tops = [(x0 + ln, yt), (x0 + ln + wd, yt + 6)]
        elif cut == "round":
            tops = [(x0 + ln, yt + 4), (x0 + ln + 2, yt + 1), (x0 + ln + wd / 2, yt), (x0 + ln + wd - 2, yt + 1), (x0 + ln + wd, yt + 4)]
        elif cut == "split":
            tops = [(x0 + ln, yt), (x0 + ln + 3, yt + 2), (x0 + ln + 4, yt + 9), (x0 + ln + 6, yt + 3), (x0 + ln + wd, yt + 6)]
        else:
            tops = [(x0 + ln, yt), (x0 + ln + wd, yt)]
        m = back.add(c.poly([(x0, yb)] + tops + [(x0 + wd, yb)]), PLANK[mi], shadow=0, rim=False)
        planks |= m
        # lit left edge and sawn top, a grain line, a knot or a nail
        edge = m & ~np.roll(m, 1, axis=1)
        flat(back, edge, PLANK[mi].tones[2])
        cap = m & ~np.roll(m, 1, axis=0)
        flat(back, cap | (m & np.roll(cap, 1, axis=0)), ("W5", "W4", "N6")[mi])
        gx = x0 + wd * 0.6
        strokes(back, c, [((gx + ln * 0.8, yt + 12), (gx + ln * 0.3, yt + 40)), ((gx - 2 + ln * 0.2, yt + 52), (gx - 2, yb - 8))],
                PLANK[mi].tones[0], clip=m)
    # the cross-brace: one board nailed on at a slant, overhanging both ends
    br = c.poly([(94, py - 54), (152, py - 70), (153, py - 63), (95, py - 47)])
    bm = back.add(br, PLANK[0], shadow=0, rim=False)
    flat(back, bm & ~np.roll(bm, 1, axis=0), "W5")
    for nx, ny in ((103, py - 53), (126, py - 60), (146, py - 65)):
        flat(back, c.rect(nx, ny, nx + 2, ny + 2), "N6")
    # rope lashings: two uneven wraps with a cross and a hanging end
    for (xa, ya, xb, yb2) in ((96, py - 30, 150, py - 24), (106, py - 84, 138, py - 88)):
        for dy in (0, 4):
            rm = c.line((xa, ya + dy), (xb, yb2 + dy), 2.2)
            back.add(rm & ndi.binary_dilation(planks, iterations=1), ROPE, shadow=0, rim=False, clean=False)
        kx, ky = xa + 10, ya + 1
        flat(back, c.rect(kx, ky - 1, kx + 4, ky + 5), "W6")
        flat(back, c.rect(kx + 1, ky + 5, kx + 2, ky + 10) | c.rect(kx + 3, ky + 5, kx + 4, ky + 8), "W5")
    end = c.line((149, py - 22), (152, py - 12 + wob), 1.6)
    back.add(end, ROPE, shadow=0, rim=False, clean=False)
    # candle stub on the tallest plank, flame flickers with wob
    cx, cy = 125, py - 122
    back.add(c.rect(cx - 2, cy - 5, cx + 2, cy + 1), pix.Mat(["N6", "N7", "N8"], line="N5", hl=False, side=False, flat=True), shadow=0, rim=False, clean=False)
    fl = c.poly([(cx - 2, cy - 6), (cx + wob * 0.6, cy - 12 - abs(wob) * 0.5), (cx + 2, cy - 6)])
    back.post(fl, "F5")
    back.post(c.rect(cx - 1, cy - 8, cx + 1, cy - 6), "F6")
    return planks


def litter(step=0, bob=0, wob=0.0, cushion=True, moving=False):
    """Back and front layers of the litter as rendered images: behind the
    king the throne back and the seat cushion; in front the near armrest,
    the platform on its two carrying poles and the four bearers."""
    back = pix.Frame(320, 224)
    c = back.c
    py = PLAT_Y + bob
    throne_back(back, c, py, wob)
    # the seat: a crate turned on its side, the cushion on top
    crate = c.rect(112, py - 10, 168, py + 1)
    back.add(crate, PLANK[1], shadow=0, rim=False)
    if cushion:
        back.add(c.ellipse(142, py - 12, 27, 5), CUSHION, shadow=0, rim=False)
        back.over(c.rect(120, py - 15, 160, py - 14), "F4")
    seatf = pix.Frame(320, 224)
    c = seatf.c
    # seat front: crate slats under the cushion
    sm_ = seatf.add(c.rect(110, py - 9, 166, py + 1), PLANK[1], shadow=0, rim=False)
    flat(seatf, sm_ & ~np.roll(sm_, 1, axis=0), "W4")
    for x in (126, 141, 155):
        flat(seatf, c.rect(x, py - 8, x + 1, py + 1), "W1")
    flat(seatf, c.rect(113, py - 5, 115, py - 3) | c.rect(160, py - 5, 162, py - 3), "N6")
    if cushion:
        for x in (118, 150):
            flat(seatf, c.rect(x, py - 9, x + 2, py - 5), "F5")
    front = pix.Frame(320, 224)
    c = front.c
    # near armrest: a post (a turned table leg) and a plank arm with a worn end
    ARM = pix.Mat(["W1", "W2", "W3"], line="N1", light=0.2, shadow=0.3, hl=False, side=False)
    post_ = c.rect(161, py - 23, 165, py + 1)
    front.add(post_, ARM, shadow=0, rim=False)
    arm = c.poly([(112, py - 29), (164, py - 27), (169, py - 25), (169, py - 23), (112, py - 24)])
    am = front.add(arm, ARM, shadow=0, rim=False)
    flat(front, am & ~np.roll(am, 1, axis=0), "W4")
    flat(front, c.rect(116, py - 27, 118, py - 25) | c.rect(162, py - 25, 164, py - 23), "N5")
    # platform: mismatched boards on two poles, iron strap
    front.add(c.capsule((98, py + 9), (228, py + 9), 2.6), pix.Mat(["W1", "W2", "W3"], line="N1", hl=False, side=False), shadow=0, rim=False)
    plat = c.poly([(104, py), (214, py), (218, py + 2), (217, py + 7), (105, py + 7), (102, py + 2)])
    pm = front.add(plat, WOOD, shadow=0, rim=False)
    for x in (128, 151, 172, 195):
        front.over(c.rect(x, py + 1, x + 1, py + 7) & plat, "W1")
    flat(front, c.rect(151, py + 1, 172, py + 3) & pm, "W4")
    # the four bearers, the leading rat in front (drawn right to left)
    for i in (3, 2, 1, 0):
        x = BEARER_X[i]
        court_rat(front, c, x, 222, i, step=(step + i * 2) % 4 if moving else -1,
                  bob=(1 if (i + step) % 2 == 0 else 0) if moving else (1 if (i * 2 + step) % 8 == 0 else 0))
    return (back.render(rim_key="M6", rim_px=1, rim_top=0.2, rim_side=0.0),
            seatf.render(rim_key=None), front.render(rim_key=None))


SIT = 8                        # how far he sinks into the cushion, px


def lap(bob=0, sw=0.0):  # noqa: C901
    """What makes him sit: the cape pooled over the cushion and hanging off
    the back of the litter in two folds, and the near haunch, a big bent
    thigh with the shin tucked under it and a pink foot on the lid."""
    f = FurFrame(320, 224)
    FurFrame.jit = (0, bob)
    c = f.c
    py = PLAT_Y + bob
    cape = c.poly([(118, py - 30), (146, py - 16), (150, py - 5), (138, py - 2), (124, py - 3), (116, py + 6 + sw), (110, py + 9 + sw), (106, py + 2), (108, py - 14)])
    f.add(cape, rk.CLOAK, shadow=0, rim=False)
    strokes(f, c, [((122, py - 22), (116, py + 4)), ((132, py - 16), (126, py - 3))], "N1", clip=cape)
    hem = cape & ~np.roll(cape, -2, axis=0) & (c.X < 126)
    flat(f, hem, "W5")
    thigh = c.ellipse(155, py - 16, 17, 9, rot=-6) | c.ellipse(143, py - 15, 11, 11)
    f.add(c.capsule((168, py - 13), (171, py - 4), 5.0, 3.6), rk.FUR_D, shadow=0, rim=False)
    f.add(c.capsule((169, py - 2), (184, py - 2), 2.8, 2.2), PINK, shadow=0, rim=False)
    f.add(thigh, rk.FUR, shadow=0, rim=False)
    # tufts breaking the haunch outline: rump, under the thigh, the knee
    tuft = c.empty()
    for (tx, ty, dx, dy) in ((134, py - 22, -4, -3), (132, py - 12, -4, 2), (139, py - 6, -3, 3), (150, py - 8, -2, 4), (160, py - 8, -1, 4), (171, py - 19, 3, -3)):
        tuft |= c.poly([(tx - 2, ty - 2), (tx + 2, ty + 2), (tx + dx, ty + dy)])
    f.add(tuft & ~thigh, rk.FUR, shadow=0, rim=False, clean=False, line=False)
    strokes(f, c, [((146, py - 9), (158, py - 8)), ((158, py - 8), (166, py - 11))], "N3", clip=thigh)
    return f.render(rim_key=None)


def shift(img, dx=0, dy=0):
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.alpha_composite(img, (dx, dy)) if dx >= 0 and dy >= 0 else out.paste(img, (dx, dy), img)
    return out


def ground_offset():
    arr = np.array(rk.draw(dict()))
    ys = np.where((arr[..., 3] == 255).any(axis=1))[0]
    return max(0, 223 - int(ys[-1]))


def seated(p, step=0, bob=0, wob=0.0, moving=False, lift=LIFT, king_dx=0, **kw):
    """The king on the litter: his feet on the platform, tail curled along it."""
    q = dict(p)
    q["stand"] = 0              # seated: the standing stance is phase 2 only
    q["by"] = q.get("by", 0) - lift + bob
    feet = q.get("feet", ((132, 0), (170, 0)))
    q["feet"] = tuple((fx, fl + lift - bob) for fx, fl in feet)
    if "tail_pts" not in q:
        tw = q.get("tail", 0.0)
        y = 218 - lift + bob
        q["tail_pts"] = [(134, y - 20), (122, y - 15), (110, y - 17), (101, y - 25 + tw), (100 - tw, y - 35), (106 - tw * 2, y - 41 - tw)]
    else:
        q["tail_pts"] = [(x, y - lift + bob) for x, y in q["tail_pts"]]
    for key in ("hand_f_w", "hand_b_w"):
        if key in q:
            q[key] = (q[key][0], q[key][1] - lift + bob)
    if "glint_at" in q:
        q["glint_at"] = (q["glint_at"][0], q["glint_at"][1] - lift + bob)
    if q.get("lash"):
        q.pop("lash")
    q["by"] = q["by"] + SIT
    king = king_(q, **kw)
    back, seat, front = litter(step=step, bob=bob, wob=wob, moving=moving)
    out = Image.new("RGBA", (320, 224), (0, 0, 0, 0))
    out.alpha_composite(back)
    out.alpha_composite(shift(king, king_dx, 0))
    out.alpha_composite(seat)
    out.alpha_composite(shift(lap(bob, q.get("cloak", 0.0)), king_dx, 0))
    out.alpha_composite(front)
    if kw.get("flash"):
        out = whiten(out)
    return out


def whiten(img):
    """The baked tell flash over the whole composite (Ember eyes kept)."""
    a = np.array(img)
    op = a[..., 3] == 255
    keep = np.all(a[..., :3] == pix.RGB["F3"], axis=-1) | np.all(a[..., :3] == pix.RGB["N1"], axis=-1)
    inner = op & ~keep
    a[inner, :3] = pix.RGB["N8"]
    # interior ink becomes Bone too; only the outer ring stays Ink
    tr = np.pad(~op, 1, constant_values=True)
    outer = op & (tr[:-2, 1:-1] | tr[2:, 1:-1] | tr[1:-1, :-2] | tr[1:-1, 2:])
    ink = op & np.all(np.array(img)[..., :3] == pix.RGB["N1"], axis=-1) & ~outer
    a[ink, :3] = pix.RGB["N8"]
    return Image.fromarray(a, "RGBA")


def cough_glow(img, at, k):
    """Mould-green breath gathering at the snout (post, palette only)."""
    f = pix.Frame(320, 224)
    c = f.c
    x, y = at
    m = c.ellipse(x, y, 5 + 3 * k, 3 + 2 * k)
    f.post(m, "M4")
    f.post(c.ellipse(x - 1, y - 1, 3 + 2 * k, 1.6 + k) & m, "M5")
    for j in range(2 + k * 2):
        f.post(c.rect(x + 6 + j * 4, y - 5 + (j * 5) % 9, x + 8 + j * 4, y - 3 + (j * 5) % 9), "M6" if j % 2 else "L3")
    over = f.render(rim_key=None, outline=False)
    out = img.copy()
    out.alpha_composite(over)
    return out


def frames(only=None):
    out = {}
    off = ground_offset()

    def put(name, ims):
        out[name] = ims

    def want(name):
        return not only or name in only

    if want("throne_idle"):
        ims = []
        for k in range(8):
            t = k * math.pi / 4
            br = 1.0 - math.cos(t)
            ims.append(seated(dict(by=br, tail=0.5 * math.sin(t), cloak=0.5 * math.sin(t + 0.6), hand_f=(208 + math.sin(t), 176 + br * 0.6),
                                   sc=-55 + 3 * math.sin(t), hand_b=(176, 180 + br * 0.5), tilt=1.5 * math.sin(t + 1.0)),
                              bob=(0, 0, 1, 1, 0, 0, 1, 1)[k] if False else 0, wob=math.sin(t), step=k // 2))
        put("throne_idle", ims)
    if want("throne_move"):
        ims = []
        for k in range(6):
            bob = (0, 1, 0, 0, 1, 0)[k]
            ims.append(seated(dict(lean=3, tail=0.6 * math.sin(k * math.pi / 3), cloak=1.0 + 0.6 * math.sin(k * math.pi / 3), hand_f=(210, 174),
                                   sc=-50 + 4 * math.sin(k * math.pi / 3), hand_b=(174, 180), tilt=2 * math.sin(k * math.pi / 3)),
                              step=k, bob=bob, wob=2 * math.sin(k * math.pi / 3), moving=True))
        put("throne_move", ims)
    w0 = dict(by=2, lean=-2, rear=0.1, hand_f=(206, 158), sc=-75)
    w1 = dict(by=0, lean=-2, rear=0.3, hand_f=(230, 128), bend_f=-1, sc=-80, puff=0.0)
    w2 = dict(by=-1, lean=-2, rear=0.4, hand_f=(236, 120), bend_f=-1, sc=-84, jaw=1, glint_at=(180, 102 + off))
    if want("throne_windup"):
        put("throne_windup", [seated(w0, flash=True), seated(w1, flash=True, wob=1), seated(w2, wob=2), seated(w2, wob=2, glint_on=True)])
    a0 = dict(bx=2, lean=8, hand_f=(224, 124), sc=-30)
    a1 = dict(bx=4, lean=14, hand_f=(238, 160), sc=20, cloak=1.5)
    a2 = dict(bx=4, lean=12, hand_f=(236, 168), sc=34, cloak=1.2)
    a3 = dict(bx=2, lean=6, hand_f=(214, 168), sc=-30)
    if want("throne_attack"):
        put("throne_attack", [seated(a0), seated(a1, sm=((196, 136), 50, 40, 300, 60), bob=1), seated(a2, bob=1), seated(a3)])
    if want("throne_attack_crown_toss"):
        nc = dict(crown=False)
        put("throne_attack_crown_toss", [seated(dict(a0, **nc)), seated(dict(a1, **nc), sm=((196, 136), 50, 40, 300, 60), bob=1),
                                         seated(dict(a2, **nc), bob=1), seated(dict(a3, **nc))])
    # Plague Cough tell: the head draws back, the cheeks swell, mould breath gathers
    c0 = dict(by=1, lean=-3, rear=0.1, hand_f=(204, 170), sc=-60, puff=1.0, tilt=-4)
    c1 = dict(by=0, lean=-5, rear=0.2, hand_f=(202, 166), sc=-66, puff=2.5, tilt=-8, jaw=1)
    c2 = dict(by=-1, lean=-7, rear=0.26, hand_f=(200, 164), sc=-70, puff=4.0, tilt=-11, jaw=2)
    if want("throne_windup_plague_cough"):
        fr = [seated(c0, flash=True), seated(c1, flash=True, wob=1), seated(c2, wob=2), seated(c2, wob=2)]
        fr[2] = cough_glow(fr[2], (222, 118 - LIFT + SIT), 1)
        fr[3] = cough_glow(fr[3], (222, 118 - LIFT + SIT), 2)
        put("throne_windup_plague_cough", fr)
    if want("throne_hurt"):
        put("throne_hurt", [seated(dict(bx=-6, lean=-10, hand_f=(194, 148), sc=-110, tilt=-10, jaw=2), bob=1, wob=-2),
                            seated(dict(bx=-3, lean=-5, hand_f=(198, 156), sc=-90, tilt=-5, jaw=1), wob=-1)])
    if want("throne_phase"):
        # he rears on the platform, crouches, leaps down and lands in front of the litter
        seq = [
            (dict(by=1, lean=-4, rear=0.2, hand_f=(212, 150), sc=-70, jaw=1), LIFT, 0),
            (dict(by=-1, lean=-6, rear=0.5, hand_f=(232, 118), bend_f=-1, sc=-86, jaw=2, puff=1.0), LIFT, 0),
            (dict(by=-2, lean=-6, rear=0.6, hand_f=(236, 112), bend_f=-1, sc=-88, jaw=2, puff=1.5), LIFT, 0),
            (dict(by=4, lean=6, hand_f=(214, 172), sc=-40), LIFT, 0),
            (dict(by=-6, lean=10, hand_f=(226, 150), sc=-20, cloak=2.0, tail=1.5), LIFT + 8, 6),
            (dict(by=-2, lean=12, hand_f=(230, 160), sc=0, cloak=3.0, tail=2.0), 12, 12),
            (dict(by=5, lean=8, hand_f=(222, 182), sc=-30, cloak=1.5), 0, 14),
            (dict(by=1, lean=2, hand_f=(210, 176), sc=-52, cloak=0.5), 0, 14),
        ]
        ims = []
        for i, (p, lift, kdx) in enumerate(seq):
            back, seat, front = litter(step=i % 4, wob=(i % 3) - 1, bob=1 if i == 4 else 0)
            q = dict(p)
            sit = (SIT, SIT // 2, 0, 0, 0, 0, 0, 0)[i]      # he rises out of the seat over the first frames
            # still on his haunches until he leaps (frames 0 to 3); the landing frames stand up
            q["stand"] = (0, 0, 0, 0, 4, 6, 3, rk.STAND)[i]
            if lift:
                q["by"] = q.get("by", 0) - lift + sit
                q["feet"] = ((132, lift), (170, lift))
                q["tail_pts"] = [(134, 198 - lift), (112, 204 - lift), (96, 196 - lift), (84, 180 - lift), (86, 164 - lift)] if i >= 4 else None
                if q["tail_pts"] is None:
                    q.pop("tail_pts")
                    y = 218 - lift
                    q["tail_pts"] = [(134, y - 20), (118, y - 9), (108, y + 1), (101, y + 9), (92, y + 14), (84, y + 10)]
            king = king_(q)
            if not lift:
                king = shift(king, 0, off)
            im = Image.new("RGBA", (320, 224), (0, 0, 0, 0))
            im.alpha_composite(back)
            if lift >= LIFT:
                im.alpha_composite(shift(king, kdx, 0))
                im.alpha_composite(seat)
                if sit:
                    im.alpha_composite(lap(0, 0.0))
                im.alpha_composite(front)
            else:
                im.alpha_composite(seat)
                im.alpha_composite(front)
                im.alpha_composite(shift(king, kdx, 0))
            ims.append(im)
        put("throne_phase", ims)
    # the finished phase 2 sheet again, through the same fur and head-rim pass, so the
    # seated and the dismounted king stay the same drawing (grounded per strip as before)
    if not only or BASE & set(only):
        old = pix.Frame
        FurFrame.jit = (0, 0)
        pix.Frame = FurFrame
        try:
            base = rk.frames()
        finally:
            pix.Frame = old
        for name in sorted(BASE):
            low = max(int(np.where((np.array(im)[..., 3] == 255).any(axis=1))[0][-1]) for im in base[name])
            put(name, [shift(im, 0, max(0, 223 - low)) for im in base[name]])
    # phase 2 extras on his own feet (the same rig as the finished sheet, grounded the same way)
    def stand(p, **kw):
        return shift(king_(p, **kw), 0, off)
    if want("attack_crown_toss"):
        b0 = dict(bx=4, lean=10, hand_f=(224, 124), sc=-30, tail=1.0, feet=((124, 0), (184, 0)), crown=False)
        b1 = dict(bx=10, lean=18, hand_f=(238, 168), sc=20, tail=2.5, cloak=1.5, feet=((124, 0), (192, 0)), crown=False)
        b2 = dict(bx=10, lean=16, hand_f=(236, 178), sc=40, tail=2.0, cloak=1.2, feet=((124, 0), (192, 0)), crown=False)
        b3 = dict(bx=6, lean=8, hand_f=(214, 170), sc=-30, tail=1.0, feet=((126, 0), (184, 0)), crown=False)
        put("attack_crown_toss", [stand(b0), stand(b1, sm=((196, 136), 50, 40, 300, 60)), stand(b2), stand(b3)])
    if want("windup_plague_cough"):
        ft = ((128, 0), (174, 0))
        fr = [stand(dict(c0, feet=ft), flash=True), stand(dict(c1, feet=ft), flash=True), stand(dict(c2, feet=ft)), stand(dict(c2, feet=ft))]
        fr[2] = cough_glow(fr[2], (222, 118 + off - rk.STAND), 1)
        fr[3] = cough_glow(fr[3], (222, 118 + off - rk.STAND), 2)
        put("windup_plague_cough", fr)
    return out


def PROPS():
    ims = []
    for k in range(4):
        back, seat, front = litter(step=k, wob=(0, 1, 0, -1)[k], bob=0)
        im = Image.new("RGBA", (320, 224), (0, 0, 0, 0))
        im.alpha_composite(back)
        im.alpha_composite(seat)
        im.alpha_composite(front)
        ims.append(im)
    return {"throne_empty": (ims, [180] * 4, True, (160, 223))}


BASE = {"idle", "move", "windup", "attack", "hurt", "death"}

TIMING = {
    "idle": ([120] * 8, True), "move": ([100] * 6, True), "windup": ([60, 120, 140, 300], False),
    "attack": ([70, 70, 80, 120], False), "hurt": ([80, 80], False), "death": ([80] * 7 + [500], False),
    "throne_idle": ([120] * 8, True), "throne_move": ([90] * 6, True),
    "throne_windup": ([60, 120, 140, 300], False), "throne_attack": ([70, 70, 80, 120], False),
    "throne_attack_crown_toss": ([70, 70, 80, 120], False), "throne_windup_plague_cough": ([60, 160, 280, 500], False),
    "throne_hurt": ([80, 80], False), "throne_phase": ([120, 160, 260, 140, 90, 90, 140, 300], False),
    "attack_crown_toss": ([70, 70, 80, 120], False), "windup_plague_cough": ([60, 160, 280, 500], False),
}
