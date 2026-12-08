"""The Drowned Choirmaster and its two Veteran forms (splash figures).

A drowned cantor still conducting (enemies.md), drawn to the v2 in-game
sheet (production/qa/evidence/art/choirmaster_v2/): a long, gaunt skull of
Bone and Candle planes with sunken cheeks, Ink sockets holding small Ember
eyes, and a wide singing mouth of teeth trailing weed, deep in a teal hood
that falls into a bell-shaped cope; long teal weed hair hangs from the hood
to the chest; an upright bank of tarnished organ pipes (verdigris lips, dark
mouth notches) rises behind the head, tallest at the centre; a dark linen
under-robe lit softly at the chest; a bone claw hand raising a bone baton.
Dominant trait: the pipe bank, the skull and the baton.

Round 2 (2026-12-07): three greys for three materials, so the face leads:
skull N5 to N8 (mostly N6 and N7, N8 on brow and cheekbones), pipes N3 to N6
with teal lips, linen N3 to N5.

Round 3 (2026-12-08): a larger skull (about 27 px wide, eyes 3 px higher) in
a taller, pointed hood; cope and sleeve as flat planes with long hard folds
(2 px lit ridge, 2 px shadow band) and a 2 px T6 rim along the shoulders;
the linen as a lit plane with the hood and hair's cast shadow on it; the
Tidal wave climbing to one curling crest on the far side; the Bellwether's
claw as finger bones hanging round the handle with a thumb in front.

Round 4 (2026-12-08), Tidal only: the wave redrawn as water, not a slab: a
short back rising to a curling crest (rows 73 to 89) thrown towards the
figure, with an N8 and C6 foam lip and a C1 tube, then two lower rolling
swells with foam caps and a low foreground swell at the foot, shaded in bands
that follow each swell; the near end about 7 px lower than round 3.

Round 5 (2026-12-08), Tidal only: the near swell's crest moved to x 97 so its
foam cap sits above the card's shadow cut; both lower swells carry a C6 over
C5 cap spilling forward over a C1 notch and a lit back (C4 edge over a C3
band 2 to 4 px deep, thinning into the troughs); the far crest's back is one
lit C3 plane with a diagonal foot; the foreground chop is two low humps with
broken C4 foam and shaded forward faces; the curl's top line is C6 with N8
on 3 px at its peak, a C1 pixel parting it from the cope's T6 rim; the card's
foot row is left open, as on the Drowned and Bellwether cards.

Round 6 (2026-12-08), Tidal only: the wave as one body of water rising from
the card's near edge up to a curling crest on the far side, lifted 5 px
(peak row 67) and hooking down onto the face towards the figure over a
closed C1 tube; an unbroken 2 px foam line (C6 over C5) along the whole
crest and round the lip's outer face; swell ridges sweeping up the face into
the tube, each a lit C4 back over a shadowed C2 face, with two small swells
riding the crest line; two 2 x 2 C6 spray clusters off the curl; the
foreground chop and its dark trough line are gone.

Round 7 (2026-12-08), Tidal only: the curl's lip tapers from 4 to 5 px at
its back to 2 px at its tip, which hooks down and breaks onto the face as
short foam clusters, so the hollow is open, not ringed; the lip's inner edge
is C4 then C3, a C2 back wall runs under it and C1 is kept to a pocket low
at the front of the hollow; the curl's back has a lit C4 band under its rim
and C2 where it turns under; three short swell ridges (a lit back 2 px tall
at its widest, tapering, over a dark face 3, 5 and 4 px deep) at different
slopes; the face stays C3 to the card's foot apart from one dark pocket
under the curl; the two swells eased into the foam line; one 3 x 2 spray
cluster.

Round 8 (2026-12-08), Tidal only: the face's body as moving water feeding
the curl: two long curved swells (a lit C4 back, a short C5 crest, a 1 px C2
face) sweeping up and left into the curl, a broad C2 trough under the lower
one, and the curl's lit back band carried on round the bottom of the curl to
the card's foot; the crest line one steady slope (no bumps), lit C5 with
three broken C6 foam caps; the tip lands as one foam splash; the hollow's C3
row under the lip drops out in alternate column pairs; the wave starts at
column 2, its Ink in column 1 as on the siblings.

The Veteran forms fight as this same figure under a tint, so their cards
keep the costume and change the colour treatment and one emblem only:
tidal_choirmaster: the same teal cope; a wave rising up it.
bellwether: the same teal cope; a hand bell where the baton was.
"""
from __future__ import annotations

import math

import numpy as np
from PIL import Image
from scipy import ndimage as ndi

import pix
from kit import Bust, ball, dome, face, ridge, slope

RIM = "T6"
ACCENT = "T"

#: The organ bank: (base x at row PIPE_BASE_Y, top row, lean in degrees from
#: upright). Tallest at the centre, all within 20 degrees of vertical, with
#: uneven tops as on the sprite.
PIPES = ((31, 36, -19), (42, 21, -12), (53, 11, -6), (65, 3, 0), (77, 9, 6), (88, 20, 12), (98, 32, 17))
PIPE_BASE_Y = 82
PIPE_HW = 4.2


def _r(c, x0, y0, x1, y1):
    """An inclusive pixel rectangle: columns x0 to x1, rows y0 to y1."""
    return c.rect(x0, y0, x1 + 1, y1 + 1)


def _pipe(b, c, bx, ty, lean):
    """One pipe: a tarnished metal tube, a verdigris lip, a 2 px mouth notch."""
    a = math.radians(lean)
    ux, uy = math.sin(a), -math.cos(a)
    px_, py_ = -uy, ux
    ln = (PIPE_BASE_Y - ty) / math.cos(a)
    root = (bx, PIPE_BASE_Y)
    tip = (bx + ux * ln, PIPE_BASE_Y + uy * ln)
    hw = PIPE_HW

    def quad(d0, d1, w):
        p0 = (tip[0] - ux * d0, tip[1] - uy * d0)
        p1 = (tip[0] - ux * d1, tip[1] - uy * d1)
        return c.poly([(p0[0] - px_ * w, p0[1] - py_ * w), (p0[0] + px_ * w, p0[1] + py_ * w),
                       (p1[0] + px_ * w, p1[1] + py_ * w), (p1[0] - px_ * w, p1[1] - py_ * w)])

    pipe = quad(0, ln, hw)
    # a tube lit from the top left, cut into straight bands that follow the
    # pipe (lit stripe, body, shadow, core shadow), so no band breaks into
    # single pixels as the pipe leans
    X, Y = c.X, c.Y
    acr = ((X - root[0]) * px_ + (Y - root[1]) * py_) / hw
    for lo, hi, key in ((-9, -0.42, "N6"), (-0.42, 0.22, "N5"), (0.22, 0.66, "N4"), (0.66, 9, "N3")):
        b.add(pipe & (acr >= lo) & (acr < hi), [key] * 4, flat=True, cast=2, clean=False, edge=False)
    # verdigris run down from the lip on the shadow side, 2 px wide
    for a0, a1, d1 in ((0.10, 0.58, 9.0), (0.58, 1.0, 6.0)):
        b.over(pipe & (acr >= a0) & (acr < a1) & quad(3.0, d1, hw), "T3")
    # the top lip, one step proud of the pipe, in the act's teal (verdigris)
    b.add(quad(0.4, 3.6, hw + 1.0), ["T4", "T5", "T6", "T6"], bulge=1.5, cast=1, clean=False, line="T4")
    # the speaking mouth: a 2 px dark notch with a lit lower lip
    b.over(quad(12.0, 14.0, hw - 1.4) & pipe, "N1")
    b.over(quad(14.0, 15.2, hw - 1.4) & pipe, "N6")


def _vis(b, i):
    """The pixels of part i that no later part covers."""
    m = b.parts[i][0].copy()
    for mj, _, _ in b.parts[i + 1:]:
        m &= ~mj
    return m


def _owner(b):
    own = np.full((b.h, b.w), -1, int)
    for i, (m, _, _) in enumerate(b.parts):
        own[m] = i
    return own


def _band(c, p0, p1, d0, d1, taper=0.3):
    """A hard straight band beside the line p0 to p1: pixels whose signed
    distance to the right of the line (looking from p0 to p1) is in d0 to d1,
    narrowing to a point over the first taper of its length."""
    vx, vy = p1[0] - p0[0], p1[1] - p0[1]
    ln = math.hypot(vx, vy)
    ux, uy = vx / ln, vy / ln
    dx, dy = c.X - p0[0], c.Y - p0[1]
    t = (dx * ux + dy * uy) / ln
    d = dx * uy - dy * ux
    k = np.clip(t / taper, 0.0, 1.0) if taper else 1.0
    return (t >= 0) & (t <= 1) & (d >= d0 * k) & (d < d1 * k) & (k > 0.2)


def _fold(b, region, p0, p1, lit="T5", shade="T2", core=None):
    """One long cope fold: a 2 px lit ridge on the light side, a hard 2 px
    shadow band on the far side (and a darker core low down)."""
    c = b.c
    b.over(region & _band(c, p0, p1, -2.0, 0.0), lit)
    b.over(region & _band(c, p0, p1, 0.0, 2.0), shade)
    if core:
        mid = (p0[0] + (p1[0] - p0[0]) * 0.55, p0[1] + (p1[1] - p0[1]) * 0.55)
        b.over(region & _band(c, mid, p1, 0.0, 1.0, taper=0.4), core)


def build(variant: str = "base"):
    b = Bust()
    c = b.c
    tidal = variant == "tidal_choirmaster"
    bell = variant == "bellwether"
    cope = ["T1", "T2", "T3", "T4", "T5"]
    linen = ["N3", "N4", "N5"]
    bone = ["N5", "N6", "N7", "N8"]
    X, Y = c.X, c.Y

    # --- the organ bank, upright behind the hood
    for bx, ty, lean in PIPES:
        _pipe(b, c, bx, ty, lean)

    # --- the cope: a bell of teal from the hood to the card's foot, open on
    # the linen; broad planes only, the folds are drawn hard on top
    body = c.poly([(2, 119), (6, 100), (16, 86), (36, 74), (92, 74), (110, 84), (120, 100), (124, 119)])
    i_cope = len(b.parts)
    b.add(body, ["T2", "T3", "T3", "T4"], z=dome(body, 10, 6) + slope(c, -0.02, -0.02), lit=0.0, smooth=2.4,
          th=(0.25, 0.70, 0.93))
    # the linen under-robe, flat; its lit plane and cast shadow come later
    ln_m = c.poly([(55, 76), (77, 76), (82, 119), (52, 119)])
    i_lin = len(b.parts)
    b.add(ln_m, linen, flat=True, cast=0)
    # the cope's front edges turned back, lit on the near side
    i_edges = []
    for s, x0, x1 in ((-1, 55, 51), (1, 77, 83)):
        edge = c.poly([(x0 - 4 * (s < 0), 76), (x0 + 4 * (s > 0), 76), (x1 + 3 * (s > 0), 119),
                       (x1 - 3 * (s < 0), 119)])
        i_edges.append(len(b.parts))
        b.add(edge, ["T2", "T3", "T4", "T4"] if s > 0 else ["T3", "T4", "T5", "T5"], flat=True, cast=2,
              line="T2")

    # --- the hood: a tall cowl with a pointed peak, falling into the cope
    hood = c.ellipse(66, 54, 28, 32) | c.poly([(40, 52), (44, 34), (52, 21), (61, 12), (64, 12), (75, 20), (86, 32), (92, 50)])
    hood &= Y < 86
    zh = (dome(hood, 12, 9) + ridge(c, (46, 34), (40, 80), 4, -1.4) + ridge(c, (86, 36), (91, 80), 4, -1.4)
          + ridge(c, (60, 20), (48, 40), 3, 1.5))
    i_hood = len(b.parts)
    b.add(hood, cope, z=zh, cast=3)
    mouth_h = c.ellipse(66, 59, 18, 26) & (Y < 84)
    b.add(mouth_h, ["T1", "T1", "T1", "T2"], bulge=3, line="N1", rim=False)

    # --- the drowned skull: long and gaunt, bone planes, Ink sockets
    head, z, P = face(c, 66, 56, 0.92, 0.90, brow=3.6, socket=5.0, nose=2.2, cheek=3.6, hollow=5.0, mouth=0.6,
                      chin=2.0, jaw=-1.6)
    i_head = len(b.parts)
    b.add(head, bone, z=z, th=(0.12, 0.44, 0.84), shade=0.6, cast=6, lit=0.08, rim=False)
    # the sunken hollows under the cheekbones
    b.over(head & c.poly([P(-14, 6), P(-8, 8), P(-6, 14), P(-10, 18), P(-14, 13)]), "N6")
    b.over(head & c.poly([P(10, 4), P(16, 2), P(15, 15), P(10, 17)]), "N6")
    # the sockets, Ink, each holding a 2 x 2 Ember eye
    for ex, ey, rx, ry in ((-7, -4, 5.6, 4.2), (9, -4, 4.8, 4.0)):
        b.over(c.ellipse(*P(ex, ey), rx * 0.74, ry * 0.84), "N1")
    for ex, ey in ((-7, -4), (9, -4)):
        x, y = P(ex, ey)
        x, y = int(round(x)), int(round(y))
        b.dots([(x - 1, y), (x, y), (x - 1, y + 1), (x, y + 1)], "F3")
    # the nasal cavity, a dark notch
    nx, ny = P(3, 5)
    b.dots([(int(nx), int(ny)), (int(nx) + 1, int(ny)), (int(nx), int(ny) + 1), (int(nx) + 1, int(ny) + 1)], "N2")
    # the wide singing mouth: one Ink shape, four clear 2 px teeth along its top
    mx, my = P(2, 13)
    mx, my = int(round(mx)), int(round(my))
    b.over(c.ellipse(mx + 0.5, my + 0.5, 5.8, 3.7) & head, "N1")
    for tx in (-5, -2, 1, 4):
        b.dots([(mx + tx, my - 3), (mx + tx + 1, my - 3), (mx + tx, my - 2), (mx + tx + 1, my - 2)], "N7")
    if tidal or bell:
        # the Veteran treatment: the far jaw turns one plane further from the light
        b.over(head & c.poly([P(9, 8), P(16, 4), P(14, 16), P(7, 21), P(5, 18)]), "N5")
        # the throat shows red behind the note (the Veteran tell)
        b.over(c.rect(mx - 1, my, mx + 3, my + 3) & head, "F1")
        b.dots([(mx, my + 1), (mx + 1, my + 1)], "F2")
    else:
        b.over(c.rect(mx - 1, my, mx + 3, my + 3) & head, "N2")
    # weed spilling from the mouth over the chin
    for k, (dx, ln, sway) in enumerate(((-4, 10, -1.2), (0, 16, 1.4), (4, 12, -1.0))):
        x0, y0 = mx + dx, my + 3
        pts = [(x0, y0), (x0 + sway, y0 + ln * 0.45), (x0 - sway * 0.6, y0 + ln)]
        b.add(c.chain(pts, [1.5, 1.3, 1.0]), ["T2", "T3", "T4", "T4"], bulge=1.5, rim=False, cast=2,
              clean=False, lit=0.12 if k % 2 else -0.06, line="T2")
    # long weed hair hanging from under the hood either side of the face to the chest
    for (x0, y0), (x1, y1), (x2, y2), r in (
            (P(-15, -10), P(-17, 14), (51, 100), 1.7), (P(-12, -2), P(-13, 18), (56, 93), 1.4),
            (P(16, -10), P(18, 14), (82, 100), 1.7), (P(13, -2), P(14, 20), (77, 93), 1.4)):
        b.add(c.chain([(x0, y0), (x1, y1), (x2, y2)], [r, r, r * 0.75]), ["T2", "T3", "T4", "T4"],
              bulge=1.5, rim=False, cast=2, clean=False, lit=0.10, line="T1")
    # the hood's front lip over the brow
    lip = c.ellipse(66, 54, 28, 32) & ~c.ellipse(66, 61, 17, 25) & (Y < 66) & (Y > 22)
    b.add(lip, cope, z=dome(lip, 4, 3) + slope(c, 0, 0.05), cast=5, lit=0.08, edge=False)

    # --- the near arm: a bell sleeve, a bone claw hand, the baton or the bell
    hx, hy = (105, 72) if bell else (101, 80)
    # a bell sleeve: from the shoulder up to the wrist, its open cuff
    # flaring and hanging below the hand
    sl = c.poly([(79, 84), (85, 77), (hx - 5, hy - 3), (hx - 1, hy + 1), (hx + 1, hy + 13), (hx - 5, hy + 15),
                 (86, 96), (79, 91)])
    sp0 = (84, 80)
    i_sl = len(b.parts)
    b.add(sl, ["T3", "T4", "T4", "T4"], flat=True, cast=3)
    if tidal:
        i_wave = len(b.parts)
        wave_m = _wave_mask(c)
        b.add(wave_m, ["C2"] * 4, flat=True, rim=False, cast=0, clean=False, edge=False)
    if bell:
        _bell(b, c, hx, hy, bone)
    else:
        _baton(b, c, hx, hy, bone)

    # --- hard planes, drawn on each part's visible pixels
    cv = _vis(b, i_cope)
    cvi = cv & ndi.binary_erosion(cv)
    # far cope: three long folds running from the shoulder to the foot
    for p0, p1 in (((31, 80), (22, 118)), ((19, 90), (9, 118)), ((43, 80), (39, 118))):
        _fold(b, cvi, p0, p1, core="T1")
    # near cope under the sleeve: two folds falling away from the light
    for p0, p1 in (((98, 90), (104, 118)), ((109, 95), (113, 118))):
        _fold(b, cvi, p0, p1, lit="T4", core="T1")
    # sleeve: a lit top plane, a hard shadow band underneath, one crease
    sv = _vis(b, i_sl)
    up = sv & ~np.roll(sv, 3, axis=0)
    dn = sv & ~np.roll(sv, -2, axis=0)
    b.over(sv & up, "T5")
    b.over(sv & dn, "T2")
    # one long fold from the shoulder down into the hanging cuff, and the cuff's dark mouth
    b.over(sv & ~up & _band(c, (sp0[0] + 2, sp0[1] + 3), (hx - 3, hy + 13), 0.0, 2.0, taper=0.25), "T2")
    b.over(sv & ~up & _band(c, (sp0[0] + 2, sp0[1] + 3), (hx - 3, hy + 13), -2.0, 0.0, taper=0.25), "T5")
    b.over(sv & c.poly([(hx - 1, hy + 3), (hx + 1, hy + 12), (hx - 2, hy + 13)]), "T1")
    # linen: a lit plane under the chin, the body, a cast shadow from the hood and hair
    lv = _vis(b, i_lin)
    front = np.zeros_like(lv)
    for m, _, _ in b.parts[i_lin + 1:]:
        front |= m
    shadow = np.zeros_like(lv)
    for k in range(1, 5):
        shadow |= np.roll(np.roll(front, k, axis=0), (k + 1) // 2, axis=1)
    plane = c.poly([(54, 76), (77, 76), (74, 88), (64, 102), (53, 110)])
    b.over(lv & plane & ~shadow, "N5")
    # the robe's lower front turned up to the light again, a fold between
    low = c.poly([(56, 108), (66, 103), (80, 106), (82, 119), (53, 119)])
    b.over(lv & low & ~shadow, "N5")
    b.over(lv & _band(c, (66, 103), (80, 106), -2.0, 0.0, taper=0.0) & ~plane, "N3")
    b.over(lv & shadow, "N3")
    if tidal:
        _wave_paint(b, c, wave_m)

    out = b.render(rim_key=RIM, rim_y=84, rim_side_y=50, shadow_cut=(1.0, 0.62, 160.0))
    a = np.array(out)
    a = _shoulder_rim(a, _owner(b), {i_cope, i_sl, *i_edges}, {i_hood, i_head})
    a = _bounce(a, _owner(b), {i_cope})
    a = _merge_orphans(a)
    if tidal:
        a = _wave_finish(a, _owner(b), i_wave)
    return Image.fromarray(a, "RGBA")


def _bounce(a, own, keep):
    """A 1 px step of bounced light (T3) along the near cope's outer edge
    under the card's shadow cut, so the dark cope does not sink into the
    backdrop's dark half."""
    a = a.copy()
    t2, t3 = pix.RGB["T2"], pix.RGB["T3"]
    h, w = own.shape
    for y in range(86, h - 2):
        for x in range(96, w - 1):
            if (own[y, x] in keep and a[y, x, 3] == 255 and tuple(a[y, x + 1, :3]) == INK
                    and (x + 2 >= w or a[y, x + 2, 3] == 0)):
                if tuple(a[y, x, :3]) in (t2, pix.RGB["T1"]):
                    a[y, x, :3] = t3
    return a


def _shoulder_rim(a, own, keep, stop):
    """The boss rim (bible 4.6 rule 3): 2 px of T6 along the top of the
    shoulders and sleeve, unbroken where the pipes pass behind them."""
    a = a.copy()
    t6 = pix.RGB["T6"]
    h, w = own.shape
    for x in range(1, w - 1):
        if 46 <= x <= 85:
            continue
        for y in range(60, 100):
            if own[y, x] in keep and a[y, x, 3] == 255 and tuple(a[y, x, :3]) != INK:
                if own[y - 1, x] in keep or own[y - 1, x] in stop:
                    break
                a[y, x, :3] = t6
                if own[y + 1, x] in keep:
                    a[y + 1, x, :3] = t6
                break
    return a


INK = (0x0E, 0x0A, 0x12)
#: Colours an orphan pass never touches: the Ink line and the Ember eyes.
KEEP = {INK, (0xB3, 0x32, 0x2F)}


def _merge_orphans(a):
    """A last clean-up: an interior pixel that shares its colour with none of
    its 8 neighbours takes the colour most of its 4 neighbours share."""
    a = a.copy()
    h, w = a.shape[:2]
    key = a[..., 0].astype(int) * 65536 + a[..., 1].astype(int) * 256 + a[..., 2]
    key[a[..., 3] == 0] = -1
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            k = key[y, x]
            if k < 0 or tuple(int(v) for v in a[y, x, :3]) in KEEP:
                continue
            nb = key[y - 1:y + 2, x - 1:x + 2].ravel().tolist()
            nb.pop(4)
            if k in nb or -1 in nb:
                continue
            four = [key[y - 1, x], key[y + 1, x], key[y, x - 1], key[y, x + 1]]
            four = [v for v in four if v != INK[0] * 65536 + INK[1] * 256 + INK[2]] or four
            best = max(set(four), key=four.count)
            key[y, x] = best
            a[y, x, :3] = (best >> 16, (best >> 8) & 255, best & 255)
    return a



#: The tide as one body of water. The face's crest line (x, row), from where
#: the curl's lip lands on it on the far side down to the card's near edge:
#: steepest under the curl, flattening into the trough, so the face rises
#: from the near edge up to the curl in one line of action. Round 8: no
#: bumps on it, so its steps only lengthen from the curl to the near edge.
FACE = ((38, 87), (44, 90.5), (52, 93.5), (62, 96.5), (74, 99.5), (88, 102.5), (102, 105), (116, 107),
        (127, 108.5))
#: Round 8: swells riding up the face and sweeping up and left into the curl
#: (points (x, row) from the near end to the curl end, lit back width, dark
#: face width, where along it the C5 crest sits (0 near end, 1 curl end),
#: whether it fades out at the curl end). The lowest one carries the curl's
#: lit back band on round the bottom of the curl to the card's foot.
SWELLS = (
    (((126, 114.0), (112, 111.8), (98, 109.4), (82, 106.4), (66, 102.6), (53, 98.6), (43, 95.6), (34, 93.0), (25, 91.4)),
     3, 1, 0.42, True),
    (((124, 121.0), (108, 118.6), (90, 115.4), (72, 111.6), (56, 107.6), (42, 104.0), (29, 100.6), (19, 96.6), (12, 91.0)),
     4, 1, 0.50, True),
    (((52, 117.6), (38, 116.0), (26, 112.8), (16, 107.4), (10, 101.0), (7, 94.0), (6, 86.0)), 5, 1, 0.55, False),
)
#: Round 8: a broad C2 trough under the middle swell's face (x range, depth).
TROUGH = (30, 70, 4.5)
#: Round 8: foam caps breaking along the crest line (x0, x1): C6 in short
#: broken clusters on the top row with C5 under them.
CAPS = ((54, 63), (80, 88), (106, 113))


def _pchip(pts, X):
    from scipy.interpolate import PchipInterpolator
    xs, ys = zip(*pts)
    f = PchipInterpolator(xs, ys, extrapolate=False)(np.clip(X, 0, 127).astype(float))
    return np.where(np.isnan(f), 999.0, f)


def _curve(c, pts, n=800):
    """A smooth curve through pts: for every pixel the distance to it on its
    lit side (towards the top left; negative on the far side), where along it
    the nearest point is (0 to 1) and the curve's length."""
    from scipy.interpolate import CubicSpline
    from scipy.spatial import cKDTree
    p = np.array(pts, float)
    s = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
    fx, fy = CubicSpline(s, p[:, 0]), CubicSpline(s, p[:, 1])
    u = np.linspace(0, s[-1], n)
    q = np.stack([fx(u), fy(u)], 1)
    tx, ty = fx(u, 1), fy(u, 1)
    nl = np.hypot(tx, ty)
    nx, ny = ty / nl, -tx / nl
    flip = (nx + ny) > 0
    nx[flip], ny[flip] = -nx[flip], -ny[flip]
    pix_ = np.stack([c.X.ravel(), c.Y.ravel()], 1)
    dist, j = cKDTree(q).query(pix_)
    sd = ((pix_[:, 0] - q[j, 0]) * nx[j] + (pix_[:, 1] - q[j, 1]) * ny[j]).reshape(c.X.shape)
    t = (u[j] / s[-1]).reshape(c.X.shape)
    end = ((j == 0) | (j == n - 1)).reshape(c.X.shape)
    return np.where(end, 999.0, sd), t, s[-1]


def _curl_parts(c):
    """The breaking crest on the far side: a lip 4 to 5 px thick at its back,
    climbing to its peak at x 20 (row 67) and thrown forward to the right
    (towards the figure), thinning to 2 px as it hooks down; the hollow
    under it, open where the tip breaks onto the face."""
    lip = c.chain([(0, 88), (2, 81), (6, 75), (11, 71), (17, 69.2), (23, 69.2), (29, 70.6), (34, 73.6),
                   (38, 78), (39.6, 82)],
                  [2.3, 2.4, 2.4, 2.3, 2.2, 2.0, 1.8, 1.6, 1.3, 1.0])
    tube = c.poly([(8, 80), (11, 73), (19, 70), (28, 70.5), (35, 74), (38.5, 80.5), (38, 86), (36.5, 89.5),
                   (31, 88), (24, 84.5), (17, 81.5), (11, 80.5)])
    tube &= ~lip
    return lip, tube


def _top(c, lip):
    """Each column's first water row: the lip's top over the curl, the face's
    crest line beyond it."""
    face = _pchip(FACE, c.X)
    lt = np.where(lip.any(axis=0), np.argmax(lip, axis=0), 999)
    return np.minimum(face, lt[np.clip(c.X, 0, 127).astype(int)])


def _wave_mask(c):
    X, Y = c.X, c.Y
    lip, tube = _curl_parts(c)
    m = (Y >= np.ceil(_top(c, lip) - 0.01)) | lip | tube
    # round 8: the wave starts at column 2, so its Ink sits in column 1 as on
    # the Drowned and Bellwether cards
    return ndi.binary_fill_holes(m & (X > 2) & (X < 126) & (Y < 118))


def _wave_paint(b, c, m):
    """One body of water rising from the near edge to a curling crest on the
    far side. The lip: C6 foam over a C5 body, N8 only at its peak, its inner
    edge C4, then a C3 row in the hollow that drops out in alternate column
    pairs; inside the hollow a C2 back wall under the lip and a C1 pocket only
    low at the front; the tip lands on the face as one foam splash. The face:
    a lit crest line (C5, with broken C6 foam caps), a lit C4 band under it,
    then swells sweeping up and left into the curl, each a lit C4 back with a
    short C5 crest over a 1 px C2 face, a broad C2 trough under the middle
    one, and the curl's lit back band carried round the bottom of the curl to
    the card's foot. The lit tones are painted a step up under the card's
    shadow cut, so they keep their value."""
    X, Y = c.X, c.Y
    Xi, Yi = X.astype(int), Y.astype(int)
    lip, tube = _curl_parts(c)
    top = np.ceil(_top(c, lip) - 0.01).astype(int)
    d = Yi - top
    body = m & ~lip & ~tube
    cut = X + 0.62 * Y > 160.0
    up = {"C1": "C2", "C2": "C3", "C3": "C4", "C4": "C5", "C5": "C6", "C6": "C6"}

    def lit(mask, key):
        b.over(mask & ~cut, key)
        b.over(mask & cut, up[key])

    wob = np.sin(Xi / 7.0 + 0.6) + 0.35 * np.sin(Xi / 3.1 + 2.0)
    lit(body, "C3")
    # one dark pocket at the foot, directly under the curl's back band
    deep = 115 + np.round(0.8 * np.sin(Xi / 4.0)) + np.maximum(Xi - 8, 0) * 0.40
    b.over(body & (Yi >= deep) & (Xi < 16), "C2")
    b.over(body & (Yi >= deep + 2) & (Xi < 7), "C1")
    # the curl's back: a lit band under its rim, C2 where it turns under
    dl = ndi.distance_transform_edt(~lip)
    dt = ndi.distance_transform_edt(~tube)
    back = body & (Xi < 30) & (Yi < 92)
    lit(back & (dl < 3.6) & ((Xi < 10) | (Yi > 86)), "C4")
    turn = body & (dt < 1.6 + (Xi % 3 == 0) * 0.8) & (Xi < 15)
    turn |= body & (dt < 2.5 - np.clip((Xi - 24) * 0.18, 0, 1.5)) & (Xi >= 12) & (Xi < 34) & (Yi > 80)
    b.over(turn, "C2")
    # the face's lit top under the crest line, 2 to 3 px deep
    wl = np.clip(np.round(2.6 + 0.7 * wob), 2, 3)
    face = body & (Xi >= 38)
    lit(face & (d >= 1) & (d < 1 + wl), "C4")
    # the trough: a broad lens of C2 under the middle swell
    sd2, t2, _ = _curve(c, SWELLS[1][0])
    tx0, tx1, tdep = TROUGH
    tu = np.clip((X - tx0) / float(tx1 - tx0), 0, 1)
    tw = tdep * np.sin(np.pi * tu) ** 0.8
    b.over(body & (X > tx0) & (X < tx1) & (sd2 <= 0) & (sd2 > -tw - 0.5), "C2")
    # the swells: a lit C4 back over a 1 px C2 face, a 2 to 3 px C5 crest
    for pts, wb_, wd_, tc, fade in SWELLS:
        sd, t, ln = _curve(c, pts)
        k = np.clip(t / 0.18, 0, 1)
        if fade:
            k = np.minimum(k, np.clip((1.0 - t) / 0.24, 0, 1))
        wb = np.where(k > 0.12, np.maximum(np.round(wb_ * k ** 0.7 + 0.1), 1), 0)
        wd = np.where((k > 0.45) & (fade | (t < 0.5)), wd_, 0)
        lit(body & (sd > 0) & (sd <= wb), "C4")
        lit(body & (sd <= 0) & (sd > -wd), "C2")
        lit(body & (sd > 0) & (sd <= 1) & (np.abs(t - tc) * ln < 1.5), "C5")
    # the hollow: a C2 back wall under the lip, a C1 pocket low at the front,
    # its first row under the lip C3 in alternate column pairs
    b.over(tube, "C1")
    wall = np.clip(6.0 - (X - 14) * 0.2 - np.maximum(Y - 80, 0) * 0.4, 0, 5.0)
    b.over(tube & (dl < wall + 1.6), "C2")
    b.over(tube & (dl < 1.6) & (((Xi // 2) % 2 == 0) | (Yi > 77)), "C3")
    # the lip: foam on top, a C5 body, its inner edge C4
    b.over(lip, "C5")
    ltop = lip & ~np.roll(lip, 1, axis=0)
    b.over(lip & (ltop | (np.roll(ltop, 1, axis=0) & (Xi < 30))), "C6")
    pt = np.pad(tube | (body & (X < 12)), 1)
    inner = lip & (pt[:-2, 1:-1] | pt[2:, 1:-1] | pt[1:-1, :-2] | pt[1:-1, 2:]) & (Xi > 3)
    b.over(inner, "C4")
    b.over(lip & ltop & (Xi >= 19) & (Xi <= 21), "N8")
    # the crest line: lit C5, broken by foam caps (C6 clusters over C5)
    lit(face & (d == 0), "C5")
    tcol = top[0]
    for x0, x1 in CAPS:
        # clusters of 2 or 3 px, each on one step of the crest line, a 1 px
        # gap of crest between them
        on = c.empty()
        x = x0
        while x <= x1:
            n = 0
            while x + n <= x1 and n < 3 and tcol[x + n] == tcol[x]:
                n += 1
            if n >= 2:
                on[:, x:x + n] = True
                x += n + 1
            else:
                x += n
        b.over(face & on & (d == 0), "C6")
        b.post(face & on & cut & (d == 0), "C6")
        lit(face & on & (d == 1), "C5")
    # the tip landing on the face: one foam splash
    for x0, y0, x1, y1, k in BREAK:
        b.over(c.rect(x0, y0, x1, y1) & m, k)
    # spray thrown off the curl, one 3 x 2 cluster
    for sx, sy in SPRAY:
        b.over(c.rect(sx, sy, sx + 3, sy + 2), "C6")


#: The tip landing on the face: (x0, y0, x1, y1, tone) rectangles, one
#: splash 4 px across, C6 over a C5 underside.
BREAK = ((38, 84, 40, 85, "C6"), (37, 85, 41, 87, "C6"), (37, 87, 40, 88, "C5"))
#: Spray off the curl: the top-left corner of the 3 x 2 C6 cluster.
SPRAY = ((42, 67),)


def _wave_finish(a, own, i_wave):
    """After the render: a C1 pixel wherever the wave's pale foam (C5, C6,
    N8) touches the cope's pale T5 and T6 rim, so the crest reads as its
    own shape; then any wave pixel that shares its colour with none of its 4 neighbours takes the
    colour most of its wave neighbours share."""
    a = a.copy()
    h, w = own.shape
    rgb = {k: tuple(v) for k, v in pix.RGB.items()}
    inv = {v: k for k, v in rgb.items()}
    inv[INK] = "INK"
    pale_w = {"C5", "C6", "N8"}
    pale_f = {"T5", "T6"}
    key = lambda y, x: inv.get(tuple(int(v) for v in a[y, x, :3]), "?") if a[y, x, 3] else "."
    wave = own == i_wave
    hits = set()
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if not wave[y, x] or key(y, x) not in pale_w:
                continue
            for yy, xx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if own[yy, xx] >= 0 and not wave[yy, xx] and key(yy, xx) in pale_f:
                    hits.add((y, x))
                    break
    for y, x in hits:
        a[y, x, :3] = rgb["C1"]
    for _ in range(3):
        changed = 0
        for y in range(1, h - 1):
            for x in range(1, w - 1):
                if not wave[y, x]:
                    continue
                k = key(y, x)
                if k in ("INK", "N8") or (y, x) in hits:
                    continue
                n4 = [(y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)]
                if any(key(yy, xx) == k for yy, xx in n4):
                    continue
                cand = [key(yy, xx) for yy, xx in n4 if wave[yy, xx] and key(yy, xx) not in ("INK", ".")]
                if not cand:
                    continue
                best = max(sorted(set(cand)), key=cand.count)
                a[y, x, :3] = rgb[best]
                changed += 1
        if not changed:
            break
    return a


def _baton(b, c, hx, hy, bone):
    """The bone baton, 2 px with a Candle tip, and the claw that holds it."""
    tip = (124, 55)
    b.add(c.capsule((hx - 2, hy + 2), tip, 1.95), ["N1"] * 4, flat=True, clean=False, cast=0, rim=False, edge=False)
    rod = c.capsule((hx - 2, hy + 2), tip, 0.95)
    b.add(rod, ["N7", "N7", "N7", "N7"], flat=True, clean=False, cast=0, rim=False)
    b.over(c.capsule((tip[0] - 3.0, tip[1] + 3.0), tip, 1.2) & rod, "N8")
    # the bone claw: a knuckled fist over the baton, two dark finger gaps,
    # three hooked tips under it
    fist = c.ellipse(hx, hy, 5.6, 4.6)
    b.add(fist, bone, z=ball(c, hx, hy, 5.6, 4.6, 4) + slope(c, 0, -0.08), cast=1, th=(0.30, 0.60, 0.94), lit=0.0)
    for tx in (-2, 1):
        b.over(_r(c, hx + tx, hy - 1, hx + tx, hy + 3) & fist, "N4")
    for tx in (-4, -1, 2):
        b.add(_r(c, hx + tx, hy + 4, hx + tx + 1, hy + 6), ["N6", "N6", "N6", "N6"], flat=True, rim=False,
              clean=False, cast=0, edge=False)


#: The Bellwether's grip on the handle (x = hx - 7 + column, y = hy - 4 +
#: row): three finger bones hanging down the front of the handle with Ink
#: gaps between them, Candle knuckles along the top, hooked tips, and a
#: thumb crossing in front from the sleeve side. 1 Ink, 5 to 8 N5 to N8.
CLAW = (
    "..111111111.",
    ".1881881871.",
    ".1771771761.",
    "11761761661.",
    "17161761651.",
    "18711651651.",
    "11771651551.",
    ".116615151..",
    "...111111...",
)


def _bell(b, c, hx, hy, bone):
    """The hand bell in its own material: grey bell metal with a specular
    stripe, a T6 rim on its lit shoulder, a dark mouth; held by a bone claw
    round a dark oak handle."""
    b.add(c.capsule((hx, hy - 8), (hx, hy + 8), 2.0), ["W1", "W2", "W3", "W3"], bulge=2, cast=0, rim=False)
    top = hy + 9
    k = 1.12
    bell_m = c.poly([(hx - 3 * k, top), (hx + 3 * k, top), (hx + 7 * k, top + 3 * k), (hx + 9 * k, top + 9 * k),
                     (hx + 10 * k, top + 15 * k), (hx + 12 * k, top + 19 * k), (hx + 15 * k, top + 22 * k),
                     (hx - 15 * k, top + 22 * k), (hx - 12 * k, top + 19 * k), (hx - 10 * k, top + 15 * k),
                     (hx - 9 * k, top + 9 * k), (hx - 7 * k, top + 3 * k)])
    X = c.X.astype(float)
    zb_ = 9 * np.sqrt(np.clip(1 - ((X - hx) / (15.0 * k)) ** 2, 0, 1))
    # the lower flare and the mouth sit a step lighter than round 2, so they
    # stand off the backdrop's dark half under the card's shadow cut
    b.add(bell_m, ["N5", "N5", "N6", "N7"], z=zb_, th=(0.30, 0.62, 0.90), rim=False, cast=3)
    lip_y = int(top + 21 * k)
    b.add(_r(c, hx - 17, lip_y, hx + 17, lip_y + 2), ["N6", "N6", "N6", "N7"], bulge=2, cast=1, rim=False)
    # the dark mouth under the lip, the clapper hanging in it
    b.add(_r(c, hx - 13, lip_y + 3, hx + 13, lip_y + 4), ["N4", "N4", "N4", "N4"], flat=True, cast=0, rim=False)
    b.add(_r(c, hx - 1, lip_y + 3, hx + 2, lip_y + 6), ["N5", "N6", "N6", "N6"], bulge=1.5, clean=False, cast=0,
          rim=False)
    # a shoulder band and the specular stripe
    b.over(_r(c, hx - 12, lip_y - 4, hx + 12, lip_y - 3) & bell_m, "N5")
    b.over(_r(c, hx - 8, top + 4, hx - 6, top + 17) & bell_m, "N8")
    # the act rim on the lit shoulder and the lip's top-left
    sh = bell_m & ~np.pad(bell_m, 1)[1:-1, 2:] | bell_m & ~np.pad(bell_m, 1)[:-2, 1:-1]
    b.over(sh & (c.X <= hx + 2) & (c.Y < top + 16), "T6")
    b.over(_r(c, hx - 17, lip_y, hx - 9, lip_y), "T6")
    claw = c.empty()
    for j, row in enumerate(CLAW):
        for i_, ch in enumerate(row):
            if ch != ".":
                claw[hy - 4 + j, hx - 7 + i_] = True
    b.add(claw, ["N1"] * 4, flat=True, cast=0, rim=False, clean=False, edge=False)
    for key in "5678":
        m = c.empty()
        for j, row in enumerate(CLAW):
            for i_, ch in enumerate(row):
                if ch == key:
                    m[hy - 4 + j, hx - 7 + i_] = True
        b.over(m, "N" + key)
