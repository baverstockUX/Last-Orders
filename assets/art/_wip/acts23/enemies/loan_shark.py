"""Loan Shark (loan_shark; Act 3 normal, 57 px; veteran pool).

A dapper lender with a shark's head: a Velvet double-breasted suit, a bone
shirt with a 2 px card-red tie, a blue-grey shark head jutting forward on a
hunched neck (pale underjaw, three gill slits, a grin of 2 px teeth, a 1 x 2
Ember eye) and a tall dorsal fin rising through the back seam of his jacket
(the dominant trait: the fin and the wedge snout, Act 3 triangles). A small
iron cash box is tucked under the rear arm; the front hand carries a hook on
a short chain.

Round 2 (critics A and B, round 1):
- Palette: the suit moved from Moss to the Vault's Velvet (V2 to V5, V6 rim);
  the only green left is a 2 x 3 banknote poking from the breast pocket.
- Materials (four): Velvet suit, Steel shark skin, Bone (shirt, collar,
  belly, teeth) and iron (hook, chain, shoes, cash box). Gilt buttons and
  bone spats are gone; the tie is a 2 px Blood accent.
- Shading: one top key. Jacket shoulders and lapels carry the V5 highlight,
  the chest is V3 to V4, trousers sit a step darker than the jacket, the rear
  arm and rear leg a step darker again. No lit patch on the back hip.
- Trait: the Debt Collector's ledger is gone; the cash box is small and sits
  behind the body, so the silhouette is fin, snout and hook.
- Motion: the walk moves the whole body (1 px bob down on the contacts and up
  on the passing frames, head dips on the down beat, the fin lags a frame,
  the hook arm swings against the front leg); the idle has four distinct
  poses; the attack leans the torso and head forward of the hips with the
  back foot up on its toe; the death has seven distinct frames ending with
  the fin tipping over and the hook dropping out of his hand.
- Tell: frame 4 glints on the raised hook at anchor + params.glint
  (16, -58), on a Candle and Ink ring, the same tell glint as the Chip Stack.
- Smear: Bone N7 with a Candle N8 leading edge, as on the Debt Collector.
Act 3 enemy: Velvet V6 rim, 1 px.
"""
import math

import numpy as np
from PIL import Image

import pix
from enemies.rig import ik, glint, smear

SPEC = {"cell": (128, 80), "anchor": [64, 79], "tier": "normal", "ramp": "V", "prefix": "enemy_loan-shark",
        "ground": True}
GLINT = (16, -58)  # data/enemies.json loan_shark params.glint

SUIT = pix.Mat(["V3", "V4", "V5"], line="V2", light=0.16, shadow=0.34, hl=False, side=False)
SUIT_REAR = pix.Mat(["V2", "V3"], line="V1", light=0.3, shadow=0.0, hl=False, side=False)
TROUS = pix.Mat(["V2", "V3", "V4"], line="V1", light=0.22, shadow=0.35, hl=False, side=False)
SKIN = pix.Mat(["C2", "C3", "C4", "C5"], line="C2", light=0.4, shadow=0.2, side=False)
BONE = pix.Mat(["N6", "N7", "N8"], line="N5", light=0.4, shadow=0.25, hl=False, side=False)
IRON = pix.Mat(["N2", "N4", "N5", "N6"], line="N1", light=0.45, shadow=0.2, side=False)
HOOK = pix.Mat(["N5", "N6", "N7", "N8"], line="N4", light=0.5, shadow=0.2, side=False)
SHIRT = pix.Mat(["N7"], flat=True)
PAGE = pix.Mat(["N7"], flat=True)
CLASP = pix.Mat(["F5"], flat=True)
LEDGER = pix.Mat(["W2", "W3", "W4"], line="W1", light=0.3, shadow=0.3, hl=False, side=False)
RIM = "V6"
SMEAR = ("N7", "N8")   # body, leading edge: the Debt Collector's smear
HIP = (62, 53)


def hook_shape(f, c, top, ang, size=1.0, mirror=1):
    """A J hook hanging from `top` along angle ang (deg, 90 = straight down):
    a shank, then a curl ending in a barbed point. mirror -1 turns the curl
    to the other side (the point faces outward, away from the body). Returns
    the point of the curl."""
    a = math.radians(ang)
    ux, uy = math.cos(a), math.sin(a)
    vx, vy = -uy * mirror, ux * mirror

    def q(s, t):
        return (top[0] + ux * s * size + vx * t * size, top[1] + uy * s * size + vy * t * size)
    shank = c.capsule(q(-0.5, 0), q(6.5, 0), 1.05)
    curl = c.ellipse(*q(8.0, 2.8), 3.9 * size, 3.9 * size) & ~c.ellipse(*q(7.8, 2.8), 1.8 * size, 1.8 * size)
    curl &= ~c.poly([q(0, 1.6), q(7.7, 1.6), q(7.7, 9), q(0, 9)])
    barb = c.poly([q(2.6, 6.6), q(6.2, 5.0), q(6.2, 8.2)])   # the point, turned up like a gaff
    eye = c.ellipse(*q(-1.5, 0), 1.7, 1.7) & ~c.ellipse(*q(-1.5, 0), 0.6, 0.6)
    f.add(shank | curl | barb | eye, HOOK, shadow=0, clean=False, rim=False)
    # a Candle highlight on the outside of the curve
    hx, hy = [round(v) for v in q(11.1, 2.4)]
    f.over(c.rect(hx, hy, hx + 1, hy + 2) & curl, "N8")
    return q(4.0, 6.4)


def chain(f, c, p0, p1, n=None):
    """A bead chain like the Debt Collector's: 2 x 2 links every 3 px, lit
    top row, alternating light (N7 over N6) and dark (N6 over N5) links, the
    1 px gaps between them left open so the outline breaks the links."""
    L = math.hypot(p1[0] - p0[0], p1[1] - p0[1])
    n = n or max(2, int(round(L / 3.0)))
    for k in range(n + 1):
        x, y = pix.lerp(p0, p1, k / n)
        x, y = round(x) - 1, round(y) - 1
        top, bot = ("N7", "N6") if k % 2 == 0 else ("N6", "N5")
        f.over(c.rect(x, y, x + 2, y + 1), top)
        f.over(c.rect(x, y + 1, x + 2, y + 2), bot)


def ledger(f, c, ctr, open_=False):
    """A small Ochre ledger (8 x 6) with a Bone page edge and a Gold clasp,
    tucked under the rear arm; open_ shows it fallen open on the floor."""
    cx, cy = round(ctr[0]), round(ctr[1])
    if open_:
        f.add(c.poly([(cx - 7, cy + 2), (cx, cy), (cx + 7, cy + 2), (cx + 7, cy + 4), (cx - 7, cy + 4)]), LEDGER,
              shadow=0, rim=False)
        f.over(c.poly([(cx - 6, cy + 1), (cx, cy - 1), (cx + 6, cy + 1), (cx + 6, cy + 2), (cx - 6, cy + 2)]), "N7")
        f.over(c.rect(cx - 5, cy, cx + 6, cy + 1) & c.poly([(cx - 6, cy + 1), (cx, cy - 1), (cx + 6, cy + 1)]), "N8")
        f.over(c.rect(cx, cy - 1, cx + 1, cy + 3), "W2")
        return
    f.add(c.rect(cx - 4, cy - 3, cx + 4, cy + 3), LEDGER, shadow=0, rim=False)
    f.add(c.rect(cx - 3, cy + 1, cx + 4, cy + 2), PAGE, shadow=0, rim=False, line=False, clean=False, cast=False)
    f.add(c.rect(cx - 4, cy - 1, cx - 3, cy + 1), CLASP, shadow=0, rim=False, line=False, clean=False, cast=False)


def front_arm(f, c, p, B):
    """The front arm with the hook on its chain; returns the hook point."""
    sh_f = B(71, 37)
    hf = p.get("hand_f", B(80, 52))
    ef = ik(sh_f, hf, 10, 10, bend=p.get("bend_f", -1))
    if p.get("hook_in_hand", True):
        hook_top = p.get("hook_top", (hf[0] + 1, hf[1] + 9))
        chain(f, c, (hf[0] + 1, hf[1] + 2), hook_top)
        tip = hook_shape(f, c, hook_top, p.get("hook_ang", 90), mirror=p.get("hook_mirror", 1))
    else:
        tip = hf
    f.add(c.capsule(sh_f, ef, 3.8, 3.3) | c.capsule(ef, hf, 3.3, 2.9), SUIT)
    cuff = c.capsule(pix.lerp(ef, hf, 0.8), hf, 2.9)
    f.add(cuff, BONE, shadow=0, rim=False)
    f.add(c.ellipse(hf[0], hf[1], 2.8, 2.6), SKIN, shadow=0)
    cl = pix.lerp(ef, hf, 0.78)
    f.px(round(cl[0]), round(cl[1]), "F5")   # gold cufflink
    return tip


def draw(p, flash=False, glint_at=None, sm=None):
    f = pix.Frame(128, 80)
    c = f.c
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 6)
    hip = (HIP[0] + bx, HIP[1] + by)

    def B(x, y):
        return pix.rot((x + bx, y + by), hip, lean)

    # rear arm with the cash box tucked under it
    sh_b = B(56, 38)
    hb = p.get("hand_b", B(54, 54))
    eb = ik(sh_b, hb, 10, 10, bend=p.get("bend_b", 1))
    if p.get("box", True):
        ledger(f, c, p.get("box_at", B(52, 49)))
    f.add(c.capsule(sh_b, eb, 3.6, 3.2) | c.capsule(eb, hb, 3.2, 2.8), SUIT_REAR)
    f.add(c.ellipse(hb[0], hb[1], 2.6, 2.4), SKIN, shadow=0)
    # legs (rear, front): trousers and iron shoes; a lifted heel = on the toe
    feet = p.get("feet", ((56, 0), (70, 0)))
    toes = p.get("toe", (False, False))
    for i, (fx, lift) in enumerate(feet):
        h = (hip[0] + (-3 if i == 0 else 3), hip[1])
        foot = (fx + bx * 0.4, 74.5 - lift)
        knee = p.get("knees", (None, None))[i] or ik(h, foot, 11.5, 11.5, bend=-1)
        f.add(c.capsule(h, knee, 3.8, 3.3) | c.capsule(knee, foot, 3.3, 2.8), SUIT_REAR if i == 0 else TROUS, rim=False)
        if toes[i]:
            shoe = c.poly([(foot[0] - 1, foot[1] + 0.5), (foot[0] + 3, foot[1] + 1), (foot[0] + 6, foot[1] + 3.6),
                           (foot[0] + 1, foot[1] + 3.6)])
        else:
            shoe = c.poly([(foot[0] - 3, foot[1] + 1), (foot[0] + 5, foot[1] + 1.4), (foot[0] + 6.5, foot[1] + 3.6),
                           (foot[0] - 3, foot[1] + 3.6)])
        f.add(shoe, IRON, shadow=0, rim=False)
    # dorsal fin through the jacket's back seam; it lags the body by a frame
    fin_h = p.get("fin", 1.0)
    fdx, fdy = p.get("fin_lag", (0, 0))
    fin = c.poly([B(52, 40), (B(50 - 3 * fin_h, 24 + 4 * (1 - fin_h))[0] + fdx, B(50 - 3 * fin_h, 24 + 4 * (1 - fin_h))[1] + fdy),
                  B(55, 27 + 2 * (1 - fin_h)), B(62, 38)])
    f.add(fin, SKIN)
    # jacket: broad padded shoulders, nipped waist, flared skirt with a vent
    jacket = c.poly([B(50, 37), B(58, 33), B(72, 34), B(76, 38), B(72, 48), B(74, 57), B(64, 59), B(60, 56), B(56, 59),
                     B(51, 57), B(53, 48)])
    f.add(jacket, SUIT)
    # shirt front, a 2 px tie, the lapel, a banknote in the breast pocket
    # white shirt-front wedge: 4 px at the collar, narrowing to the tie knot
    shirt = c.poly([B(62.5, 34), B(68.5, 34), B(66.2, 46), B(65.4, 46)])
    f.add(shirt, SHIRT, shadow=0, rim=False, line=False, clean=False, cast=False)
    tx, ty = [round(v) for v in B(66, 36)]
    f.over(c.rect(tx, ty, tx + 1, ty + 6), "V1")
    # lapel line (collar to waist) and two gold buttons below the wedge
    f.over(c.line(B(63, 34.5), B(65.6, 47.5), 1.0) & jacket, "V2")
    for by_ in (48.5, 52.5):
        bx_, byy = [round(v) for v in B(67.2, by_)]
        f.px(bx_, byy, "F5")
    # a folded white pocket square (one Candle peak)
    nx, ny = [round(v) for v in B(57, 40)]
    f.over(c.rect(nx, ny + 1, nx + 3, ny + 2), "N7")
    f.px(nx + 1, ny, "N8")
    if p.get("arm_back"):
        tip = front_arm(f, c, p, B)
    # head: shark wedge jutting forward, pale underjaw, gills, grin, eye
    hx, hy = B(*p.get("head", (73, 32)))
    ha = lean + p.get("tilt", 0)

    def H(x, y):
        return pix.rot((hx + x, hy + y), (hx, hy), ha)
    jaw = p.get("jaw", 0.0)
    skull = c.poly([H(-9, -1), H(-6, -8), H(2, -10), H(10, -7), H(17, -3), H(20, 0), H(17, 2), H(4, 3), H(-8, 4)])
    f.add(skull, SKIN)
    under = c.poly([H(-7, 3), H(4, 2.5), H(16, 2 + jaw), H(13, 5 + jaw), H(4, 8 + jaw * 0.5), H(-4, 8), H(-8, 6)])
    f.add(under, BONE)
    teeth_row(f, c, H, jaw, skull | under)
    for k in range(2):
        gx_, gy_ = [round(v) for v in H(-4 + k * 2.5, -3)]
        f.over(c.rect(gx_, gy_, gx_ + 1, gy_ + 3) & skull, "C2")
    ex, ey = [int(round(v)) for v in H(8, -4)]
    f.over(c.rect(ex - 1, ey - 1, ex + 2, ey), "C1")
    f.px(ex, ey, "N1" if p.get("dead") else "F3")
    f.px(ex, ey + 1, "N1" if p.get("dead") else "F3")
    # collar (bone) between head and jacket
    f.add(c.poly([B(62, 34), B(70, 33), B(71, 36), B(63, 37)]), BONE, shadow=0)
    if not p.get("arm_back"):
        tip = front_arm(f, c, p, B)
    for (kind, x, y, a) in p.get("props", ()):
        if kind == "ledger":
            ledger(f, c, (x, y), open_=a == 1)
        elif kind == "hook":
            hook_shape(f, c, (x, y), a)
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4])
        f.post(m, SMEAR[0])
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), SMEAR[1])
    if glint_at:
        tell_glint(f, glint_at[0], glint_at[1])
    return finish(f, flash=flash, rim_top=0.6, rim_side=0.45)


def finish(f, flash=False, rim_top=0.6, rim_side=0.45):
    return clean_rim(f.render(rim_key=RIM, flash=flash, rim_top=rim_top, rim_side=rim_side))


def teeth_row(f, c, H, jaw, face):
    """The grin: an Ink mouth with 2 px Candle teeth and 1 px gaps."""
    mouth = c.poly([H(1, 2), H(15, 1.2), H(14, 2.4 + jaw), H(2, 4.4 + jaw * 0.6)])
    f.over(mouth & face, "N1")
    for k in range(4):
        x, y = [round(v) for v in H(3 + k * 3, 1.6)]
        f.over(c.rect(x, y, x + 2, y + 2) & mouth, "N8")
    if jaw > 0.8:
        for k in range(3):
            x, y = [round(v) for v in H(4.5 + k * 3, 3.2 + jaw * 0.55)]
            f.over(c.rect(x, y, x + 2, y + 1) & mouth, "N7")


def tell_glint(f, x, y):
    """The rig's size-2 F3 glint on a Candle ring and an outer Ink ring."""
    core = {(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)} | {(2, 0), (-2, 0), (0, 2), (0, -2)}

    def grow(s):
        return s | {(a + ox, b + oy) for a, b in s for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1))}
    g1 = grow(core)
    g2 = grow(g1)
    g3 = grow(g2)
    for dx, dy in g3 - g2:
        f.px(x + dx, y + dy, "N1", post=True)
    for dx, dy in g2 - g1:
        f.px(x + dx, y + dy, "N8", post=True)
    glint(f, x, y, size=2)


def clean_rim(img, key=RIM):
    """Strips rim pixels from undersides and from the rear (left) side (see
    chip_golem.clean_rim)."""
    arr = np.array(img)
    rgb = pix.RGB[key]
    ink = pix.RGB["N1"]
    h, w, _ = arr.shape
    is_key = (arr[..., 3] == 255) & np.all(arr[..., :3] == rgb, axis=-1)
    inside = (arr[..., 3] == 255) & ~np.all(arr[..., :3] == ink, axis=-1)
    rows = np.where(inside.any(axis=1))[0]
    top = int(rows[0]) if len(rows) else 0
    for _ in range(2):
        changed = False
        for y, x in zip(*np.where(is_key)):
            below_out = y + 1 >= h or not inside[y + 1, x]
            above_in = y > 0 and inside[y - 1, x] and not is_key[y - 1, x]
            left_out = x == 0 or not inside[y, x - 1]
            top_facing = y == 0 or not inside[y - 1, x]
            if (below_out and above_in) or (left_out and not top_facing and y > top + 2):
                src = (y - 1, x) if (y > 0 and inside[y - 1, x] and not is_key[y - 1, x]) else (y, min(x + 1, w - 1))
                arr[y, x] = arr[src]
                is_key[y, x] = False
                changed = True
        if not changed:
            break
    # join diagonal rim steps into 2 px runs (a lone rim pixel whose only rim
    # neighbour is diagonal below also colours the inside pixel under it)
    for y, x in zip(*np.where(is_key)):
        if any(0 <= y + dy < h and 0 <= x + dx < w and is_key[y + dy, x + dx] for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            continue
        for dx in (1, -1):
            if y + 1 < h and 0 <= x + dx < w and is_key[y + 1, x + dx] and inside[y + 1, x] and not is_key[y + 1, x]:
                arr[y + 1, x] = arr[y, x]
                is_key[y + 1, x] = True
                break
    return Image.fromarray(arr, "RGBA")


def ground_offset(img):
    a = np.array(img)[..., 3]
    ys = np.where((a == 255).any(axis=1))[0]
    return max(0, SPEC["anchor"][1] - int(ys[-1]))


def frames():
    out = {}
    # idle: four poses: breath in, hook swings out, breath out, jaw works
    poses = [dict(by=0, sw=0.0, jaw=0.4, tilt=0, fin_lag=(0, 0)),
             dict(by=1, sw=1.0, jaw=0.8, tilt=2, fin_lag=(0, -1)),
             dict(by=1, sw=0.3, jaw=1.4, tilt=3, fin_lag=(0, 0)),
             dict(by=0, sw=-0.8, jaw=0.8, tilt=1, fin_lag=(1, 1))]
    idle = []
    for q in poses:
        sw = q.pop("sw")
        b = q["by"]
        idle.append(draw(dict(hand_f=(80, 52 + b), hook_top=(81 + sw * 1.5, 63 + b), hook_ang=90 - sw * 12,
                              hook_mirror=-1, hand_b=(55, 54 + b), **q)))
    out["idle"] = idle
    go = ground_offset(idle[0])
    gx, gy = SPEC["anchor"][0] + GLINT[0], SPEC["anchor"][1] + GLINT[1] - go
    # move: contacts (0, 3) down a pixel, passing (1, 4) up; the hook arm
    # swings against the front leg; the fin trails the bob by one frame
    cyc = [
        dict(by=1, feet=((52, 0), (74, 0)), sw=-1.0, tilt=3),
        dict(by=-1, feet=((58, 3), (70, 0)), sw=-0.4, tilt=0),
        dict(by=0, feet=((66, 4), (64, 0)), sw=0.4, tilt=1),
        dict(by=1, feet=((74, 0), (52, 0)), sw=1.0, tilt=3),
        dict(by=-1, feet=((70, 0), (58, 3)), sw=0.4, tilt=0),
        dict(by=0, feet=((64, 0), (66, 4)), sw=-0.4, tilt=1),
    ]
    mv = []
    sws = [q.pop("sw") for q in cyc]
    for i, q in enumerate(cyc):
        sw = sws[i]
        lag_sw = sws[i - 1]   # the hook follows where the hand was a frame ago
        prev = cyc[i - 1]["by"]
        lag = (1 if q["by"] > prev else -1 if q["by"] < prev else 0)
        trail = (sw - lag_sw) * 3.0   # hand moving forward: hook hangs back
        mv.append(draw(dict(lean=8, hand_f=(82 + sw * 3, 52 + q["by"]),
                            hook_top=(83 + lag_sw * 3.5 - (1 if trail > 0 else 0), 63 + q["by"]),
                            hook_ang=90 + trail * 6, hook_mirror=-1, hand_b=(55 - sw * 2.5, 54 + q["by"]), jaw=0.5,
                            fin_lag=(1, -lag), **q)))
    out["move"] = mv
    # windup: rears back, the hook swung up beside the head; the glint sits
    # exactly on anchor + params.glint
    w0 = dict(by=1, lean=0, hand_f=(76, 46), hook_top=(84, 50), hook_ang=40, jaw=1.0, feet=((54, 0), (72, 0)))
    w1 = dict(by=0, lean=-6, arm_back=True, hand_f=(60, 20), bend_f=1, hook_top=(70, 15), hook_ang=10, jaw=1.6,
              feet=((54, 0), (72, 0)), fin_lag=(1, 0))
    w2 = dict(by=0, lean=-8, arm_back=True, hand_f=(57, 17), bend_f=1, hook_top=(72, 14), hook_ang=30, jaw=2.0,
              feet=((54, 0), (72, 0)))
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_at=(gx, gy))]
    # attack: the hook whips over and forward; torso and head lunge 3 to 4 px
    # ahead of the hips, the back foot up on its toe; smear; recover
    a0 = dict(bx=1, lean=4, arm_back=True, hand_f=(74, 22), bend_f=1, hook_top=(84, 16), hook_ang=-30, jaw=2.0,
              feet=((54, 0), (74, 0)))
    a1 = dict(bx=6, lean=20, hand_f=(96, 48), hook_top=(108, 49), hook_ang=0, jaw=2.2, feet=((50, 2), (82, 0)),
              toe=(True, False), knees=(None, None), fin_lag=(-1, 0), tilt=4)
    a2 = dict(bx=6, lean=18, hand_f=(94, 50), hook_top=(106, 52), hook_ang=20, jaw=1.4, feet=((50, 2), (82, 0)),
              toe=(True, False), fin_lag=(-1, 1), tilt=3)
    a3 = dict(bx=3, lean=10, hand_f=(85, 52), hook_top=(89, 61), hook_ang=80, jaw=0.8, feet=((54, 0), (76, 0)),
              hook_mirror=-1)
    out["attack"] = [draw(a0), draw(a1, sm=((78, 44), 30, 23, 300, 30)), draw(a2), draw(a3)]
    out["hurt"] = [draw(dict(bx=-3, lean=-8, hand_f=(76, 48), hook_top=(80, 57), hook_ang=110, jaw=2.0, tilt=-8,
                             fin_lag=(2, 1))),
                   draw(dict(bx=-2, lean=-2, hand_f=(78, 50), hook_top=(80, 59), hook_ang=100, jaw=1.2, tilt=-4,
                             fin_lag=(1, 0)))]
    out["death"] = death()
    return out


def death():
    d = []
    d.append(draw(dict(bx=-3, lean=-10, hand_f=(74, 46), hook_top=(76, 55), hook_ang=120, jaw=2.4, tilt=-12,
                       fin_lag=(2, 1))))
    d.append(draw(dict(bx=-2, by=4, lean=2, hand_f=(78, 58), hook_top=(80, 67), hook_ang=90, jaw=2.0, tilt=6,
                       knees=((54, 70), (70, 70)), feet=((50, 0), (66, 0)), fin=0.9, dead=True)))
    d.append(draw(dict(bx=-1, by=10, lean=16, hand_f=(84, 70), hook_top=(88, 75), hook_ang=10, jaw=1.6, tilt=10,
                       knees=((56, 75), (68, 75)), feet=((46, 0), (60, 0)), box=False,
                       props=(("ledger", 40, 74, 0),), fin=0.8, dead=True)))
    for k in range(4):
        d.append(lying(k))
    return d


def lying(k):
    """Face down. 0: impact (body 1 px high, fin upright, hook in hand);
    1: settles flat; 2: the fin tips over towards his back; 3: the hook drops
    out of his hand onto the floor and the jaw falls slack."""
    f = pix.Frame(128, 80)
    c = f.c
    sink = 0 if k == 0 else 1
    ledger(f, c, (36, 74), open_=k >= 1)
    # legs trailing back
    f.add(c.capsule((50, 74), (30, 76), 3.4, 3.0), SUIT_REAR, rim=False)
    f.add(c.capsule((50, 72 + sink * 0.5), (34, 72.5 + sink * 0.5), 3.2, 2.8), TROUS, rim=False)
    f.add(c.poly([(24, 74), (29, 74), (29, 79), (24, 79)]), IRON, shadow=0, rim=False)
    # fin: upright, then tipping back onto the body
    fin_pts = [
        [(56, 67), (57, 54), (62, 57), (68, 66)],
        [(56, 68), (57, 55), (62, 58), (68, 67)],
        [(56, 68), (49, 59), (55, 59), (66, 67)],
        [(56, 68), (47, 62), (53, 61), (66, 67)],
    ][k]
    f.add(c.poly(fin_pts), SKIN)
    body = c.poly([(46, 70 + sink), (56, 66 + sink), (72, 66 + sink), (80, 69 + sink), (80, 77), (46, 77)])
    f.add(body, SUIT)
    # head on the floor, snout forward
    hx, hy = 88, 70 + sink

    def H(x, y):
        return (hx + x, hy + y)
    skull = c.poly([H(-9, -1), H(-6, -7), H(2, -9), H(10, -6), H(17, -2), H(20, 1), H(17, 2), H(-8, 3)])
    f.add(skull, SKIN)
    under = c.poly([H(-7, 3), H(16, 2), H(12, 6), H(-5, 7)])
    f.add(under, BONE)
    teeth_row(f, c, H, 0.6 + (0.8 if k == 3 else 0), skull | under)
    for j in range(2):
        f.over(c.rect(hx - 4 + j * 3, hy - 4, hx - 3 + j * 3, hy - 1), "C2")
    f.over(c.rect(hx + 7, hy - 4, hx + 9, hy - 3), "N1")
    # arm flung forward; the hook in the hand, then dropped clear of it
    f.add(c.capsule((76, 73), (100, 76), 3.2, 2.8), SUIT)
    f.add(c.ellipse(102, 76, 2.6, 2.2), SKIN, shadow=0)
    if k < 3:
        chain(f, c, (103, 75), (106, 72))
        hook_shape(f, c, (107, 71), 10)
    else:
        hook_shape(f, c, (110, 76), -4, mirror=-1)
    return finish(f, rim_top=0.9, rim_side=0.6)
