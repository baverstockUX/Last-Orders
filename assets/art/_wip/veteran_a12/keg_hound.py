"""Keg Hound (Act 1 normal, Veteran Nights; about 27 px high, 50 px long).

A cellar mastiff kept to guard the casks: a deep barrel chest, a heavy
black-masked head, a mangy oak-brown coat with two Cellar Mould patches
(shoulder and haunch), a docked tail, and round its neck a brass cask hoop
for a collar with a brass spigot at the throat that still drips ale. The
brass hoop and the tap sticking out of the throat line are its dominant
trait (art bible 3: one oversized feature).

Round 2 (critic-a12-r1-A/B): drawn in the round 1 coordinates and shrunk
by S = 0.8 about the anchor (63 x 34 px to about 50 x 27 px), fur lifted
one step (W3 mid, W4 lit, W2 shadow; far legs W1 so near and far legs
read as two planes), the iron collar replaced by a 5 px brass hoop and a
spigot that breaks the silhouette, idle reduced to ribcage and tail, the
run kept at one body silhouette, a bite smear of two jaw arcs, attack at
60/80/80/80 ms (the runtime scales it into the 0.12 s active window) and a
side-on slump for the death.

Tell (bite 0.4 s, bowl over 0.6 s): forequarters drop, hackles rise, the
head rears with the jaws gaping; the glint sits on the upper jaw at
params.glint [18, -30], clear of the eye.

Round 3 (critic-a12-r2-A/B): the head is a hand-placed template (W4 skull
plane, W1 brow shelf, F3 eye in an N2 socket, drop ear, masked muzzle with
an N5 top plane, shut, panting and 3 px open jaws), tilted by column shear;
the collar is a 2 px W5/W4/W2 ring square to the neck with a 3 x 4 tap
(1 px Gold F5) hanging off the throat; a breathing idle (about 300 px a
step); a reaching gallop with a 2 px body stretch; a 10 px plus bite
crescent (N8, N7 tail).
"""
import math

import numpy as np

import pix
from enemies.rig import ik, glint
from a12util import ScaledFrame, finish, arc_mask, tpl, stamp

W, H = 96, 48
AX, AY = 48, 47
S = 0.8
D = (48, 55)  # drawing coordinates of the anchor (round 1 layout)
SPEC = {
    "cell": (W, H), "anchor": [AX, AY], "ramp": "M", "rim": "N7", "act": 1, "prefix": "enemy_keg-hound",
    "glint": [18, -30],
    "timing": {
        "idle": [150] * 4, "move": [80] * 6, "windup": [40, 60, 60, 240],
        "attack": [60, 80, 80, 80], "hurt": [80, 80], "death": [80] * 6 + [400],
    },
}
GX, GY = AX + SPEC["glint"][0], AY + SPEC["glint"][1]

FUR = pix.Mat(["W2", "W3", "W4"], line="W1", light=0.3, shadow=0.28, hl=False)
FAR = pix.Mat(["N2", "W1", "W2"], line="N2", light=0.25, shadow=0.2, hl=False)
MASK = pix.Mat(["N2", "N3", "N4", "N5"], line="N2", light=0.3, shadow=0.25)
# the skull: a broad W4 top plane, W3 sides, W2 under the jaw line
HEAD = pix.Mat(["W2", "W3", "W4"], line="W1", light=0.45, shadow=0.22, hl=False)
# round 3: the collar is a brass ring (W5 lit face, W4 mid, W2 underside);
# Gold F5 is kept for a single specular pixel on the tap
HOOP = pix.Mat(["W2", "W4", "W5"], line="W2", light=0.4, shadow=0.3, side=False, hl=False)
TAP = pix.Mat(["W3", "W5", "F5", "F6"], line="W2", light=0.4, shadow=0.3, side=False)
RIM = "N7"
GROUND = 54.6  # paw soles, drawing coordinates

# the spigot tap, pixel offsets from the ring's throat point (x forward,
# y down): a 3 x 2 barrel, a 2 px nozzle turned down at the front, and a
# 2 px handle standing up off the barrel; 1 px of Gold F5 as its specular
TAP_PX = {(0, 0): "W5", (1, 0): "F5", (2, 0): "W5",
          (0, 1): "W2", (1, 1): "W4", (2, 1): "W4",
          (2, 2): "W4", (2, 3): "W2",
          (1, -1): "W4", (1, -2): "W5"}


HEAD_KEY = {"4": "W4", "3": "W3", "2": "W2", "1": "W1", "R": "N7", "E": "W2", "e": "F3", "s": "N2",
            "h": "N5", "n": "N4", "m": "N3", "k": "N2", "o": "N1", "r": "F1", "t": "N7"}
_TOP = [
    "....RRRRR.....",
    "..RR44444R....",
    ".R444444444...",
    "E1344444444hR.",
    "EE33111144hhh.",
    "EE3sees1nnhhhR",
    "E2333ss1nnnnno",
    ".23333kmnnnnnm",
    ".223333kmmmmmm",
]
HEAD_PANT = _TOP + ["..22233krrrrt.", "...2222kmmmmm.", "....222kkkkk.."]
HEAD_SHUT = _TOP + ["..22233kkmmmm.", "...2222kmmmm..", "....222kkkk..."]
# jaws wide: a 3 px F1 gap, a fang down from the upper jaw, one up from the lower
HEAD_OPEN = _TOP + ["..22233krrrrrt", "...2222krrrrr.", "....222krrrr..", "....22kmmmmt..", ".....2kkkkk..."]


class _Raw:
    """Lets rig.glint write in pixel coordinates on a ScaledFrame."""

    def __init__(self, f):
        self.px = f.pp


def frame():
    return ScaledFrame(W, H, S, (AX, AY), D)


def leg_front(c, sh, paw, a=8.0, b=8.5, r=(3.6, 2.9, 2.5)):
    el = ik(sh, (paw[0], paw[1] - 2), a, b, bend=1)
    m = c.capsule(sh, el, r[0], r[1]) | c.capsule(el, (paw[0], paw[1] - 2), r[1], r[2])
    m |= c.ellipse(paw[0] + 1.2, paw[1] - 1.3, 3.1, 1.9)
    return m


def leg_hind(c, hip, paw, a=8.5, b=7.0, r=(4.8, 3.0, 2.5)):
    hock = (paw[0] - 2.5, paw[1] - 6.5)
    knee = ik(hip, hock, a, b, bend=-1)
    m = c.capsule(hip, knee, r[0], r[1]) | c.capsule(knee, hock, r[1], 2.5) | c.capsule(hock, (paw[0], paw[1] - 1.5), 2.5, r[2])
    m |= c.ellipse(paw[0] + 1.2, paw[1] - 1.3, 3.1, 1.9)
    return m


def ring(f, c, n0, n1, t=0.42, tap=True, drip=None):
    """The brass collar: a 2 px band hand-placed round the neck, square to
    the neck line, from 1 px above the nape to 1 px below the throat (W5
    lit face over the top third, W4 mid, W2 underside, a W1 shadow line on
    the fur behind it); the spigot tap hangs off its throat end, forward and
    down, out in the silhouette."""
    ux, uy = n1[0] - n0[0], n1[1] - n0[1]
    L = math.hypot(ux, uy) or 1.0
    ux, uy = ux / L, uy / L
    cx, cy = n0[0] + ux * L * t, n0[1] + uy * L * t
    neck = c.capsule(n0, n1, 7.0, 6.0)
    q = f.to_px(cx, cy)
    nx, ny = -uy, ux  # square to the neck, pointing down
    if ny < 0:
        nx, ny = -nx, -ny
    step = (1, 0) if abs(ux) >= abs(uy) else (0, -1)  # the band's second pixel, toward the head
    pts = []
    s = 0.0
    while s > -12:  # up to the nape
        x, y = int(round(q[0] + nx * s)), int(round(q[1] + ny * s))
        if not (0 <= y < H and 0 <= x < W and neck[y, x]):
            pts.insert(0, (x, y))
            break
        if (x, y) not in pts:
            pts.insert(0, (x, y))
        s -= 0.5
    s = 0.5
    while s < 12:  # down to the throat
        x, y = int(round(q[0] + nx * s)), int(round(q[1] + ny * s))
        if (x, y) not in pts:
            pts.append((x, y))
        if not (0 <= y < H and 0 <= x < W and neck[y, x]):
            break
        s += 0.5
    n = len(pts)
    for i, (x, y) in enumerate(pts):
        fr = i / max(n - 1, 1)
        back, front = ("W4", "W5") if fr < 0.75 else ("W2", "W4") if i < n - 1 else ("W2", "W2")
        if 0 < i < n - 1:
            f.pp(x - step[0], y - step[1], "W1")
            f.pp(x + 2 * step[0], y + 2 * step[1], "W1")
    for i, (x, y) in enumerate(pts):
        fr = i / max(n - 1, 1)
        back, front = ("W4", "W5") if fr < 0.75 else ("W2", "W4") if i < n - 1 else ("W2", "W2")
        f.pp(x, y, back)
        f.pp(x + step[0], y + step[1], front)
    bottom = pts[-1]
    if not tap:
        return
    # a W1 line round the tap so it reads as a separate brass object even
    # where it overlaps the chest
    for (dx, dy) in TAP_PX:
        for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (dx + ox, dy + oy) not in TAP_PX:
                f.pp(bottom[0] + 2 + dx + ox, bottom[1] - 1 + dy + oy, "W1")
    for (dx, dy), k in TAP_PX.items():
        f.pp(bottom[0] + 2 + dx, bottom[1] - 1 + dy, k)
    if drip is not None and drip >= 0:
        f.pp(bottom[0] + 4, bottom[1] + 4 + drip, "W5", post=True)
        if drip < 2:
            f.pp(bottom[0] + 4, bottom[1] + 5 + drip, "W4", post=True)


def draw(p, flash=False, glint_on=False, smear_on=False, drip=None):
    f = frame()
    c = f.c
    bx, by, lean = p.get("bx", 0) / S, p.get("by", 0) / S, p.get("lean", 0)
    st = p.get("st", 0) / S  # gallop stretch: forequarters forward, hindquarters back
    piv = (46 + bx, 40 + by)

    def B(pt, k=0.0):
        return pix.rot((pt[0] + bx + k * st, pt[1] + by), piv, lean)

    fy = lambda q: (q[0] + bx * p.get("feet_follow", 0), min(q[1], GROUND))  # noqa: E731
    # far legs (behind the body): one step darker, a separate plane
    f.add(leg_hind(c, B((33, 40), -1), fy(p["hb"])), FAR, shadow=0)
    f.add(leg_front(c, B((58, 41), 1), fy(p["fb"])), FAR, shadow=0)
    # tail: docked stub, raised; it ticks through the idle
    ta = math.radians(p.get("tail", -50))
    t0 = B((24, 34), -1)
    tl = p.get("tail_len", 7.0)
    f.add(c.capsule(t0, (t0[0] - 3.0 + 1.5 * math.cos(ta), t0[1] + tl * math.sin(ta)), 2.6, 1.9), FUR, shadow=0)
    # body: haunch, tucked waist, barrel chest
    hip_m = c.ellipse(*B((32, 38), -1), 9.0, 7.5)
    waist = c.poly([B((32, 31), -1), B((54, 30), 1), B((56, 44), 1), B((44, 42)), B((34, 45), -1)])
    q = B((53.5, 39.5), 1)
    chest = c.ellipse(q[0], q[1], 10.6, 9.0, rot=-8 - lean)
    hack = p.get("hackles", 0)
    if hack:
        waist |= c.poly([B((38, 31)), B((42, 31 - hack)), B((46, 30.5)), B((50, 30 - hack), 1), B((54, 31), 1)])
    body_m = hip_m | waist | chest
    f.add(body_m, FUR, rim="all")
    # near legs
    f.add(leg_hind(c, B((35, 41), -1), fy(p["hf"])), FUR, shadow=1)
    f.add(leg_front(c, B((56, 42), 1), fy(p["ff"]), r=(4.0, 3.1, 2.7)), FUR, shadow=1)
    # Cellar Mould mange: two fixed patches (haunch, shoulder), lit pixel on top
    mange = c.empty()
    for (x, y, rx, ry, k) in ((31, 34.5, 3.0, 1.9, -1), (49, 32.5, 2.8, 1.9, 1)):
        qq = B((x, y), k)
        mange |= c.ellipse(qq[0], qq[1], rx, ry)
    mange &= body_m
    f.over(mange, "M3")
    hi = mange & ~np.roll(mange, 1, axis=0)
    f.over(hi, "M4")
    # neck and head
    hx, hy = p.get("head", (70, 30))
    ha = p.get("hang", 0)  # head tilt: negative raises the muzzle
    hx, hy = hx + bx + st, hy + by
    n0, n1 = B((58, 34), 1), (hx - 3, hy + 2)
    neck = c.capsule(n0, n1, 7.0, 6.0)
    f.add(neck, FUR, shadow=0, rim="all")
    ring(f, c, n0, n1, t=p.get("ring_t", 0.3), tap=p.get("tap", True), drip=drip)

    # the head: a hand-placed template (skull W4 top plane, W3 sides, W2
    # under the jaw line, W1 brow shelf over an F3 eye in an N2 socket, the
    # drop ear behind the skull, the black mask on the muzzle with an N5 top
    # plane); tilted by shearing the columns, so the 1 px features survive
    jaw = p.get("jaw", 0.0)
    rows = HEAD_SHUT if jaw < 0.2 else (HEAD_PANT if jaw < 0.7 else HEAD_OPEN)
    t = tpl(rows, HEAD_KEY)
    if p.get("eye_shut"):
        t = {q: ("W1" if k == "F3" else k) for q, k in t.items()}
    k = max(-0.6, min(0.6, -ha / 60.0))
    t = {(x, y - int(math.floor((x - 2) * k))): v for (x, y), v in t.items()}
    hp = f.to_px(hx, hy)
    ox, oy = hp[0] - 6, hp[1] - 6
    stamp(f, t, ox, oy)
    if smear_on:
        # the bite smear: a crescent of at least 10 px swept from above the
        # nose down past the lower jaw, 2 px thick at its widest, N8 with N7
        # at the trailing end
        pc = pix.Canvas(W, H)
        hinge = (ox + 7.0, oy + 8.5)
        a0, a1 = -80.0, 70.0
        m = arc_mask(pc, hinge, 10.5, a0 % 360, a1 % 360, 1.0, 2.6)
        ang = np.degrees(np.arctan2(pc.Y - hinge[1], pc.X - hinge[0]))
        tt = ((ang - a0) % 360) / (a1 - a0)
        f.post(m, "N8")
        f.post(m & (tt < 0.3), "N7")
    if glint_on:
        glint(_Raw(f), GX, GY, size=2)
    return finish(f.render(rim_key=RIM, flash=flash, rim_top=0.5, rim_side=0.3), "W1", flash=flash)


STAND = dict(hb=(32, 54), fb=(62, 54), hf=(37, 54), ff=(58, 54), head=(70, 30))


def P(**kw):
    d = dict(STAND)
    d.update(kw)
    return d


def frames():
    out = {}
    # idle: a breathing cycle. The chest and back rise 1 px on frames 1 and
    # 2 (legs stay planted), the head bobs a frame behind, the jowl drops as
    # it pants, the stub tail ticks up and back; ale drips off the tap
    out["idle"] = [draw(P(jaw=0.3, by=0, head=(70, 30), tail=-45, drip=0)),
                   draw(P(jaw=0.4, by=-0.5, head=(70, 29.4), tail=-62, drip=1)),
                   draw(P(jaw=0.55, by=-1, head=(70.6, 28.6), tail=-75, tail_len=8.0, drip=2)),
                   draw(P(jaw=0.45, by=-0.5, head=(70.4, 29.6), tail=-58, drip=3))]
    # move: a reaching gallop. Gather (all four feet under), push (hind
    # drive back), full extension (forelegs right out in front, hind legs
    # right out behind, body stretched 2 px), flight (legs tucked, body up),
    # front landing, rear swing through
    g = [
        dict(by=1, lean=2, st=-1, hb=(42, 54), hf=(46, 54), fb=(50, 54), ff=(55, 54), tail=-38, head=(70, 31)),
        dict(by=0, lean=0, st=0, hb=(28, 54), hf=(31, 54), fb=(63, 50), ff=(69, 48), tail=-48, head=(70, 30)),
        dict(by=-1, lean=-2, st=2, hb=(17, 50), hf=(21, 52), fb=(74, 51), ff=(81, 50), tail=-60, head=(71, 29)),
        dict(by=-2, lean=-1, st=1, hb=(30, 48), hf=(34, 49), fb=(62, 47), ff=(66, 48), tail=-56, head=(70, 29)),
        dict(by=0, lean=2, st=0, hb=(35, 51), hf=(39, 50), fb=(66, 54), ff=(71, 54), tail=-46, head=(70, 31)),
        dict(by=1, lean=3, st=-1, hb=(39, 53), hf=(44, 54), fb=(58, 54), ff=(62, 54), tail=-40, head=(70, 32)),
    ]
    out["move"] = [draw(P(jaw=0.45, **q)) for q in g]
    # windup: forequarters drop, hackles up, the head rears, jaws gape
    w0 = P(by=1, lean=4, jaw=0.5, hackles=1, head=(69, 30))
    w1 = P(by=1, lean=6, jaw=0.85, hackles=2, head=(66, 26), hang=-30, ff=(60, 54), fb=(64, 54), tail=-70)
    w2 = P(by=1, lean=7, jaw=1.0, hackles=3, head=(65, 24), hang=-42, ff=(61, 54), fb=(65, 54), hb=(30, 54), hf=(35, 54), tail=-80, ear=-1)
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_on=True)]
    # attack: spring (jaws wide), snap (the jaw smear), bite shut, head-down
    # ram pose held for the bowl over charge
    a0 = P(bx=4, by=-1, lean=-5, jaw=1.0, head=(72, 29), hang=-10, hb=(30, 53), hf=(34, 54), fb=(74, 50), ff=(78, 49), tail=-60)
    a1 = P(bx=8, by=0, lean=-3, jaw=0.45, head=(74, 31), hang=4, hb=(37, 54), hf=(40, 54), fb=(76, 53), ff=(80, 54), tail=-50)
    a2 = P(bx=8, by=0, lean=1, jaw=0.0, head=(73, 33), hang=10, hb=(39, 54), hf=(43, 54), fb=(73, 54), ff=(77, 54), tail=-45)
    a3 = P(bx=5, by=1, lean=5, jaw=0.15, head=(71, 35), hang=20, hackles=2, hb=(34, 54), hf=(38, 53), fb=(66, 54), ff=(70, 54), tail=-35)
    out["attack"] = [draw(a0), draw(a1, smear_on=True), draw(a2), draw(a3)]
    # hurt: yelp, recoil back onto the haunches
    out["hurt"] = [draw(P(bx=-3, by=1, lean=-8, jaw=0.9, head=(67, 28), hang=-18, ff=(57, 53), tail=-15)),
                   draw(P(bx=-1, by=1, lean=-3, jaw=0.5, head=(69, 30), hang=-6, tail=-25))]
    # death: stagger, legs buckle, it sinks and slumps on its side (legs
    # folded under), the tap works loose and rolls clear
    d = [draw(P(bx=-2, lean=-10, jaw=1.0, head=(67, 27), hang=-26, ff=(58, 51), tail=-15)),
         draw(P(bx=-1, by=2, lean=-2, jaw=0.7, head=(68, 33), hang=12, hf=(37, 54), ff=(60, 54), fb=(63, 54), tail=0)),
         draw(P(bx=0, by=4, lean=3, jaw=0.5, head=(70, 38), hang=28, hb=(29, 54), hf=(39, 54), fb=(63, 54), ff=(66, 54), tail=10))]
    for k in range(4):
        d.append(slump(k))
    out["death"] = d
    return out


def slump(k):
    """Lying on its side, legs folded under, head down on the floor in front;
    the brass hoop stays on, the tap has come off and rolls a few px clear,
    a small ale puddle spreads under where it was (the held frame settles)."""
    f = frame()
    c = f.c
    s = min(k, 2) * 0.6
    # far legs: folded, only the paws show under the belly
    f.add(c.ellipse(60, 53.4, 4.0, 1.8) | c.ellipse(30, 53.4, 4.5, 1.8), FAR, shadow=0)
    body_m = c.ellipse(45, 47.5 + s, 15.5, 6.6) | c.ellipse(31, 48 + s, 8.5, 6.2) | c.ellipse(56, 47.5 + s, 8.5, 6.8)
    f.add(body_m, FUR)
    mange = (c.ellipse(32, 44 + s, 3.0, 1.9) | c.ellipse(50, 43 + s, 2.8, 1.9)) & body_m
    f.over(mange, "M3")
    f.over(mange & ~np.roll(mange, 1, axis=0), "M4")
    # near legs folded under: haunch over the tucked hind paw, foreleg bent
    f.add(c.ellipse(33, 49.5 + s, 6.5, 4.6), FUR, shadow=1)
    f.add(c.capsule((35, 52.5), (43, 53.0), 2.6, 2.2), FUR, shadow=0)
    f.add(c.capsule((57, 50 + s), (64, 53.0), 3.2, 2.4) | c.ellipse(66, 53.0, 2.8, 1.8), FUR, shadow=0)
    # tail flat on the floor
    f.add(c.capsule((22, 50 + s), (17, 53), 2.4, 1.8), FUR, shadow=0)
    # head down on the floor, jaw slack, eye shut (the same head template,
    # tipped muzzle-down)
    t = tpl(HEAD_PANT, HEAD_KEY)
    t = {q: ("W1" if v == "F3" else v) for q, v in t.items()}
    t = {(x, y - int(math.floor((x - 2) * -0.25))): v for (x, y), v in t.items()}
    hp = f.to_px(70, 47.0 + s * 0.5)
    stamp(f, t, hp[0] - 6, hp[1] - 6)
    # the hoop stays round the neck
    ring(f, c, (58, 47 + s * 0.5), (66, 46 + s * 0.5), t=0.5, tap=False)
    # the tap, loose on the floor, rolling clear and stopping
    tx = (82, 85, 87, 87)[k]
    q = f.to_px(tx, 54.6)
    lying = {(0, -2): "W5", (1, -2): "F5", (2, -2): "W5", (3, -2): "W4", (0, -1): "W4", (1, -1): "W4",
             (2, -1): "W2", (3, -1): "W2", (1, -3): "W5", (0, 0): "W2", (3, 0): "W2"}
    if k == 1:  # mid-roll: on its end
        lying = {(0, -3): "W5", (1, -3): "F5", (0, -2): "W4", (1, -2): "W4", (0, -1): "W4", (1, -1): "W2",
                 (2, -2): "W5", (0, 0): "W2", (1, 0): "W2"}
    stamp(f, lying, q[0], q[1] - 1)
    if k >= 1:
        q = f.to_px(72, 55)
        for i in range(2 + 2 * min(k, 2)):
            f.pp(q[0] + i, q[1], "W4", post=True)
    return finish(f.render(rim_key=RIM, rim_top=0.5, rim_side=0.3), "W1")
