"""Chip Stack (chip_golem; Act 3 normal, about 56 px; veteran pool).

A golem built from casino chips: three offset chip columns (a short rear
stack, a tall middle stack that is the hunched back, a front stack carrying
the head pushed forward), standing on a hip chip and two short leg stacks.
Every chip is a flat disc seen edge-on: a lit top row, a mid row that runs
the full width, a dark underside row, the two end corners of the top and
bottom rows clipped so each chip is a capsule and the outline steps once per
chip. Edge inserts are 2 x 2 spots at fixed positions in each column, so the
spots line up up the stack instead of alternating like mortar. Every column
ends in a flat chip face (an ellipse with an inner ring). The arms are short
chains of chip segments (lit from the top, dark undersides), and the fists
are chip stacks, the front one a chip taller than the rear.

Round 3 (critics A and B, round 2):
- Chips, not bricks: capsule chips, aligned edge spots, three columns with
  bases 1 px apart, chip faces on every column top, per-chip outline steps.
- Shape: the stack leans 3 px forward (1 px every few chips), the tall
  middle stack is the hump and the head sits forward of it; front fist one
  chip taller; arms of chip segments, ending at thigh height (no floor drag);
  idle width about 53 px.
- Denominations: one Gold chip (F5 top, W5, W4 underside) in the hump, one
  Steel chip (C4, C3, C2) in the rear stack, a gilt dealer's button with a
  Steel diamond facet on the head. Lower chips are a ramp step darker.
- Animation: attack frame 1 is the apex, the overhead stack tipping forward;
  stacks lean as clean 1 px stair-steps of flat chips (no rotated bands);
  hurt knocks the head back 4 px, jolts the top chips off-axis and lifts the
  fists; the death shears the tower and spills it chip by chip into a heap.
- Tell: windup frame 4 glints on the top of the fists hoisted overhead at
  anchor + params.glint (0, -64), on a Candle and Ink ring.
Act 3 enemy: Velvet V6 rim on top-facing edges of the upper figure.
"""
import math

import numpy as np
from scipy import ndimage as ndi

import pix
from enemies.rig import glint, smear

SPEC = {"cell": (128, 80), "anchor": [64, 79], "tier": "normal", "ramp": "V", "prefix": "enemy_chip-golem",
        "ground": True}
GLINT = (0, -64)  # data/enemies.json chip_golem params.glint
W, H = 128, 80
RIM = "V6"
SMEAR = ("N7", "N8")   # body, leading edge: the Debt Collector's smear

# denomination: light top, mid, dark underside, edge spot, face, face ring, selective line
DEN = {
    "vel": ("V4", "V3", "V2", "N7", "V5", "V3", "V1"),
    "vel_low": ("V3", "V2", "V1", "N6", "V4", "V2", "V1"),
    "grey": ("N7", "N6", "N5", "V4", "N8", "N6", "N4"),
    "grey_low": ("N6", "N5", "N4", "V3", "N7", "N5", "N3"),
    "gold": ("F5", "W5", "W4", "N8", "F5", "W4", "W3"),
    "steel": ("C4", "C3", "C2", "N7", "C5", "C3", "C1"),
}
NO_RIM = {"F5", "W5", "W4", "W3", "F3", "C5", "C6", "N1"}

# columns: (group, x0, width, base chip top, denominations bottom to top, spot offsets)
COLS = [
    ("A", 46, 11, 61, ["vel_low", "grey_low", "vel_low", "vel", "steel", "vel", "grey", "vel"], (2, 7)),
    ("B", 56, 12, 62, ["vel_low", "vel_low", "grey_low", "vel", "gold", "vel", "grey", "vel", "vel",
                       "grey", "grey", "vel"], (2, 8)),
    ("C", 67, 12, 63, ["grey_low", "vel_low", "vel", "grey", "vel", "vel", "grey", "vel"], (2, 8)),
]
LEAN_Y0, LEAN_Y1 = 64, 24   # the lean grows from the hip (0) to the top (lean px)


# --------------------------------------------------------------------------- ops
def op(x, y, w, den, grp, h=3, spots=(), face=False, **kw):
    d = dict(x=int(x), y=int(y), w=int(w), den=den, grp=grp, h=h, spots=spots, face=face)
    d.update(kw)
    return d


def ldx(y, lean):
    """Forward shift of a chip whose top row is y, for a stack leaning `lean`
    px at its top: whole pixels only, so the lean is a clean stair-step."""
    t = (LEAN_Y0 - y) / float(LEAN_Y0 - LEAN_Y1)
    return int(math.floor(lean * max(t, 0.0) + 0.5))


def fist(x0, ytop, n, den, grp, w=10, tip=0.0):
    """A fist: n chips, top chip first at ytop; tip > 0 leans it forward
    (1 px per chip at tip 1)."""
    out = []
    for k in range(n):
        y = ytop + 3 * k
        dx = int(math.floor(tip * (n - 1 - k) + 0.5))
        out.append(op(x0 + dx, y, w, den, grp, spots=(2, w - 4), face=(k == 0)))
    return out


def arm(sh, hand, den, grp, w=5):
    """Chip segments (w x 4, dark underside) strung from the shoulder to the
    hand; drawn bottom first so each upper chip sits on the one below."""
    dist = math.hypot(hand[0] - sh[0], hand[1] - sh[1])
    n = max(2, int(round(dist / 4.0)))
    pts = [(sh[0] + (hand[0] - sh[0]) * k / n, sh[1] + (hand[1] - sh[1]) * k / n) for k in range(n + 1)]
    segs = [op(round(x - w / 2), round(y - 2), w, den, grp, h=4) for x, y in pts]
    segs.sort(key=lambda s: -s["y"])
    return segs


def body(p):
    """All the ops of a standing pose, back to front."""
    bx, by = p.get("bx", 0), p.get("by", 0)
    lean = p.get("lean", 3)
    jolt = p.get("jolt", {})
    td = p.get("top_dy", 0)
    ops = []
    tops = {}
    # rear arm and fist (behind everything)
    a_top = COLS[0][3] - 3 * (len(COLS[0][4]) - 1)
    sh_b = (52 + bx + ldx(a_top, lean), a_top + 4 + by)
    fb = p.get("fist_b", (40, 60))
    fb = (fb[0] + bx, fb[1] + by + p.get("fist_dy", 0))
    nb = p.get("nb", 2)
    if not p.get("fists_up"):
        ops += arm(sh_b, (fb[0] + 5, fb[1] - 1), "vel_low", "armb")
        ops += fist(fb[0], fb[1], nb, "grey_low", "fistb", w=9, tip=p.get("tip_b", 0))
    # legs (rear, front) and the hip chip
    feet = p.get("feet", ((49, 0, 0), (63, 0, 0)))
    for i, (fx, lift, fdx) in enumerate(feet):
        dens = ["grey_low", "vel_low", "vel_low", "grey_low"] if i == 0 else ["grey_low", "vel_low", "grey_low", "vel_low"]
        for k, den in enumerate(dens):
            y = 76 - 3 * k - lift + (by if k == 3 else 0)
            x = fx + bx + (fdx if k < 2 else int(fdx / 2)) - (1 if k == 0 else 0)
            ops.append(op(x, y, 10 + (2 if k == 0 else 0), den, "leg%d" % i, spots=(3,) if k else ()))
    # columns
    for gi, (g, x0, w, base, dens, spots) in enumerate(COLS):
        n = len(dens)
        for k, den in enumerate(dens):
            y0 = base - 3 * k
            jx, jy = jolt.get((g, k - n), (0, 0)) if k >= n - 2 else (0, 0)
            dy = by + (td if k >= n - 4 else 0)
            x = x0 + bx + ldx(y0, lean) + jx
            ops.append(op(x, y0 + dy + jy, w, den, g, spots=spots, face=(k == n - 1 and g != "C")))
            if k == n - 1:
                tops[g] = (x, y0 + dy + jy, w)
    # hip chip in front of the column bases
    ops.append(op(47 + bx + ldx(64, lean), 64 + by, 31, "grey_low", "hip", spots=(4, 14, 24)))
    # head on the front column
    cx, cy, cw = tops["C"]
    hdx, hdy = p.get("head", (0, 0))
    hx, hy = cx + 3 + hdx, cy - 3 + hdy
    head = [op(hx, hy, 13, "grey_low", "head", spots=(2, 9)),
            op(hx + 1, hy - 3, 13, "grey", "head", visor=True, dead=p.get("dead", False)),
            op(hx + 3 + p.get("cap_dx", 0), hy - 6, 9, "gold", "cap", face=True, diamond=True)]
    for o in head[2:]:
        o["spots"] = ()
    # front arm and fist
    c_top = tops["C"]
    sh_f = (c_top[0] + c_top[2] - 2, c_top[1] + 5)
    ff = p.get("fist_f", (82, 58))
    ff = (ff[0] + bx, ff[1] + by + p.get("fist_dy", 0))
    nf = p.get("nf", 3)
    front = []
    if p.get("fists_up"):
        # the whole fist stack hoisted overhead: rear fist chips under the front fist's
        fx, fy = p["fists_up"]
        tip = p.get("tip", 0.0)
        stack = fist(fx, fy, nf + nb, "grey", "fistf", w=11, tip=tip)
        for s in stack[nf:]:
            s["den"] = "grey_low"
        bot = stack[-1]
        ops += arm(sh_b, (bot["x"] + 3, bot["y"] + 3), "vel_low", "armb")
        front += arm(sh_f, (bot["x"] + 7, bot["y"] + 3), "vel", "armf")
        front += stack
    else:
        front += arm(sh_f, (ff[0] + 5, ff[1] - 1), "vel", "armf")
        front += fist(ff[0], ff[1], nf, "grey", "fistf", tip=p.get("tip_f", 0))
    if p.get("head_front"):
        ops += front + head
    else:
        ops += head + front
    return ops


# --------------------------------------------------------------------------- render
def paint(ops):
    key = np.full((H, W), "", dtype=object)
    own = np.full((H, W), -1, int)
    line = {}
    order = {}

    def put(x, y, k, gi):
        if 0 <= x < W and 0 <= y < H:
            key[y, x] = k
            own[y, x] = gi
    for o in ops:
        g = o["grp"]
        if g not in order:
            order[g] = len(order)
        gi = order[g]
        lt, md, dk, sp, fc, rg, ln = DEN[o["den"]]
        line[gi] = line.get(gi, {})
        x0, y0, w, h = o["x"], o["y"], o["w"], o["h"]
        for r in range(h):
            # top corners clipped: the chip reads as a disc and the outline
            # steps in once per chip (a 1 px notch at every seam)
            clip = 1 if r == 0 or (r == h - 1 and o.get("round")) else 0
            col = lt if r == 0 else dk if r == h - 1 else md
            for x in range(x0 + clip, x0 + w - clip):
                put(x, y0 + r, col, gi)
                line[gi][(x, y0 + r)] = ln
        for s in o["spots"]:
            for dx in (0, 1):
                xx = x0 + s + dx
                if x0 + 1 <= xx < x0 + w - 1:
                    put(xx, y0 + 1, sp, gi)
        if o.get("visor"):
            yv = y0 + 1
            for x in range(x0 + 2, x0 + w - 1):
                put(x, yv, "N1", gi)
            for x in (x0 + 5, x0 + 6, x0 + 8, x0 + 9):
                put(x, yv, "N4" if o.get("dead") else "F3", gi)
        if o["face"]:
            # flat chip face: an ellipse two rows deep with an inner ring
            fa, fb = y0 - 2, y0 - 1
            if w < 10:
                fa = fb   # a small chip (the button): a one-row face
            for x in range(x0 + 2, x0 + w - 2):
                put(x, fa, fc, gi)
            for x in range(x0 + 1, x0 + w - 1):
                put(x, fb, fc, gi)
            if w >= 10:
                put(x0 + 3, fa, rg, gi)
                put(x0 + w - 4, fa, rg, gi)
                for x in range(x0 + 3, x0 + w - 3):
                    put(x, fb, rg, gi)
            for x in range(x0 + 1, x0 + w - 1):
                line[gi][(x, fa)] = ln
                line[gi][(x, fb)] = ln
        if o.get("diamond"):
            # the Act 3 diamond facet, cut into the button's edge
            cx = x0 + w // 2
            for (x, y, k) in ((cx - 1, y0, "C6"), (cx, y0, "C5"),
                              (cx - 2, y0 + 1, "C5"), (cx - 1, y0 + 1, "C6"), (cx, y0 + 1, "C5"), (cx + 1, y0 + 1, "C4"),
                              (cx - 1, y0 + 2, "C4"), (cx, y0 + 2, "C3")):
                put(x, y, k, gi)
    # pinholes where the clipped chip corners of two columns meet: seam tone
    holes = ndi.binary_fill_holes(key != "") & (key == "")
    for y, x in zip(*np.where(holes)):
        key[y, x] = "V1"
        own[y, x] = max(own[max(y - 1, 0), x], own[min(y + 1, H - 1), x], 0)
    # selective line: a pixel touching a later (front) group takes its own line tone
    out = key.copy()
    for y in range(H):
        for x in range(W):
            gi = own[y, x]
            if gi < 0 or key[y, x] in ("N1", "F3"):
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < W and 0 <= yy < H and own[yy, xx] > gi:
                    out[y, x] = line[gi].get((x, y), out[y, x])
                    break
    return out


def rim(key, frac=0.5):
    fig = key != ""
    ys = np.where(fig.any(axis=1))[0]
    if not len(ys):
        return key
    top, bot = ys[0], ys[-1]
    lim = top + (bot - top) * frac
    r = np.zeros_like(fig)
    for y in range(H):
        if y > lim:
            break
        for x in range(W):
            if fig[y, x] and (y == 0 or not fig[y - 1, x]) and key[y, x] not in NO_RIM:
                r[y, x] = True
    # keep runs of 2 or more only
    keep = r.copy()
    for y, x in zip(*np.where(r)):
        if not ((x > 0 and r[y, x - 1]) or (x < W - 1 and r[y, x + 1])):
            keep[y, x] = False
    out = key.copy()
    out[keep] = RIM
    return out


def render(ops, flash=False, glint_at=None, sm=None, dust=None, rim_frac=0.5):
    key = rim(paint(ops), rim_frac)
    f = pix.Frame(W, H)
    for k in set(key[key != ""].tolist()):
        f.over(key == k, k)
    c = f.c
    if sm:
        m = smear(c, sm[0], sm[1], sm[2], sm[3], sm[4]) & (key == "")
        f.post(m, SMEAR[0])
        f.post(m & ~c.ellipse(sm[0][0], sm[0][1], sm[1] - 2, sm[1] - 2), SMEAR[1])
    if dust:
        x0, w = dust
        for k, (dx, h) in enumerate(((-w, 2), (-w + 5, 4), (w - 6, 4), (w - 1, 2))):
            f.post(c.ellipse(x0 + dx, 77 - h / 2, 2.4, h / 2 + 0.6), "N5" if k % 2 else "N6")
    if glint_at:
        tell_glint(f, glint_at[0], glint_at[1])
    return f.render(rim_key=None, flash=flash)


def tell_glint(f, x, y):
    """The rig's size-2 F3 glint (Candle centre, Ink ring) on a Candle ring
    and an outer Ink ring, so it reads on the Pewter fist and on the room."""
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


def draw(p, **kw):
    return render(body(p), **kw)


def ground_offset(img):
    a = np.array(img)[..., 3]
    ys = np.where((a == 255).any(axis=1))[0]
    return max(0, SPEC["anchor"][1] - int(ys[-1]))


# --------------------------------------------------------------------------- frames
def frames():
    out = {}
    # idle: the chips settle in sequence: head, then the top chips, then the fists
    seq = [dict(), dict(head=(0, 1), cap_dx=1), dict(head=(0, 1), top_dy=1, fist_dy=1),
           dict(top_dy=1, fist_dy=1, cap_dx=-1)]
    idle = [draw(dict(**q)) for q in seq]
    out["idle"] = idle
    go = ground_offset(idle[0])
    gx, gy = SPEC["anchor"][0] + GLINT[0], SPEC["anchor"][1] + GLINT[1] - go
    # move: a heavy waddle; the stack rocks over the planted leg, the fists
    # swing against the legs and the top chips lag a frame
    cyc = [
        dict(lean=3, feet=((48, 0, -2), (64, 0, 1)), fist_f=(83, 55), fist_b=(40, 58)),
        dict(by=1, lean=4, feet=((49, 3, 1), (63, 0, 0)), fist_f=(82, 56), fist_b=(41, 59),
             jolt={("B", -1): (-1, 0)}),
        dict(by=-1, lean=3, feet=((51, 1, 2), (62, 0, 0)), fist_f=(80, 55), fist_b=(43, 57), head=(0, 1)),
        dict(lean=3, feet=((50, 0, 1), (62, 0, -2)), fist_f=(79, 55), fist_b=(43, 58)),
        dict(by=1, lean=2, feet=((49, 0, 0), (63, 3, 1)), fist_f=(80, 56), fist_b=(42, 59),
             jolt={("B", -1): (1, 0)}),
        dict(by=-1, lean=3, feet=((48, 0, 0), (65, 1, 2)), fist_f=(82, 55), fist_b=(40, 57), head=(0, 1)),
    ]
    out["move"] = [draw(q) for q in cyc]
    # windup: crouch, then the fists hauled overhead as one chip stack; the
    # head stays in front of the arms
    w0 = dict(by=2, lean=0, fist_f=(80, 44), fist_b=(46, 46), nf=3, head_front=True)
    w1 = dict(by=3, lean=-2, fists_up=(60, 22), nb=1, head_front=True, head=(1, 0))
    w2 = dict(by=4, lean=-4, fists_up=(59, 17), nb=1, head_front=True, head=(1, 0))
    top = body(w2)
    fy = min(o["y"] for o in top if o["grp"] == "fistf")
    w2 = dict(w2, fists_up=(gx - 5, w2["fists_up"][1] + (gy + 3 - fy)))
    out["windup"] = [draw(w0, flash=True), draw(w1, flash=True), draw(w2), draw(w2, glint_at=(gx, gy))]
    # attack: 0 the apex, the hoisted stack tipping forward past the windup;
    # 1 down-smear and impact; 2 chips jump; 3 recover
    a0 = dict(by=1, lean=2, fists_up=(gx - 2, gy + 5), nb=1, tip=1.0, head_front=True, head=(1, 0))
    a1 = dict(by=2, lean=11, fist_f=(91, 70), fist_b=(81, 73), nf=3, head=(3, 1), tip_f=0, feet=((48, 0, -1), (64, 0, 1)))
    a2 = dict(by=2, lean=10, fist_f=(91, 70), fist_b=(81, 73), head=(3, 2), feet=((48, 0, -1), (64, 0, 1)),
              jolt={("B", -1): (2, -2), ("C", -1): (1, 0)})
    a3 = dict(by=1, lean=4, fist_f=(85, 60), fist_b=(66, 64), head=(1, 1))
    att = [draw(a0), draw(a1, sm=((84, 44), 32, 24, 290, 50), dust=(101, 13)),
           render(body(a2) + loose([(110, 60, "grey"), (80, 58, "vel")]), dust=(101, 16)),
           render(body(a3) + loose([(112, 76, "grey"), (100, 76, "vel")]))]
    out["attack"] = att
    # hurt: knocked back; head 4 px back, top chips jolted, fists lifted
    h0 = dict(bx=-2, lean=-3, head=(-4, -1), fist_f=(80, 49), fist_b=(39, 52),
              jolt={("B", -1): (-3, -1), ("B", -2): (-1, 0), ("A", -1): (-2, -1), ("C", -1): (-1, 0)})
    h1 = dict(bx=-1, lean=0, head=(-2, 0), fist_f=(81, 53), fist_b=(40, 56), jolt={("B", -1): (-1, 0)})
    out["hurt"] = [draw(h0), draw(h1)]
    out["death"] = death()
    return out


def loose(spec):
    """Single loose chips (8 x 3, outlined) thrown off a slam or a fall."""
    return [op(x, y, 8, den, "loose%d" % i) for i, (x, y, den) in enumerate(spec)]


def death():
    out = []
    out.append(draw(dict(bx=-3, lean=-4, head=(-5, -1), fist_f=(78, 47), fist_b=(38, 50),
                         jolt={("B", -1): (-4, -1), ("B", -2): (-2, 0), ("A", -1): (-2, -1)})))
    out.append(draw(dict(bx=1, by=1, lean=6, head=(2, 1), fist_f=(90, 64), fist_b=(60, 66), dead=True,
                         jolt={("B", -1): (2, 0)})))
    # the tower shears forward over the front foot and spills into a heap
    base = body(dict(lean=6, dead=True, fist_f=(90, 64), fist_b=(60, 66)))
    chips = [o for o in base]
    # heap: three rows on the floor in front of the feet, widest chips at the bottom
    order = sorted(range(len(chips)), key=lambda i: (-chips[i]["w"], chips[i]["y"]))
    # rows overlap by one pixel row, so the heap reads as a pile, not a wall
    rows = [(76, 26, 110), (74, 30, 106), (72, 36, 100), (70, 42, 94), (68, 48, 88), (66, 54, 82), (64, 58, 78),
            (62, 62, 74)]
    rest = {}
    ri, cx = 0, rows[0][1]
    for i in order:
        o = chips[i]
        if o["grp"] == "cap":
            continue
        y, xa, xb = rows[ri]
        if cx + o["w"] > xb:
            if ri + 1 < len(rows):
                ri += 1
                y, xa, xb = rows[ri]
                cx = xa
            else:
                cx = rows[1][1] + (i * 7) % 60   # buried in the pile
                y = 74
        rest[i] = (cx, y)
        cx += o["w"] - 2
    sched = [(14, 0.0), (22, 0.35), (0, 0.75), (0, 1.0), (0, 1.0)]
    top_row = rows[-1][0]
    caps = [(96, 30), (104, 40), (92, 50), (76, top_row - 9), (72, top_row - 3)]
    for fi, (shear, spill) in enumerate(sched):
        ops = []
        for i, o in enumerate(chips):
            if o["grp"] == "cap":
                continue
            h = (78 - o["y"]) / 54.0
            x = o["x"] + int(round(shear * h * h * 1.6))
            y = o["y"] + int(round(shear * h * 0.5))
            t = min(1.0, max(0.0, spill * (0.4 + h * 1.2)))
            rx, ry = rest[i]
            x = round(x + (rx - x) * t)
            y = round(y + (ry - y) * t - (math.sin(t * math.pi) * (2 + (i % 3) * 2) if 0.05 < t < 0.95 else 0))
            n = dict(o, x=x, y=min(y, 76), face=o["face"] and t < 0.5, dead=True, h=3)
            if t > 0.5:
                n["visor"] = False
            n["grp"] = "p%d" % i
            ops.append(n)
        ops.sort(key=lambda o: -o["y"])
        if 1 <= fi <= 2:
            ops += loose([(108, 50, "grey"), (24, 58, "vel")] if fi == 1 else [(114, 66, "grey"), (20, 70, "vel")])
        bx_, by_ = caps[fi]
        ops.append(op(bx_, by_, 8, "gold", "cap", face=True, diamond=True))
        out.append(render(ops, rim_frac=0.9))
    return out
