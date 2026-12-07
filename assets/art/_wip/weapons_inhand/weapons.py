"""Code-drawn in-hand weapons for the Newcomer (Chain Flail, Rapier,
Butcher's Cleaver), in the master palette of acts23/pix.py, matching the
round 3 icons (veteran_icons/weapons_veteran.py): steel N5 to N8, brass
W4 to W6, oak W2 to W4, leather W1 to W3. Top key light: a part's
up-facing edge steps one tone lighter, its down-facing edge one darker.
Each weapon is described in local coordinates: u along the weapon from
the hand (forwards positive), v across it (positive = 90 degrees
clockwise of forwards on screen). Ink outline 1 px, outside only."""
from __future__ import annotations
import math
import numpy as np
from scipy import ndimage as ndi

HEX = {"N1": "0E0A12", "N2": "1C1622", "N3": "2E2536", "N4": "463B4F", "N5": "6A5E6E", "N6": "988C94",
       "N7": "CBBFB8", "N8": "F4EDE1", "W1": "3A1F1A", "W2": "5C3324", "W3": "85502F", "W4": "B07444",
       "W5": "D9A066", "W6": "F2CF8C", "C4": "4C7F94", "C5": "7FB3B8"}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in HEX.items()}
# material -> (shade, base, lit, top rim). The rim is the Newcomer's Straw
# W6 on the up-facing edge of a weapon's broad parts (art bible 4.6 rule 3:
# "head, shoulders, outer arm, top of weapon"); thin parts have none.
MAT = {
    "steel": ("N5", "N6", "N7", None),
    "plate": ("N5", "N6", "N7", "W6"),
    "edge": ("N6", "N7", "N8", None),
    "blade": ("N6", "N6", "N8", None),
    "glint": ("N8", "N8", "N8", None),
    "iron": ("N4", "N5", "N6", None),
    "spine": ("N5", "N6", "N7", "W6"),
    "ball": ("N5", "N6", "N7", "W6"),
    "brass": ("W4", "W5", "W6", None),
    "oak": ("W2", "W3", "W4", None),
    "leather": ("W1", "W2", "W3", None),
    "hole": None,
}
# Candle flash (art bible 5.5: the weapon flashes Candle on the heavy's
# frame 3): every ramp steps up, keeping one darker tone so the form holds.
FLASH = {
    "steel": ("N6", "N7", "N8", None), "plate": ("N5", "N7", "N8", "N8"), "spine": ("N6", "N7", "N8", "N8"),
    "edge": ("N7", "N7", "N7", None), "blade": ("N7", "N7", "N8", None), "glint": ("N7", "N7", "N7", None),
    "iron": ("N5", "N6", "N7", None), "ball": ("N6", "N7", "N8", "N8"), "brass": ("W5", "W6", "W6", None),
    "oak": ("W3", "W4", "W5", None), "leather": ("W2", "W3", "W4", None),
}
H, W = 80, 128
YS, XS = np.mgrid[0:H, 0:W]
PX, PY = XS + 0.5, YS + 0.5


def frame_uv(hand, ang):
    d = (math.cos(math.radians(ang)), math.sin(math.radians(ang)))
    n = (-d[1], d[0])
    dx, dy = PX - hand[0], PY - hand[1]
    return dx * d[0] + dy * d[1], dx * n[0] + dy * n[1], max(abs(d[0]), abs(d[1]))


def thin(v, k, w=1):
    """Pixels of a w px wide straight run (clean at any angle)."""
    return np.abs(v) <= 0.5 * k * w


class Layer:
    """Material map for one weapon in one frame (later parts paint over)."""

    def __init__(self):
        self.mat = np.full((H, W), "", dtype=object)
        self.fixed = np.zeros((H, W), bool)  # tone given, no auto light
        self.front = np.zeros((H, W), bool)  # drawn over the figure (a guard over the fist)

    def put(self, m, mat, fixed=False, front=False):
        self.mat[m] = mat
        self.fixed[m] = fixed
        self.front[m] = front


# ------------------------------------------------------------------ rapier
def raster_line(hand, ang, u0, u1):
    """Pixel centres of a straight 1 px line from u0 to u1 along the weapon,
    one pixel per column (shallow) or per row (steep), so every step is
    regular."""
    a = math.radians(ang)
    d = (math.cos(a), math.sin(a))
    p0 = (hand[0] + d[0] * u0, hand[1] + d[1] * u0)
    p1 = (hand[0] + d[0] * u1, hand[1] + d[1] * u1)
    pts = []
    if abs(d[0]) >= abs(d[1]):
        xs = range(int(math.floor(min(p0[0], p1[0]))), int(math.floor(max(p0[0], p1[0]))) + 1)
        for x in xs:
            t = (x + 0.5 - p0[0]) / (p1[0] - p0[0]) if p1[0] != p0[0] else 0
            if 0 <= t <= 1:
                pts.append((x, int(math.floor(p0[1] + (p1[1] - p0[1]) * t))))
    else:
        ys = range(int(math.floor(min(p0[1], p1[1]))), int(math.floor(max(p0[1], p1[1]))) + 1)
        for y in ys:
            t = (y + 0.5 - p0[1]) / (p1[1] - p0[1])
            if 0 <= t <= 1:
                pts.append((int(math.floor(p0[0] + (p1[0] - p0[0]) * t)), y))
    return pts, abs(d[0]) >= abs(d[1])


def rapier(L, hand, ang, blade=25.0, smear=False, dark=False):
    """Icon match: an even 2 px blade (lit top row over a Pewter row) to two
    thirds of its length, then a 1 px needle, rastered one pixel per column so
    the steps are regular; an N8 ricasso glint; a brass cup and quillons over
    the fist with a knuckle bow; leather grip and steel pommel. On the hit
    frame (smear) the blade itself is the smear: Candle over Bone."""
    u, v, k = frame_uv(hand, ang)
    L.put((u >= -5) & (u <= 0.5) & thin(v, k, 2), "leather")
    L.put(((u + 6.0) ** 2 + v ** 2) <= 2.0, "steel")
    pts, shallow = raster_line(hand, ang, 2.5, blade)
    # the Newcomer's Straw rim runs along the blade's top edge (4.6 rule 3);
    # on the hit frame the blade is Candle over Bone
    top, low = ("N8", "N7") if smear else ("W6", "N6")
    cut = blade - 3.0
    for j, (x, y) in enumerate(pts):
        if not (0 <= x < W and 0 <= y < H):
            continue
        uu = (x + 0.5 - hand[0]) * math.cos(math.radians(ang)) + (y + 0.5 - hand[1]) * math.sin(math.radians(ang))
        L.mat[y, x] = "c_" + top
        L.fixed[y, x] = True
        if uu <= cut:
            yy, xx = (y + 1, x) if shallow else (y, x + (1 if math.cos(math.radians(ang)) * math.sin(math.radians(ang)) < 0 else -1))
            if 0 <= xx < W and 0 <= yy < H:
                # dark: the inner half of the underside in Dusk N5 (a third steel tone)
                L.mat[yy, xx] = "c_" + ("N5" if dark and uu <= blade * 0.5 else low)
                L.fixed[yy, xx] = True
    if not smear:
        for x, y in pts[:3] if pts and pts[0][0] < pts[-1][0] or not shallow else pts[-3:]:
            pass
    bow = (np.abs(np.hypot(u + 1.6, v - 0.2) - 3.4) <= 0.55) & (v > 1.2) & (u > -4.2) & (u < 1.2)
    L.put(bow, "brass", front=True)
    L.put((u >= 0.4) & (u <= 1.4) & (np.abs(v) <= 3.0), "brass", front=True)
    L.put((u >= 0.9) & (u <= 2.9) & (np.abs(v) <= 1.6), "brass", front=True)
    L.put((u >= 1.6) & (u <= 2.6) & (v >= -1.6) & (v <= -0.6), "glint", fixed=True, front=True)


# ------------------------------------------------------------------ cleaver
def cleaver(L, hand, ang, edge_side=1):
    """A broad square slab 12 x 8 on a short oak handle: an Ash spine with a
    Straw rim, a Bone band under it, a Pewter face that steps to Ash at the
    lower heel, a 2 px Candle and Bone cutting edge, a hanging hole."""
    u, v, k = frame_uv(hand, ang)
    v = v * edge_side
    L.put((u >= -6) & (u <= 1.5) & thin(v, k, 2), "oak")
    L.put((np.abs(u + 3.5) <= 0.5) & thin(v, k, 2), "brass")
    L.put(((u + 6.6) ** 2 + v ** 2) <= 1.3, "iron")
    slab = (u >= 1.5) & (u <= 13.5) & (v >= -2.6) & (v <= 5.4)
    L.put(slab, "plate")
    L.put(slab & (u < 6.0) & (v > 1.5) & (v <= 3.2), "iron", fixed=True)
    L.put(slab & (v <= -1.6), "spine")
    L.put(slab & (v >= 4.3), "c_N7", fixed=True)
    L.put(((u - 11.0) ** 2 + (v - 0.6) ** 2) <= 0.7, "hole")


# ------------------------------------------------------------------ flail
HAFT = 11.0


def flail_handle(L, hand, ang):
    u, v, k = frame_uv(hand, ang)
    # a long oak haft as on the icon, in fixed tones so it never bands:
    # a lit top row and a shaded bottom row whatever the angle
    band = thin(v, k, 2)
    top = v < 0
    oak = (u >= -3.5) & (u <= HAFT - 1.7) & band
    L.put(oak, "c_W2", fixed=True)
    L.put(oak & top, "c_W3", fixed=True)
    ring = (np.abs(u - 3.0) <= 0.6) & band
    L.put(ring, "c_W5", fixed=True)
    L.put(ring & top, "c_W6", fixed=True)
    cap = (u > HAFT - 1.7) & (u <= HAFT + 0.2) & band
    L.put(cap, "c_N6", fixed=True)
    L.put(cap & top, "c_N7", fixed=True)
    pommel = (u >= -5.2) & (u < -3.5) & band
    L.put(pommel, "c_N5", fixed=True)
    L.put(pommel & top, "c_N6", fixed=True)
    a = math.radians(ang)
    return (hand[0] + math.cos(a) * HAFT, hand[1] + math.sin(a) * HAFT)


def flail(L, hand, ang, ball, sag=1.0, ball_front=False, flash=False, bow=0.0):
    """Oak haft, an even 2 px chain of links (a Bone or Ash top pixel over a
    Pewter one, alternating every 2 px), a sag when slack or a sideways bow
    when it trails, and a 7 px spiked head lit from the top."""
    tip = flail_handle(L, hand, ang)
    bx, by = ball
    dist = math.hypot(bx - tip[0], by - tip[1])
    ux, uy = (bx - tip[0]) / max(dist, 1e-6), (by - tip[1]) / max(dist, 1e-6)
    nx, ny = -uy, ux
    n = max(8, int(dist * 4))
    pts = []
    # a slack chain leaves the cap along the haft and falls in a smooth
    # curve to the head (a quadratic through a control point out along the
    # haft and down by the sag), so it never kinks at the cap
    a_ = math.radians(ang)
    hx, hy = math.cos(a_), math.sin(a_)
    reach = 0.45 * dist * min(sag, 1.0)
    cx_ = (tip[0] + bx) / 2 * (1 - min(sag, 1.0)) + (tip[0] + hx * reach) * min(sag, 1.0)
    cy_ = (tip[1] + by) / 2 * (1 - min(sag, 1.0)) + (tip[1] + hy * reach + 3.0) * min(sag, 1.0)
    for i in range(n + 1):
        t = i / n
        hump = math.sin(math.pi * t)
        qx = (1 - t) ** 2 * tip[0] + 2 * (1 - t) * t * cx_ + t * t * bx
        qy = (1 - t) ** 2 * tip[1] + 2 * (1 - t) * t * cy_ + t * t * by
        pts.append((qx + nx * hump * bow, qy + ny * hump * bow))
    steep = abs(by - tip[1]) > abs(bx - tip[0])
    cells = {}
    for x, y in pts:
        cx, cy = int(math.floor(x)), min(int(math.floor(y)), 75)
        key = cy if steep else cx
        cells.setdefault(key, (cx, cy))
    # one pixel per row (steep) or column (shallow), plus its partner below
    # or beside it, so the chain is an even 2 px band with regular steps
    order = sorted(cells.items(), key=lambda kv: kv[0])
    for j, (_, (cx, cy)) in enumerate(order):
        if not (0 <= cx < W - 1 and 0 <= cy < H - 1):
            continue
        link = (j // 2) % 2 == 0
        if flash:
            L.mat[cy, cx] = "c_N7"
            L.mat[cy + (0 if steep else 1), cx + (1 if steep else 0)] = "c_N6"
        else:
            L.mat[cy, cx] = "c_N7" if link else "c_N6"
            L.mat[cy + (0 if steep else 1), cx + (1 if steep else 0)] = "c_N5"
        for yy, xx in ((cy, cx), (cy + (0 if steep else 1), cx + (1 if steep else 0))):
            L.fixed[yy, xx] = True
            L.front[yy, xx] = False
    # one fixed head in every frame (icon match): a 7 px ball on a snapped
    # centre, four 2 px spikes at the cardinals and four 1 px at the
    # diagonals, lit from the top left (Bone crest, Pewter, Ash, Dusk heel)
    bx, by = math.floor(bx) + 0.5, math.floor(by) + 0.5
    dx, dy = PX - bx, PY - by
    body = dx * dx + dy * dy <= 3.6 ** 2
    spikes = np.zeros((H, W), bool)
    # four solid spikes: a 3 px base and a 1 px point, so no spike is a
    # single-pixel nub
    for sx, sy in ((0, -1), (1, 0), (0, 1), (-1, 0)):
        along = dx * sx + dy * sy
        perp = np.abs(dx * sy - dy * sx)
        spikes |= (along > 3.5) & (along < 5.5) & (perp < 0.5)
    spikes &= ~body
    # lit from the top: Bone crown, Ash body, Pewter and Dusk underside
    L.put(body, "c_N6", fixed=True, front=ball_front)
    L.put(body & (dx * 0.4 + dy > 1.4), "c_N5", fixed=True, front=ball_front)
    L.put(body & (dy < 0.5) & (dx + dy < 0.5), "c_N7", fixed=True, front=ball_front)
    L.put(body & (np.abs(dy + 2) < 0.5) & (dx > -1.5) & (dx < 0.5), "c_N8", fixed=True, front=ball_front)
    L.put(spikes, "c_N6", fixed=True, front=ball_front)
    L.put(spikes & (dy > 0.5), "c_N5", fixed=True, front=ball_front)
    # the hero's Straw rim on the top of the weapon (4.6 rule 3)
    L.put(spikes & (dy < -3.5), "c_W6", fixed=True, front=ball_front)
    L.put(body & (dy < -2.5) & (np.abs(dx) < 1.5), "c_W6", fixed=True, front=ball_front)
    if flash:
        # Candle flash on the heavy's held frame (5.5): the ball goes Candle,
        # the spikes Bone, so it keeps its spiked-ball shape
        L.put(body, "c_N8", fixed=True, front=ball_front)
        L.put(body & (dx * 0.4 + dy > 1.4), "c_N7", fixed=True, front=ball_front)
        L.put(spikes, "c_N7", fixed=True, front=ball_front)
        L.put(spikes & (dy > 0.5), "c_N6", fixed=True, front=ball_front)



# ------------------------------------------------------------------ warhammer
WH_HAFT = 13.0
SPEAR_SHAFT = 22.0


def warhammer(L, hand, ang, edge_side=1, haft=WH_HAFT, flash=False):
    """Icon match: a long oak haft (2 px, lit top row) with an iron butt cap,
    and at its end a blocky steel head set across the haft: a flat square
    striking face on the leading side and a short tapered beak behind, a
    Straw rim along its top, a brass collar under the head."""
    u, v, k = frame_uv(hand, ang)
    v = v * edge_side
    band = thin(v, k, 2)
    L.put((u >= -4.0) & (u <= haft) & band, "c_W2", fixed=True)
    L.put((u >= -4.0) & (u <= haft) & band & (v < 0), "c_W3", fixed=True)
    L.put((u >= -6.0) & (u < -4.0) & band, "iron")
    L.put((np.abs(u - (haft - 3.0)) <= 0.6) & thin(v, k, 3), "brass")
    # the head: centred on the haft end, 6 px along the haft, 13 across
    hu = (u >= haft - 1.5) & (u <= haft + 4.5)
    face = hu & (v >= -7.0) & (v <= 0.5)          # the striking block
    beak = (u >= haft - 0.5) & (u <= haft + 3.5) & (v > 0.5) & (v <= 4.5 - np.abs(u - haft - 1.5) * 0.6)
    L.put(face, "plate")
    L.put(beak, "steel")
    L.put(face & (v <= -6.0), "c_N8", fixed=True)  # the striking face, lit
    if flash:
        # 5.5: Candle on the striking face and top edge; the body stays
        # pewter so it does not melt into the smear
        L.put(face & (v <= -6.0), "c_N8", fixed=True)
        L.put(face & (u >= haft + 3.5) & (v <= -3.0), "c_N8", fixed=True)
    L.put(hu & (np.abs(v + 0.0) <= 0.5) & (u >= haft - 0.5) & (u <= haft + 3.5), "iron", fixed=True)


# ------------------------------------------------------------------ spear
def spear(L, hand, ang, shaft=SPEAR_SHAFT, back=12.0, glint=False, flash=False):
    """Icon match: a long ash shaft (2 px oak, lit top row) running back past
    the fist, a brass collar, and a 7 px leaf head: 3 px wide at its widest,
    a Bone top edge with the Straw rim and a Pewter lower edge, a Candle tip."""
    u, v, k = frame_uv(hand, ang)
    band = thin(v, k, 2)
    L.put((u >= -back) & (u <= shaft) & band, "c_W3", fixed=True)
    L.put((u >= -back) & (u <= shaft) & band & (v < 0), "c_W4", fixed=True)
    L.put((u >= -back - 1.0) & (u < -back) & band, "c_N4", fixed=True)
    L.put((u >= shaft - 1.0) & (u <= shaft + 1.0) & thin(v, k, 3), "brass")
    # leaf: half-width rises to 1.8 at a third of the head, then tapers to the tip
    t = (u - (shaft + 1.0)) / 10.0
    half = np.where(t < 0.35, 1.2 + 3.7 * t, 2.5 * (1.0 - t) / 0.65)
    leaf = (t >= 0) & (t <= 1.0) & (np.abs(v) <= half)
    L.put(leaf, "blade")
    L.put(leaf & (v < -0.2), "c_N7", fixed=True)
    L.put(leaf & (v < -0.2) & (v <= -half + 0.9) & (t < 0.7), "c_W6", fixed=True)
    L.put(leaf & (v > 0.2), "c_N6", fixed=True)
    L.put(leaf & (t >= 0.8), "c_N8", fixed=True)
    if flash:
        # Candle on the top edge and the point only, so the leaf keeps its form
        L.put(leaf & (v < -0.2), "c_N8", fixed=True)


def spear_streak(hand, ang, shaft=SPEAR_SHAFT, length=20.0, lines=1):
    """Thrust smear for the spear (5.4: one smear frame): solid 1 px
    Candle speed lines one pixel clear of the shaft, above and below it,
    tapering back from the head to Straw tails (a third line on the heavy).
    The shaft itself stays clean wood."""
    u, v, k = frame_uv(hand, ang)
    end = shaft - 1.0
    top = (u > end - length) & (u < end) & (np.abs(v + 3.0 * k) <= 0.5 * k)
    low = (u > end - length * 0.6) & (u < end - 1.0) & (np.abs(v - 3.0 * k) <= 0.5 * k)
    band = top | low
    if lines >= 3:
        band |= (u > end - length * 0.75) & (u < end - 3.0) & (np.abs(v + 5.0 * k) <= 0.5 * k)
    out = np.zeros((H, W, 4), np.uint8)
    out[band] = (*RGB["N8"], 255)
    out[band & (u < end - length * 0.45)] = (*RGB["W6"], 255)
    return out, band, band


def slash_line(p0, p1, width=3.0, ink=True):
    """A straight cut smear from p0 to p1: full width at p1, tapering to
    1 px at p0, Candle with a Straw tail."""
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    L_ = max(math.hypot(dx, dy), 1e-6)
    ux, uy = dx / L_, dy / L_
    t = ((PX - p0[0]) * ux + (PY - p0[1]) * uy) / L_
    d = np.abs((PX - p0[0]) * -uy + (PY - p0[1]) * ux)
    half = 0.5 + 0.5 * (width - 1.0) * np.minimum(t, (1.0 - t) * 2.5)
    band = (t >= 0) & (t <= 1) & (d <= half)
    out = np.zeros((H, W, 4), np.uint8)
    edge = np.zeros_like(band)
    if ink:
        # a 1 px Ink underside so the cut holds against skin and scarf
        sd = (PX - p0[0]) * -uy + (PY - p0[1]) * ux
        side = 1.0 if ux >= 0 else -1.0
        edge = (t >= 0.05) & (t <= 0.97) & (sd * side > half) & (sd * side <= half + 1.0)
        out[edge] = (*RGB["N1"], 255)
    out[band] = (*RGB["N8"], 255)
    out[band & (t < 0.3)] = (*RGB["W6"], 255)
    return out, band | edge, band | edge


def far_dagger(L, fist, ang=160.0, flash=False):
    """The second dagger, in the far hand held at the chest in a reverse grip
    (point down and back): a 3 px fist in skin tones over the body, the grip
    hidden in it, a 2 px blade below."""
    fx, fy = fist
    a = math.radians(ang)
    # the fist sits a little behind the guard so the guard shows
    fx, fy = fx - math.cos(a) * 1.5, fy - math.sin(a) * 1.5
    m = ((PX - fx) ** 2 + (PY - fy) ** 2) <= 2.3
    dagger(L, fist, ang, blade=9.0, front=True)
    L.put(m, "c_W3", fixed=True, front=True)
    L.put(m & (PY < fy), "c_W4", fixed=True, front=True)
    if flash:
        u, v, k = frame_uv(fist, ang)
        L.put((L.mat == "c_N6") & (u > 1.6), "c_N8", fixed=True, front=True)


def dagger(L, hand, ang, blade=9.5, reverse=False, front=False):
    """Icon match: a short 2 px blade (Bone top with Straw rim, Pewter under)
    tapering to a 1 px point, a 5 px brass crossguard, a tan leather grip and
    a brass pommel. reverse: held point-down below the fist."""
    a = ang + 180.0 if reverse else ang
    u, v, k = frame_uv(hand, a)
    L.put((u >= -3.5) & (u <= 0.5) & thin(v, k, 2), "c_W4", fixed=True, front=front)
    L.put((u >= -3.5) & (u <= 0.5) & thin(v, k, 2) & (v < 0), "c_W5", fixed=True, front=front)
    L.put(((u + 4.5) ** 2 + v ** 2) <= 1.2, "brass", front=front)
    L.put((u >= 0.6) & (u <= 1.6) & (np.abs(v) <= 2.6), "brass", front=front)
    bl = (u > 1.6) & (u <= blade) & (np.abs(v) <= np.where(u > blade - 3.0, 1.2 * (blade - u) / 3.0 + 0.2, 1.2))
    L.put(bl, "c_N6", fixed=True, front=front)
    L.put(bl & (v < 0), "c_N7", fixed=True, front=front)
    L.put(bl & (v < 0) & (u < blade - 2.5) & (u > 3.0) & (v <= -0.5), "c_W6", fixed=True, front=front)
    L.put(bl & (u > blade - 1.5), "c_N8", fixed=True, front=front)

def render(L: Layer, flash=False):
    """Material map -> RGBA weapon image (with 1 px Ink outline) and mask."""
    out = np.zeros((H, W, 4), np.uint8)
    solid = (L.mat != "") & (L.mat != "hole")
    for mat in set(L.mat[solid].tolist()):
        m = solid & (L.mat == mat)
        if mat.startswith("c_"):
            out[m] = (*RGB[mat[2:]], 255)
            continue
        ramp = (FLASH if flash else MAT)[mat]
        up = m & ~np.roll(solid, 1, axis=0)
        down = m & ~np.roll(solid, -1, axis=0)
        base = m.copy()
        for mm, idx in ((base, 1), (down & ~L.fixed, 0), (up & ~L.fixed, 2)):
            out[mm] = (*RGB[ramp[idx]], 255)
        if ramp[3] and not flash:
            # inner lit band under a Straw top rim
            up2 = m & np.roll(up, 1, axis=0) & ~L.fixed
            out[up2] = (*RGB[ramp[2]], 255)
            out[up & ~L.fixed] = (*RGB[ramp[3]], 255)
    ring = ndi.binary_dilation(solid, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)) & ~solid
    hole = L.mat == "hole"
    out[ring] = (*RGB["N1"], 255)
    out[hole] = (*RGB["N1"], 255)
    fs = solid & L.front
    front = fs | (ring & ndi.binary_dilation(fs, structure=np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)))
    return out, solid | ring | hole, front


def composite(body, weapon, wmask, fmask=None, front=False, hand=None, fist_r=2.6):
    """Puts the weapon behind the figure (default) or in front, then puts the
    fist back over the grip so the hand wraps it."""
    out = body.copy()
    if front:
        out[wmask] = weapon[wmask]
        if hand is not None:
            fist = ((PX - hand[0]) ** 2 + (PY - hand[1]) ** 2 <= fist_r ** 2) & (body[..., 3] > 0)
            out[fist] = body[fist]
    else:
        under = wmask & ((body[..., 3] == 0))
        out[under] = weapon[under]
    if fmask is not None:
        out[fmask] = weapon[fmask]
        # Ink of the figure that now sits between two weapon colour pixels
        # stays (it reads as the weapon passing behind).
    return out


def thrust_streak(hand, ang, length=24.0):
    """Thrust smear (5.4: one smear frame): one tapered streak along the top
    of the blade, 2 px at the guard narrowing to 1 px, Candle with a Straw
    tail, ending before the point."""
    u, v, k = frame_uv(hand, ang)
    w = 1.0 + (1.0 - np.clip((u + 6.0) / (length + 6.0), 0, 1))
    row1 = (u > 3) & (u < length) & (np.abs(v + 1.0 * k) <= 0.5 * k)
    row2 = (u > 3) & (u < length * 0.55) & (np.abs(v + 2.0 * k) <= 0.5 * k)
    band = row1 | row2
    out = np.zeros((H, W, 4), np.uint8)
    out[band] = (*RGB["N8"], 255)
    out[row2 & (u < 8)] = (*RGB["N7"], 255)
    return out, band, row1


def arc_smear(pivot, a_from, a_to, r_in, r_out, front=False, tail="N7", point=False):
    """Swing smear: a crescent about `pivot` from angle a_from to a_to
    (degrees, screen), full width r_in..r_out at the a_to end (where the
    weapon is) tapering to 1 px at a_from. Outer edge Candle N8, body Bone
    N7, trailing inner edge Pewter N6 (art bible 5.4)."""
    ang = np.degrees(np.arctan2(PY - pivot[1], PX - pivot[0]))
    span = a_to - a_from
    t = ((ang - a_from) * np.sign(span)) % 360.0 / max(abs(span), 1e-6)
    d = np.hypot(PX - pivot[0], PY - pivot[1])
    inner = r_out - 2.0 - (r_out - r_in - 2.0) * np.clip(t, 0, 1) ** 1.5
    band = (t >= 0.08) & (t <= 1) & (d <= r_out) & (d >= inner)
    if point:
        # taper both ends to 1 px points, so neither end is a flat cut, and
        # keep the arc above the feet row
        band = (t >= 0.03) & (t <= 1) & (d <= r_out) & (d >= r_out - 1.0 - (r_out - r_in - 1.0) * np.clip(t, 0, 1) ** 1.5)
        lead = np.clip((1.0 - t) / 0.18, 0, 1)
        band &= d >= r_out - 1.0 - (r_out - inner - 1.0) * lead
        band &= PY < 76.0
    out = np.zeros((H, W, 4), np.uint8)
    out[band] = (*RGB["N8"], 255)
    out[band & (d < inner + 1.0) & (t > 0.25)] = (*RGB["W6"], 255)
    out[band & (t < 0.25)] = (*RGB[tail], 255)
    return out, band, (band if front else None)


def spin_ring(centre, rx, ry, front_half=True, clear=None):
    """The flail's overhead spin: a flattened 2 px ellipse of the head's
    path; the near (lower) half Candle and Bone in front of the figure, the
    far half Pewter behind it."""
    e = ((PX - centre[0]) / rx) ** 2 + ((PY - centre[1]) / ry) ** 2
    # angle round the ring, 0 at the head (right), counted the way it spins
    # (the near half sweeps left to right towards the head)
    th = np.degrees(np.arctan2(-(PY - centre[1]) / ry, (PX - centre[0]) / rx)) % 360.0
    w = 1.6 + 1.8 * (th / 360.0)
    ring = (e <= 1.0) & (e >= (1.0 - w / ry)) & (th > 30.0)
    near = PY >= centre[1]
    out = np.zeros((H, W, 4), np.uint8)
    out[ring & ~near] = (*RGB["W6"], 255)
    out[ring & near] = (*RGB["N8"], 255)
    inner = ring & (e < 1.0 - 1.6 / ry)
    out[inner & near] = (*RGB["W6"], 255)
    if clear is not None:
        keep = ((PX - clear[0]) ** 2 + (PY - clear[1]) ** 2) > 3.8 ** 2
        ring &= keep
        out[~keep] = 0
    return out, ring, (ring & near) if front_half else None


def tip_glint(hand, ang, at, arm=1.6):
    """A Candle cross at the point of a finishing thrust (arm 1.6 = 3 px,
    2.6 = 5 px for the heavy)."""
    a = math.radians(ang)
    cx, cy = math.floor(hand[0] + math.cos(a) * at) + 0.5, math.floor(hand[1] + math.sin(a) * at) + 0.5
    m = ((np.abs(PX - cx) <= arm) & (np.abs(PY - cy) <= 0.5)) | ((np.abs(PY - cy) <= arm) & (np.abs(PX - cx) <= 0.5))
    out = np.zeros((H, W, 4), np.uint8)
    out[m] = (*RGB["N8"], 255)
    return out, m, m


def sweep_smear(hand, ball):
    """The lunge's smear: one tapered streak hugging the underside of the
    chain from the fist to the head and joined to it, 1 px Straw at the
    fist growing to a 2 px Candle-over-Straw band at the head (5.4)."""
    x0, x1 = int(hand[0]) + 4, int(ball[0]) - 2
    out = np.zeros((H, W, 4), np.uint8)
    m = np.zeros((H, W), bool)
    for x in range(x0, x1 + 1):
        t = (x - x0) / max(x1 - x0, 1)
        y = int(math.floor(hand[1] + (ball[1] - hand[1]) * t)) + 3
        if not (0 <= x < W and 0 <= y + 1 < H):
            continue
        if t < 0.4:
            out[y, x] = (*RGB["W6"], 255); m[y, x] = True
        else:
            out[y, x] = (*RGB["N8"], 255); m[y, x] = True
            out[y + 1, x] = (*RGB["W6"], 255); m[y + 1, x] = True
    return out, m, None


def trail_line(hand, ang, u0=-15.0, u1=-5.0):
    """A 1 px speed line behind the guard on a thrust's hit frame, Bone
    fading in to Candle at the hand, along the blade's line."""
    pts, _ = raster_line(hand, ang, u0, u1)
    out = np.zeros((H, W, 4), np.uint8)
    m = np.zeros((H, W), bool)
    for j, (x, y) in enumerate(pts):
        if 0 <= x < W and 0 <= y < H:
            m[y, x] = True
            out[y, x] = (*RGB["N8" if j > len(pts) // 2 else "N7"], 255)
    return out, m, None


def thrust_trail(hand, ang, length=9.0):
    """The heavy lunge's thrust streak: a Candle band just above the blade's
    root running back from the guard, 3 px tapering to 1 px."""
    u, v, k = frame_uv(hand, ang)
    w = 3.0 - 2.0 * np.clip(-u / length, 0, 1)
    band = (u <= 1.0) & (u > -length) & (v < -1.5 * k) & (v >= -1.5 * k - w * k)
    out = np.zeros((H, W, 4), np.uint8)
    out[band] = (*RGB["N8"], 255)
    out[band & (u < -length * 0.55)] = (*RGB["W6"], 255)
    return out, band, None


def impact_ticks(ball):
    """Contact accent where the heavy's head lands (not a smear): two short
    Straw ticks flicking up and out either side of the head."""
    out = np.zeros((H, W, 4), np.uint8)
    m = np.zeros((H, W), bool)
    bx, by = int(ball[0]), int(ball[1])
    for sx in (-1, 1):
        # a short angled tick each side, kicked up off the floor row
        for x, y in ((bx + sx * 8, 78), (bx + sx * 9, 78), (bx + sx * 9, 77), (bx + sx * 10, 77), (bx + sx * 10, 76)):
            if 0 <= x < W and 0 <= y < H:
                out[y, x] = (*RGB["W6"], 255); m[y, x] = True
    return out, m, None


def fill_pinholes(img, passes=3):
    """Fills transparent pixels enclosed by the figure (3+ opaque 4-neighbours)
    with their most common neighbouring colour."""
    out = img.copy()
    for _ in range(passes):
        a = out[..., 3] > 0
        changed = False
        for y in range(1, H - 1):
            for x in range(1, W - 1):
                if a[y, x]:
                    continue
                nb = [(y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)]
                op = [p for p in nb if a[p]]
                if len(op) >= 3:
                    cols = [tuple(out[p][:3]) for p in op if tuple(out[p][:3]) != tuple(RGB["N1"])] or [tuple(out[p][:3]) for p in op]
                    c = max(set(cols), key=cols.count)
                    out[y, x] = (*c, 255)
                    changed = True
        if not changed:
            break
    return out
