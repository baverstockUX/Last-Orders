"""arena_cask (hanging tool) and arena_cask_fall (the dropped cask), Act 1.

Round 2. The cask hangs upright in a rope cradle from a knot, a single rope
and an iron J hook in a ceiling plate. The hook point is the cell's top
centre (the anchor). Every swing is a true rotation of the rope, cradle and
cask about the hook bowl (HOOK), drawn from rotated geometry, so the hook and
the top of the rope never move and the shading is recomputed on each pose.

Shading is a top key: the cask's top third is lit (W4, W5 highlight under the
brass band), the middle W3, the lower third W2 with W1 on the lower flanks.
Stave seams are one step darker than the wood under them. Hoops are 2 px
(lit top row, shadowed lower row); the top hoop is brass (W6 over W5, an F5
glint), the strike spot where the cradle ropes bite. Ropes are a 2 px twist
(W5 and W4 in 2 px diagonal runs) edged off the wood by W1.
"""
from __future__ import annotations

import math

from lib import (Frame, Mat, tf, mask_px, blank, cut, outline, paste, rotate_chunk, crop_alpha, put, put_under,
                 mote, blob, line4, step, despeckle, paint, arr, key_at, ring_outline, rotsprite, rot)
import numpy as np
from PIL import Image  # noqa: E402
from lib import RGB  # noqa: E402

BODY = Mat(["W1", "W2", "W3", "W4", "W5"], line="W1", light=0.30, shadow=0.30, side=True)
HEAD = Mat(["W1", "W1", "W2"], line="W1", side=False, hl=False, light=0.0, shadow=0.0)
IRON = Mat(["N2", "N3", "N4", "N5", "N6"], line="N2", side=False, light=0.5, shadow=0.0, hl=False)
ROPE = Mat(["W3", "W4", "W5"], line="W2", light=0.0, shadow=0.0, side=False, hl=False)

H = 27                   # cask height
HW0, HWB = 9.0, 11.5     # half width at the heads and at the belly
SEAMS = [-0.58, -0.2, 0.2, 0.58]
RIM = "N7"               # Act 1 rim (art bible 4.6 rule 3)

CW, CH = 32, 56
CX = 16
TOP = 25
HOOK = (16.0, 11.0)      # the bowl of the hook: the pivot of every swing


def hw(t, belly=0.0, w0=HW0, wb=HWB):
    return w0 + (wb + belly - w0) * math.sin(math.pi * t)


class Geo:
    """Cask geometry in its own upright frame, mapped to the cell by xf."""

    def __init__(self, cx, top, h=H, belly=0.0, w0=HW0, wb=HWB, xf=None, ang=0.0, pivot=HOOK):
        self.cx, self.top, self.h, self.belly, self.w0, self.wb = cx, top, h, belly, w0, wb
        self.ang, self.pivot = ang, pivot
        self.xf = xf or (lambda pts: tf(pts, ang=ang, pivot=pivot))

    def local(self, x, y):
        """Cell pixel centre to (u, t): u -1 left flank .. 1 right flank, t 0 top .. 1 bottom."""
        lx, ly = tf([(x + 0.5, y + 0.5)], ang=-self.ang, pivot=self.pivot)[0] if self.ang else (x + 0.5, y + 0.5)
        t = (ly - self.top) / self.h
        w = self.w(min(1.0, max(0.0, t)))
        return (lx - self.cx) / max(w, 0.5), t

    def w(self, t):
        return hw(t, self.belly, self.w0, self.wb)

    def y(self, t):
        return self.top + t * self.h

    def pt(self, f, t):
        """Point at fraction f (-1 left flank .. 1 right flank) and t (0 top .. 1 bottom)."""
        return self.xf([(self.cx + f * self.w(t), self.y(t))])[0]

    def profile(self, n=24):
        L = [(self.cx - self.w(i / n), self.y(i / n)) for i in range(n + 1)]
        R = [(self.cx + self.w(i / n), self.y(i / n)) for i in range(n + 1)]
        return self.xf(L + R[::-1])


def twist(im, mask, a="W5", b="W4"):
    """Recolours rope pixels with 2 px diagonal twist runs (no orphans)."""
    ys, xs = np.nonzero(mask)
    for y, x in zip(ys, xs):
        if im.getpixel((int(x), int(y)))[3] and key_at(im, x, y) != "N1":
            put(im, x, y, a if ((x + y) // 2) % 2 == 0 else b)
    return im


def draw_cask(F, g: Geo, cradle=True, sling=True):
    """Adds body, bottom head and cradle ropes. Returns the rope mask."""
    c = F.c
    bot_t = 1.0
    # bottom head seen from below: a dark sliver under the lower chime
    head = [g.pt(-0.9, 1.0)] + [g.xf([(g.cx + u * (g.w(1.0) - 1.0), g.y(1.0) + 1.6 * math.sqrt(max(0, 1 - u * u)))])[0]
                                for u in np.linspace(-1, 1, 11)] + [g.pt(0.9, 1.0)]
    F.add(c.poly(head), HEAD, shadow=0, clean=False, rim=False, line=False)
    F.add(c.poly(g.profile()), BODY, shadow=0, clean=True)
    rope = c.empty()
    if cradle:
        for s_ in (-1, 1):
            pts = [g.xf([(g.cx + s_ * (g.w(i / 12) - 2.8), g.y(i / 12))])[0] for i in range(13)]
            m = c.chain(pts, [1.0] * 13) & c.poly(g.profile())
            F.add(m, ROPE, shadow=0, rim=False, clean=False)
            rope |= m
        if sling:
            pts = g.xf([(g.cx - g.w(1.0) + 2.8, g.y(1.0) - 0.5), (g.cx - 3, g.y(1.0) + 2.2),
                        (g.cx + 3, g.y(1.0) + 2.2), (g.cx + g.w(1.0) - 2.8, g.y(1.0) - 0.5)])
            m = c.chain(pts, [1.0] * 4)
            F.add(m, ROPE, shadow=0, rim=False, clean=False)
            rope |= m
    return rope


W_UP = {"W1": "W2", "W2": "W3", "W3": "W4", "W4": "W5", "W5": "W5"}
W_DN = {"W5": "W4", "W4": "W3", "W3": "W2", "W2": "W1", "W1": "W1"}


def shade_body(im, g: Geo, body_mask):
    """Round barrel shading: a lit W4 column just left of centre, W3 body, W2
    then W1 on both flanks; the top third one step lighter (top key), the
    lower fifth one step darker (the barrel's underside)."""
    a = arr(im)
    ys, xs = np.nonzero(body_mask & (a[..., 3] > 0))
    for y, x in zip(ys, xs):
        k = key_at(im, x, y)
        if not k or k[0] != "W":
            continue
        u, t = g.local(x, y)
        side = abs(u + 0.12)
        if side > 0.80:
            nk = "W1"
        elif side > 0.56:
            nk = "W2"
        elif side < 0.26:
            nk = "W4"
        else:
            nk = "W3"
        if t < 0.30 and side <= 0.80:
            nk = W_UP[nk]
            if nk == "W5" and not (t < 0.16 and side < 0.26):
                nk = "W4"
        elif t > 0.80:
            nk = W_DN[nk]
        put(im, x, y, nk)
    return im


def paint_cask_details(im, g: Geo, hoops=True, brass=True):
    """Stave seams (one step darker), 2 px hoops and the brass strike band."""
    c_mask = arr(im)[..., 3] > 0
    for f in SEAMS:
        pts = [g.pt(f, t) for t in np.linspace(0.12, 0.93, 10)]
        px = [p for p in line4(pts)]
        m = np.zeros(c_mask.shape, bool)
        for x, y in px:
            if 0 <= x < im.width and 0 <= y < im.height:
                k = key_at(im, x, y)
                if k and k[0] == "W" and k != "W1":
                    m[y, x] = True
        im = step(im, m, -1)
    if hoops:
        bands = [(0.03, ("W6", "W5") if brass else ("N6", "N4")), (0.26, ("N6", "N4")), (0.66, ("N6", "N4")),
                 (0.90, ("N6", "N4"))]
        for t0, (k_top, k_bot) in bands:
            w = g.w(t0) - 0.2
            for i in range(-40, 41):
                u = i / 40.0
                sag = round(1.0 * (1 - u * u))
                p = g.xf([(g.cx + u * w, g.y(t0) + sag)])[0]
                x, y = int(math.floor(p[0])), int(math.floor(p[1]))
                kt, kb = k_top, k_bot
                if k_top == "N6":
                    kt = "N7" if -0.62 <= u <= 0.30 else "N6"
                    kb = "N3" if abs(u) > 0.78 else "N4"
                elif abs(u) > 0.78:
                    kt, kb = "W5", "W4"
                for dy, k in ((0, kt), (1, kb)):
                    if 0 <= x < im.width and 0 <= y + dy < im.height:
                        kk = key_at(im, x, y + dy)
                        if kk and kk != "N1":
                            put(im, x, y + dy, k)
            # brass glint on the strike band's top row, left of centre (3 px run)
            if brass and t0 < 0.1:
                for i in range(3):
                    p = g.xf([(g.cx - w * 0.45 + i, g.y(t0) + round(1.0 * (1 - 0.45 ** 2)))])[0]
                    x, y = int(math.floor(p[0])), int(math.floor(p[1]))
                    if key_at(im, x, y) == "W6":
                        put(im, x, y, "F5")
    return im


def draw_hook(F):
    c = F.c
    cx = CX
    F.add(c.rect(cx - 4, 0, cx + 4, 2), IRON, shadow=0, clean=False, rim=False)
    shank = c.rect(cx - 1, 2, cx + 1, 9)
    bowl = c.chain([(cx, 8.5), (cx - 0.2, 11.2), (cx - 2.6, 11.6), (cx - 3.4, 9.4)], [1.0, 1.0, 1.0, 0.9])
    F.add(shank | bowl, IRON, shadow=0, clean=False, rim=False)


def draw_main_rope(F, knot, xf):
    """Loop over the hook bowl and the single rope down to the knot."""
    c = F.c
    loop = c.ellipse(HOOK[0] - 1, HOOK[1] + 0.6, 2.4, 1.7)
    F.add(loop, ROPE, shadow=0, clean=False, rim=False)
    a = (HOOK[0] - 0.5, HOOK[1] + 1.5)
    m = c.capsule(a, (knot[0] - 0.5, knot[1]), 1.0)
    F.add(m, ROPE, shadow=0, rim=False, clean=False)
    return loop | m


def draw_cradle_top(F, knot, g: Geo):
    c = F.c
    kx, ky = knot
    m = c.empty()
    for s_ in (-1, 1):
        end = g.xf([(g.cx + s_ * (g.w(0.0) - 2.8), g.y(0.0) + 0.5)])[0]
        m |= c.capsule((kx, ky + 1), end, 0.95)
    F.add(m, ROPE, shadow=0, rim=False, clean=False)
    knot_m = c.ellipse(kx, ky + 0.5, 2.3, 1.9)
    F.add(knot_m, ROPE, shadow=0, clean=False, rim=False)
    return m | knot_m


# --------------------------------------------------------------- hanging
def hanging(ang=0.0, dy=0, fray=0, dust=(), top=TOP):
    """The hanging cask rotated by ang degrees about the hook bowl; dy lowers
    the cask on a stretching rope; top moves the whole cask (rearm). The hook
    is always the back layer: the rope loop and the cradle knot sit over it."""
    F = Frame(CW, CH)
    xf = (lambda pts: tf(pts, ang=ang, pivot=HOOK))
    g = Geo(CX, top + dy, ang=ang)
    knot = xf([(CX, top + dy - 6)])[0]
    ropes = F.c.empty()
    draw_hook(F)
    if knot[1] > HOOK[1] + 2:
        ropes |= draw_main_rope(F, knot, xf)
    else:
        # rearm, first frames: the knot is hauled up tight under the bowl
        loop = F.c.ellipse(HOOK[0] - 1, HOOK[1] + 0.6, 2.4, 1.7)
        F.add(loop, ROPE, shadow=0, clean=False, rim=False)
        ropes |= loop
    ropes |= draw_cask(F, g)
    ropes |= draw_cradle_top(F, knot, g)
    im = F.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.0)
    im = shade_body(im, g, F.c.poly(g.profile()) & ~ropes)
    im = paint_cask_details(im, g)
    im = twist(im, ropes & (arr(im)[..., 3] > 0))
    # fraying: 2 px fibre tufts standing out of the main rope under the loop
    tufts = {1: [((CX - 3, 14), (CX - 3, 15))],
             2: [((CX - 3, 14), (CX - 3, 15)), ((CX + 2, 15), (CX + 2, 16))],
             3: [((CX - 3, 13), (CX - 3, 14)), ((CX + 2, 15), (CX + 2, 16)), ((CX - 3, 16), (CX - 4, 16))]}
    for a, b in tufts.get(fray, []):
        for x, y in (a, b):
            put(im, x, y, "W6")
    if fray >= 2:
        # the rope necks: its core shows dark for 2 px
        for y in (14, 15):
            if key_at(im, CX - 1, y) not in (None, "N1"):
                put(im, CX - 1, y, "W2")
    for x, y, k, s in dust:
        mote(im, x, y, k, s)
    return despeckle(im, protect=("F5",))


def coil_frame(turns, stub=False):
    """rearm_wait: the hook with a fresh rope being hauled up from the vault
    and coiled on it, one more turn each quarter of the wait (0 to 3 turns).
    stub=True is the frayed end left after the drop (the spent picture)."""
    F = Frame(CW, CH)
    draw_hook(F)
    c = F.c
    loop = c.ellipse(HOOK[0] - 1, HOOK[1] + 0.6, 2.4, 1.7)
    rope = loop.copy()
    if stub:
        rope |= c.rect(CX - 2, 12, CX, 19) | c.rect(CX - 3, 19, CX - 1, 21) | c.rect(CX - 1, 19, CX + 1, 22)
    else:
        # the coil hangs from the bowl as a bundle of long loops, one more
        # loop each quarter, each new loop a little longer, so the bundle
        # thickens and lengthens; the free end hangs from the last loop
        cx0 = HOOK[0] - 1
        for i in range(turns):
            ox = (i - (turns - 1) / 2.0) * 2.6
            ry = 6.0 + 1.6 * i
            cy = 12.0 + ry
            rx = 4.2
            rope |= c.ellipse(cx0 + ox, cy, rx, ry) & ~c.ellipse(cx0 + ox, cy, rx - 1.7, ry - 1.7)
        if turns:
            ry = 6.0 + 1.6 * (turns - 1)
            tx = int(round(cx0 + (turns - 1) / 2.0 * 2.6 + 2))
            ty = int(round(12.0 + 2 * ry))
            rope |= c.rect(tx, ty - 2, tx + 2, ty + 4)
    F.add(rope, ROPE, shadow=0, clean=False, rim=False)
    im = F.render(rim_key=None)
    im = twist(im, rope & (arr(im)[..., 3] > 0))
    if stub:
        for x, y in ((CX - 3, 20), (CX - 3, 21), (CX, 21), (CX, 22)):
            if key_at(im, x, y) not in (None, "N1"):
                put(im, x, y, "W6")
    return despeckle(im)


def anims_hanging():
    # idle: a slow pendulum about the hook, about 1 px at the cask's foot
    idle = [hanging(a) for a in (0.0, 1.4, 0.0, -1.4)]
    # creak: hard swings of 2 to 3 px, the rope stretches 1 px and frays,
    # grit (2 x 2) drops from the vault
    dust = [
        [(10, 3, "N6", 2), (21, 5, "N7", 2)],
        [(10, 9, "N6", 2), (21, 12, "N7", 2), (25, 3, "N6", 2)],
        [(9, 16, "N6", 2), (22, 19, "N7", 2), (25, 9, "N6", 2), (5, 4, "N7", 2)],
        [(9, 23, "N6", 2), (22, 26, "N7", 2), (25, 16, "N6", 2), (5, 11, "N7", 2)],
    ]
    creak = [hanging(-2.6, 0, 1, dust[0]), hanging(3.4, 1, 2, dust[1]), hanging(-3.4, 1, 3, dust[2]),
             hanging(2.6, 1, 3, dust[3])]
    spent = coil_frame(0, stub=True)
    # rearm_wait (stepped by the game over the wait): stub, then 1, 2, 3 turns
    wait = [spent, coil_frame(1), coil_frame(2), coil_frame(3)]
    # rearm: the new cask comes down from the hook, the knot hauled tight under
    # the bowl at first, then paid out; it overshoots 2 px and settles
    rearm = [hanging(0, top=t) for t in (18, 19, 21, 24, 27, 25)]
    return idle, creak, [spent], wait, rearm


# --------------------------------------------------------------- falling
FW, FH = 80, 56
FX = 40
FLOOR = 55
DY = FLOOR - 47          # round 2 layouts were drawn for a 48 px tall cell


def falling_cask(top=10, h=27, w0=HW0, wb=HWB, belly=0.0, rope=True, streaks=True, streak_len=1.0):
    """The dropped cask with a snapped rope end and Bone N7 speed streaks
    above it. It is the hazard in flight, so it carries the Ember F3 rim
    outside its Ink line (art bible 4.3), like the burst's danger frames."""
    F = Frame(FW, FH)
    top += DY
    g = Geo(FX, top, h=h, belly=belly, w0=w0, wb=wb)
    ropes = draw_cask(F, g)
    knot = (FX, top - 5)
    ropes |= draw_cradle_top(F, knot, g)
    if rope:
        ropes |= F.add(F.c.rect(FX - 1, knot[1] - 6, FX + 1, knot[1]), ROPE, shadow=0, clean=False, rim=False)
    im = F.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.0)
    im = shade_body(im, g, F.c.poly(g.profile()) & ~ropes)
    im = paint_cask_details(im, g)
    im = twist(im, ropes & (arr(im)[..., 3] > 0))
    if rope:
        for x, y in ((FX - 2, knot[1] - 7), (FX - 2, knot[1] - 8), (FX + 1, knot[1] - 7), (FX + 1, knot[1] - 8)):
            put(im, x, y, "W6")
    im = despeckle(im, protect=("F5",))
    im = despeckle(ring_outline(im, "F3"), protect=("F5",))
    if streaks:
        # speed lines: 1 px wide, long, tapering from Bone to Pewter
        for x, n in ((FX - 15, 12), (FX + 14, 10), (FX - 10, 6), (FX + 10, 5)):
            n = int(round(n * streak_len))
            y0 = max(0, top - 10 - n // 2)
            for y in range(y0, y0 + n):
                if key_at(im, x, y) is None:
                    put(im, x, y, "N7" if y > y0 + n * 0.5 else "N6")
    return im


def squashed_cask(belly=3.0, h=21):
    """Contact pose: the cask squashed on the floor, belly bulging."""
    top = FLOOR - 2 - h
    F = Frame(FW, FH)
    g = Geo(FX, top, h=h, belly=belly, w0=10.0, wb=12.5)
    ropes = draw_cask(F, g, sling=False)
    im = F.render(rim_key=RIM, rim_px=1, rim_top=0.55, rim_side=0.0)
    im = shade_body(im, g, F.c.poly(g.profile()) & ~ropes)
    im = paint_cask_details(im, g)
    im = twist(im, ropes & (arr(im)[..., 3] > 0))
    return im


def stave_chunks():
    """Five stave pieces of the cask as separate chunks (debris, >= 3 px wide)."""
    F = Frame(FW, FH)
    top = 10
    g = Geo(FX, top)
    F.add(F.c.poly(g.profile()), BODY, shadow=0)
    im = F.render(rim_key=None, outline=False)
    im = shade_body(im, g, F.c.poly(g.profile()))
    im = paint_cask_details(im, g)
    chunks = []
    edges = [-1.05, -0.58, -0.2, 0.2, 0.58, 1.05]
    for a, b in zip(edges, edges[1:]):
        poly = [(FX + a * hw(i / 12), top + H * i / 12) for i in range(13)]
        poly += [(FX + b * hw(i / 12), top + H * i / 12) for i in range(12, -1, -1)]
        m = F.c.poly(poly)
        chunks.append(crop_alpha(cut(im, m))[0])
    return chunks


def place(dst, chunk, cx, by, ang=0):
    """Places a chunk (outlined in Ink) with its centre at x=cx and its bottom
    on row by, rotated by ang."""
    ch = chunk if not ang else crop_alpha(rotsprite_free(chunk, ang))[0]
    ch = outline(ch)
    paste(dst, ch, int(round(cx - ch.width / 2)), int(round(by - ch.height + 1)))


def rotsprite_free(im, ang):
    pad = int(max(im.width, im.height))
    big = blank(im.width + 2 * pad, im.height + 2 * pad)
    paste(big, im, pad, pad)
    r = rotsprite(big, ang, (big.width / 2, big.height / 2))
    return crop_alpha(r)[0]


ALE = Mat(["W3", "W4", "W5", "W6"], line="W3", light=0.35, shadow=0.25, side=False, hl=False)


def jag_mask(c, cx, by, spikes, body_rx, body_ry):
    """A jagged crown: a low dome plus sharp triangular spikes (hazard edge)."""
    m = c.ellipse(cx, by, body_rx, body_ry)
    for ang, ln, wd in spikes:
        a = math.radians(ang)
        tip = (cx + math.sin(a) * ln, by - math.cos(a) * ln)
        nx, ny = math.cos(a), math.sin(a)
        b0 = (cx + nx * wd, by + ny * wd)
        b1 = (cx - nx * wd, by - ny * wd)
        m |= c.poly([b0, tip, b1])
    return m


def crown(dst, cx, by, spikes, rx, ry, hazard=True, core="N8", drops=()):
    """Burst crown of ale: W5/W6 body, an N8 core, jagged spikes and, while it
    can hurt the player, an Ember red F3 rim outside an Ink line (4.3)."""
    F = Frame(FW, FH)
    c = F.c
    m = jag_mask(c, cx, by, spikes, rx, ry)
    for x, y, r in drops:
        m |= c.ellipse(x, y, r, r * 1.1)
    m &= c.rect(0, 0, FW, FLOOR + 1)
    F.add(m, ALE, shadow=0, rim=False, clean=True)
    if core:
        F.over(c.ellipse(cx, by - 1, rx * 0.55, ry * 0.6) & m, core)
    im = F.render(rim_key=None, outline=True)
    if hazard:
        im = ring_outline(im, "F3")
        a = arr(im)
        a[FLOOR + 1:] = 0
        from PIL import Image
        im = Image.fromarray(a, "RGBA")
    paste(dst, im, 0, 0)


def puddle(dst, cx, rx, ry=1.6):
    F = Frame(FW, FH)
    c = F.c
    m = c.ellipse(cx, FLOOR - ry + 0.5, rx, ry) & c.rect(0, 0, FW, FLOOR + 1)
    F.add(m, Mat(["W2", "W3", "W4"], line="W2", side=False, hl=False, light=0.4, shadow=0.0), shadow=0, rim=False)
    im = F.render(rim_key=None, outline=True)
    # a head of foam: pale M6 runs of 2 to 4 px along the puddle's top row
    ys, xs = np.nonzero(m)
    if len(ys):
        y0 = ys.min()
        row = sorted(xs[ys == y0])
        for i, x in enumerate(row):
            if (i // 3) % 2 == 0:
                put(im, x, y0, "M6")
    a = arr(im)
    a[FLOOR + 1:] = 0
    from PIL import Image
    paste(dst, Image.fromarray(a, "RGBA"), 0, 0)


def ring_img(rx, ry):
    """The burst iron hoop in flight: a 2 px ring, lit top, shadowed lower."""
    from pix import Canvas
    w, h = int(2 * rx + 3), int(2 * ry + 3)
    c = Canvas(w, h)
    m = c.ellipse(w / 2, h / 2, rx, ry) & ~c.ellipse(w / 2, h / 2, rx - 2.0, max(0.3, ry - 2.0))
    im = blank(w, h)
    for y in range(h):
        for x in range(w):
            if m[y, x]:
                put(im, x, y, "N6" if y < h / 2 else "N4")
    return outline(crop_alpha(im)[0])


def dust2(dst, pts):
    for x, y, k in pts:
        mote(dst, x, y, k, 2)


def outline_keep_floor(im):
    """Ink outline around a ground telegraph, kept off the rows under the floor."""
    o = outline(im)
    a = arr(o)
    a[FLOOR + 1:] = 0
    from PIL import Image
    return Image.fromarray(a, "RGBA")


def lock_floor(im):
    """Locks the figure's lowest row to the floor row (anchor row)."""
    bb = im.getbbox()
    if not bb:
        return im
    d = FLOOR + 1 - bb[3]
    if d == 0:
        return im
    out = blank(FW, FH)
    paste(out, im, 0, d)
    return out


def drop_singles(im):
    """Removes loose 1 px specks (8-connected clusters of one pixel) so flying
    debris is 2 px shards or bigger."""
    from scipy import ndimage as ndi
    a = arr(im)
    op = a[..., 3] > 0
    lab, n = ndi.label(op, structure=np.ones((3, 3)))
    if n:
        sizes = ndi.sum(op, lab, range(1, n + 1))
        small = np.isin(lab, [i + 1 for i, s_ in enumerate(sizes) if s_ <= 1])
        a[small] = 0
    from PIL import Image
    return Image.fromarray(a, "RGBA")


# --------------------------------------------------------------- round 4 burst
def _canvas(w, h):
    from pix import Canvas
    return Canvas(w, h)


def _edges(m):
    """Masks of pixels whose up, down, left, right neighbour is empty."""
    p = np.pad(m, 1)
    return (m & ~p[:-2, 1:-1], m & ~p[2:, 1:-1], m & ~p[1:-1, :-2], m & ~p[1:-1, 2:])


def _paint_mask(dst, m, key):
    ys, xs = np.nonzero(m)
    for y, x in zip(ys, xs):
        put(dst, x, y, key)


def stave_img(L, ang, bow=1.0, hoop=0.28, broken=False):
    """One curved oak stave, drawn in its final pose (no raw rotation): a
    3 px bowed plank, L px long, its axis at ang degrees from the horizontal
    (clockwise on screen). Top key: W5 on every up-facing edge with W4 under
    it, W3 body, W1 underside, W4 on the left flank, W2 on the right flank.
    An iron hoop scrap (N5, N6 top) crosses it at hoop of its length; a
    broken stave ends in a 2 px splintered W5 tip. Ink outline. Returns the
    cropped chunk."""
    from pix import clean_mask
    S = int(L + 10)
    c = _canvas(S, S)
    o = (S / 2, S / 2)
    n = 9
    pts, ts = [], []
    for i in range(n):
        t = i / (n - 1) - 0.5
        pts.append(rot((o[0] + t * L, o[1] - bow * (1 - (2 * t) ** 2)), o, ang))
        ts.append(t)
    m = clean_mask(c.chain(pts, [1.85] * n), passes=1)
    up, dn, lf, rt = _edges(m)
    im = blank(S, S)
    _paint_mask(im, m, "W3")
    _paint_mask(im, rt & ~up, "W2")
    _paint_mask(im, lf & ~dn, "W4")
    under_up = np.zeros_like(m)
    under_up[1:] = up[:-1]
    _paint_mask(im, under_up & m & ~dn, "W4")
    _paint_mask(im, dn, "W1")
    _paint_mask(im, up, "W5")
    if hoop is not None:
        # a 2 px iron band across the stave at its hoop line
        hp = rot((o[0] + (hoop - 0.5) * L, o[1]), o, ang)
        a = math.radians(ang)
        ax, ay = math.cos(a), math.sin(a)
        d = (c.X - hp[0]) * ax + (c.Y - hp[1]) * ay
        band = m & (np.abs(d) < 1.0)
        _paint_mask(im, band, "N4")
        _paint_mask(im, band & up, "N6")
    im = outline(im)
    if broken:
        tip = rot((o[0] + 0.5 * L + 1.5, o[1]), o, ang)
        put(im, round(tip[0]), round(tip[1]), "W5")
        put(im, round(tip[0]) + (1 if math.cos(math.radians(ang)) > 0 else -1), round(tip[1]) - 1, "W4")
    return crop_alpha(im)[0]


def put_stave(dst, cx, by, L, ang, bow=1.0, hoop=0.28, broken=False):
    """Places a stave with its centre column at cx and its lowest row
    (outline included) on row by."""
    ch = stave_img(L, ang, bow, hoop, broken)
    paste(dst, ch, int(round(cx - ch.width / 2)), int(round(by - ch.height + 1)))


def hoop_img(rx, ry, ang):
    """The burst iron hoop as a tilted band seen almost edge on: a 2 px ring
    rotated by ang, N6 on its up-facing arc, N4 body, N3 on its underside,
    Ink outline (no halo, it reads as iron)."""
    S = int(2 * rx + 8)
    c = _canvas(S, S)
    o = S / 2
    outer = c.ellipse(o, o, rx, ry, rot=ang)
    inner = c.ellipse(o, o, rx - 1.9, max(0.2, ry - 1.9), rot=ang)
    m = outer & ~inner
    up, dn, lf, rt = _edges(m)
    im = blank(S, S)
    _paint_mask(im, m, "N4")
    _paint_mask(im, dn & ~up, "N3")
    _paint_mask(im, up, "N6")
    return crop_alpha(outline(im))[0]


def put_hoop(dst, cx, cy, rx, ry, ang, by=None):
    h = hoop_img(rx, ry, ang)
    y = int(round(cy - h.height / 2)) if by is None else by - h.height + 1
    paste(dst, h, int(round(cx - h.width / 2)), y)


def ale_layer(blobs, tongues=(), drops=(), hazard=False, core=None, foam_rows=1):
    """Spilt ale as liquid, not a flash: a mask built from floor blobs
    (cx, rx, ry, lift), curling tongues ((x0, y0), (x1, y1), r0, r1) and flying
    drops (x, y, r). Honey W5 body, Straw W6 foam on every up-facing edge, a
    W4 band low down, a W3 pool edge on the floor rows and lower flanks, an Ink
    line, and while it can hurt, the Ember F3 rim outside it (4.3). Rows under
    the floor stay empty. Returns a full cell image."""
    from pix import clean_mask
    c = _canvas(FW, FH)
    m = c.empty()
    for cx, rx, ry, lift in blobs:
        m |= c.ellipse(cx, FLOOR + 1 - lift, rx, ry)
    for p0, p1, r0, r1 in tongues:
        m |= c.capsule(p0, p1, r0, r1)
    m = clean_mask(m, passes=1)
    dm = c.empty()
    for x, y, r in drops:
        dm |= c.ellipse(x, y, r, r * 1.15)
    m &= c.rect(0, 0, FW, FLOOR + 1)
    up, dn, lf, rt = _edges(m)
    yy = np.arange(FH)[:, None]
    im = blank(FW, FH)
    _paint_mask(im, m, "W5")
    _paint_mask(im, m & (yy >= FLOOR - 2), "W4")
    _paint_mask(im, m & (yy >= FLOOR) , "W3")
    _paint_mask(im, (lf | rt) & (yy >= FLOOR - 3) & ~up, "W3")
    fm = up.copy()
    for _ in range(foam_rows - 1):
        nxt = np.zeros_like(fm)
        nxt[1:] = fm[:-1]
        fm |= nxt & m
    _paint_mask(im, fm, "W6")
    # the W4 band under the foam on the crest of each tongue: the wave turns
    sub = np.zeros_like(fm)
    sub[2:] = fm[:-2]
    _paint_mask(im, sub & m & ~fm & (yy < FLOOR - 3) & (lf | rt), "W4")
    if core:
        for x, y, rx, ry in core:
            _paint_mask(im, c.ellipse(x, y, rx, ry) & m, "N8")
    im = outline(im)
    if hazard:
        im = ring_outline(im, "F3")
    # flying drops: W5 with a W6 top and a W4 underside, Ink line, never
    # rimmed (only the slosh itself is the damage footprint)
    d = blank(FW, FH)
    _paint_mask(d, dm, "W5")
    du, dd, _, _ = _edges(dm)
    _paint_mask(d, dd, "W4")
    _paint_mask(d, du, "W6")
    paste(im, outline(d), 0, 0)
    a = arr(im)
    a[FLOOR + 1:] = 0
    from PIL import Image
    return Image.fromarray(a, "RGBA")


# --------------------------------------------------------------- round 5 burst
def slat_img(runs, steps, vert=False, flip=False, hoop="a", broken=False):
    """Round 5 flying stave: a curved oak slat drawn pixel by pixel, never
    rotated. Along its length it is a run of columns; runs[i] columns sit on
    one row and steps[i] (-1 up, +1 down) moves the next run one row, so a
    curve is a clean 2, 2, 3 (or longer) step sequence. Each column is 3 px:
    a W4 top edge, a W3 body and a W2 underside. A hoop scrap (2 columns of
    iron, N6 top, N4 below) sits at end "a" (first run) or "b" (last run); a
    broken end has a 2 px W5 splinter. vert turns it into a steep slat (the
    top edge becomes the lit left flank). Ink outline. Returns the chunk."""
    cols = []
    y = 0
    for i, n in enumerate(runs):
        cols += [y] * n
        if i < len(steps):
            y += steps[i]
    lo = min(cols)
    cols = [c - lo for c in cols]
    L = len(cols)
    H = max(cols) + 3
    im = blank(L + 2, H + 3)
    for x, c in enumerate(cols):
        for r, k in enumerate(("W4", "W3", "W2")):
            put(im, x + 1, c + r + 1, k)
    ends = {"a": (0, 1), "b": (L - 2, L - 1)}
    if hoop in ends:
        for x in ends[hoop]:
            c = cols[x]
            put(im, x + 1, c + 1, "N6")
            put(im, x + 1, c + 2, "N4")
            put(im, x + 1, c + 3, "N4")
    if broken:
        x = L - 1 if hoop != "b" else 0
        c = cols[x]
        put(im, x + 1, c + 3, "W5")
        put(im, x + 1, c + 2, "W5")
    if vert:
        im = im.transpose(Image.TRANSPOSE)
    if flip:
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
        if vert:
            # keep the lit flank on the left after the mirror
            im = recolour_swap(im, "W4", "W2")
    return crop_alpha(outline(im))[0]


def recolour_swap(im, a_, b_):
    a = arr(im)
    ca, cb = RGB[a_], RGB[b_]
    ma = (a[..., 0] == ca[0]) & (a[..., 1] == ca[1]) & (a[..., 2] == ca[2]) & (a[..., 3] > 0)
    mb = (a[..., 0] == cb[0]) & (a[..., 1] == cb[1]) & (a[..., 2] == cb[2]) & (a[..., 3] > 0)
    a[ma, :3] = cb
    a[mb, :3] = ca
    return Image.fromarray(a, "RGBA")


def put_slat(dst, cx, by, *a, **k):
    ch = slat_img(*a, **k)
    paste(dst, ch, int(round(cx - ch.width / 2)), int(round(by - ch.height + 1)))
    return ch


POOL_FOAM = {3: [(-15, 3), (-6, 2), (4, 3), (12, 2)], 4: [(-13, 2), (-4, 3), (6, 2), (13, 2)],
             5: [(-12, 2), (-3, 2), (7, 3)]}


def pool_mask(w=40, h=4):
    """The held ale pool: 40 x 4 on the floor rows, the ends rounded (top row
    in 3 px, second row in 1 px each side)."""
    m = np.zeros((FH, FW), bool)
    x0 = FX - w // 2
    for r in range(h):
        y = FLOOR - h + 1 + r
        inset = (3, 1, 0, 0)[r] if r < 4 else 0
        m[y, x0 + inset:x0 + w - inset] = True
    return m


def pool(dst, k):
    """Paints the pool: W3 edge round it, W5 body, W6 foam in 2 and 3 px
    clusters along the top row (a W6 pixel under the longer ones)."""
    m = pool_mask()
    p = np.pad(m, 1)
    edge = m & ~(p[:-2, 1:-1] & p[2:, 1:-1] & p[1:-1, :-2] & p[1:-1, 2:])
    top = np.argmax(m.any(axis=1))
    _paint_mask(dst, m, "W5")
    _paint_mask(dst, edge, "W3")
    for dx, n in POOL_FOAM[k]:
        for j in range(n):
            put(dst, FX + dx + j, top, "W6")
        if n >= 3:
            put(dst, FX + dx + 1, top + 1, "W6")
    return m


def sink(dst, m, by, under):
    """Staves lying in the pool: their pixels on the pool's rows from by
    down turn back to ale (the pool image `under`), so they sit in it, half
    sunk, not on it."""
    a = arr(dst)
    u = arr(under)
    yy = np.arange(FH)[:, None]
    sel = m & (yy >= by)
    a[sel] = u[sel]
    dst.paste(Image.fromarray(a, "RGBA"))


def drop_round(dst, x, y):
    """A rounded ale droplet, 4 x 3 with its corners cut: a W6 crown, W5
    body, W4 foot, Ink outline."""
    d = blank(FW, FH)
    for dx, dy, k in ((1, 0, "W6"), (2, 0, "W6"), (0, 1, "W5"), (1, 1, "W6"), (2, 1, "W5"), (3, 1, "W5"),
                      (1, 2, "W4"), (2, 2, "W4")):
        put(d, x + dx, y + dy, k)
    paste(dst, outline(d), 0, 0)


def shadow_frames():
    """The 0.6 s creak tell on the floor where the cask will land (art bible
    4.3, a ground telegraph), readable at 1x from frame 0: an ellipse 20 x 4
    growing to 38 x 7, a 2 px Ember F3 rim inside an Ink line, a lighter
    inner fill (Ash N5 with a Pewter N6 centre), an F4 inner row on the upper arc, and a 4 px F3 tick
    with a 2 px F4 core standing at each end, 6 px tall growing to 9. Runtime may pulse it; the source
    stays binary."""
    out = []
    c = _canvas(FW, FH)
    for i, (w, h) in enumerate(((20, 5), (26, 6), (32, 7), (38, 8))):
        im = blank(FW, FH)
        cy = FLOOR + 1 - h / 2
        body = c.ellipse(FX, cy, w / 2, h / 2)
        up, dn, lf, rt = _edges(body)
        e1 = up | dn | lf | rt
        b2 = body & ~e1
        u2, d2, l2, r2 = _edges(b2)
        e2 = u2 | d2 | l2 | r2
        inner = b2 & ~e2
        _paint_mask(im, body, "F3")
        _paint_mask(im, inner, "N5")
        core = inner & (np.abs(c.X - FX) < w / 2 - 4.5) & (np.abs(c.Y - cy) < h / 2 - 1.5)
        _paint_mask(im, core, "N6")
        # bright upper arc: the inner rim row on the top half is F4
        _paint_mask(im, e2 & (np.arange(FH)[:, None] < cy) & ~e1, "F4")
        th = 6 + i
        xl = FX - int(math.ceil(w / 2)) - 6
        xr = FX + int(math.ceil(w / 2)) + 2
        for x0 in (xl, xr):
            for x in range(x0, x0 + 4):
                for y in range(FLOOR - th + 1, FLOOR + 1):
                    k = "F4" if (x in (x0 + 1, x0 + 2) or y == FLOOR - th + 1) else "F3"
                    put(im, x, y, k)
        out.append(despeckle(outline_keep_floor(im), protect=("F4", "N6")))
    return out


def anims_fall():
    # fall: two in-flight frames, the second stretched 4 px along the drop
    fall = [falling_cask(), falling_cask(top=8, h=31, w0=8.0, wb=10.5, streak_len=1.5)]
    fr = []
    # f0 contact (60 ms): the cask squashed on the stone, ale spurting low and
    # sideways out of the seams (more to the left than the right), a small
    # white contact flash at the floor; jagged F3 rim, the hazard footprint
    im = blank(FW, FH)
    paste(im, squashed_cask(), 0, 0)
    crown(im, FX, FLOOR, [(-86, 27, 2.0), (83, 23, 2.0), (-66, 16, 2.0), (72, 19, 2.0), (-36, 8, 1.8)], 14, 3,
          core=None)
    for x, y in ((FX - 3, FLOOR), (FX - 2, FLOOR), (FX - 1, FLOOR), (FX, FLOOR), (FX + 1, FLOOR),
                 (FX - 2, FLOOR - 1), (FX - 1, FLOOR - 1), (FX, FLOOR - 1)):
        put(im, x, y, "N8")
    fr.append(lock_floor(im))
    # f1 the hoops go: the staves splay as curved slats (clean 2, 2, 3 step
    # runs, W4 top, W2 underside, Ink line, an iron scrap at one end), two
    # skidding low, two kicked up steep, one tumbling high; the hoop starts
    # its arc up off the right; a low slosh of ale with the F3 rim
    im = blank(FW, FH)
    put_hoop(im, FX + 22, FLOOR - 14, 7.0, 3.4, -30)
    put_slat(im, FX - 16, FLOOR - 1, [3, 4, 5, 4], [-1, -1, 1], hoop="a")
    put_slat(im, FX - 7, FLOOR - 6, [2, 2, 3, 3], [-1, -1, -1], vert=True, flip=True, hoop="b")
    put_slat(im, FX + 8, FLOOR - 5, [2, 2, 3, 3], [-1, -1, -1], vert=True, hoop="b")
    put_slat(im, FX + 17, FLOOR - 1, [4, 5, 4, 3], [-1, 1, 1], hoop="b")
    put_slat(im, FX - 1, FLOOR - 18, [2, 2, 3, 3, 2], [-1, -1, -1, -1], hoop=None, broken=True)
    paste(im, ale_layer([(FX - 3, 15, 3.6, 0), (FX + 7, 8, 3.0, 0)],
                        tongues=[((FX + 7, FLOOR - 2), (FX + 14, FLOOR - 8), 2.6, 1.7),
                                 ((FX - 11, FLOOR - 2), (FX - 18, FLOOR - 5), 2.2, 1.4)],
                        drops=[(FX - 24, FLOOR - 9, 1.2), (FX + 19, FLOOR - 21, 1.1)], hazard=True, foam_rows=2), 0, 0)
    fr.append(lock_floor(im))
    # f2 widest danger (about 56 px): two staves skid flat, two tumble at
    # different heights; the hoop at the top of its arc
    im = blank(FW, FH)
    put_hoop(im, FX + 27, FLOOR - 27, 7.0, 3.4, -52)
    put_slat(im, FX - 22, FLOOR - 1, [5, 6, 5], [-1, 1], hoop="a")
    put_slat(im, FX - 13, FLOOR - 16, [2, 2, 3, 4], [1, 1, 1], hoop="b", broken=True)
    put_slat(im, FX + 21, FLOOR - 1, [5, 6, 5], [-1, 1], hoop="b")
    put_slat(im, FX + 8, FLOOR - 19, [2, 2, 3, 3], [-1, -1, -1], vert=True, hoop="a")
    put_slat(im, FX - 1, FLOOR - 30, [3, 2, 2, 3], [1, 1, 1], hoop=None, broken=True)
    paste(im, ale_layer([(FX - 4, 23, 3.2, 0), (FX + 12, 9, 3.4, 0)],
                        tongues=[((FX + 10, FLOOR - 3), (FX + 19, FLOOR - 9), 2.8, 1.8),
                                 ((FX + 19, FLOOR - 9), (FX + 24, FLOOR - 7), 1.8, 1.3),
                                 ((FX - 18, FLOOR - 2), (FX - 25, FLOOR - 4), 2.0, 1.3)],
                        drops=[(FX - 29, FLOOR - 10, 1.2), (FX + 30, FLOOR - 13, 1.2), (FX + 2, FLOOR - 11, 1.0)],
                        hazard=True, foam_rows=2), 0, 0)
    fr.append(lock_floor(im))
    # f3 no longer a hazard: the ale falls back into the 40 x 4 pool (W3
    # edge, W5 body, W6 foam clusters); two staves have come down across it,
    # the skidding ones lie at its ends, the high one is still turning; the
    # hoop lower and further right, still in the air; two rounded drops
    def held(k, staves, hoop, extra=()):
        im = blank(FW, FH)
        under = blank(FW, FH)
        m = pool(under, k)
        paste(im, under, 0, 0)
        for st in staves:
            put_slat(im, *st[0], **st[1])
        for st in extra:
            put_slat(im, *st[0], **st[1])
        hoop(im)
        sink(im, m, FLOOR - 1, under)
        return im
    S = lambda *a, **k: (a, k)  # noqa: E731
    im = held(3, [S(FX - 29, FLOOR, [5, 6, 5], [-1, 1], hoop="a"), S(FX + 28, FLOOR, [5, 6, 5], [-1, 1], hoop="b"),
                  S(FX - 8, FLOOR, [4, 5, 4], [-1, 1], hoop="b", broken=True)],
              lambda d: put_hoop(d, FX + 31, FLOOR - 13, 6.5, 3.0, -70),
              [S(FX + 8, FLOOR - 9, [2, 2, 3, 3], [1, 1, 1], vert=True, hoop="a"),
               S(FX - 1, FLOOR - 16, [2, 3, 4, 3, 2], [-1, -1, 1, 1], hoop=None, broken=True)])
    drop_round(im, FX - 15, FLOOR - 13)
    drop_round(im, FX + 15, FLOOR - 17)
    fr.append(lock_floor(im))
    # f4 down: the staves lie in the pool and at its ends, the hoop has
    # landed and rolls on its rim at the right, dust kicks up at the left
    im = held(4, [S(FX - 29, FLOOR, [5, 6, 5], [-1, 1], hoop="a"), S(FX + 28, FLOOR, [5, 6, 5], [-1, 1], hoop="b"),
                  S(FX - 8, FLOOR, [4, 5, 4], [-1, 1], hoop="b", broken=True),
                  S(FX + 9, FLOOR, [3, 4, 3], [-1, 1], hoop=None, broken=True)],
              lambda d: put_hoop(d, FX + 31, 0, 3.2, 7.0, 6, by=FLOOR))
    dust2(im, [(FX - 38, FLOOR - 6, "N6"), (FX - 35, FLOOR - 3, "N5")])
    fr.append(lock_floor(im))
    # f5 settled and held: the same, the hoop down flat beside the pool
    im = held(5, [S(FX - 29, FLOOR, [5, 6, 5], [-1, 1], hoop="a"), S(FX + 28, FLOOR, [5, 6, 5], [-1, 1], hoop="b"),
                  S(FX - 8, FLOOR, [4, 5, 4], [-1, 1], hoop="b", broken=True),
                  S(FX + 9, FLOOR, [3, 4, 3], [-1, 1], hoop=None, broken=True)],
              lambda d: None)
    # the hoop lies flat over the end of the right-hand stave
    put_hoop(im, FX + 31, 0, 6.0, 1.6, -4, by=FLOOR)
    fr.append(lock_floor(im))
    fr = [drop_singles(despeckle(f, protect=("N8", "W6", "F3"))) for f in fr]
    return fall, fr, shadow_frames()
