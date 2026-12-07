"""Small helpers shared by the enemy modules."""
from __future__ import annotations

import math

import numpy as np

import pix


def ik(s, h, a, b, bend=1.0):
    """Two-bone IK: elbow for shoulder s, hand h, bone lengths a and b.
    bend +1 puts the elbow on the left of the s->h direction (screen)."""
    dx, dy = h[0] - s[0], h[1] - s[1]
    d = math.hypot(dx, dy)
    d = min(max(d, 1e-3), a + b - 1e-3)
    cos_a = (a * a + d * d - b * b) / (2 * a * d)
    cos_a = max(-1.0, min(1.0, cos_a))
    ang = math.atan2(dy, dx) - bend * math.acos(cos_a)
    return (s[0] + a * math.cos(ang), s[1] + a * math.sin(ang))


def add(p, q):
    return (p[0] + q[0], p[1] + q[1])


def smear(c: pix.Canvas, centre, r_out, r_in, a0, a1, offset=(0, 0)):
    """Crescent between two arcs (degrees, 0 = right, 90 = down)."""
    cx, cy = centre
    ang = np.degrees(np.arctan2(c.Y - cy, c.X - cx)) % 360
    d = np.hypot(c.X - cx, c.Y - cy)
    lo, hi = a0 % 360, a1 % 360
    inarc = (ang >= lo) & (ang <= hi) if lo <= hi else (ang >= lo) | (ang <= hi)
    # taper: inner radius grows towards the ends
    t = ((ang - lo) % 360) / max(((hi - lo) % 360), 1)
    taper = np.abs(t - 0.5) * 2
    rin = r_in + (r_out - r_in) * taper ** 2
    m = inarc & (d <= r_out) & (d >= rin)
    ic = np.hypot(c.X - cx - offset[0], c.Y - cy - offset[1])
    return m


def glint(f: pix.Frame, x, y, key="F3", size=1):
    """The tell glint (art bible 4.3), sized to the body: size 1 = a 5 px
    plus (normal enemies), 2 = a 3 x 3 core with 1 px arms (normal, larger),
    3 = a 5 x 5 plus with 2 px arms (elites), 4 = a 3 x 3 core with 2 px
    arms (bosses). A Candle hot pixel at the centre, an Ink ring round it so
    it reads on any background."""
    pts = set()
    if size == 1:
        pts = {(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)}
    elif size == 2:
        pts = {(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)} | {(2, 0), (-2, 0), (0, 2), (0, -2)}
    elif size == 3:
        pts = {(dx, 0) for dx in range(-2, 3)} | {(0, dy) for dy in range(-2, 3)} | {(1, 1), (-1, -1), (1, -1), (-1, 1)}
    else:
        pts = {(dx, dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)}
        pts |= {(dx, 0) for dx in (-3, -2, 2, 3)} | {(0, dy) for dy in (-3, -2, 2, 3)}
    ring = set()
    for (dx, dy) in pts:
        for ox, oy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (dx + ox, dy + oy)
            if q not in pts:
                ring.add(q)
    for dx, dy in ring:
        f.px(x + dx, y + dy, "N1", post=True)
    for dx, dy in pts:
        f.px(x + dx, y + dy, key, post=True)
    f.px(x, y, "N8", post=True)


def catmull(pts, step=1.5):
    """Smooth curve through pts (Catmull-Rom), sampled about every `step` px."""
    import math
    P = [pts[0]] + list(pts) + [pts[-1]]
    out = []
    for i in range(1, len(P) - 2):
        p0, p1, p2, p3 = P[i - 1], P[i], P[i + 1], P[i + 2]
        seg = math.hypot(p2[0] - p1[0], p2[1] - p1[1])
        n = max(2, int(seg / step))
        for k in range(n):
            t = k / n
            t2, t3 = t * t, t * t * t
            x = 0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = 0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            out.append((x, y))
    out.append(pts[-1])
    return out


def tube(c, pts, r0, r1, offset=0.0, scale=1.0):
    """Mask of a tapered tube along the smooth curve through pts. offset
    shifts it along the left normal (in units of the local radius)."""
    import math
    curve = catmull(pts)
    n = len(curve)
    m = c.empty()
    for i, (x, y) in enumerate(curve):
        t = i / max(n - 1, 1)
        r = (r0 + (r1 - r0) * t)
        j0, j1 = max(i - 1, 0), min(i + 1, n - 1)
        tx, ty = curve[j1][0] - curve[j0][0], curve[j1][1] - curve[j0][1]
        L = math.hypot(tx, ty) or 1
        nx, ny = -ty / L, tx / L
        cx, cy = x + nx * offset * r, y + ny * offset * r
        rr = max(r * scale, 0.6)
        m |= (c.X - cx) ** 2 + (c.Y - cy) ** 2 <= rr * rr
    return m, curve
