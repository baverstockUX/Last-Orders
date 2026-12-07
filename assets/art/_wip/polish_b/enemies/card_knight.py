"""Card Knight (card_knight; Act 3 grunt, 52 px; art bible 3: "paper-thin
flat body that turns edge-on").

A thin Pewter-harnessed knight in a Velvet card-back tabard behind a tower
shield that is one huge playing card (Bone, a Velvet diamond and corner
pips), with a lance whose head is a spade. Dominant trait: the card. The
body is a card's width seen edge-on; the shield is the same card seen flat.

Guard states (EnemyAnimVariants picks them from CardKnightBrain):
- default: the card held out in front (blocks frontal hits);
- `_up` (idle_up, move_up, windup_up, attack_up): the card held flat
  overhead once the player has been above for turn_up_s;
- `hurt_broken`: guard broken, the card creased and flung up off the arm.
Tell: lance drawn back level, the suit on the card glints at params.glint
(20, -34). Attack: one smear frame, the lance driven out to +60 px.
Death: the armour drops and the knight turns edge-on into a fan of cards.

Materials (four): Bone card, Pewter harness, Velvet cloth, Ember eyes.
Act 3 rim: Velvet V6, 1 px. Master palette plus Velvet only.
"""
import math

import numpy as np
from PIL import Image

import pix
from enemies.rig import ik, glint
import fix

SPEC = {
    "cell": (128, 80), "anchor": [64, 79], "ramp": "V", "prefix": "enemy_card-knight", "act": 3,
    "timing": {
        "idle": ([150] * 4, True), "move": ([100] * 6, True),
        "windup": ([60, 100, 100, 240], False),   # suit_thrust telegraph_s 0.50
        "attack": ([70, 70, 80, 80], False), "hurt": ([80, 80], False), "death": ([80] * 6 + [400], False),
    },
}
GLINT = (20, -34)   # data/enemies.json card_knight params.glint
GROUND = 78

STEEL = pix.Mat(["N4", "N5", "N6", "N7"], line="N3", light=0.36, shadow=0.24)
STEEL_DK = pix.Mat(["N3", "N4", "N5"], line="N2", light=0.25, shadow=0.35, hl=False)
CLOTH = pix.Mat(["V2", "V3", "V4"], line="V1", light=0.22, shadow=0.3, hl=False)
CLOTH_DK = pix.Mat(["V1", "V2", "V3"], line="V1", light=0.2, shadow=0.3, hl=False)
PLUME = pix.Mat(["V5", "V5", "V6"], line="V4", light=0.35, shadow=0.25, hl=False, side=False)
CARD = pix.Mat(["N6", "N7", "N7", "N8"], line="N5", light=0.08, shadow=0.1, side=False)
SHAFT = pix.Mat(["N4", "N5", "N5"], line="N3", flat=True, side=False, hl=False)
GREAVE = pix.Mat(["N3", "N4", "N5"], line="N2", light=0.3, shadow=0.3, hl=False)
GREAVE_DK = pix.Mat(["N2", "N3", "N4"], line="N2", light=0.25, shadow=0.35, hl=False)
TABARD = pix.Mat(["V2", "V3", "V3"], line="V1", light=0.2, shadow=0.22, hl=False, side=False)


def flat(key):
    return pix.Mat([key, key, key], flat=True, side=False, hl=False)
BLADE = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.4, shadow=0.25, side=False)
RIM = "V6"


def diamond(c, cx, cy, rx, ry):
    return c.poly([(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)])


def card_front(f, c, x, y, w=16, h=28, crease=False, suit=True):
    """The shield held out: the card face-on. (x, y) = top-left."""
    m = c.rect(x, y, x + w, y + h)
    for (ax, ay) in ((x, y), (x + w - 1, y), (x, y + h - 1), (x + w - 1, y + h - 1)):
        m &= ~c.rect(ax, ay, ax + 1, ay + 1)
    f.add(m, CARD, shadow=0, line=False, rim=False, clean=False)
    # inner border, one step down
    edge = m & ~c.rect(x + 2, y + 2, x + w - 2, y + h - 2) & c.rect(x + 1, y + 1, x + w - 1, y + h - 1)
    f.over(edge, "N6")
    f.over(m & c.rect(x + 1, y, x + w - 1, y + 1), "N8")
    if suit:
        cx, cy = x + w / 2.0, y + h / 2.0
        f.over(diamond(c, cx, cy, 4.6, 7.0), "V4")
        f.over(diamond(c, cx, cy, 4.6, 7.0) & c.rect(0, 0, 128, cy - 1) & c.rect(cx - 1, 0, 128, 80), "V5")
        f.over(c.rect(x + 3, y + 3, x + 5, y + 5), "V4")
        f.over(c.rect(x + w - 5, y + h - 5, x + w - 3, y + h - 3), "V4")
    if crease:
        f.over(m & c.line((x + 1, y + h * 0.45), (x + w - 1, y + h * 0.6), 1.2), "N5")
        f.over(m & c.rect(x, y + int(h * 0.6) + 1, x + w, y + h), "N6")
    return (x + w / 2.0, y + h / 2.0)


def card_flat(f, c, cx, cy, hw=15, hh=4, skew=3, back=False):
    """The card held flat overhead (or lying): a skewed slab showing its face."""
    m = c.poly([(cx - hw + skew, cy - hh), (cx + hw + skew, cy - hh), (cx + hw - skew, cy + hh), (cx - hw - skew, cy + hh)])
    f.add(m, CARD if not back else CLOTH, shadow=0, line=False, rim=False)
    if not back:
        f.over(m & c.rect(0, int(cy - hh), 128, int(cy - hh) + 1), "N8")
        f.over(m & c.rect(0, int(cy + hh) - 1, 128, 80), "N6")
        f.over(diamond(c, cx, cy, 4.2, 2.2) & m, "V4")
    else:
        f.over(diamond(c, cx, cy, 4.2, 2.2) & m, "V5")
    return m


def card_edge(f, c, p0, p1):
    """A card seen edge-on: a 2 px Bone sliver with a lit end."""
    f.add(c.capsule(p0, p1, 1.05), CARD, shadow=0, line=False, rim=False, clean=False)


def lance(f, c, hand, ang, back=14.0, fwd=30.0, flashy=False):
    """Shaft through the hand at ang degrees (0 = level, pointing right;
    negative = tip up), spade head at the tip. Returns the tip point."""
    a = math.radians(ang)
    hand = (round(hand[0]), round(hand[1]))
    ux, uy = math.cos(a), math.sin(a)
    butt = (hand[0] - ux * back, hand[1] - uy * back)
    neck = (hand[0] + ux * fwd, hand[1] + uy * fwd)
    nx0, ny0 = (-uy, ux) if ux > 0 else (uy, -ux)      # the normal that points up
    if ny0 > 0:
        nx0, ny0 = -nx0, -ny0
    # a true 2 px shaft: Pewter N6 with a lit V6 top row, so it reads at 1x
    shaft = c.capsule(butt, neck, 1.0)
    below = np.zeros_like(shaft)
    below[1:, :] = shaft[:-1, :]
    f.add(shaft & below, flat("N6"), shadow=0, line=False, rim=False, clean=False)
    f.add(shaft & ~below, flat("V6"), shadow=0, line=False, rim=False, clean=False)
    # spade head: a leaf with two lobes at its base
    tip = (neck[0] + ux * 11, neck[1] + uy * 11)
    nx, ny = -uy, ux
    base = (neck[0] + ux * 3, neck[1] + uy * 3)
    head = c.poly([tip, (base[0] + nx * 4.2, base[1] + ny * 4.2), (neck[0] + nx * 1.5, neck[1] + ny * 1.5),
                   (neck[0] - nx * 1.5, neck[1] - ny * 1.5), (base[0] - nx * 4.2, base[1] - ny * 4.2)])
    head |= c.ellipse(base[0] + nx * 2.4, base[1] + ny * 2.4, 2.3, 2.3) | c.ellipse(base[0] - nx * 2.4, base[1] - ny * 2.4, 2.3, 2.3)
    f.add(head, BLADE, shadow=0, line=False, rim=True)
    # collar
    col = (neck[0] - ux * 1.5, neck[1] - uy * 1.5)
    f.over(c.ellipse(col[0], col[1], 1.6, 1.6), "V5")
    if flashy:
        # the thrust: a 2 px hot point on the tip
        t0 = (tip[0] - ux * 2.5, tip[1] - uy * 2.5)
        f.over(c.line(t0, tip, 2.0) & head, "N8")
    return tip


def helm(f, c, hx, hy, tilt=0, dead=False):
    """Great helm, 10 x 11: flat top, visor slit with two Ember eyes."""
    m = c.rect(hx - 5, hy - 12, hx + 6, hy + 1) | c.rect(hx - 6, hy - 10, hx + 7, hy - 1)
    m |= c.poly([(hx + 5, hy - 8), (hx + 10, hy - 4), (hx + 5, hy - 1)])   # the beak of the visor
    f.add(m, STEEL, shadow=2, rim=True)
    f.over(c.rect(hx, hy - 7, hx + 8, hy - 5) & m, "N1")
    if not dead:
        f.over(c.rect(hx + 3, hy - 7, hx + 5, hy - 5), "F3")
        f.px(hx + 4, hy - 7, "F5")
    # breaths
    f.over(c.rect(hx + 2, hy - 2, hx + 3, hy) | c.rect(hx + 4, hy - 2, hx + 5, hy), "N3")
    return m


def plume(f, c, hx, hy, sway=0.0, droop=0.0):
    """A horsehair crest swept back off the helm's crown: a thick root and
    three ragged tails of different lengths (never one ear-shaped tube)."""
    root = (hx - 1, hy - 12)
    crest = (hx - 4, hy - 16 + droop * 0.5)
    m = c.capsule(root, crest, 2.0, 2.8)
    tips = ((-14, -17, 0.6), (-17, -11, 1.2), (-12, -6, 1.8))
    for n, (dx, dy, k) in enumerate(tips):
        tip = (hx + dx + (sway if n != 1 else sway * 1.5), hy + dy + droop * (n + 1) + sway * k)
        mid = ((crest[0] + tip[0]) / 2.0 - 0.5, (crest[1] + tip[1]) / 2.0 - 1.5 + n)
        m |= c.capsule(crest, mid, 2.4, 1.9) | c.capsule(mid, tip, 1.9, 0.7)
    f.add(m, PLUME, shadow=0, rim="all")
    # Ink core: the quill line from the root along the middle tail, so the bright plume has a dark heart
    mid_tip = (hx + tips[1][0] + sway * 1.5, hy + tips[1][1] + droop * 2 + sway * tips[1][2])
    core = c.line(root, crest, 1.0) | c.line(crest, ((crest[0] + mid_tip[0]) / 2.0, (crest[1] + mid_tip[1]) / 2.0 + 0.5), 1.0)
    inner = m.copy()
    for ax, sh_ in ((0, 1), (0, -1), (1, 1), (1, -1)):
        inner &= np.roll(m, sh_, axis=ax)
    f.add(core & inner, flat("N1"), shadow=0, line=False, rim=False, clean=False)


def draw(p, flash=False):
    f = pix.Frame(128, 80)
    c = f.c
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 6)
    hip = (62 + bx, 58 + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), hip, lean)

    guard = p.get("guard", "front")
    sh_pt = B(63, 41)
    neck = B(63, 38)
    hx, hy = neck[0] + 1 + p.get("head_dx", 0), neck[1] + p.get("head_dy", 0)
    hx, hy = int(round(hx)), int(round(hy))
    # --- behind the body: plume, lance (rear hand), rear arm, rear leg
    lh = p.get("lance_hand", (60, 52))
    lh = (lh[0] + bx, lh[1] + by)
    tip = None
    if p.get("lance", True):
        tip = lance(f, c, lh, p.get("lance_ang", -58), p.get("lance_back", 16), p.get("lance_fwd", 30),
                    flashy=p.get("thrust", False))
    plume(f, c, hx, hy, p.get("sway", 0), p.get("droop", 0))
    eb = ik(B(60, 42), lh, 8, 8, bend=p.get("bend_b", -1))
    f.add(c.capsule(B(60, 42), eb, 2.4, 2.0) | c.capsule(eb, lh, 2.5, 2.4), STEEL_DK, shadow=1)
    f.over(c.ellipse(lh[0], lh[1], 1.8, 1.8), "N5")
    feet = p.get("feet", ((57, 0), (68, 0)))
    tab = c.poly([B(56, 39), B(70, 39), B(71, 66), B(55, 67)])
    legs = []
    for i, (fx, lift) in enumerate(feet):
        mat = GREAVE_DK if i == 0 else GREAVE
        top = (hip[0] + (-2.5 if i == 0 else 2.5), hip[1])
        foot = (fx, GROUND - 1.5 - lift)
        knee = ik(top, foot, 10.5, 10.5, bend=-1)
        lm = f.add(c.capsule(top, knee, 3.3, 2.9) | c.capsule(knee, foot, 3.4, 3.0), mat, shadow=1)
        # sabaton pointing forward
        f.add(c.rect(int(foot[0]) - 2, int(foot[1]) - 1, int(foot[0]) + 6, int(foot[1]) + 2), mat, shadow=0, rim=False, clean=False)
        # lit top edge on the boot, so the feet part from the floor
        f.add(c.rect(int(foot[0]) - 1, int(foot[1]) - 1, int(foot[0]) + 5, int(foot[1])), flat("N5" if i == 0 else "N7"),
              shadow=0, line=False, rim=False, clean=False)
        legs.append((lm, knee))
    for i, (lm, knee) in enumerate(legs):
        # V6 rim on the leg's outer edge (rear leg: its back; front leg: its shin),
        # so the greaves part from dark Velvet; then a Velvet knee cop
        sh = np.zeros_like(lm)
        if i == 0:
            sh[:, 1:] = lm[:, :-1]
        else:
            sh[:, :-1] = lm[:, 1:]
        edge = lm & ~sh & ~tab & c.rect(0, 0, 128, GROUND - 3)
        if i == 0:
            edge &= ~legs[1][0]
        f.over(edge, RIM)
        cop = c.ellipse(knee[0] + 0.5, knee[1], 2.6, 2.3) & ~tab
        if i == 0:
            continue                     # the rear knee stays plain: one cop reads, two are noise
        f.over(cop, "V5")
        up = np.zeros_like(cop)
        up[1:, :] = cop[:-1, :]
        f.over(cop & ~up, "V6")
    torso(f, c, p, B)
    # pauldron and helm (the arm that holds the card overhead passes behind the helm)
    if guard == "up":
        up_hand = (p.get("up_at", (68, 17))[0] - 5, p.get("up_at", (68, 17))[1] + 4)
        up_el = ik(sh_pt, up_hand, 9, 9, bend=1)
        f.add(c.capsule(sh_pt, up_el, 2.5, 2.1) | c.capsule(up_el, up_hand, 2.6, 2.5), STEEL_DK, shadow=1)
    f.add(c.ellipse(sh_pt[0], sh_pt[1], 5.4, 4.2), STEEL, shadow=1)
    helm(f, c, hx, hy, dead=p.get("dead", False))
    # front arm to the card
    if guard == "front":
        sx, sy = p.get("shield", (77, 30))
        hand = (sx + 4, sy + 14)
    elif guard == "up":
        hand = (p.get("up_at", (68, 17))[0] - 2, p.get("up_at", (68, 17))[1] + 4)
    else:
        hand = p.get("hand_f", (72, 54))
    ef = ik(sh_pt, hand, 10.5, 10.5, bend=p.get("bend_f", -1))
    if guard != "up":
        f.add(c.capsule(sh_pt, ef, 2.6, 2.3), CLOTH, shadow=1)                # Velvet sleeve
        f.add(c.capsule(ef, hand, 3.1, 2.8), STEEL, shadow=1)                 # vambrace
        f.add(c.ellipse(ef[0], ef[1], 2.6, 2.6), STEEL, shadow=0)             # elbow cop
    centre = None
    if guard == "front":
        centre = card_front(f, c, sx, sy)
    elif guard == "up":
        ux, uy = p.get("up_at", (68, 17))
        card_flat(f, c, ux, uy)
    elif guard == "broken":
        cx, cy, a = p.get("loose", (86, 22, -30))
        ca, sa = math.cos(math.radians(a)), math.sin(math.radians(a))
        q = [(-8, -14), (8, -14), (8, 14), (-8, 14)]
        m = c.poly([(cx + u * ca - v * sa, cy + u * sa + v * ca) for (u, v) in q])
        f.add(m, CARD, shadow=0, line=False, rim=False)
        f.over(m & c.line((cx - 8 * ca, cy - 8 * sa), (cx + 8 * ca, cy + 8 * sa), 1.2), "N5")
        f.over(diamond(c, cx, cy, 3.2, 4.6) & m, "V4")
    for (m, key) in p.get("fx", ()):
        f.post(m(c), key)
    if p.get("glint") and centre:
        glint(f, int(centre[0]), int(centre[1]), size=2)
    elif p.get("glint"):
        glint(f, p["glint"][0], p["glint"][1], size=2)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.5, rim_side=0.3)


def torso(f, c, p, B):
    """The tabard: a card's width hanging to the knee, Velvet V4 with two
    large V2 harlequin lozenges and a V2 hem, belted; a V6 rim on its
    shoulder line and its outer (back) edge so the knight parts from a
    Velvet room (art bible 4.6 rule 3)."""
    a, b, d, e = B(56, 39), B(70, 39), B(71, 66), B(55, 67)
    m = f.add(c.poly([a, b, d, e]), TABARD, shadow=0, cast=False)
    for (qx, qy) in ((63, 46.5), (63, 60)):
        q = B(qx, qy)
        f.add(diamond(c, round(q[0]), round(q[1]), 3.6, 4.6) & m, flat("V2"), shadow=0, line=False, rim=False, clean=False)
    q0, q1 = B(55, 53), B(71, 53)
    f.add(c.capsule(q0, q1, 0.9) & m, flat("N5"), shadow=0, line=False, rim=False, clean=False)
    left = np.zeros_like(m)
    left[:, 1:] = m[:, :-1]
    up = np.zeros_like(m)
    up[1:, :] = m[:-1, :]
    f.add(m & (~left | ~up), flat("V6"), shadow=0, line=False, rim=False, clean=False)


def frames():
    out = {}
    gx, gy = SPEC["anchor"][0] + GLINT[0], SPEC["anchor"][1] + GLINT[1] - 1
    base = {
        "front": dict(guard="front"),
        "up": dict(guard="up"),
    }
    for g, extra in base.items():
        sfx = "" if g == "front" else "_" + g
        # idle: slow breath; the lance sways, the plume drifts, the card dips and comes back
        idle = []
        for (by, sw, sdy, la) in ((0, 0, 0, -78), (1, 0.5, 0, -77), (1, 1.0, 1, -76), (0, 0.5, 1, -77)):
            idle.append(draw(dict(by=by, sway=sw, shield=(77, 30 + by + sdy), up_at=(68, 16 + by + sdy), lance_ang=la + 20, **extra)))
        out["idle" + sfx] = idle
        # move: a stiff march behind the card, which stays level; lance couched upright
        cyc = [
            dict(by=0, feet=((54, 0), (71, 0)), sway=1.0),
            dict(by=1, feet=((58, 3), (69, 0)), sway=0.5),
            dict(by=0, feet=((64, 2), (66, 0)), sway=0.0),
            dict(by=0, feet=((71, 0), (57, 0)), sway=1.0),
            dict(by=1, feet=((69, 0), (58, 3)), sway=1.5),
            dict(by=0, feet=((66, 0), (64, 2)), sway=0.5),
        ]
        out["move" + sfx] = [draw(dict(lean=8, shield=(78, 30 + q["by"]), up_at=(69, 16 + q["by"]), lance_ang=-56,
                                       lance_hand=(60, 52), **q, **extra)) for q in cyc]
        # windup: the lance drops level and draws back behind the card; glint on the suit
        w0 = dict(bx=-1, by=1, lean=1, lance_ang=-40, lance_hand=(56, 50), lance_back=20, lance_fwd=26, shield=(77, 31),
                  up_at=(67, 17), feet=((54, 0), (69, 0)), **extra)
        w1 = dict(bx=-3, by=2, lean=-5, lance_ang=-8, lance_hand=(51, 50), lance_back=14, lance_fwd=32, shield=(77, 30),
                  up_at=(66, 17), feet=((52, 0), (69, 0)), droop=0.5, sway=1, **extra)
        w2 = dict(bx=-5, by=3, lean=-9, lance_ang=0, lance_hand=(48, 49), lance_back=12, lance_fwd=34, shield=(76, 29),
                  up_at=(65, 17), feet=((51, 0), (70, 0)), droop=1.0, sway=2, **extra)
        w3 = dict(w2, glint=(gx, gy))
        out["windup" + sfx] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w3)]

        # attack: a committed lunge. The body is thrown 8 then 11 px forward over a deep
        # front knee, the card is lifted so the whole lance shows under it (one smear
        # frame), held at full stretch, then hauled back.
        def smear_m(c):
            return c.poly([(82, 54.5), (100, 52), (111, 52), (111, 58), (100, 58), (82, 55.5)])

        def smear_e(c):
            return c.poly([(92, 54.5), (104, 54), (111, 54), (111, 56), (104, 56), (92, 55.5)])
        a0 = dict(bx=8, by=3, lean=20, lance_ang=0, lance_hand=(70, 52), lance_back=12, lance_fwd=34, shield=(88, 21),
                  up_at=(78, 21), feet=((54, 0), (80, 0)), droop=-0.5, sway=-3, fx=((smear_m, "V6"), (smear_e, "N8")),
                  thrust=True, **extra)
        a1 = dict(bx=11, by=4, lean=24, lance_ang=0, lance_hand=(69, 51), lance_back=13, lance_fwd=33, shield=(91, 23),
                  up_at=(82, 23), feet=((56, 0), (86, 0)), sway=-4, droop=-0.5, thrust=True, **extra)
        a2 = dict(bx=8, by=3, lean=17, lance_ang=-3, lance_hand=(66, 51), lance_back=15, lance_fwd=31, shield=(87, 26),
                  up_at=(77, 21), feet=((55, 0), (82, 0)), sway=-1, droop=1, **extra)
        a3 = dict(bx=3, by=1, lean=9, lance_ang=-32, lance_hand=(61, 50), lance_back=22, lance_fwd=24, shield=(80, 30),
                  up_at=(70, 17), feet=((55, 0), (73, 0)), sway=2, droop=1.5, **extra)
        out["attack" + sfx] = [draw(a0), draw(a1), draw(a2), draw(a3)]
    # hurt (struck from behind or above: the guard was not in the way): pitched forward over the card
    out["hurt"] = [
        draw(dict(bx=2, by=1, lean=16, lance_ang=-44, lance_hand=(62, 52), shield=(80, 33), feet=((56, 0), (71, 0)),
                  droop=-1, sway=-2, head_dy=1)),
        draw(dict(bx=1, by=1, lean=11, lance_ang=-50, lance_hand=(61, 52), shield=(79, 32), feet=((56, 0), (70, 0)),
                  sway=-1)),
    ]
    # guard broken: thrown back, the card creased and spinning off the arm
    out["hurt_broken"] = [
        draw(dict(bx=-3, by=1, lean=-12, guard="broken", loose=(84, 30, -25), hand_f=(74, 40), lance_ang=-100,
                  lance_hand=(54, 50), feet=((52, 0), (66, 0)), droop=2, sway=2, head_dx=-1)),
        draw(dict(bx=-4, by=2, lean=-16, guard="broken", loose=(88, 22, -55), hand_f=(72, 46), lance_ang=-108,
                  lance_hand=(52, 51), feet=((50, 0), (65, 0)), droop=3, sway=3, head_dx=-1)),
    ]
    out["death"] = death()
    # the rig stands one row high: drop every frame so the outline sits on the anchor row
    return fix.clean({k: [shift_down(im) for im in v] for k, v in out.items()})


def shift_down(img, n=1):
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img.crop((0, 0, img.width, img.height - n)), (0, n))
    return out


# --------------------------------------------------------------------------- death
def death():
    out = []
    # 0: thrown back; 1: buckles, the card and lance leave the hands
    out.append(draw(dict(bx=-3, by=1, lean=-14, guard="broken", loose=(84, 30, -20), hand_f=(74, 42), lance_ang=-100,
                         lance_hand=(54, 50), feet=((52, 0), (66, 0)), droop=2, dead=True)))
    out.append(draw(dict(bx=-4, by=6, lean=-24, guard="broken", loose=(90, 34, -70), hand_f=(72, 52), lance_ang=-128,
                         lance_hand=(48, 52), lance_back=22, feet=((50, 0), (68, 0)), droop=4, dead=True)))
    # 2 to 6: the harness is empty; it turns edge-on and spills as cards, the helm drops and rolls
    #   (helm centre, tabard fall 0..1, cards [(x, y, kind, angle)], lance angle)
    sched = [
        ((56, 50), 0.35, [(72, 40, "e", -60), (60, 34, "f", 0), (84, 52, "e", 30)], 150),
        ((54, 64), 0.7, [(76, 52, "f", 0), (58, 46, "e", -30), (90, 64, "e", 60), (44, 58, "b", 0)], 168),
        ((52, 73), 1.0, [(80, 66, "e", 10), (62, 60, "f", 0), (94, 72, "b", 0), (40, 68, "e", -20)], 178),
        ((50, 73), 1.0, [(82, 74, "b", 0), (64, 70, "f", 0), (96, 75, "f", 0), (38, 74, "b", 0)], 180),
        ((49, 73), 1.0, [(82, 75, "b", 0), (64, 74, "f", 0), (97, 75, "f", 0), (37, 75, "b", 0)], 180),
    ]
    for k, (hc, fall, cards, la) in enumerate(sched):
        f = pix.Frame(128, 80)
        c = f.c
        # lance falling flat behind
        ly = 60 + 16 * min(1.0, fall * 1.1)
        lance(f, c, (58, min(ly, 76.5)), la, 22, 24)
        # the heap of harness: greaves and tabard sinking
        top = 58 + 14 * fall
        f.add(c.poly([(56, top), (70, top), (73, 78), (53, 78)]), CLOTH, shadow=0)
        f.add(c.rect(53, 75, 60, 78) | c.rect(66, 75, 74, 78), STEEL, shadow=0, rim=False, clean=False)
        if fall < 1.0:
            f.add(c.ellipse(63, top - 1, 5, 3), STEEL, shadow=0)
        for (x, y, kind, a) in cards:
            y = min(y, 75)
            if kind == "e":
                r = math.radians(a)
                card_edge(f, c, (x - 7 * math.cos(r), y - 7 * math.sin(r)), (x + 7 * math.cos(r), y + 7 * math.sin(r)))
            else:
                card_flat(f, c, x, y, hw=8, hh=2.5, skew=2, back=(kind == "b"))
        helm(f, c, hc[0], min(hc[1] + 5, 77), dead=True)
        out.append(f.render(rim_key=RIM, rim_top=0.4, rim_side=0.2))
    return out
