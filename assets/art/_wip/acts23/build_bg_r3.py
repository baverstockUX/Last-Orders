#!/usr/bin/env python3
"""Round 3 parallax layers for Acts 2 and 3, drawn 1:1 on the pixel grid
(geo.py), in the same hand as Act 1's code-drawn masonry (a2r3/vault.py).

Why redrawn: both round 1 critics marked the quantised-painting layers down
on line, cleanliness and consistency (blotch textures, wobbly columns and
wheels, lumpy rims), Act 3 far failed the palette lock (9 Hearthlight pixels)
and its seam doubled the edge vault door, and Act 2 used Drowned Teal step 3
above the Dusk N4 value cap. Here every course, voussoir, rivet and coin is a
deliberate cluster lit from above, every shape repeats inside 640 px (most
inside 320 px), and nothing but light sources rises above the cap.

The compositions follow the wave 2 layers (raw/ previews, gens.log): Act 2
far a flooded colonnade under groin vaults; Act 2 mid an arcade of open
arches on columns with a sluice gate, hand wheel and falling water; Act 3
far vault doors behind coin hoards under chandeliers; Act 3 mid (kept from
wave 2, rebuilt by build_act3_mid below) the wheel of chance between drapes.

Run from the repo root: python3 assets/art/_wip/acts23/build_bg_r3.py [act3_far ...]
"""
from __future__ import annotations

import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, HERE)
import geo  # noqa: E402
from geo import Layer, W  # noqa: E402

OUT = os.path.join(ROOT, "assets", "art", "backgrounds")


# --------------------------------------------------------------------------- Act 3 far
def chandelier(L, cx, y_hang, chain_top=0):
    """Distant chandelier: a chain, a gilt stem and bowl (W1 with W2 lit
    tops), six arms curving up to candle cups on two tiers, N4 wax candles,
    Flame bases, Gold flames and Spark cores (light sources, exempt from the
    value cap)."""
    for y in range(chain_top, y_hang):
        on = (y - chain_top) % 4 < 2
        L.px(cx, y, "N3" if on else "N2")
        L.px(cx + 1, y, "N2" if on else "N1")
    # stem with two knops
    L.put(L.rect(cx - 1, y_hang, cx + 3, y_hang + 14), "W1")
    L.put(L.rect(cx, y_hang, cx + 1, y_hang + 14), "W2")
    for ky in (y_hang + 3, y_hang + 9):
        L.put(L.ellipse(cx + 1, ky, 3.2, 1.6), "W1")
        L.put(L.rect(cx - 2, ky - 1, cx + 4, ky), "W2")
    # bowl: a wide gilt dish, lit top, a drop finial under it
    by = y_hang + 18
    L.put(L.ellipse(cx + 1, by, 11, 3.6) & (L.Y >= by - 2), "W1")
    L.put(L.rect(cx - 10, by - 2, cx + 12, by - 1), "W2")
    L.put(L.poly([(cx - 3, by + 3), (cx + 5, by + 3), (cx + 1, by + 9)]), "W1")
    L.put(L.rect(cx, by + 3, cx + 2, by + 6), "W2")
    cups = []
    # arms: from the bowl rim, out and up (a quarter ellipse), 2 px thick
    for side in (-1, 1):
        for (reach, rise, x_off) in ((10, 8, 6), (19, 4, 9)):
            x0 = cx + 1 + side * x_off
            pts = []
            for t in np.linspace(0, 1, 40):
                a = t * math.pi / 2
                x = x0 + side * reach * math.sin(a)
                y = by - 1 + 3 * math.sin(a * 2) - rise * (1 - math.cos(a))
                pts.append((x, y))
            for (x, y) in pts:
                L.px(round(x), round(y), "W2")
                L.px(round(x), round(y) + 1, "W1")
            cups.append((int(round(pts[-1][0])), int(round(pts[-1][1])) - 1))
    cups.append((cx, y_hang - 1))
    for (x, y) in cups:
        L.put(L.rect(x - 1, y - 1, x + 2, y + 1), "W1")
        L.put(L.rect(x - 1, y - 1, x + 2, y), "W2")
        L.put(L.rect(x, y - 5, x + 1, y - 1), "N4")
        L.px(x, y - 6, "F4")
        L.px(x, y - 7, "F5")
        L.px(x, y - 8, "F6")
        L.px(x, y - 9, "F5")
    return cups


def vault_door(L, cx, cy, R):
    """Round vault door: riveted outer ring lit along its top arc, a recessed
    face with one concentric groove and a hub with six handle spokes."""
    dx = L.dxp(cx)
    dy = L.Y - cy
    d = np.hypot(dx, dy)
    th = np.arctan2(-dy, dx)  # 0 right, +pi/2 up
    # frame shadow round the door
    L.put(d < R + 3, "N1")
    outer = (d < R) & (d >= R - 9)
    L.put(outer, "N2")
    L.put(outer & (d >= R - 2) & (np.sin(th) > 0.15), "N3")
    L.put(outer & (d < R - 7), "N1")
    face = d < R - 9
    L.put(face, "V1")
    groove = face & (d < R - 26) & (d >= R - 28)
    L.put(groove, "N1")
    L.put(face & (d < R - 28) & (d >= R - 29) & (np.sin(th) > 0.2), "N2")
    # rivets on the outer ring: 2 x 2, lit pixel top-left
    for k in range(20):
        a = 2 * math.pi * k / 20 + 0.08
        rx = cx + math.cos(a) * (R - 5)
        ry = cy - math.sin(a) * (R - 5)
        x, y = int(round(rx)), int(round(ry))
        L.put(L.rect(x, y, x + 2, y + 2), "N3")
        L.px(x + 1, y + 1, "N2")
    # spokes (6) from the hub, 3 px wide, lit top edge, knob ends
    for k in range(6):
        a = math.pi / 2 + k * math.pi / 3
        x1 = cx + math.cos(a) * (R - 36)
        y1 = cy - math.sin(a) * (R - 36)
        sp = L.line((cx, cy), (x1, y1), 4.0)
        L.put(sp, "N2")
        L.put(L.line((cx, cy - 1), (x1, y1 - 1), 1.6) & sp & (np.abs(math.cos(a)) > 0.3), "N3")
        L.put(L.disc(x1, y1, 3.2), "N2")
        L.put(L.disc(x1, y1 - 1, 1.6), "N3")
    L.put(L.disc(cx, cy, 9), "N1")
    L.put(L.disc(cx, cy, 8), "N2")
    L.put(L.disc(cx, cy, 8) & (L.Y < cy - 4), "N3")
    L.put(L.disc(cx, cy, 3.5), "N1")


def coin_column(L, x, base, h, w=10, tone=0):
    """A stack of coins: 2 px coin edges (W2 lit row over W1), an elliptical
    W2 face on top with a W1 rim, Ink outline; tone 1 = a step darker
    (stacks further back)."""
    hi, lo = ("W2", "W1") if tone == 0 else ("W1", "N1")
    top = base - h
    side = L.rect(x, top, x + w, base, periodic=True)
    L.put(L.rect(x - 1, top - 2, x + w + 1, base, periodic=True), "N1")
    rows = (L.YI - top) % 2 == 0
    L.put(side & rows, hi)
    L.put(side & ~rows, lo)
    # a slight lean: every 6th coin sits 1 px proud on the right
    proud = side & (((L.YI - top) // 2) % 6 == 3) & (L.XI % W == (x + w) % W - 0)
    L.put(proud, hi)
    face = L.ellipse(x + w / 2, top, w / 2, 2.2)
    L.put(face, hi)
    L.put(face & ~L.ellipse(x + w / 2, top, w / 2 - 1.5, 1.2), lo if tone == 0 else "N1")
    L.put(L.ellipse(x + w / 2, top, w / 2 + 0.5, 2.7) & ~face & (L.Y < top), "N1")


def coin_heap(L, cx, base, rx, ry, seed=0):
    """A heap of loose coins: W1 mound, W2 discs (5 x 2) set in offset rows
    over it, each with an Ink shadow under it."""
    mound = L.ellipse(cx, base, rx, ry) & (L.Y < base)
    L.put(L.ellipse(cx, base, rx + 1, ry + 1) & (L.Y < base), "N1")
    L.put(mound, "W1")
    for row in range(0, int(ry) + 2, 3):
        y = base - ry + row + 1
        half = rx * math.sqrt(max(0.0, 1 - ((base - y) / max(ry, 1)) ** 2))
        off = 3 if (row // 3) % 2 else 0
        x = cx - half + off + 1
        while x < cx + half - 3:
            if geo.h3(int(x), int(y), seed) % 6:
                L.put(L.rect(x + 1, y - 1, x + 5, y), "W2")
                L.put(L.rect(x, y, x + 6, y + 1), "W2")
                L.put(L.rect(x + 1, y + 1, x + 5, y + 2) & mound, "N1")
            x += 7


def hoard(L, x0, base, cols, heap, seed=0):
    """A coin hoard: columns (x offset, height, width, tone) behind, a heap in
    front, a few coins spilled on the floor."""
    for (ox, h, w, tone) in sorted(cols, key=lambda c: c[3], reverse=True):
        coin_column(L, x0 + ox, base, h, w, tone)
    hx, rx, ry = heap
    coin_heap(L, x0 + hx, base + 1, rx, ry, seed)
    for k in range(3):
        sx = x0 + hx + rx + 4 + k * 7 + geo.h3(seed, k) % 3
        L.put(L.rect(sx, base - 1, sx + 4, base), "W2")
        L.put(L.rect(sx, base, sx + 4, base + 1), "N1")


def build_act3_far():
    L = Layer(360, fill="N1")
    floor_y = 330
    # back wall: large dark velvet-black ashlar
    geo.ashlar(L, L.Y < floor_y, 32, 14, body="V1", joint="N1", seed=3, dark="N1", dark_every=7)
    # bays every 320 px (centres 0 and 320): pilasters at 160 and 480
    for pcx in (160, 480):
        x0, x1 = pcx - 24, pcx + 24
        body = L.rect(x0, 0, x1, floor_y, periodic=False)
        L.put(body, "N2")
        L.put(L.rect(x0, 0, x0 + 1, floor_y, periodic=False) | L.rect(x1 - 1, 0, x1, floor_y, periodic=False), "N1")
        # fluting: two recessed channels
        for fx in (pcx - 11, pcx + 9):
            L.put(L.rect(fx, 40, fx + 2, floor_y - 24, periodic=False), "N1")
        # capital: stepped mouldings, lit tops
        for (y, x_out, k) in ((18, 4, "N3"), (19, 4, "N2"), (22, 2, "N3"), (23, 2, "N2"), (26, 0, "N1")):
            L.put(L.rect(x0 - x_out, y, x1 + x_out, y + (3 if k != "N1" else 1), periodic=False), k)
        L.put(L.rect(x0 - 4, 16, x1 + 4, 18, periodic=False), "N1")
        # base
        for (y, x_out, k) in ((floor_y - 18, 2, "N3"), (floor_y - 17, 2, "N2"), (floor_y - 10, 4, "N3"), (floor_y - 9, 4, "N2")):
            L.put(L.rect(x0 - x_out, y, x1 + x_out, y + (7 if k == "N2" else 1), periodic=False), k)
        # velvet banner with a pointed foot and a gilt diamond
        bx0, bx1, by0, by1 = pcx - 14, pcx + 14, 30, 140
        ban = L.poly([(bx0, by0), (bx1, by0), (bx1, by1), (pcx, by1 + 16), (bx0, by1)])
        L.put(L.poly([(bx0 - 1, by0), (bx1 + 1, by0), (bx1 + 1, by1), (pcx, by1 + 18), (bx0 - 1, by1)]), "N1")
        L.put(ban, "V2")
        # folds: two shadow channels, lit stripe left of each
        for fx in (pcx - 6, pcx + 5):
            L.put(ban & L.rect(fx, by0 + 4, fx + 2, by1 + 12, periodic=False), "V1")
            L.put(ban & L.rect(fx - 2, by0 + 4, fx, by1 + 8, periodic=False), "V3")
        L.put(ban & (L.Y < by0 + 3), "V3")
        L.put(L.rect(bx0 - 2, by0 - 3, bx1 + 2, by0, periodic=False), "W1")
        L.put(L.rect(bx0 - 2, by0 - 3, bx1 + 2, by0 - 2, periodic=False), "W2")
        dmy = 86
        dm = L.poly([(pcx, dmy - 12), (pcx + 8, dmy), (pcx, dmy + 12), (pcx - 8, dmy)])
        L.put(L.poly([(pcx, dmy - 14), (pcx + 10, dmy), (pcx, dmy + 14), (pcx - 10, dmy)]), "N1")
        L.put(dm, "W1")
        L.put(dm & L.poly([(pcx, dmy - 12), (pcx + 8, dmy), (pcx - 8, dmy)]), "W2")
        L.put(L.poly([(pcx, dmy - 5), (pcx + 3, dmy), (pcx, dmy + 5), (pcx - 3, dmy)]), "V1")
    # arches over each bay: a deep recess with a voussoir ring
    spring, r, ring = 150, 112, 14
    for cx in (0, 320):
        dx = L.dxp(cx)
        recess = ((np.hypot(dx, spring - L.Y) < r) & (L.Y <= spring)) | ((np.abs(dx) < r) & (L.Y > spring) & (L.Y < floor_y))
        L.put(recess, "N1")
        # back wall of the recess: one step darker coursed stone
        geo.ashlar(L, recess & (np.abs(dx) < r - 3) & ((np.hypot(dx, spring - L.Y) < r - 3) | (L.Y > spring)),
                   24, 12, body="N1", joint="N1", lit="V1", seed=9)
        geo.voussoir_arch(L, cx, spring, r, ring, 21, body="N2", joint="N1", lit="N3", soffit="N1", key=True, alt="V1", seed=cx)
        # jambs below the springing: dressed stone, lit edge on the reveal
        jamb = (np.abs(dx) >= r) & (np.abs(dx) < r + ring) & (L.Y > spring) & (L.Y < floor_y)
        geo.ashlar(L, jamb, ring, 10, body="N2", joint="N1", lit="N3", offset_rows=False, x0=0, seed=4)
        # imposts
        imp = (np.abs(dx) >= r - 3) & (np.abs(dx) < r + ring + 3) & (L.Y > spring) & (L.Y <= spring + 5)
        L.put(imp, "N2")
        L.put(imp & (L.YI == spring + 1), "N3")
        L.put(imp & (L.YI == spring + 5), "N1")
        vault_door(L, cx, 234, 82)
    # chandeliers hang in the arch heads
    for cx in (0, 320):
        chandelier(L, cx, 52, 0)
    # floor: flagstones, a lit front edge
    fl = L.Y >= floor_y
    geo.ashlar(L, fl, 40, 8, body="V1", joint="N1", lit="N2", seed=12, x0=0, y0=floor_y)
    L.put(L.rect(0, floor_y, W, floor_y + 1), "N2")
    # coin hoards in front of the doors and pilasters (different per bay)
    hoard(L, 196, floor_y, [(0, 20, 10, 1), (8, 38, 12, 0), (22, 54, 12, 0), (36, 30, 10, 0), (48, 16, 10, 1),
                            (56, 46, 12, 0), (70, 66, 12, 0), (84, 34, 10, 0), (96, 22, 10, 1)], (52, 62, 20), seed=1)
    hoard(L, 404, floor_y, [(0, 30, 10, 0), (12, 46, 12, 0), (26, 20, 10, 1), (34, 36, 10, 0)], (22, 30, 12), seed=2)
    hoard(L, 540, floor_y, [(0, 18, 10, 1), (10, 34, 10, 0), (22, 58, 12, 0), (36, 28, 10, 0), (48, 44, 12, 0), (62, 70, 12, 0),
                            (76, 30, 10, 0), (88, 14, 10, 1)], (44, 56, 18), seed=3)
    hoard(L, 40, floor_y, [(0, 26, 10, 0), (12, 40, 12, 0), (26, 18, 10, 1), (34, 30, 10, 0)], (20, 30, 12), seed=4)
    return L


# --------------------------------------------------------------------------- Act 2
def voronoi_lines(L, mask, cell=26, seed=0, key="T2", jitter=0.8):
    """Thin caustic network: borders of a periodic Voronoi diagram (light
    netting thrown up by the water onto the vaults), 1 px lines."""
    nx = W // cell
    ny = L.h // cell + 2
    pts = []
    for i in range(nx):
        for j in range(-1, ny):
            hx = geo.h3(i, j, seed)
            pts.append(((i + 0.5 + (hx % 1000 / 1000 - 0.5) * jitter) * cell,
                        (j + 0.5 + ((hx >> 10) % 1000 / 1000 - 0.5) * jitter) * cell))
    P = np.array(pts)
    d1 = np.full(L.k.shape, 1e9)
    d2 = np.full(L.k.shape, 1e9)
    for (px, py) in P:
        for off in (-W, 0, W):
            dd = np.hypot(L.X - px - off, L.Y - py)
            lo = np.minimum(d1, dd)
            d2 = np.where(dd < d1, d1, np.minimum(d2, dd))
            d1 = lo
    edge = (d2 - d1) < 1.1
    L.put(mask & edge, key)


def column(L, cx, top, bottom, shaft=14, cap=26, body="C1", lit="T2", edge="N1", cap_body="C1", cap_lit="C2",
           base=True):
    """A round column: Ink edges, a lit stripe left of the axis (top key
    light reads on the rounded shaft as a soft vertical band), a capital of
    two stepped blocks with lit tops and a plain base."""
    x0 = cx - shaft // 2
    L.put(L.rect(x0, top, x0 + shaft, bottom), body)
    L.put(L.rect(x0 + shaft // 2 - 3, top, x0 + shaft // 2, bottom), lit)
    L.put(L.rect(x0 + shaft - 3, top, x0 + shaft - 1, bottom), edge if shaft >= 12 else body)
    L.put(L.rect(x0, top, x0 + 1, bottom) | L.rect(x0 + shaft - 1, top, x0 + shaft, bottom), edge)
    # capital: abacus and echinus
    cw = cap
    L.put(L.rect(cx - cw // 2, top - 10, cx + cw // 2, top - 4), cap_body)
    L.put(L.rect(cx - cw // 2, top - 10, cx + cw // 2, top - 9), cap_lit)
    L.put(L.rect(cx - cw // 2, top - 5, cx + cw // 2, top - 4), edge)
    L.put(L.rect(cx - cw // 2 + 3, top - 4, cx + cw // 2 - 3, top), cap_body)
    L.put(L.rect(cx - cw // 2 + 3, top - 4, cx + cw // 2 - 3, top - 3), cap_lit)
    L.put(L.rect(cx - cw // 2 + 3, top - 1, cx + cw // 2 - 3, top), edge)
    if base:
        L.put(L.rect(cx - cw // 2 + 2, bottom - 6, cx + cw // 2 - 2, bottom), cap_body)
        L.put(L.rect(cx - cw // 2 + 2, bottom - 6, cx + cw // 2 - 2, bottom - 5), cap_lit)
        L.put(L.rect(cx - cw // 2 + 2, bottom - 1, cx + cw // 2 - 2, bottom), edge)


def wisp_light(L, x, y, big=False):
    """A wisp: 2 x 2 T6 core, C6 hot pixel, T5 petals, a 2 px T4 trail under
    it (light source; exempt from the cap)."""
    L.put(L.rect(x, y, x + 2, y + 2), "T6")
    L.px(x, y, "C6")
    for dx, dy in ((0, -1), (1, -1), (0, 2), (1, 2)) + (((-1, 0), (2, 0), (-1, 1), (2, 1)) if big else ()):
        L.px(x + dx, y + dy, "T5")
    L.px(x, y + 4, "T4")
    L.px(x, y + 5, "T4")


def build_act2_far():
    L = Layer(360, fill="N1")
    water_y = 292
    # ---- back colonnade (seen through every front arch): small arches on
    # thin columns, darkest steps, fading into fog towards the water
    back = L.Y < water_y
    geo.ashlar(L, back & (L.Y < 140), 20, 10, body="T1", joint="N1", seed=21, dark="N1", dark_every=5)
    for k in range(16):
        cx = 20 + k * 40
        geo.voussoir_arch(L, cx, 168, 15, 6, 9, body="T1", joint="N1", lit="C1", soffit="N1", key=False, open_key="N1")
        L.put(L.rect(cx - 15, 168, cx + 15, water_y), "N1")
    for k in range(16):
        column(L, 40 + k * 40, 172, water_y, shaft=6, cap=12, body="T1", lit="C1", edge="N1", cap_body="T1", cap_lit="C1", base=False)
    # fog over the far colonnade's feet: 2 x 2 ordered checker T1 / C1
    fog = (L.Y >= 236) & (L.Y < water_y)
    chk = ((L.XI // 2 + L.YI // 2) % 2 == 0)
    L.put(fog & chk & (L.Y >= 262), "C1")
    L.put(fog & ~chk & (L.Y >= 262), "T1")
    L.put(fog & chk & (L.Y < 262) & (L.k == "N1"), "T1")
    # ---- front arcade: four arches (pitch 160) on columns at 0, 160, 320, 480
    spring, r, ring = 118, 66, 12
    front_wall = L.Y < spring + 2
    for cx in (80, 240, 400, 560):
        dx = L.dxp(cx)
        head = (np.hypot(dx, spring - L.Y) < r) & (L.Y <= spring)
        front_wall &= ~head
    geo.ashlar(L, front_wall, 24, 12, body="T1", joint="N1", lit="C1", seed=22, dark="N1", dark_every=6)
    for cx in (80, 240, 400, 560):
        dx = L.dxp(cx)
        head = (np.hypot(dx, spring - L.Y) < r) & (L.Y <= spring)
        # groin vault seen inside the arch head: Deep with a caustic net
        vault = head & (L.Y < spring - 6)
        L.put(vault, "C1")
        # the vault's lower edge: a shadowed rib where it meets the back wall
        L.put(head & (L.Y >= spring - 6) & (L.Y < spring - 4), "N1")
        geo.voussoir_arch(L, cx, spring, r, ring, 15, body="C1", joint="N1", lit="T2", soffit="N1", key=True, seed=cx)
    voronoi_lines(L, (L.k == "C1") & (L.Y < spring - 6) & (L.Y > 20), cell=22, seed=5, key="T2")
    for cx in (0, 160, 320, 480):
        column(L, cx, spring + 12, water_y + 2, shaft=16, cap=34, body="C1", lit="T2", edge="N1", cap_body="C1", cap_lit="T2")
    # string course at the top of the arcade
    L.put(L.rect(0, 22, W, 26), "C1")
    L.put(L.rect(0, 22, W, 23), "T2")
    L.put(L.rect(0, 26, W, 27), "N1")
    # ---- water: still and black, column reflections broken into dashes
    wat = L.Y >= water_y
    L.put(wat, "N1")
    L.put(L.rect(0, water_y, W, water_y + 1), "T1")
    for cx in (0, 160, 320, 480):
        for y in range(water_y + 3, 360, 3):
            k = (y - water_y) // 3
            wob = (geo.h3(cx, y, 7) % 3) - 1
            half = 7 - min(k // 4, 4)
            w = L.rect(cx - half + wob, y, cx + half + wob, y + 1)
            L.put(w, "C1" if k < 10 else "T1")
            if k % 3 == 0 and k < 12:
                L.put(L.rect(cx - 2 + wob, y, cx + 1 + wob, y + 1), "T2")
    for k in range(16):
        cx = 40 + k * 40
        for y in range(water_y + 2, water_y + 26, 4):
            L.put(L.rect(cx - 2 + (geo.h3(cx, y) % 3) - 1, y, cx + 2, y + 1), "T1")
    # wisps drifting in the colonnade (light sources)
    for (x, y, big) in ((118, 206, True), (304, 178, False), (452, 224, True), (586, 196, False), (40, 190, False)):
        wisp_light(L, x, y, big)
    return L


def weed(L, x, y, length, seed=0, sway=1):
    """Hanging weed: a 3 px clump at the root, a 2 px strand that tapers to
    1 px and swings gently, Moss dark L1 with a Deep T1 shadow edge."""
    L.put(L.rect(x - 1, y, x + 3, y + 2), "L1")
    for k in range(length):
        t = k / max(length - 1, 1)
        ox = int(round(math.sin(t * math.pi * 1.3 + seed) * 1.5 * sway))
        L.px(x + ox, y + k, "L1")
        if t < 0.7:
            L.px(x + ox + 1, y + k, "L1")
            L.px(x + ox + 2, y + k, "T1")
    if length > 16:
        for k in range(length // 3):
            L.px(x - 1 - k // 4, y + 3 + k, "L1")
            L.px(x - k // 4, y + 3 + k, "T1")


def build_act2_mid():
    L = Layer(360)
    ledge_y, water_y = 280, 300
    arches = (104, 536)
    r, ring, spring = 54, 14, 96
    # opaque wall everywhere first
    solid = np.ones(L.k.shape, bool)
    geo.ashlar(L, solid, 32, 16, body="T1", joint="N1", lit="C1", seed=31, dark="N1", dark_every=7)
    # big open arches (transparent), voussoir rings, columns either side
    for cx in arches:
        dx = L.dxp(cx)
        opening = (((np.hypot(dx, spring - L.Y) < r) & (L.Y <= spring)) | ((np.abs(dx) < r) & (L.Y > spring))) & (L.Y < ledge_y)
        L.clear(opening)
        geo.voussoir_arch(L, cx, spring, r, ring, 15, body="C1", joint="N1", lit="T2", soffit="N1", key=True, alt="T1", seed=cx)
        # reveal: dark jambs inside the opening
        jam = (np.abs(dx) >= r - 3) & (np.abs(dx) < r) & (L.Y > spring) & (L.Y < ledge_y)
        L.put(jam, "N1")
        for side in (-1, 1):
            column(L, cx + side * (r + 8), spring + 12, ledge_y, shaft=14, cap=28, body="C1", lit="T2", edge="N1",
                   cap_body="C1", cap_lit="T2")
    # pier at the seam (x = 0): a broad buttress with a lit edge, drain spout
    L.put(L.rect(-18, 0, 18, ledge_y), "N1")
    geo.ashlar(L, L.rect(-17, 0, 17, ledge_y), 17, 12, body="C1", joint="N1", lit="T2", seed=33)
    # centre: the sluice gate in a stone frame, the hand wheel above
    gx0, gx1, gy0 = 262, 378, 112
    frame = L.rect(gx0 - 10, gy0 - 14, gx1 + 10, ledge_y)
    geo.ashlar(L, frame, 16, 14, body="C1", joint="N1", lit="T2", seed=34, offset_rows=False, x0=gx0 - 10)
    L.put(L.rect(gx0 - 14, gy0 - 20, gx1 + 14, gy0 - 14), "C1")
    L.put(L.rect(gx0 - 14, gy0 - 20, gx1 + 14, gy0 - 19), "T2")
    L.put(L.rect(gx0 - 14, gy0 - 15, gx1 + 14, gy0 - 14), "N1")
    culvert = L.rect(gx0, gy0, gx1, ledge_y)
    L.put(culvert, "N1")
    # gate leaf: raised a little (dark gap under it), riveted cross beams
    leaf = L.rect(gx0 + 4, gy0 + 10, gx1 - 4, ledge_y - 26)
    L.put(leaf, "N2")
    for bx in range(gx0 + 8, gx1 - 6, 12):
        L.put(L.rect(bx, gy0 + 10, bx + 6, ledge_y - 26), "N3")
        L.put(L.rect(bx, gy0 + 10, bx + 2, ledge_y - 26), "N4")
        L.put(L.rect(bx + 5, gy0 + 10, bx + 6, ledge_y - 26), "N1")
    for by in (gy0 + 10, gy0 + 64, ledge_y - 36):
        L.put(L.rect(gx0 + 4, by, gx1 - 4, by + 9), "N2")
        L.put(L.rect(gx0 + 4, by, gx1 - 4, by + 1), "N4")
        L.put(L.rect(gx0 + 4, by + 8, gx1 - 4, by + 9), "N1")
        for rx in range(gx0 + 9, gx1 - 6, 14):
            L.put(L.rect(rx, by + 3, rx + 2, by + 5), "N4")
            L.px(rx + 1, by + 4, "N3")
    # guide rails and the lifting spindle up to the wheel
    for rx in (gx0 + 1, gx1 - 4):
        L.put(L.rect(rx, gy0, rx + 3, ledge_y), "N2")
        L.put(L.rect(rx, gy0, rx + 1, ledge_y), "N3")
    L.put(L.rect(318, 40, 322, gy0 + 10), "N2")
    L.put(L.rect(318, 40, 319, gy0 + 10), "N3")
    # hand wheel: clean circle, four spokes, hub
    wcx, wcy, wr = 320, 50, 17
    L.put(L.ring(wcx, wcy, wr + 1, wr - 3), "N1")
    rim = L.ring(wcx, wcy, wr, wr - 3)
    L.put(rim, "N2")
    L.put(rim & (L.Y < wcy - wr * 0.45), "N3")
    for a in (45, 135):
        ar = math.radians(a)
        L.put(L.line((wcx - math.cos(ar) * (wr - 2), wcy - math.sin(ar) * (wr - 2)),
                     (wcx + math.cos(ar) * (wr - 2), wcy + math.sin(ar) * (wr - 2)), 2.6), "N2")
    L.put(L.disc(wcx, wcy, 4.5), "N1")
    L.put(L.disc(wcx, wcy, 3.5), "N2")
    L.put(L.disc(wcx, wcy - 1, 1.5), "N3")
    for a in range(0, 360, 45):
        ar = math.radians(a + 22.5)
        L.put(L.disc(wcx + math.cos(ar) * (wr - 1), wcy + math.sin(ar) * (wr - 1), 1.6), "N3")
    # ledge band behind the enemies' legs: dark, one lit lip only
    lb = L.rect(0, ledge_y, W, water_y)
    geo.ashlar(L, lb, 24, 10, body="T1", joint="N1", seed=35, y0=ledge_y, dark="N1", dark_every=4)
    L.put(L.rect(0, ledge_y, W, ledge_y + 2), "C1")
    L.put(L.rect(0, ledge_y, W, ledge_y + 1), "T2")
    L.put(L.rect(0, water_y - 1, W, water_y), "N1")
    # channel water below the ledge
    wat = L.Y >= water_y
    L.put(wat, "N1")
    for y in range(water_y + 3, 360, 4):
        for x0 in range(0, W, 23):
            xx = x0 + geo.h3(x0, y, 3) % 11
            L.put(L.rect(xx, y, xx + 4 + geo.h3(x0, y) % 5, y + 1), "T1")
    # falling water: a sheet pouring from under the raised gate leaf, broken
    # into streaks (T2 body, C2 streaks, T1 gaps), splashing in the channel
    fx0, fx1 = 296, 346
    for x in range(fx0, fx1):
        for y in range(ledge_y - 26, water_y + 2):
            k = "T2"
            if (x - fx0 + (y // 11)) % 7 in (0, 1) and x not in (fx0, fx1 - 1):
                k = "C2"
            if (x - fx0) % 9 == 5:
                k = "T1"
            L.px(x, y, k)
    # splash where the sheet meets the channel: chunky 2 x 1 foam
    for k in range(14):
        x = fx0 - 8 + (k * 5) % (fx1 - fx0 + 16)
        y = water_y + 2 + (geo.h3(k, 5) % 5)
        L.put(L.rect(x, y, x + 2 + geo.h3(k) % 2, y + 1), "C2" if k % 3 else "T2")
    # damp: dark streaks running down from the ledges and arch springers
    for (x, y, ln) in ((40, 120, 90), (178, 112, 120), (232, 160, 100), (404, 150, 110), (462, 112, 130), (598, 120, 96),
                       (250, 40, 60), (390, 36, 70)):
        for k in range(ln):
            t = k / ln
            w = 3 if t < 0.6 else 2
            m = L.rect(x, y + k, x + w, y + k + 1) & (L.k == "T1")
            L.put(m, "N1")
    # moss pads on the column capitals and the gate lintel
    for (x, y, w) in ((41, 106, 12), (152, 106, 10), (474, 106, 12), (586, 106, 10), (262, 92, 18), (352, 92, 14)):
        L.put(L.rect(x, y, x + w, y + 2), "L1")
        L.put(L.rect(x + 2, y - 1, x + w - 3, y), "L1")
    for cx in arches:
        x0 = cx + 18
        for y in range(spring - r + 4, water_y + 2):
            if y > ledge_y and (y // 4) % 2:
                continue
            L.put(L.rect(x0, y, x0 + 2, y + 1), "T2")
            L.px(x0 + 2, y, "T1")
        L.put(L.rect(x0 - 3, water_y + 2, x0, water_y + 3) | L.rect(x0 + 3, water_y + 1, x0 + 6, water_y + 2), "C2")
    # weed hanging from the arch rings and the gate lintel
    for cx in arches:
        for (ox, ln, sd) in ((-44, 26, 1), (-30, 40, 2), (-12, 18, 3), (16, 30, 4), (34, 44, 5), (46, 22, 6)):
            th = math.acos(max(-1, min(1, ox / (r + 1))))
            y0 = int(spring - math.sin(th) * (r + 1)) + 1
            weed(L, cx + ox, y0, ln, sd)
    for (ox, ln) in ((-6, 18), (10, 30), (34, 14), (60, 26), (82, 20), (104, 34)):
        weed(L, gx0 + ox, gy0 - 13, ln, ox)
    return L


# --------------------------------------------------------------------------- Act 3 mid
def drape(L, xl_pts, xr_pts, y0, y1, folds, tie_y, flip=False):
    """A velvet drape between a left and a right boundary (each a list of
    (y, x) knots, linearly interpolated). Folds run along the drape: the
    across-fraction u picks the fold phase, cos(2 pi u folds) picks the tone.
    Above the tie-back the lit fold is V3; below it the drape sits one step
    darker (V2 lit, V1 body, N1 crease) so the play band stays quiet."""
    from scipy.interpolate import PchipInterpolator
    ys = np.arange(L.h)
    xl = PchipInterpolator([p[0] for p in xl_pts], [p[1] for p in xl_pts])(ys)
    xr = PchipInterpolator([p[0] for p in xr_pts], [p[1] for p in xr_pts])(ys)
    XL = xl[:, None]
    XR = xr[:, None]
    inside = (L.X >= XL) & (L.X < XR) & (L.Y >= y0) & (L.Y < y1)
    u = (L.X - XL) / np.maximum(XR - XL, 1)
    if flip:
        u = 1 - u
    # uneven fold widths: a slow warp across the drape
    u = u + 0.035 * np.sin(2 * math.pi * u * 2.0 + 1.3) + 0.02 * np.sin(2 * math.pi * u * 5.0)
    ph = np.cos(2 * math.pi * (u * folds + 0.15))
    upper = L.Y < tie_y
    tone = np.where(ph > 0.72, 3, np.where(ph > -0.25, 2, np.where(ph > -0.8, 1, 0)))
    keys_up = np.array(["N1", "V1", "V2", "V3"], dtype=object)
    keys_lo = np.array(["N1", "V1", "V1", "V2"], dtype=object)
    out = np.where(upper, keys_up[tone], keys_lo[tone])
    L.k[inside] = out[inside]
    # Ink edge along the free (outer) boundary so the drape reads against
    # the far layer seen through the opening
    edge_x = np.round(xl if not flip else xr - 1).astype(int)
    for y in range(int(y0), int(y1)):
        L.px(edge_x[y], y, "N1")
    # hem: a 2 px darker band and a gold fringe line at the floor
    hem = inside & (L.Y >= y1 - 3)
    L.put(hem, "V1")
    L.put(inside & (L.Y >= y1 - 1), "W1")
    return inside


def swag_valance(L, top=4, dip=26, pitch=80):
    """A gilt cornice and a row of velvet swags with a gold fringe."""
    L.put(L.rect(0, 0, W, top + 10), "V1")
    L.put(L.rect(0, 0, W, top + 4), "W1")
    L.put(L.rect(0, top, W, top + 1), "W2")
    L.put(L.rect(0, top + 3, W, top + 4), "N1")
    for k in range(W // pitch):
        x0 = k * pitch
        cx = x0 + pitch / 2
        t = (L.X - cx) / (pitch / 2)
        low = top + 6 + (dip - 6) * np.clip(1 - t * t, 0, 1)
        sw = (np.abs(L.dxp(cx)) < pitch / 2) & (L.Y >= top + 4) & (L.Y < low)
        L.put(sw, "V2")
        # two lit folds following the swag curve, a crease under each
        for band, off in (("V3", 4), ("V1", 6), ("V3", 11), ("V1", 13)):
            lowb = top + 4 + off * np.clip(1 - t * t, 0.15, 1) + (dip - 18) * np.clip(1 - t * t, 0, 1) * 0.5
            L.put(sw & (np.abs(L.Y - lowb) < 0.9), band)
        # fringe under the swag: alternating gold strands, 4 px
        fr = (np.abs(L.dxp(cx)) < pitch / 2 - 2) & (L.Y >= low) & (L.Y < low + 4)
        L.put(fr & (L.XI % 2 == 0), "W2")
        L.put(fr & (L.XI % 2 == 1), "W1")
        L.put((np.abs(L.dxp(cx)) < pitch / 2) & (L.Y >= low + 4) & (L.Y < low + 5) & (L.XI % 2 == 0), "N1")
        # tassel drop at the joint between swags
        jx = x0
        L.put(L.rect(jx - 2, top + 4, jx + 2, top + 16), "W1")
        L.put(L.rect(jx - 1, top + 4, jx, top + 16), "W2")
        L.put(L.rect(jx - 3, top + 16, jx + 3, top + 22), "W1")
        L.put(L.rect(jx - 3, top + 16, jx + 3, top + 17), "W2")
        L.put(L.rect(jx - 3, top + 22, jx + 3, top + 23), "N1")


def pilaster_a3(L, cx, top, bottom, w=26):
    """Velvet pilaster with gilt mouldings and diamond inlays."""
    x0, x1 = cx - w // 2, cx + w // 2
    L.put(L.rect(x0, top, x1, bottom), "V2")
    L.put(L.rect(x0, top, x0 + 1, bottom) | L.rect(x1 - 1, top, x1, bottom), "N1")
    L.put(L.rect(x0 + 4, top + 12, x1 - 4, bottom - 14), "V1")
    L.put(L.rect(x0 + 4, top + 12, x1 - 4, top + 13), "N1")
    L.put(L.rect(x0 + 5, bottom - 15, x1 - 5, bottom - 14), "V2")
    for (y, out_, k) in ((top, 3, "W1"), (top, 3, "W2"), (top + 4, 1, "W1"), (bottom - 8, 2, "W1"), (bottom - 8, 2, "W2")):
        L.put(L.rect(x0 - out_, y, x1 + out_, y + (4 if k == "W1" else 1)), k)
    L.put(L.rect(x0 - 3, top + 4, x1 + 3, top + 5), "N1")
    for dy in (top + 40, (top + bottom) // 2, bottom - 44):
        d = L.poly([(cx, dy - 9), (cx + 6, dy), (cx, dy + 9), (cx - 6, dy)])
        L.put(L.poly([(cx, dy - 11), (cx + 8, dy), (cx, dy + 11), (cx - 8, dy)]), "N1")
        L.put(d, "W1")
        L.put(d & L.poly([(cx, dy - 9), (cx + 6, dy), (cx - 6, dy)]), "W2")


def wheel_of_chance(L, cx, cy, R, n=16):
    """The great wheel: gilt rim with even studs, wedges alternating V1 and
    V2 (quiet behind the play), W1 dividers, a gilt hub and a pointer."""
    dx = L.dxp(cx)
    dy = L.Y - cy
    d = np.hypot(dx, dy)
    th = (np.degrees(np.arctan2(dy, dx)) + 360 + 90) % 360
    L.put(d < R + 2, "N1")
    rim = (d < R) & (d >= R - 7)
    L.put(rim, "W1")
    L.put(rim & (d >= R - 2) & (dy < -R * 0.3), "W2")
    L.put(rim & (d < R - 6), "N1")
    face = d < R - 7
    wedge = np.floor(th / (360 / n)).astype(int)
    L.put(face & (wedge % 2 == 0), "V2")
    L.put(face & (wedge % 2 == 1), "V1")
    # dividers: 1 px gilt lines between wedges
    frac = (th % (360 / n)) * np.pi / 180 * d
    L.put(face & (frac < 1.0) & (d > 22), "W1")
    # a gilt pip near the rim of every wedge (the wheel's numbers at 1x)
    for k in range(n):
        a = math.radians((k + 0.5) * 360 / n - 90)
        x = cx + math.cos(a) * (R - 18)
        y = cy + math.sin(a) * (R - 18)
        L.put(L.poly([(x, y - 3.5), (x + 2.5, y), (x, y + 3.5), (x - 2.5, y)]), "W1")
    # studs on the rim
    for k in range(32):
        a = 2 * math.pi * k / 32
        x = cx + math.cos(a) * (R - 3.5)
        y = cy + math.sin(a) * (R - 3.5)
        xi, yi = int(math.floor(x)), int(math.floor(y))
        L.put(L.rect(xi, yi, xi + 2, yi + 2), "W2")
    # hub
    L.put(L.disc(cx, cy, 20), "N1")
    L.put(L.disc(cx, cy, 19), "W1")
    L.put(L.disc(cx, cy, 19) & (L.Y < cy - 9), "W2")
    L.put(L.disc(cx, cy, 12), "N1")
    L.put(L.disc(cx, cy, 11), "V2")
    L.put(L.disc(cx, cy, 5), "W1")
    L.put(L.disc(cx, cy - 1, 2.5), "W2")
    # pointer above the rim (a gilt arrowhead pointing down)
    py = cy - R - 2
    L.put(L.poly([(cx - 9, py - 12), (cx + 9, py - 12), (cx, py + 8)]), "N1")
    L.put(L.poly([(cx - 7, py - 11), (cx + 7, py - 11), (cx, py + 5)]), "W1")
    L.put(L.poly([(cx - 7, py - 11), (cx + 7, py - 11), (cx, py - 4)]), "W2")
    # bracket under the wheel (a gilt finial)
    by = cy + R + 1
    L.put(L.poly([(cx - 10, by), (cx + 10, by), (cx, by + 16)]), "N1")
    L.put(L.poly([(cx - 8, by), (cx + 8, by), (cx, by + 13)]), "W1")
    L.put(L.rect(cx - 8, by, cx + 8, by + 1), "W2")


def build_act3_mid():
    L = Layer(360)
    wain_y, floor_y = 282, 352
    # back wall behind the wheel and between the drapes: V1 damask
    wall = L.rect(196, 10, 444, wain_y)
    L.put(wall, "V1")
    dam = wall & ((L.XI + L.YI) % 12 == 0) & ((L.XI - L.YI) % 12 == 0)
    for oy, ox in ((0, 0), (0, 1), (1, 0), (1, 1)):
        sh = np.zeros_like(dam)
        sh[oy:, ox:] = dam[:L.h - oy, :W - ox]
        L.put(sh & wall, "V2")
    # wainscot across the full width
    wa = L.rect(0, wain_y, W, floor_y)
    L.put(wa, "V1")
    L.put(L.rect(0, wain_y, W, wain_y + 5), "W1")
    L.put(L.rect(0, wain_y, W, wain_y + 1), "W2")
    L.put(L.rect(0, wain_y + 5, W, wain_y + 6), "N1")
    for k in range(W // 64):
        px0 = k * 64 + 8
        pan = L.rect(px0, wain_y + 12, px0 + 48, floor_y - 14)
        L.put(pan, "N1")
        L.put(L.rect(px0 + 1, wain_y + 13, px0 + 47, floor_y - 15), "V1")
        L.put(L.rect(px0 + 1, wain_y + 13, px0 + 47, wain_y + 14), "V2")
        L.put(L.rect(px0 + 4, wain_y + 17, px0 + 44, floor_y - 19), "N1")
        L.put(L.rect(px0 + 5, wain_y + 18, px0 + 43, floor_y - 20), "V1")
        dcx, dcy = px0 + 24, (wain_y + floor_y) // 2
        L.put(L.poly([(dcx, dcy - 7), (dcx + 5, dcy), (dcx, dcy + 7), (dcx - 5, dcy)]), "W1")
    L.put(L.rect(0, floor_y - 6, W, floor_y), "W1")
    L.put(L.rect(0, floor_y - 6, W, floor_y - 5), "W2")
    L.put(L.rect(0, floor_y, W, 360), "N1")
    # pilasters: two flanking the wheel, one at the seam
    for cx in (210, 430):
        pilaster_a3(L, cx, 26, wain_y)
    pilaster_a3(L, 0, 26, wain_y, w=28)
    # the wheel of chance
    wheel_of_chance(L, 320, 150, 104)
    # drapes: hung under the valance, tied back at y 196, falling to the floor
    tie = 196
    left = drape(L, [(0, 50), (60, 64), (tie, 146), (260, 110), (360, 74)], [(0, 198), (360, 206)], 20, floor_y, 7, tie)
    right = drape(L, [(0, 442), (360, 434)], [(0, 590), (60, 576), (tie, 494), (260, 530), (360, 566)], 20, floor_y, 7, tie,
                  flip=True)
    # tie-backs: a gilt cord across each drape and a tassel at the gather
    for (x0, x1, tx) in ((146, 206, 150), (434, 494, 490)):
        for x in range(x0, x1):
            y = tie - 4 + int(round(3 * math.sin((x - x0) / (x1 - x0) * math.pi)))
            L.px(x, y, "W2")
            L.px(x, y + 1, "W1")
            L.px(x, y + 2, "W1")
            L.px(x, y + 3, "N1")
        L.put(L.ellipse(tx, tie + 2, 4, 3.5), "W1")
        L.put(L.ellipse(tx, tie + 1, 3, 2) & (L.Y < tie + 1), "W2")
        L.put(L.poly([(tx - 3, tie + 5), (tx + 4, tie + 5), (tx + 6, tie + 22), (tx - 5, tie + 22)]), "W1")
        L.put(L.rect(tx - 3, tie + 5, tx + 4, tie + 6), "W2")
        for k in range(-4, 6, 2):
            L.put(L.rect(tx + k, tie + 9, tx + k + 1, tie + 22), "W2")
        L.put(L.rect(tx - 5, tie + 22, tx + 7, tie + 23), "N1")
    # openings: everything left transparent between the seam pilaster and the
    # drapes, above the wainscot
    swag_valance(L)
    return L


register_later = [("act2_far", build_act2_far), ("act2_mid", build_act2_mid), ("act3_mid", build_act3_mid)]


BUILDERS = {}


def register(name):
    def deco(fn):
        BUILDERS[name] = fn
        return fn
    return deco


register("act3_far")(build_act3_far)
for _n, _f in register_later:
    register(_n)(_f)


if __name__ == "__main__":
    names = sys.argv[1:] or list(BUILDERS)
    for n in names:
        L = BUILDERS[n]()
        geo.merge_singles(L, protect=("F4", "F5", "F6", "T4", "T5", "T6", "C6", "N4"))
        act, layer = n.split("_")
        out = os.path.join(OUT, act, layer + ".png")
        L.image().save(out)
        cnt, rate = geo.isolated(L)
        print(n, "->", out, "isolated px", cnt, "per 1000: %.2f" % rate)
