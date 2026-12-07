"""Drowned Bellringer (Act 2 normal, Veteran Nights; 49 px with the hood).

A drowned bell-ringer of the cistern choir: a tall, narrow, sodden habit
on the Drowned Teal ramp (T4 mid, T5 lit, T3 shadow, T2 folds, T6 rim
the full outer edge) with a pointed hood whose wet tip sags back, a
pallid Bone face sunk in the hood's shadow with Ember eyes, a 2 px weed
sash, a hem that drips to points, a grey forearm and hand, and in that
hand, held low and forward by its handle, a pewter handbell gone green at
the lip (the dominant trait). Act 2 shapes: a tall arch over a long
S-curved back, drips at the hem. Unlike the Hollow Cantor (an elite that
holds its bell upright before it) this one lets the bell hang mouth down
at arm's length and only lifts it to ring.

Round 2 (critic-a12-r1-A/B): robe lifted from T1/T2 to a T4 mid with T5
lights and T3 shadow, T2 only in the folds (3.5:1 on the Act 2 floor), silhouette redrawn tall and narrow (45 to 49 px), face and
bell separated by the arm and 12 px of robe, no detached pixels (the
drips hang from the hem points), idle bob spread over the four frames, a
walk with hem sway, a 1 px bob and a bell that lags a frame, ring arcs on
both sides of the bell kept inside the canvas, a lean-back hurt, a kneel
in the death.

Tell (peal, 0.8 s): the bell rises over the head, mouth down, and holds;
the glint sits on the bell's lip at params.glint [12, -50]. Attack (0.6 s
active, the ring): the bell swings left and right overhead, each stroke
throwing ring arcs out on both sides.

Round 3 (critic-a12-r2-A/B): every frame settles onto row 79; the bell
arm for the tell and the peal rises from the far shoulder behind the hood,
so the hood point and the face stay clear; a 3 px forward stoop; top-lit
robe (T5 shoulders, T4 to the belt, T3 below, a T2 pinch, three tapering
folds with T4 lit edges, T2 hem pockets); drips off the hem corner and
the bell lip in idle and move; six distinct move frames; a C5 pallor and a
weed strand on the bell handle.
"""
import math

import numpy as np

import pix
from enemies.rig import ik, glint
from a12util import finish, exterior

W, H = 96, 80
AX, AY = 48, 79
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "T", "rim": "T6", "act": 2, "prefix": "enemy_bell-ringer",
    "glint": [12, -50],
    "timing": {
        "idle": [150] * 4, "move": [100] * 6, "windup": [80, 120, 200, 400],
        "attack": [70, 70, 80, 80, 80], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX + SPEC["glint"][0], AY + SPEC["glint"][1]

# round 3: a drowned pallor (Ash N5 shadow, Pewter N6, pale Damp C5 lit)
SKIN = pix.Mat(["N5", "N6", "C5"], line="N4", light=0.3, shadow=0.3, hl=False)
FLESH = pix.Mat(["N4", "N5", "N6"], line="N4", light=0.34, shadow=0.3, hl=False)
ROBE = pix.Mat(["T3", "T4", "T5"], line="T2", light=0.22, shadow=0.0, hl=False)
HOOD = pix.Mat(["T3", "T4", "T5"], line="T2", light=0.34, shadow=0.2, hl=False)
SLEEVE = pix.Mat(["T2", "T3", "T4", "T5"], line="T1", light=0.45, shadow=0.25, side=False)
BELL = pix.Mat(["N4", "N5", "N6", "N6"], line="N3", light=0.45, shadow=0.22)
HANDLE = pix.Mat(["N2", "N3", "N4", "N4"], line="N2", side=False, hl=False)
WEED = pix.Mat(["L1", "L2", "L3"], line="L1", light=0.3, shadow=0.3, hl=False, side=False)
DARK = pix.Mat(["T1", "T1", "T1"], flat=True)
RIM = "T6"
GROUND = 79.4

def bell(c, hand, ang, size=1.0):
    """Handbell hanging from hand; ang in degrees, 0 = mouth down. Returns
    (handle mask, bell mask, lip centre, across unit vector)."""
    a = math.radians(ang)
    ux, uy = math.sin(a), math.cos(a)
    px_, py_ = uy, -ux
    hx, hy = hand
    handle = c.capsule((hx - ux * 1.5, hy - uy * 1.5), (hx + ux * 3, hy + uy * 3), 1.5, 1.5)
    top = (hx + ux * 3.5, hy + uy * 3.5)
    lip = (hx + ux * (3.5 + 11 * size), hy + uy * (3.5 + 11 * size))
    shoulder = 3.6 * size
    mouth = 7.2 * size
    body = c.poly([(top[0] + px_ * shoulder, top[1] + py_ * shoulder), (top[0] - px_ * shoulder, top[1] - py_ * shoulder),
                   (lip[0] - px_ * mouth, lip[1] - py_ * mouth), (lip[0] + px_ * mouth, lip[1] + py_ * mouth)])
    body |= c.ellipse(top[0] + ux * 1.6, top[1] + uy * 1.6, 4.0 * size, 3.6 * size)
    body |= c.ellipse(lip[0], lip[1], mouth + 0.6, 2.0, rot=math.degrees(-a))
    return handle, body, lip, (px_, py_), (ux, uy)


STOOP = 3.0  # px the hood and shoulders lean forward of the hem (art bible 5.3: hunched)


def settle(img):
    """Moves the figure down so its lowest pixel sits on the anchor row (79):
    no frame floats 1 px above the floor."""
    arr = np.array(img)
    ys = np.where((arr[..., 3] == 255).any(axis=1))[0]
    if not len(ys) or ys[-1] >= AY:
        return img
    k = AY - int(ys[-1])
    out = np.zeros_like(arr)
    out[k:] = arr[:-k]
    from PIL import Image
    return Image.fromarray(out, "RGBA")


def arm_and_bell(f, c, sh, hf, p, sleeve_rim=True):
    la, lb = p.get("bones", (10.0, 10.0))
    el = ik(sh, hf, la, lb, bend=p.get("bend_f", -1))
    handle, bm, lp, across, along = bell(c, hf, p.get("bell", 0.0), p.get("bsize", 0.95))
    wr = pix.lerp(el, hf, 0.55)
    f.add(c.capsule(sh, el, 3.0, 2.8) | c.capsule(el, wr, 2.8, 2.6), SLEEVE, shadow=1, rim=sleeve_rim)
    f.add(c.capsule(wr, hf, 1.6, 1.5), FLESH, shadow=0, rim=False)
    f.add(handle, HANDLE, shadow=0, rim=False)
    f.add(bm, BELL)
    # a verdigris band above the lip and a Candle highlight run on the lip
    band = c.line((lp[0] - across[0] * 6 - along[0] * 2.2, lp[1] - across[1] * 6 - along[1] * 2.2),
                  (lp[0] + across[0] * 6 - along[0] * 2.2, lp[1] + across[1] * 6 - along[1] * 2.2), 1.2) & bm
    f.over(band, "T4")
    lipl = c.line((lp[0] - across[0] * 3 - along[0] * 0.6, lp[1] - across[1] * 3 - along[1] * 0.6),
                  (lp[0] + across[0] * 1 - along[0] * 0.6, lp[1] + across[1] * 1 - along[1] * 0.6), 1.0) & bm
    f.over(lipl, "N8")
    # a strand of weed caught round the handle, hanging off the knuckles
    wd = c.chain([(hf[0] - 1.5, hf[1] - 1.0), (hf[0] - 2.5, hf[1] + 2.0), (hf[0] - 2.0, hf[1] + 4.5)], [0.7, 0.6, 0.5])
    f.add(wd & ~bm, WEED, shadow=0, rim=False, clean=False)
    f.add(c.ellipse(hf[0], hf[1], 2.2, 2.0), FLESH, shadow=0, rim=False)
    return lp, along


def draw(p, flash=False, glint_on=False, rings=0):
    f = pix.Frame(W, H)
    c = f.c
    dx, dy, lean = p.get("dx", 0), p.get("dy", 0), p.get("lean", 0)
    sq = p.get("sq", 1.0)  # vertical squash towards the floor (kneeling)
    hb = p.get("hb", 0)  # extra head and hood bob
    st = p.get("stoop", STOOP)
    piv = (48 + dx, GROUND)
    sway = p.get("sway", 0.0)  # hem sway, px
    lift_b, lift_f = p.get("lift", (0.0, 0.0))  # back and front hem points lifted

    def B(x, y, k=1.0):
        s = st * min(max((60.0 - y) / 30.0, 0.0), 1.0)
        y2 = GROUND - (GROUND - (y + dy)) * sq
        return pix.rot((x + dx + s, y2), piv, lean * k)

    def Hd(x, y):
        return B(x, y + hb)

    far = p.get("far_arm", False)
    hf = p.get("hand_f", (64, 58))
    hf = (hf[0] + dx, hf[1] + dy)
    lp = along = None
    if far:
        # the bell arm raised from the far shoulder, behind the hood, so the
        # hood point and the face stay clear for the whole tell and peal
        lp, along = arm_and_bell(f, c, B(46.5, 50), hf, p)
    # habit: narrow shoulders, a long S-curved back, flaring to a hem that
    # hangs in three dripping points
    hem = [(61.5, 75.5), (59.5, 79.4 - lift_f), (57, 76.5), (52, 77), (49.5, 79.4), (47, 77), (42, 76.5),
           (39.5, 79.4 - lift_b), (37, 75.5)]
    hem = [B(x + sway * (1.0 if y > 77 else 0.8), min(y, GROUND), 0.3) for (x, y) in hem]
    robe = c.poly([B(47, 45), B(54, 46), B(57, 51), B(58, 58), B(59.5, 66), B(61.5, 72)] + hem
                  + [B(37.5 + sway * 0.5, 70, 0.6), B(39, 62), B(40, 54), B(42, 48)])
    points = c.empty()
    for (x, y) in hem:
        if y > 77.5:
            robe |= c.ellipse(x, y - 1.8, 1.2, 1.4)
            points |= c.ellipse(x, y - 1.8, 1.6, 2.2)
    robe = f.add(robe, ROBE)
    i_robe = len(f.parts) - 1
    tail = c.chain([B(55, 61), B(55.5 + sway * 0.5, 65.5), B(55 + sway, 69)], [1.2, 1.1, 0.9])
    f.add(tail, WEED, shadow=0, rim=False)
    # hood: a tall point that sags back, the brow peak over the face
    tip = p.get("tip", 0.0)
    hood = c.poly([Hd(43 - tip, 30.0), Hd(47, 32.5), Hd(52, 34), Hd(56.5, 37), Hd(59.5, 40.5), Hd(59, 43),
                   Hd(57.5, 47.5), Hd(50, 49), Hd(43, 48), Hd(41, 43), Hd(41, 37)])
    f.add(hood, HOOD, shadow=1)
    # the face, sunk in the hood: a dark opening, the pallid face inside it,
    # a T3 shadow cast by the hood's brim across its top
    fc = Hd(56.2, 43.2)
    opening = c.ellipse(fc[0], fc[1], 3.4, 4.2)
    f.add(opening & hood, DARK, shadow=0, rim=False, clean=False, line=False)
    face = c.ellipse(fc[0] + 0.6, fc[1] + 0.8, 2.6, 3.2)
    f.add(face & hood, SKIN, shadow=0, rim=False, clean=False)
    brim = c.rect(fc[0] - 2, fc[1] - 2.4, fc[0] + 3.2, fc[1] - 1.2) & face
    f.over(brim, "T3")
    e = (int(fc[0] + 0.2), int(fc[1] - 1))
    f.px(e[0], e[1], "F3")
    f.px(e[0] + 1, e[1], "F3")
    if p.get("mouth", 0) > 0.6:
        f.px(e[0] + 1, e[1] + 3, "N3")
        f.px(e[0] + 1, e[1] + 4, "N3")
    if not far:
        # the bell arm hanging in front: sleeve, grey forearm, the hand on the handle
        lp, along = arm_and_bell(f, c, B(52, 50), hf, p)
    # robe shading, top-lit (critic-a12-r2-A/B): T5 on the shoulders (the
    # material's lit band), T4 to the rope belt, T3 below it, a T2 pinch
    # under the belt, three folds that start 1 px under the belt and widen
    # to 3 px at the hem (T2 with a T4 lit edge), and T2 hem pockets
    later = c.empty()
    for (m, mat, o) in f.parts[i_robe + 1:]:
        later |= m
    vis = robe & ~later
    s0, s1 = B(39.5, 58), B(58, 61)
    slope = (s1[1] - s0[1]) / (s1[0] - s0[0])
    belt_y = s0[1] + (c.X - s0[0]) * slope
    below = c.Y > belt_y + 1.6
    f.over(vis & below, "T3")
    pinch = below & (c.Y <= belt_y + 2.6)
    f.over(vis & pinch, "T2")
    for (x0, x1) in ((43.5, 42.5), (48.5, 48.8), (53.5, 55.0)):
        b0 = B(x0, s0[1] + (x0 - s0[0]) * slope + 2.0)
        h0 = B(x1 + sway * 0.8, 76.2, 0.3)
        fold = c.poly([(b0[0] - 0.2, b0[1]), (b0[0] + 0.7, b0[1]), (h0[0] + 1.6, h0[1]), (h0[0] - 1.2, h0[1])])
        fold &= vis & below & ~pinch
        lit = np.roll(fold, -1, axis=1) & ~fold & vis & below & ~pinch
        f.over(fold, "T2")
        f.over(lit, "T4")
    f.over(vis & (c.Y > 76.0) & ~points, "T2")
    # the weed sash over it: 2 px, Lichen top pixel
    band = c.line(s0, s1, 2.2) & vis
    f.over(band, "L2")
    f.over(band & ~np.roll(band, 1, axis=0), "L3")
    # drips: water running off the front hem corner and the bell lip, a
    # 4-step cycle (bead, stretch, fall, splash / gone)
    dk = p.get("drip")
    if dk is not None:
        q = B(61.5 + sway * 0.8, 75.5, 0.3)
        qx, qy = int(round(q[0])) - 1, int(round(q[1])) + 1
        if dk == 0:
            f.px(qx, qy, "T6", post=True)
        elif dk == 1:
            f.px(qx, qy, "T5", post=True)
            f.px(qx, qy + 1, "T6", post=True)
        elif dk == 2:
            f.px(qx, qy + 3, "T6", post=True)
        else:
            f.px(qx - 1, AY, "T6", post=True)
            f.px(qx + 1, AY, "T6", post=True)
        if lp is not None and not far:
            lx, ly = int(round(lp[0] + along[0] * 2.4)), int(round(lp[1] + along[1] * 2.4))
            k2 = (dk + 2) % 4
            if k2 == 0:
                f.px(lx, ly, "T6", post=True)
            elif k2 == 1:
                f.px(lx, ly, "T6", post=True)
                f.px(lx, ly + 1, "T6", post=True)
            elif k2 == 2 and ly + 3 < AY:
                f.px(lx, ly + 3, "T6", post=True)
    img = finish(f.render(rim_key=RIM, flash=flash, rim_top=0.62, rim_side=0.7), "T1", flash=flash)
    if rings:
        img = add_rings(img, lp, rings)
    img = settle(img)
    if glint_on:
        # written after settling, so it sits exactly on anchor + params.glint
        img = _glint_on(img)
    return img


class _Pts:
    def __init__(self):
        self.pts = []

    def px(self, x, y, key, post=False):
        self.pts.append((int(x), int(y), key))


def _glint_on(img):
    s = _Pts()
    glint(s, GX, GY, size=2)
    arr = np.array(img)
    for (x, y, k) in s.pts:
        arr[y, x, :3] = pix.RGB[k]
        arr[y, x, 3] = 255
    from PIL import Image
    return Image.fromarray(arr, "RGBA")


def add_rings(img, centre, rings):
    """Ring arcs round the bell on both sides (the peal is a ring attack):
    full circles of growing radius, drawn only on empty pixels with 1 px
    clear of the figure, every radius kept inside the canvas."""
    arr = np.array(img)
    fig = arr[..., 3] == 255
    near = fig.copy()
    p = np.pad(fig, 1)
    near |= p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    ys, xs = np.mgrid[0:H, 0:W]
    cx, cy = centre
    d = np.hypot(xs + 0.5 - cx, ys + 0.5 - cy)
    rmax = min(cx - 1, W - 1 - cx, cy - 1, H - 1 - cy)
    for k, r in enumerate(rings):
        r = min(r, rmax)
        ang = np.degrees(np.arctan2(ys + 0.5 - cy, xs + 0.5 - cx))
        side = (np.abs(ang) < 55) | (np.abs(ang) > 125)
        ring = (d <= r) & (d > r - 1.2) & ~near & side
        ring &= (xs >= 1) & (xs <= W - 2) & (ys >= 1)
        key = "N8" if k == len(rings) - 1 else "C6"
        arr[ring, :3] = pix.RGB[key]
        arr[ring, 3] = 255
    # never let an arc close a pocket against the figure (no enclosed Ink)
    for _ in range(4):
        pocket = (arr[..., 3] == 0) & ~exterior(arr[..., 3])
        if not pocket.any():
            break
        pp_ = np.pad(pocket, 1)
        touch = np.zeros_like(pocket)
        for oy in (0, 1, 2):
            for ox in (0, 1, 2):
                touch |= pp_[oy:oy + H, ox:ox + W]
        isring = (arr[..., 3] == 255) & ~fig
        arr[touch & isring, 3] = 0
        arr[pocket, 3] = 0
    # drop ring scraps under 4 px (clipped ends read as dust, not a ring)
    from scipy import ndimage as ndi
    isring = (arr[..., 3] == 255) & ~fig
    lab, n = ndi.label(isring, structure=np.ones((3, 3)))
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() < 4:
            arr[m, 3] = 0
    from PIL import Image
    return Image.fromarray(arr, "RGBA")


def P(**kw):
    d = {}
    d.update(kw)
    return d


OVER = dict(hand_f=(62, 15), bones=(19.0, 19.0), bend_f=-1, bsize=1.0, far_arm=True, hb=3)


def frames():
    out = {}
    # idle: the head and hood nod (0, 1, 1, 1 px), the shoulders breathe
    # 1 px, the bell sways from the hand; water drips off the front hem
    # corner and the bell lip (bead, stretch, fall, splash)
    out["idle"] = [draw(P(hb=0, dy=0, bell=-3, drip=0)), draw(P(hb=1, dy=0, bell=0, tip=0.5, drip=1)),
                   draw(P(hb=1, dy=1, bell=4, tip=1.5, sway=0.6, mouth=0.8, drip=2)), draw(P(hb=1, dy=0, bell=0, tip=0.5, drip=3))]
    # move: a shuffle in six distinct steps; the hem swings 1 to 2 px side to
    # side on a phase that never repeats a value, the back or front drip
    # point lifts 1 px on the passing frames, the body drops 1 px on the
    # contacts, the bell swings a frame behind the body
    mv = []
    for k in range(6):
        ph = k * math.pi / 3 + math.pi / 6
        mv.append(draw(P(dy=(1, 0, 0, 1, 0, 0)[k], lean=2, sway=2 * math.sin(ph),
                         lift=((0, 0), (1, 0), (0, 0), (0, 0), (0, 1), (0, 0))[k],
                         bell=12 * math.sin(ph - math.pi / 2), tip=0.5 + 0.5 * math.sin(ph - math.pi / 3),
                         hand_f=(64, 58 + (1, 0, 0, 1, 0, 0)[k]), drip=k % 4)))
    out["move"] = mv
    # windup: straighten, the bell rises behind the hood from the far
    # shoulder until it hangs over the head, mouth down, and holds; the hood
    # point and the face stay clear on every frame
    w0 = P(lean=-1, hand_f=(60, 36), bell=-20, bones=(14.0, 14.0), far_arm=True)
    w1 = P(lean=-2, hand_f=(61, 24), bell=-8, bones=(17.0, 17.0), tip=1.0, far_arm=True, hb=2)
    w2 = P(lean=-2, tip=1.0, mouth=1.0, **OVER)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: the bell swings right, left, right, left overhead, each stroke
    # throwing rings out on both sides; then it comes down in front
    sw = [(64, 16, 28), (58, 16, -28), (64, 16, 30), (58, 16, -30)]
    a = []
    rr = [(6,), (6, 10), (8, 12), (10, 14)]
    for k, (x, y, b) in enumerate(sw):
        a.append(draw(P(lean=-1 + (k % 2) * -1, hand_f=(x, y), bell=b, bones=(19.0, 19.0), mouth=1.0,
                        tip=1.0 - (k % 2), far_arm=True, hb=3), rings=rr[k]))
    a.append(draw(P(lean=0, hand_f=(64, 40), bell=10, bones=(14.0, 14.0), mouth=0.8)))
    out["attack"] = a
    # hurt: leans back 2 to 3 px, the bell swings forward the other way
    out["hurt"] = [draw(P(dx=-1, lean=-6, hand_f=(63, 57), bell=28, mouth=1.0, tip=1.0)),
                   draw(P(dx=-1, lean=-3, hand_f=(64, 58), bell=12, mouth=0.8, tip=0.5))]
    # death: jolts back, sags, kneels (about 26 px), folds forward, then the
    # empty habit heaps and the bell rolls clear and rocks to a stop
    d = [draw(P(dx=-1, lean=-7, hand_f=(62, 55), bell=30, mouth=1.0, tip=1.0)),
         draw(P(sq=0.8, lean=3, hand_f=(64, 64), bell=15, mouth=1.0, tip=1.5)),
         draw(P(sq=0.58, lean=6, hand_f=(65, 70), bell=40, mouth=0.6, tip=2.0, bones=(7.0, 7.0)))]
    for k in range(4):
        d.append(heap(k))
    out["death"] = d
    return out


def heap(k):
    """The empty habit sags into a heap, the hood's point fallen forward over
    it; the bell has rolled clear on its side and rocks to a stop."""
    f = pix.Frame(W, H)
    c = f.c
    s = min(k, 2)
    robe = c.ellipse(44, 74.5 + s * 0.4, 14, 5.0 - s * 0.3) | c.ellipse(40, 71.5 + s * 0.5, 7, 4)
    f.add(robe, ROBE)
    band = c.line((32, 74), (52, 75.5), 2.0) & robe
    f.over(band, "L2")
    f.over(band & ~np.roll(band, 1, axis=0), "L3")
    hood = c.poly([(47, 70 + s * 0.5), (54, 69 + s * 0.4), (59, 72.5), (58, 77.5), (49, 77.5)])
    f.add(hood, HOOD)
    f.over(c.ellipse(55.5, 74.5, 2.2, 2.0) & hood, "T1")
    rock = (12, -6, 3, 0)[k]
    handle, bm, lp, across, along = bell(c, (65, 73.5), -90 + rock, 0.95)
    f.add(handle, HANDLE, shadow=0, rim=False)
    f.add(bm, BELL)
    return settle(finish(f.render(rim_key=RIM, rim_top=0.62, rim_side=0.7), "T1"))
