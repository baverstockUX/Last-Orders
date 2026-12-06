"""Choir Wisp (Act 2 normal, 20 px; art bible 3: floating teardrop with an
open mouth).

A drowned chorister's last note: a teardrop of cold light (Drowned Teal T3
to T6 with an Ice core on the crown), a wavering tail trailing behind, two
dark eye hollows with Ember pupils and a round singing mouth. Tell (0.7 s):
the mouth opens wide and a Candle-cored orb with an Ember rim gathers in it.
Cell 48 x 48; the anchor sits 14 px under the body centre, as the fallback
art and the orb muzzle (0, -12) expect.
"""
import math

import pix
from enemies.rig import tube, glint

SPEC = {"cell": (48, 48), "anchor": [24, 47], "tier": "normal", "ramp": "T", "prefix": "enemy_choir-wisp"}
GLOW = pix.Mat(["T4", "T5", "T6", "C6"], line="T3", light=0.34, shadow=0.26)
TAIL = pix.Mat(["T3", "T4", "T5", "T6"], line="T3", light=0.4, shadow=0.2, side=False)
RIM = "T6"
CY = 33  # body centre row (anchor row 47 minus 14)


def draw(dy=0, mouth=0.3, tail=0.0, tilt=0.0, scale=1.0, flash=False, orb=0.0, glint_on=False, burst=0, motes=None, body=True):
    f = pix.Frame(48, 48)
    c = f.c
    cx, cy = 25, CY + dy
    if body:
        # tail: trails back and down from the body, waving
        pts = [(cx - 2, cy + 3), (cx - 8, cy + 5 + 1.5 * math.sin(tail)), (cx - 13, cy + 4 + 2.5 * math.sin(tail + 1.2)),
               (cx - 18 - tilt, cy + 1 + 3 * math.sin(tail + 2.4))]
        t, _ = tube(c, pts, 4.2 * scale, 0.9)
        f.add(t, TAIL, shadow=0, line=False)
        # teardrop body: round head with the point tipping back
        head = c.ellipse(cx + tilt * 0.3, cy - 1, 7.5 * scale, 8.0 * scale)
        tip = c.poly([(cx - 4 * scale, cy - 6 * scale), (cx - 9 * scale - tilt, cy - 12 * scale), (cx + 1, cy - 8 * scale)])
        f.add(head | tip, GLOW, shadow=0)
        # face: eye hollows with Ember pupils, round mouth
        ex, ey = int(cx + 1 + tilt * 0.3), int(cy - 3)
        for x0 in (ex, ex + 4):
            f.over(c.rect(x0, ey, x0 + 2, ey + 3), "T1")
            f.px(x0 + 1, ey + 1, "F3")
        mr = 1.2 + 2.6 * mouth
        mouth_m = c.ellipse(cx + 3.5 + tilt * 0.3, cy + 3 + mouth, 1.6 + mouth * 1.4, mr)
        f.over(mouth_m, "T1")
        # Ice core glint on the crown
        f.over(c.ellipse(cx - 2, cy - 5, 2.2, 1.6), "N8")
    if orb > 0:
        r = 1.5 + 1.6 * orb
        o = c.ellipse(cx + 4, cy + 3, r, r)
        f.post(o & ~c.ellipse(cx + 4, cy + 3, r - 1, r - 1), "F3")
        f.post(c.ellipse(cx + 4, cy + 3, r - 1, r - 1), "N8")
    if burst:
        for k in range(8):
            a = k * math.pi / 4
            d = 5 + 3 * burst
            x, y = cx + 4 + math.cos(a) * d, cy + 3 + math.sin(a) * d
            f.post(c.rect(int(x), int(y), int(x) + 2, int(y) + 1 if k % 2 else int(y) + 2), "T6" if burst == 1 else "T5")
    for (x, y, k) in (motes or []):
        f.post(c.rect(x, y, x + 2, y + 2), k)
    if glint_on:
        glint(f, cx + 4, cy - 12)
    return f.render(rim_key=RIM, flash=flash, rim_top=0.55, rim_side=0.35)


def frames():
    out = {}
    out["idle"] = [draw(dy=d, mouth=m, tail=t) for d, m, t in ((0, 0.3, 0.0), (-1, 0.45, 1.6), (-1, 0.6, 3.1), (0, 0.45, 4.7))]
    out["move"] = [draw(dy=(0, -1, -1, 0, 1, 1)[k], mouth=0.3, tail=k * 1.05, tilt=3) for k in range(6)]
    out["windup"] = [draw(mouth=0.8, tail=0.5, flash=True), draw(dy=-1, mouth=1.0, tail=1.0, flash=True),
                     draw(dy=-1, mouth=1.2, tail=1.5, orb=0.6), draw(dy=-1, mouth=1.2, tail=2.0, orb=1.0, glint_on=True)]
    out["attack"] = [draw(dy=1, mouth=1.3, tail=2.5, tilt=-2, burst=1), draw(dy=1, mouth=1.0, tail=3.0, tilt=-2, burst=2),
                     draw(dy=0, mouth=0.6, tail=3.5), draw(dy=0, mouth=0.4, tail=4.0)]
    out["hurt"] = [draw(dy=1, mouth=0.9, tail=0.0, tilt=-3, scale=0.9), draw(dy=0, mouth=0.6, tail=0.8, tilt=-1)]
    d = []
    d.append(draw(mouth=1.2, tail=1.0, scale=1.0))
    d.append(draw(dy=1, mouth=1.0, tail=1.6, scale=0.85, motes=[(14, 36, "T5"), (36, 26, "T6")]))
    d.append(draw(dy=2, mouth=0.8, tail=2.2, scale=0.7, motes=[(12, 34, "T5"), (37, 24, "T6"), (20, 20, "T5")]))
    d.append(draw(dy=3, mouth=0.6, tail=2.8, scale=0.55, motes=[(10, 33, "T4"), (38, 22, "T5"), (19, 17, "T6"), (31, 40, "T5")]))
    d.append(draw(body=False, motes=[(9, 31, "T4"), (39, 20, "T5"), (18, 15, "T5"), (31, 38, "T4"), (25, 33, "T6")]))
    d.append(draw(body=False, motes=[(8, 29, "T3"), (40, 18, "T4"), (17, 13, "T4"), (25, 31, "T5")]))
    d.append(draw(body=False, motes=[(24, 30, "T4")]))
    out["death"] = d
    return out
