"""Dice Imp (dice_imp; Act 3 small foe, 24 px; art bible 3: "cube body").

The imp IS a die: a Bone cube seen three-quarter (lit top face, front face,
darker rear side face) with a carved face on the front (two Ember eyes in
Velvet sockets under slanted brows, a two-tooth grin), Velvet horns, stubby
bat wings, a spade-tipped tail and thin Velvet limbs. It juggles a small die
in its front hand; the tell hauls a big die overhead showing the rolled face
(one windup strip per face, `windup_f1` to `windup_f6`, picked by
EnemyAnimVariants from the brain's die_face), and the blink dissolves it
into pips (`windup_blink`, `attack_blink`).

Materials (four): Bone die, Velvet hide, Ember eyes and pips, Ink sockets.
Act 3 rim: Velvet V6, 1 px, on the horn tips, wing bones and the cube's top
edge. Master palette plus Velvet only; alpha 0 or 255.
"""
import math

import numpy as np
from PIL import Image

import pix
from enemies.rig import glint, smear
import fix

SPEC = {
    "cell": (64, 48), "anchor": [32, 47], "ramp": "V", "prefix": "enemy_dice-imp", "act": 3,
    "timing": {
        "idle": ([150] * 4, True), "move": ([80] * 6, True),
        "windup": ([60, 100, 140, 300], False),       # die_throw telegraph_s 0.60
        "windup_blink": ([60, 100, 100, 140], False),  # blink telegraph_s 0.40
        "attack": ([60, 80, 80], False), "attack_blink": ([60, 70, 80], False),
        "hurt": ([80, 80], False), "death": ([80] * 6 + [400], False),
    },
}
GLINT = (0, -34)  # data/enemies.json dice_imp params.glint
S = 13            # front face edge
D = 3             # depth of the top and side faces
GROUND = 46       # last figure row (the outline lands on the anchor row 47)


def flat(key):
    return pix.Mat([key, key, key], flat=True, side=False, hl=False)


BONE_TOP, BONE_FRONT, BONE_SIDE = flat("N8"), flat("N7"), flat("N6")
HIDE, HIDE_DK, HIDE_LT = flat("V4"), flat("V3"), flat("V5")
PIP = "F3"


def die_face(f, c, x, y, n, size=12, flash=False):
    """A flat die face (top-left x, y) showing n pips: Bone with a Candle
    top edge, a Pewter foot and 2 x 2 Ember pips on a 3 x 3 grid."""
    if size >= 12:
        f.add(c.poly([(x - 2, y - 2), (x, y), (x, y + size), (x - 2, y + size - 2)]), BONE_SIDE, shadow=0, line=False,
              rim=False, clean=False)
        f.add(c.poly([(x - 2, y - 2), (x + size - 2, y - 2), (x + size, y), (x, y)]), BONE_TOP, shadow=0, line=False,
              rim=False, clean=False)
    f.add(c.rect(x, y, x + size, y + size), BONE_FRONT, shadow=0, line=False, rim=False, clean=False)
    if size < 12:
        f.over(c.rect(x, y, x + size, y + 1), "N8")
    f.over(c.rect(x, y + size - 1, x + size, y + size), "N6")
    f.over(c.rect(x + size - 1, y + 1, x + size, y + size), "N6")
    if size >= 12:
        cols = (2, 5, 8)
        spots = {1: [(1, 1)], 2: [(0, 0), (2, 2)], 3: [(0, 0), (1, 1), (2, 2)], 4: [(0, 0), (2, 0), (0, 2), (2, 2)],
                 5: [(0, 0), (2, 0), (1, 1), (0, 2), (2, 2)], 6: [(0, 0), (2, 0), (0, 1), (2, 1), (0, 2), (2, 2)]}[n]
        for (i, j) in spots:
            f.over(c.rect(x + cols[i], y + cols[j], x + cols[i] + 2, y + cols[j] + 2), PIP)
    else:
        m = size // 2 - 1
        f.over(c.rect(x + m, y + m, x + m + 2, y + m + 2), PIP)


def cube(f, c, x, y, sh=0, eyes="open", mouth="grin", squash=0):
    """The body. (x, y) = top-left of the front face; sh shears the top
    forward (lean); squash shortens the face from the top."""
    y0 = y + squash

    def sx(dy):
        return int(round(sh * (1.0 - dy / float(S))))

    side = c.poly([(x + sh - D, y0 - D), (x + sh, y0), (x, y + S), (x - D, y + S - D)])
    top = c.poly([(x + sh - D, y0 - D), (x + sh + S - D, y0 - D), (x + sh + S, y0), (x + sh, y0)])
    front = c.poly([(x + sh, y0), (x + sh + S, y0), (x + S, y + S), (x, y + S)])
    f.add(side, BONE_SIDE, shadow=0, line=False, rim=False, clean=False)
    f.add(top, BONE_TOP, shadow=0, line=False, rim=False, clean=False)
    f.add(front, BONE_FRONT, shadow=0, line=False, rim=False, clean=False)
    # form: the front face darkens to its foot, the side face is in shadow
    f.over(front & c.rect(0, y + S - 2, 64, y + S), "N6")
    f.over(side & c.rect(0, y + S - 6, 64, y + S), "N5")
    # rim: the top face's back edge (art bible 4.6 rule 3)
    f.over(top & c.rect(0, y0 - D, 64, y0 - D + 1), "V6")
    # pips on the side and top faces (Velvet, so the red stays on the face)
    f.over(c.rect(x + sh + 4, y0 - 2, x + sh + 7, y0 - 1), "V4")

    def R(dx0, dy0, dx1, dy1):
        m = c.empty()
        for dy in range(dy0, dy1):
            yy = y0 + dy
            m |= c.rect(x + dx0 + sx(dy + squash), yy, x + dx1 + sx(dy + squash), yy + 1)
        return m & front

    # sockets under slanted brows, Ember eyes
    if eyes == "open":
        for (a, b, cc, d) in ((2, 3, 4, 4), (2, 4, 6, 5), (3, 5, 6, 6), (9, 3, 11, 4), (7, 4, 11, 5), (7, 5, 10, 6)):
            f.over(R(a, b, cc, d), "V1")
        f.over(R(3, 4, 5, 6), "F3")      # Ember red (art bible 5.3), no amber
        f.over(R(8, 4, 10, 6), "F3")
    elif eyes == "wide":      # the tell: sockets round and wide, eyes bright
        f.over(R(2, 3, 6, 7), "V1")
        f.over(R(7, 3, 11, 7), "V1")
        f.over(R(3, 4, 6, 6), "F3")
        f.over(R(8, 4, 11, 6), "F3")
    elif eyes == "shut":      # hurt: two flat slits
        f.over(R(2, 5, 6, 6), "V1")
        f.over(R(7, 5, 11, 6), "V1")
    elif eyes == "dead":      # crosses
        for (a, b) in ((2, 3), (4, 5), (3, 4), (4, 3), (2, 5), (8, 3), (10, 5), (9, 4), (10, 3), (8, 5)):
            f.over(R(a, b, a + 1, b + 1), "V1")
    if mouth == "grin":
        f.over(R(3, 8, 10, 9), "V1")
        f.over(R(4, 9, 9, 10), "V1")
        f.over(R(4, 8, 6, 9), "N8")
        f.over(R(7, 8, 9, 9), "N8")
    elif mouth == "open":
        f.over(R(4, 8, 9, 11), "V1")
        f.over(R(5, 8, 8, 9), "N8")
        f.over(R(5, 10, 8, 11), "V4")
    elif mouth == "flat":
        f.over(R(4, 9, 9, 10), "V1")
    return front | top | side


def horns(f, c, x, y, sh=0, back=0):
    """Two short horns off the top face's corners, curling back."""
    for (hx, lean, mat) in ((x + sh - 2, -1.5 - back, HIDE), (x + sh + S - 5, 1.5 - back, HIDE_LT)):
        base = c.poly([(hx, y - D + 1), (hx + 3, y - D + 1), (hx + 1.5 + lean + 0.5, y - D - 5), (hx + 1.5 + lean - 0.5, y - D - 5)])
        f.add(base | c.rect(hx, y - D, hx + 3, y - D + 1), mat, shadow=0, line=False, rim=False, clean=False)
        tx = int(math.floor(hx + 1.5 + lean - 0.5))
        f.over(c.rect(tx, y - D - 5, tx + 1, y - D - 3), "V6")


def wing(f, c, x, y, flap):
    """Rear bat wing: one scalloped membrane off the shoulder, split by a
    dark finger bone into an upper (V4) and a lower (V3) panel, with a 1 px
    V6 rim along its whole top edge so it parts from the Velvet curtains.
    flap: 1 up, 0 level, -1 down. Returns the mask (the tail keeps clear)."""
    root = (x - 0.5, y + 5.5)
    ang = {1: 24, 0: 0, -1: -26}[1 if flap > 0 else (0 if flap == 0 else -1)]

    def at(dx, dy):
        return pix.rot((root[0] + dx, root[1] + dy), root, ang)
    tip, mid, low = at(-13, -8), at(-12.5, 0.5), at(-8, 4.5)
    whole = c.poly([at(1, -3), at(-5, -8.5), tip, at(-10.5, -3.5), mid, at(-8, 0.5), low, at(-4, 2.5), at(1, 3)])
    whole = pix.clean_mask(whole)
    upper = whole & c.poly([at(1, -3), at(-5, -8.5), tip, at(-10.5, -3.5), mid, at(1, 0.5)])
    f.add(whole, HIDE_DK, shadow=0, line=False, rim=False, clean=False)
    f.add(upper, HIDE, shadow=0, line=False, rim=False, clean=False)
    f.over(c.line(root, mid, 1.0) & whole, "V2")
    up = np.zeros_like(whole)
    up[1:, :] = whole[:-1, :]
    f.over(whole & ~up, "V6")
    # leading edge: the outer (left) edge of the upper panel takes the same V6, so the
    # whole front of the wing is rimmed, not only the pixels that face straight up
    left = np.zeros_like(whole)
    left[:, 1:] = whole[:, :-1]
    f.over(upper & ~left, "V6")
    return whole


def tail(f, c, x, y, sway=0, avoid=None):
    """A low 2 px curl ending in a spade; kept 1 px clear of the wing."""
    pts = [(x - 2, y + S - 2), (x - 6, y + S - 1 + sway * 0.4), (x - 10, y + S - 3 + sway * 0.6), (x - 10, y + S - 5 + sway * 0.6)]
    m = c.chain(pts, [1.2, 1.1, 1.05, 1.05])
    tx, ty = int(pts[-1][0]), int(pts[-1][1])
    sp = c.poly([(tx - 2, ty + 1), (tx + 0.5, ty - 3), (tx + 3, ty + 1)])
    if avoid is not None:
        p = np.pad(avoid, 2)
        near = np.zeros_like(avoid)
        for dy in range(-1, 2):
            for dx in range(-1, 2):
                near |= p[2 + dy:2 + dy + avoid.shape[0], 2 + dx:2 + dx + avoid.shape[1]]
        m &= ~near
        sp &= ~near
        # no crumbs: drop any piece of the tail under 5 px that the wing cut off
        from scipy import ndimage as ndi
        both = m | sp
        lab, n = ndi.label(both, structure=np.ones((3, 3)))
        for q in range(1, n + 1):
            if (lab == q).sum() < 5:
                m &= lab != q
                sp &= lab != q
    f.add(m, HIDE_DK, shadow=0, line=False, rim=False, clean=False)
    f.add(sp, HIDE, shadow=0, line=False, rim=False, clean=False)


def leg(f, c, hipx, hipy, footx, footy, mat):
    """A 3 px leg ending in a 4 px foot that points forward."""
    f.add(c.capsule((hipx + 1.5, hipy), (footx + 1.5, footy - 1.5), 1.5) | c.rect(footx, footy - 1, footx + 4, footy + 1), mat,
          shadow=0, line=False, rim=False, clean=False)


def arm(f, c, sh_pt, hand, mat, hand_key="V6"):
    """A 3 px arm with a lit top row and a 3 x 3 fist."""
    m = c.capsule(sh_pt, hand, 1.5)
    f.add(m, mat, shadow=0, line=False, rim=False, clean=False)
    hx, hy = int(round(hand[0] - 1.5)), int(round(hand[1] - 1.5))
    f.over(c.rect(hx, hy, hx + 3, hy + 3), hand_key)


def draw(p, flash=False):
    """One frame from a pose dict."""
    f = pix.Frame(64, 48)
    c = f.c
    x = 26 + p.get("dx", 0)
    lift = p.get("lift", 0)          # body height above the standing pose
    sq = p.get("squash", 0)
    y = GROUND - 2 - S - lift + 0     # front face top (legs are 3 rows)
    sh = p.get("sh", 0)
    feet = p.get("feet", ((27, 0), (35, 0)))
    wm = None
    if p.get("wing", 0) is not None:
        wm = wing(f, c, x + sh, y + sq, p.get("wing", 0))
    tail(f, c, x, y, p.get("tail", 0), wm)
    # rear arm, rear leg
    hb = p.get("hand_b")
    if hb:
        arm(f, c, (x - 1, y + 7), hb, HIDE_DK, "V5")
    leg(f, c, x + 2, y + S - 1, feet[0][0], GROUND - feet[0][1], HIDE_DK)
    leg(f, c, x + 9, y + S - 1, feet[1][0], GROUND - feet[1][1], HIDE)
    horns(f, c, x, y + sq, sh, p.get("horn_back", 0))
    cube(f, c, x, y, sh, p.get("eyes", "open"), p.get("mouth", "grin"), sq)
    # the thing in hand: a small die (juggled) or the big die of the tell
    hf = p.get("hand_f", (x + S + 2, y + 9))
    big = p.get("big")
    if big:
        bx, by, n = big
        die_face(f, c, bx, by, n, 12)
    small = p.get("small")
    if small:
        die_face(f, c, small[0], small[1], 1, 7)
    arm(f, c, (x + S - 1, y + 7), hf, HIDE_LT)
    for (m, key) in p.get("fx", ()):
        f.post(m(c), key)
    if p.get("streak"):
        f.post(c.line(p["streak"][0], p["streak"][1], 2.0), "V6")
    th = p.get("thrown")
    if th:
        # the die in flight, on its corner: it leaves the hand at the end of the swing
        cx, cy, r = th
        dm = c.poly([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)])
        ring = c.poly([(cx, cy - r - 1.5), (cx + r + 1.5, cy), (cx, cy + r + 1.5), (cx - r - 1.5, cy)])
        f.post(ring, "N1")
        f.post(dm, "N7")
        f.post(dm & c.poly([(cx, cy - r), (cx + r, cy), (cx + r - 2, cy), (cx, cy - r + 2), (cx - r + 2, cy), (cx - r, cy)]), "N8")
        f.post(c.rect(cx - 1, cy - 1, cx + 1, cy + 1), PIP)
    if p.get("glint"):
        glint(f, p["glint"][0], p["glint"][1], size=1)
    return f.render(rim_key=None, flash=flash)


def pips(c, pts, size=2):
    m = c.empty()
    for (px_, py_) in pts:
        m |= c.rect(px_, py_, px_ + size, py_ + size)
    return m


def scatter(pts_key):
    """A post layer of loose 2 x 2 squares with an Ink ring: [(x, y, key)]."""
    def one(x, y, key):
        return [(lambda c: c.rect(x - 1, y - 1, x + 3, y + 3), "N1"), (lambda c: c.rect(x, y, x + 2, y + 2), key)]
    out = []
    for (x, y, key) in pts_key:
        out += one(x, y, key)
    return out


def frames():
    out = {}
    hx, hy = 42, 38   # front hand at rest
    # idle: breathing bob, wing beat, the small die tossed and caught
    idle = []
    for (lift, sq, wg, tl, toss, hdy) in ((0, 1, -1, 0, 0, 1), (0, 0, 0, 0, 2, 0), (1, 0, 1, 1, 4, 0), (1, 0, 0, 1, 2, 0)):
        hand_y = hy - lift + hdy - toss
        idle.append(draw(dict(lift=lift, squash=sq, wing=wg, tail=tl, hand_f=(hx + 1, hand_y), hand_b=(22, 39 - lift + sq),
                              small=(hx - 3, hand_y - 8))))
    out["idle"] = idle
    # move: a scuttling hop; the cube shears forward on the push, squashes on the land
    cyc = [
        dict(lift=0, sh=1, feet=((25, 0), (37, 0)), wing=0, tail=1, squash=1),
        dict(lift=1, sh=2, feet=((27, 0), (36, 2)), wing=1, tail=2),
        dict(lift=3, sh=2, feet=((29, 2), (34, 3)), wing=1, tail=2),
        dict(lift=3, sh=1, feet=((30, 3), (33, 2)), wing=0, tail=1),
        dict(lift=1, sh=1, feet=((29, 1), (36, 0)), wing=-1, tail=0),
        dict(lift=0, sh=0, feet=((27, 0), (37, 0)), wing=-1, tail=0, squash=1),
    ]
    out["move"] = [draw(dict(hand_f=(hx - 1, hy - q["lift"] - 1), hand_b=(22, 38 - q["lift"]),
                             small=(hx - 4, hy - 9 - q["lift"]), **q)) for q in cyc]
    # windup, one strip per face: crouch, haul the big die overhead, hold with the glint
    gx, gy = SPEC["anchor"][0] + GLINT[0], SPEC["anchor"][1] + GLINT[1]
    for n in range(1, 7):
        w0 = dict(lift=0, squash=2, wing=-1, tail=-1, hand_f=(41, 33), hand_b=(24, 33), big=(27, 23, n), eyes="wide",
                  horn_back=1)
        w1 = dict(lift=1, wing=1, tail=1, hand_f=(40, 23), hand_b=(25, 23), big=(27, 10, n), eyes="wide", mouth="open")
        w2 = dict(lift=1, sh=-1, wing=1, tail=2, hand_f=(40, 20), hand_b=(26, 20), big=(27, 7, n), eyes="wide",
                  mouth="open")
        w3 = dict(w2, glint=(gx + 7, gy - 7))
        out["windup_f%d" % n] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w3)]
    out["windup"] = out["windup_f6"]
    # attack: the throw. Arms whip down and forward (smear), follow through, settle
    def smear_fx(c):
        return smear(c, (31, 33), 21, 16, 258, 352)

    def smear_edge(c):
        return smear(c, (31, 33), 21, 19.5, 270, 352)
    a0 = dict(lift=1, sh=3, wing=-1, tail=2, hand_f=(49, 31), hand_b=(42, 33), mouth="open", eyes="wide",
              fx=((smear_fx, "V5"), (smear_edge, "V6")), thrown=(55, 29, 6))
    a1 = dict(dx=1, lift=0, sh=4, squash=1, wing=-1, tail=1, hand_f=(50, 36), hand_b=(43, 38), mouth="open",
              thrown=(59, 33, 4), streak=((52, 34), (56, 33)))
    a2 = dict(lift=0, sh=1, wing=0, tail=0, hand_f=(45, 37), hand_b=(23, 38))
    out["attack"] = [draw(a0), draw(a1), draw(a2)]
    # blink: the imp crouches and comes apart into pips; then lands back together from pips
    b0 = dict(lift=0, squash=2, wing=-1, tail=-1, hand_f=(40, 40), hand_b=(23, 40), eyes="wide", horn_back=1)
    b1 = dict(lift=2, wing=1, tail=1, hand_f=(42, 30), hand_b=(21, 30), eyes="wide", mouth="open")
    ring1 = scatter([(18, 22, "V6"), (44, 20, "V6"), (48, 36, "N8"), (15, 38, "N8"), (30, 16, "V5")])
    ring2 = scatter([(14, 18, "V6"), (48, 15, "V6"), (53, 34, "N8"), (10, 36, "N8"), (30, 10, "V5"), (22, 28, "F3"),
                     (40, 30, "F3")])
    out["windup_blink"] = [draw(b0, flash=True), draw(b1, flash=True), draw(dict(b1, fx=ring1)),
                           draw(dict(b1, sh=0, fx=ring2, glint=(gx, gy + 6)))]
    core = scatter([(31, 34, "N8"), (27, 30, "V6"), (35, 29, "V6"), (26, 38, "F3"), (36, 38, "F3"), (31, 25, "V5")])
    wide = scatter([(31, 34, "N8"), (20, 24, "V6"), (43, 22, "V6"), (17, 40, "V5"), (46, 40, "V5"), (31, 14, "V6")])
    out["attack_blink"] = [blank(wide), blank(core), draw(dict(lift=0, squash=2, wing=1, tail=1, hand_f=(42, 40),
                                                               hand_b=(22, 40), eyes="wide", fx=ring1))]
    # hurt: knocked back, sheared, the small die jolted out of the hand
    out["hurt"] = [
        draw(dict(dx=-3, lift=2, sh=-3, wing=1, tail=2, eyes="shut", mouth="open", hand_f=(40, 27), hand_b=(20, 30),
                  small=(44, 16), horn_back=-1), flash=False),
        draw(dict(dx=-2, lift=0, sh=-2, squash=1, wing=0, tail=1, eyes="shut", mouth="flat", hand_f=(41, 34),
                  hand_b=(20, 36), small=(46, 22))),
    ]
    out["death"] = death()
    return fix.clean(out)


def blank(fx):
    f = pix.Frame(64, 48)
    for (m, key) in fx:
        f.post(m(f.c), key)
    return f.render(rim_key=None)


# --------------------------------------------------------------------------- death
def half(f, c, x, y, left=True, tip=0):
    """One half of the split die (x, y = top-left). tip 0: upright, just
    parted (7 x 13); tip 1: fallen on its back, broken face up (13 x 7)."""
    jag = (1, 0, 2, 1, 0, 1, 2, 0, 1, 2, 0, 1, 0)
    if tip == 0:
        w, h = 7, S
        m = c.rect(x, y, x + w, y + h)
        for k in range(h):
            cut = jag[k]
            m &= ~(c.rect(x + w - cut, y + k, x + w, y + k + 1) if left else c.rect(x, y + k, x + cut, y + k + 1))
        f.add(m, BONE_FRONT, shadow=0, line=False, rim=False, clean=False)
        f.over(m & c.rect(0, y, 64, y + 1), "N8")
        f.over(m & c.rect(0, y + h - 2, 64, y + h), "N6")
        inner = c.rect(x + w - 3, y + 1, x + w, y + h - 1) if left else c.rect(x, y + 1, x + 3, y + h - 1)
        f.over(m & inner, "V2")
        ex = x + 2 if left else x + 3
        f.over(c.rect(ex, y + 4, ex + 2, y + 6) & m, "V1")
    else:
        w, h = S, 7
        m = c.rect(x, y, x + w, y + h)
        for k in range(w):
            m &= ~c.rect(x + k, y, x + k + 1, y + jag[k])
        f.add(m, BONE_FRONT, shadow=0, line=False, rim=False, clean=False)
        f.over(m & c.rect(0, y + h - 2, 64, y + h), "N6")
        f.over(m & c.rect(x + 1, y, x + w - 1, y + 3), "V2")
        f.over(m & c.rect(x + 3, y + 1, x + w - 3, y + 2), "V3")
        ex = x + 2 if left else x + w - 4
        f.over(c.rect(ex, y + 4, ex + 2, y + 5) & m, "V1")


def diamond_cube(f, c, cx, cy, r=9):
    """The cube mid-tumble, on its corner."""
    m = c.poly([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)])
    f.add(m, BONE_FRONT, shadow=0, line=False, rim=False, clean=False)
    f.over(m & c.poly([(cx, cy - r), (cx + r, cy), (cx + r - 3, cy), (cx, cy - r + 3), (cx - r + 3, cy), (cx - r, cy)]), "N8")
    f.over(m & c.poly([(cx - r, cy), (cx, cy + r), (cx + r, cy), (cx + r - 3, cy), (cx, cy + r - 3), (cx - r + 3, cy)]), "N6")
    for (a, b) in ((-3, -1), (2, -1)):
        f.over(c.rect(cx + a, cy + b, cx + a + 2, cy + b + 2), "V1")


def death():
    out = []
    # 0: the hit lifts it, eyes crossed out; 1: it tips back onto a corner
    out.append(draw(dict(dx=-2, lift=3, sh=-3, wing=1, tail=2, eyes="dead", mouth="open", hand_f=(42, 26),
                         hand_b=(20, 28), horn_back=-1)))
    f = pix.Frame(64, 48)
    c = f.c
    wing(f, c, 22, 28, 1)
    diamond_cube(f, c, 28, 33, 9)
    for (m, key) in scatter([(41, 24, "V5"), (16, 20, "V6")]):
        f.post(m(c), key)
    out.append(f.render(rim_key=None))
    # 2: lands flat with a crack; 3: splits; 4 to 6: the halves rock and settle, pips roll out
    f = pix.Frame(64, 48)
    c = f.c
    cube(f, c, 22, GROUND - S + 1, 0, "dead", "flat", 2)
    f.over(c.rect(28, 33, 29, 39) | c.rect(29, 38, 30, 42) | c.rect(28, 41, 29, GROUND + 1), "V2")
    for (m, key) in scatter([(42, 36, "V6"), (14, 34, "V5")]):
        f.post(m(c), key)
    out.append(f.render(rim_key=None))
    lay = [((18, 33), (31, 33), 0, [(43, 30, "F3"), (12, 28, "F3"), (28, 24, "V6")]),
           ((14, 34), (35, 34), 0, [(47, 38, "F3"), (9, 36, "F3"), (28, 30, "V5")]),
           ((10, 40), (36, 40), 1, [(52, 43, "F3"), (5, 42, "F3")]),
           ((9, 40), (37, 40), 1, [(54, 45, "F3"), (3, 45, "F3")])]
    for k, (l, r, tip, loose) in enumerate(lay):
        f = pix.Frame(64, 48)
        c = f.c
        half(f, c, l[0], l[1], True, tip)
        half(f, c, r[0], r[1], False, tip)
        if tip == 0:
            # a horn still on each half
            f.add(c.poly([(l[0] + 1, l[1] + 1), (l[0] + 4, l[1] + 1), (l[0] + 1, l[1] - 4)]), HIDE, shadow=0, line=False,
                  rim=False, clean=False)
            f.add(c.poly([(r[0] + 3, r[1] + 1), (r[0] + 6, r[1] + 1), (r[0] + 6, r[1] - 4)]), HIDE_LT, shadow=0,
                  line=False, rim=False, clean=False)
        else:
            # the horns lie beside the halves
            f.add(c.poly([(l[0] - 5, 46.9), (l[0] - 1, 46.9), (l[0] - 1, 44)]), HIDE, shadow=0, line=False, rim=False,
                  clean=False)
            f.add(c.poly([(r[0] + S + 1, 46.9), (r[0] + S + 5, 46.9), (r[0] + S + 1, 44)]), HIDE_LT, shadow=0,
                  line=False, rim=False, clean=False)
        for (m, key) in scatter(loose):
            f.post(m(c), key)
        out.append(f.render(rim_key=None))
    return out
