#!/usr/bin/env python3
"""Round 3 drawn pieces for the event plates: subjects redrawn on the pixel
grid in palette colours (the cask, the Act 2 Tale pillar, the rat king's
head, the reliquary chest, the stain marks and so on). Each function draws
into a 256 x 192 RGBA array and returns the mask of the pixels it drew, so
the shared finish (r3_plates.py) leaves them alone.
"""
import math

import numpy as np
from scipy import ndimage

import r3_surfaces as s

H, W = s.H, s.W


def _put(a, m, h):
    a[m, :3] = s.rgb(h)


# the cask

def cask_geometry(xl=100, xr=214, cy=73, h_end=50, h_mid=57, rs=21):
    """Per pixel of a lying cask seen a little from its right end: body mask,
    stave angle phi, axis position X, and the end-cap mask (bulge from
    h_end at the ends to h_mid in the middle; cross-sections bow left by
    rs * cos(phi), so hoops read as '(' curves and the right cap is a full
    ellipse)."""
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    hh = np.full((H, W), float(h_mid))
    X = xx.copy()
    for _ in range(3):
        v = np.clip((yy - cy) / hh, -1.5, 1.5)
        cphi = np.sqrt(np.clip(1 - v ** 2, 0, 1))
        X = xx + rs * cphi
        u = np.clip((X - xl) / (xr - xl), 0, 1)
        hh = h_end + (h_mid - h_end) * np.sin(math.pi * u)
    v = (yy - cy) / hh
    body = (np.abs(v) <= 1) & (X >= xl) & (X <= xr)
    phi = np.arcsin(np.clip(v, -1, 1))
    cap = ((xx - (xr - 0.0)) / rs) ** 2 + ((yy - cy) / h_end) ** 2 <= 1.0
    return body & ~cap, phi, X, cap, v


def leaking_cask(a):
    """The cask of 'The Leaking Cask' (critic A 4): staves along the length
    with 1 px seams, top key light (W1 underside to a W5 top highlight),
    four iron hoops, the right end cap as vertical boards with a chime ring,
    a tap, and the leak: a dark Wine and Char trickle from a stave seam down
    to a glossy pool with a Straw glint."""
    drawn = np.zeros((H, W), bool)
    xl, xr, cy, rs, h_end = 100, 214, 73, 21, 50
    body, phi, X, cap, v = cask_geometry(xl, xr, cy, h_end, 57, rs)
    # clear the old cask and the candlestick upright: floor and wall tones
    old = s.box([(74, 8, 240, 138)])
    stick = s.box([(116, 128, 134, 176)])
    floor_fill(a, stick, ("N2", "N3"))
    n_st = 13
    k = np.floor((phi + math.pi / 2) / (math.pi / n_st)).astype(int)
    kc = (k + 0.5) * (math.pi / n_st) - math.pi / 2
    # light: top and a little front, plus the candle on the left (niche)
    ny, nz = np.sin(kc), np.cos(kc)
    lit = np.clip(0.5 + 0.5 * (-ny * 0.8 + nz * 0.45), 0, 1)
    side = 1.0 - 0.45 * np.clip((X - xl) / (xr - xl), 0, 1)
    val = lit * side
    tone = np.empty((H, W), object)
    cols = ["W1", "W2", "W3", "W4", "W5"]
    cuts = [0.2, 0.4, 0.6, 0.8]
    stv = np.digitize(val, cuts)
    # a single Honey highlight stave run only near the candle side
    stv = np.where((stv == 4) & (X > xl + 62), 3, stv)
    seam = np.zeros((H, W), bool)
    seam[1:, :] = (k[1:, :] != k[:-1, :]) & body[1:, :] & body[:-1, :]
    for i, cname in enumerate(cols):
        _put(a, body & (stv == i), cname)
    sm_tone = np.clip(stv - np.where(stv >= 3, 2, 1), 0, 4)
    for i, cname in enumerate(cols):
        _put(a, seam & (sm_tone == i), cname)
    # a few short grain dashes on lit staves (deliberate, hashed)
    for kk in range(n_st):
        for j in range(3):
            if s._rand(kk, j, 5) < 0.55:
                continue
            xs = xl + 8 + int(s._rand(kk, j, 6) * (xr - xl - 30))
            m = body & (k == kk) & ~seam & (X >= xs) & (X < xs + 4 + int(s._rand(kk, j) * 5))
            rows = np.nonzero(m.any(1))[0]
            if len(rows) == 0:
                continue
            r = rows[len(rows) // 2]
            mm = np.zeros_like(m)
            mm[r] = m[r]
            st = np.clip(stv[mm] - 1, 0, 4)
            if len(st):
                _put(a, mm, cols[int(st[0])])
    # hoops: '(' bands 2 px wide along X, iron N3 to N5 by the stave light
    for hx in (xl + 10, xl + 34, xr - 34, xr - 9):
        hm = body & (X >= hx) & (X < hx + 2.2)
        hv = np.digitize(val, [0.2, 0.5])
        for i, cname in enumerate(["N3", "N4", "N5"]):
            _put(a, hm & (hv == i), cname)
        # lit lip on the top rows of the hoop, shadow line right of it
        sh = body & (X >= hx + 2.2) & (X < hx + 3.2) & ~seam
        _put(a, sh & (stv >= 2), "W2")
        _put(a, sh & (stv < 2), "W1")
    # left silhouette: Char rim so the cask leaves the wall
    edge = body & ~ndimage.binary_erosion(body, structure=np.ones((3, 3)))
    _put(a, edge & (stv <= 1), "W1")
    # end cap: vertical boards (end grain one step darker), chime ring, hoop
    yy, xx = np.mgrid[0:H, 0:W]
    capv = (yy - cy) / h_end
    capu = (xx - xr) / rs
    board = np.floor((xx - (xr - rs)) / 6).astype(int)
    cap_l = np.clip(-capv * 0.7 + 0.25 - capu * 0.15, 0, 1)
    ctone = np.digitize(cap_l, [0.05, 0.35, 0.6])
    for i, cname in enumerate(["W1", "W2", "W3", "W4"]):
        _put(a, cap & (ctone == i), cname)
    bseam = np.zeros((H, W), bool)
    bseam[:, 1:] = (board[:, 1:] != board[:, :-1]) & cap[:, 1:] & cap[:, :-1]
    _put(a, bseam, "W1")
    ring = cap & ~ndimage.binary_erosion(cap, structure=np.ones((3, 3)), iterations=2)
    _put(a, ring, "W1")
    _put(a, s.inner_edge(cap, "top") | (s.inner_edge(ndimage.binary_erosion(cap, iterations=1), "top") & (yy < cy - 30)), "W3")
    inner = cap & ~ndimage.binary_erosion(cap, structure=np.ones((3, 3)), iterations=4) & \
        ndimage.binary_erosion(cap, structure=np.ones((3, 3)), iterations=3)
    _put(a, inner & (yy < cy), "N4")
    _put(a, inner & (yy >= cy), "N3")
    drawn |= body | cap
    # tap: a short spigot low on the cap, Pewter with an Ink underside
    tap = [
        "..oo....",
        ".oPPoooo",
        "oPpPPPPo",
        "oppppppo",
        ".oooooo.",
        "...op...",
        "...oo...",
    ]
    drawn |= s.draw(a, xr - 2, cy + 22, tap, {"o": "N1", "P": "N6", "p": "N5"})
    # chocks under the belly so the cask sits on something
    for cx0 in (112, 178):
        ch = s.draw(a, cx0, 118, [
            "..oooooooooooooo..",
            ".oTTTTTTTTTTTTTTo.",
            ".oKKKKKKKKKKKKKKo.",
            "oKKKKKKKKKKKKKKKKo",
            "oKKKKkKKKKKKkKKKKo",
            "oKKKKkKKKKKKkKKKKo",
            "oKKKKkKKKKKKkKKKKo",
            "oKKKKkKKKKKKkKKKKo",
            "okkkkkkkkkkkkkkkko",
            "oooooooooooooooooo",
        ], {"o": "W1", "T": "W4", "K": "W3", "k": "W2"})
        ch &= ~body
        drawn |= ch
    # the leak: a wet seam on a lit stave, running down the belly
    lk = []
    for i, yy_ in enumerate(range(94, 131)):
        x0 = 141 + (1 if i > 14 else 0) + (1 if i > 28 else 0)
        lk.append((yy_, x0))
    for i, (yy_, x0) in enumerate(lk):
        if body[yy_, x0]:
            _put(a, s.box([(x0 - 1, yy_, x0, yy_ + 1)]), "W4" if i % 9 not in (4, 5) else "W1")
            _put(a, s.box([(x0, yy_, x0 + 2, yy_ + 1)]), "F1")
            _put(a, s.box([(x0 + 2, yy_, x0 + 3, yy_ + 1)]), "W1")
            drawn[yy_, x0 - 1:x0 + 3] = True
    wet = body & (np.abs(xx - 142) <= 3) & (yy >= 90) & (yy <= 97) & ~drawn
    s.shift(a, wet, ["W1", "W2", "W3", "W4", "W5"], -1)
    drawn |= s.draw(a, 140, 92, [".FF.", "FFFf", ".Ff."], {"F": "F1", "f": "W1"})
    # falling drops between the belly and the floor, each with a lit pixel
    drawn |= s.draw(a, 143, 133, ["s", "F", "F", ".", ".", ".", "s", "F", "f"], {"F": "F1", "f": "W1", "s": "W4"})
    # the pool: a dark Wine sheet with a candle-lit far rim, Char near rim and
    # a 3 px Straw glint (critic A 4)
    pool = s.draw(a, 116, 146, [
        "..............tttttttttt..............",
        "........ttttttFFFFFFFFFFtttttt........",
        "....ttttFFFFFFFFFFFFFFFFFFFFFFtttt....",
        "..ttFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFtt..",
        ".tFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFt.",
        "tFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFf",
        ".fFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFff.",
        "..ffFFFFFFFFFFFFFFFFFFFFFFFFFFFFfff...",
        "....fffFFFFFFFFFFFFFFFFFFFFFffff......",
        ".......fffffffFFFFFFFFFFffff..........",
        "..............ffffffffff..............",
    ], {"F": "F1", "f": "W1", "t": "W3"})
    drawn |= pool
    drawn |= s.draw(a, 130, 149, ["SSSs", ".sS."], {"S": "W6", "s": "W5"})
    drawn |= s.draw(a, 146, 152, ["sss"], {"s": "W4"})
    drawn |= s.draw(a, 136, 155, ["ss"], {"s": "W3"})
    return drawn


def floor_fill(a, m, names):
    """Fills a mask from the colours above and below it row by row (simple
    inpaint for small props removed from the floor)."""
    ys, xs = np.nonzero(m)
    if len(ys) == 0:
        return
    y0, y1 = ys.min(), ys.max()
    x0, x1 = xs.min(), xs.max()
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not m[y, x]:
                continue
            # nearest unmasked pixel left or right in the same row
            for dx in range(1, 40):
                for xx in (x - dx, x + dx):
                    if 0 <= xx < W and not m[y, xx]:
                        a[y, x, :3] = a[y, xx, :3]
                        break
                else:
                    continue
                break


RATCATCHER_FACE = [
    "....KPPPPK....",
    "...KPPPPPPK...",
    "..KLPPPPPPLK..",
    ".KLLLmmmmLLLK.",
    ".KLLLLLLLLLLK.",
    "KLLLLLnnLLLLLK",
    "KLLLLLnnLLLLLK",
    "KLLeLLLLLLeLLK",
    "KLbbLLLLLLbbLK",
    ".KLLLLLLLLLLK.",
    ".hKLLLLLLLLKh.",
    "hhhhhhhhhhhhhh",
    "hHhhhHhhhHhhHh",
    "hHh.hHhh.hHh.h",
    ".h..hh.h..h...",
    ".h...h.......h",
]


def ratcatcher_face(a):
    """Critic A 1: the face at x 120 to 134, y 106 to 122 read as a square
    mask with goggle eyes. Redrawn as an upside-down face: lit Honey chin at
    the top, Tan skin, a W2 mouth, two 1 px Soot eyes with W2 brows under
    them, hair hanging down in W2 and W3 strands."""
    return s.draw(a, 120, 105, RATCATCHER_FACE, {
        "o": "W1", "K": "W3", "P": "W5", "L": "W4", "m": "W2", "n": "W3", "e": "N2", "b": "W2",
        "h": "W2", "H": "W3"})


RAT_KING = [
    "........c.c.c.c.c...................",
    "........cCCccccco....ooo............",
    ".......occcccccccc..orrro...........",
    ".......oxcxcxcxcxo.orggppo..........",
    "......ooorrrrrrrrrrrgpppgo..........",
    "....oorrGGGGGGGGGGGGgpppgo..........",
    "...orGGGGGGGGGGGGGGGGgppgo..........",
    "..oGGGGGGGGeeGGGGGGGGGggo...........",
    ".oGGGGGGGGGeoGGGGGGGGGGgo...........",
    "opGGGGGGGGGGGGGGGGGGGGGgo...........",
    "opgGGGGGGGGGGGGGGGGGGGGgdo..........",
    ".oogggggGGGGGGGGGGGGGGggddo.........",
    "...oooggggggGGGGGGGGGgggddo.........",
    "......ooogggggggggggggggddo.........",
    ".........oooodggggggggggdddoo.......",
    "........odggggggggggggggggddwwo.....",
    ".......odgGGGGGGGGGGGGGggddwwWo.....",
    "......odgGGGkbbbbbbbGGGGgddwwWWo....",
    "......odgGGkbbBBBBbbbGGGgddwwwWo....",
    ".....odgGGkbbBBBBBBbbbGGgdddwwWo....",
    ".....odgGkbbBBBBBBBBbbbGgdddwwwWo...",
    ".....odgGkbbBBBBBBBBbbbGgddwwwwWo...",
    "....odggGkbbbBBBBBBbbbbGgddwwwwWo...",
    "....odhhhhkbbbBBBBbbbbbbgddwwwwwWo..",
    "....odhHHhhkbbbbbbbbbbbhhhhddwwwwWo.",
    "....odghhhhhhkkbbbbbbhhHHhddwwwwWo..",
    "....odggggkkkbbbbbbbbbhhhhgddwwwwWo.",
    "....odggggkbbbbbbbbbbbbbkggddwwwwWo.",
    "....odgggkkbbbbbbbbbbbbkkggddwwwwwo.",
    ".....odgggkkkbbbbbbbbbkkgggddwwwwo..",
    ".....odggggkkkkkkkkkkkkggggddwwwwo..",
    "......odggggggggggggggggggdddwwwo...",
    ".......oddggggoooooggggggdddwwwo....",
    "........oodddohhhhoddddddoowwo......",
    "..........oooohHHhooooooo..oo.......",
    "..............ohhho.................",
    "...............ooo..................",
]
RAT_KING_COLOURS = {
    "o": "N1", "d": "N3", "g": "N4", "G": "N5", "r": "N7", "p": "W4", "e": "F3",
    "b": "W5", "B": "W6", "k": "W4", "h": "W4", "H": "W5",
    "c": "F5", "C": "F6", "x": "W3", "w": "F1", "W": "F2",
}
def rat_king(a):
    """Critic B 2 and A (nice to have): the king reads as a rat. His head is
    redrawn over the old smudge as a 26 px profile with a pointed snout, a
    round ear, a Bone N7 rim along the top, an Ember red eye and Bone
    whiskers, under a crimped bottle-cap crown in Gold with a Spark glint
    (the brightest small shape). The painted body stays; its belly gets a
    second tone (Honey below Straw) and the stray Blood blobs on his
    shoulders become fur."""
    drawn = np.zeros((H, W), bool)
    k = s.key(a)
    # shoulder blobs (Wine after the remap) become fur
    for bx in [(100, 24, 118, 40), (136, 40, 146, 52)]:
        m = s.box([bx]) & (k == s.hkey("F1"))
        a[m, :3] = s.rgb("N4")
    # belly: lower part one tone down, right edge Tan
    belly = s.box([(118, 40, 166, 80)]) & (s.key(a) == s.hkey("W6"))
    ys = np.nonzero(belly.any(1))[0]
    if len(ys):
        cut = ys.min() + int((ys.max() - ys.min()) * 0.55)
        low = belly & (np.mgrid[0:H, 0:W][0] >= cut)
        a[low, :3] = s.rgb("W5")
        a[s.inner_edge(belly, "right") & belly, :3] = s.rgb("W4")
    head = RAT_KING[:15]
    # the crown sits one row higher than the head art, so it rises clear
    # clear behind the head so no old smudge shows round the new silhouette
    hm = np.zeros((H, W), bool)
    for dy, r in enumerate(head):
        for dx, ch in enumerate(r):
            if ch != ".":
                hm[14 + dy, 112 + dx] = True
    ring = s.outline(hm) & s.box([(108, 10, 146, 32)])
    a[ring & (s.key(a) != s.hkey("N1")), :3] = s.rgb("N3")
    drawn |= s.draw(a, 112, 14, head, RAT_KING_COLOURS)
    drawn |= s.line(a, 113, 24, 107, 22, "N6")
    drawn |= s.line(a, 113, 25, 106, 26, "N6")
    return drawn


def small_cask(a, xl, xr, cy, h_end, h_mid, rs, n_st=9, warm_left=True, hoops=2):
    """A lying cask (as leaking_cask, smaller): staves with W1 seams, top key
    light W1 to W4 (W5 on the lit top stave), iron hoops, right end cap with
    boards and a chime ring. Returns the drawn mask."""
    body, phi, X, cap, v = cask_geometry(xl, xr, cy, h_end, h_mid, rs)
    k = np.floor((phi + math.pi / 2) / (math.pi / n_st)).astype(int)
    kc = (k + 0.5) * (math.pi / n_st) - math.pi / 2
    lit = np.clip(0.5 + 0.5 * (-np.sin(kc) * 0.8 + np.cos(kc) * 0.45), 0, 1)
    if warm_left:
        lit = lit * (1.0 - 0.3 * np.clip((X - xl) / (xr - xl), 0, 1))
    stv = np.digitize(lit, [0.2, 0.4, 0.6, 0.82])
    cols = ["W1", "W2", "W3", "W4", "W5"]
    for i, cn in enumerate(cols):
        _put(a, body & (stv == i), cn)
    seam = np.zeros((H, W), bool)
    seam[1:, :] = (k[1:, :] != k[:-1, :]) & body[1:, :] & body[:-1, :]
    st2 = np.clip(stv - np.where(stv >= 3, 2, 1), 0, 4)
    for i, cn in enumerate(cols):
        _put(a, seam & (st2 == i), cn)
    span = xr - xl
    hx_list = [xl + span * 0.12, xr - span * 0.18] if hoops == 2 else [xl + span * 0.1, xl + span * 0.4, xr - span * 0.15]
    for hx in hx_list:
        hm = body & (X >= hx) & (X < hx + 2.2)
        hv = np.digitize(lit, [0.25, 0.55])
        for i, cn in enumerate(["N3", "N4", "N5"]):
            _put(a, hm & (hv == i), cn)
    edge = body & ~ndimage.binary_erosion(body, structure=np.ones((3, 3)))
    _put(a, edge, "W1")
    yy, xx = np.mgrid[0:H, 0:W]
    board = np.floor((xx - (xr - rs)) / 5).astype(int)
    capl = np.clip(-(yy - cy) / h_end * 0.7 + 0.25, 0, 1)
    ct = np.digitize(capl, [0.05, 0.35, 0.6])
    for i, cn in enumerate(["W1", "W2", "W3", "W4"]):
        _put(a, cap & (ct == i), cn)
    bs = np.zeros((H, W), bool)
    bs[:, 1:] = (board[:, 1:] != board[:, :-1]) & cap[:, 1:] & cap[:, :-1]
    _put(a, bs, "W1")
    ring = cap & ~ndimage.binary_erosion(cap, structure=np.ones((3, 3)), iterations=2)
    _put(a, ring, "W1")
    _put(a, s.inner_edge(cap, "top"), "W3")
    return body | cap


def brewer_pinned(a):
    """Critic B 7: Wendel wedged, not lounging. A toppled cask lies across
    his belly (his head and waving hand stay clear above it), and the grey
    dotted block at the left edge is gone (wall courses cover it)."""
    drawn = small_cask(a, 106, 182, 74, 20, 23, 10, n_st=11)
    # a dark gap line where the cask presses on him
    top = s.inner_edge(drawn, "top")
    ys, xs = np.nonzero(top)
    for y, x in zip(ys, xs):
        if y - 1 >= 0 and not drawn[y - 1, x]:
            a[y - 1, x, :3] = s.rgb("N1")
            drawn[y - 1, x] = True
    return drawn


def wax_script(a, x0, y0, w, h):
    """Critic A (nice to have) for the candle shrine: the niche becomes a
    wax panel cut with rows of tiny crowded marks (1 px Oak ticks in
    irregular runs, illegible, so no letters)."""
    drawn = s.box([(x0, y0, x0 + w, y0 + h)])
    s.rect(a, x0, y0, x0 + w, y0 + h, "W5")
    s.rect(a, x0, y0, x0 + w, y0 + 1, "W6")
    s.rect(a, x0, y0 + h - 2, x0 + w, y0 + h, "W4")
    s.rect(a, x0, y0, x0 + 1, y0 + h, "W4")
    s.rect(a, x0 + w - 1, y0, x0 + w, y0 + h, "W3")
    for r in range(5):
        yy = y0 + 5 + r * 8
        x = x0 + 3 + (r % 2)
        i = 0
        while x < x0 + w - 3:
            ln = 1 + int(s._rand(r, i, 3) * 3)
            if s._rand(r, i, 9) < 0.8:
                for k in range(ln):
                    if x + k * 2 < x0 + w - 3:
                        a[yy:yy + 2, x + k * 2, :3] = s.rgb("W3")
            x += ln * 2 + 2
            i += 1
        a[yy + 2, x0 + 2:x0 + w - 2, :3] = np.where(
            (np.arange(x0 + 2, x0 + w - 2) % 5 == 0)[:, None], s.rgb("W4"), a[yy + 2, x0 + 2:x0 + w - 2, :3])
    return drawn


BRAND = [
    "...ooooooo...",
    "..oKKKKKKKo..",
    ".oKKnnnnnKKo.",
    "oKKnnnnnnnKKo",
    "oKnnnSSSnnnKo",
    "oKnnSnnnSnnKo",
    "oKnSnnSnnSnKo",
    "oKnnSnnnSnnKo",
    "oKnnnSSSnnnKo",
    "oKKnnnnnnnKKo",
    ".oKKnnnnnKKo.",
    "..oKKKKKKKo..",
    "...ooooooo...",
]


def brand(a, cx, cy):
    """Critic B 9: the lintel medallion as a burnt brand: a Char scorch ring
    round an Ink-burnt disc, with a crisp two-stroke mark in Honey (a bar
    ring round a dot, a cooper's mark rather than letters)."""
    m = s.draw(a, cx - 6, cy - 6, BRAND, {"o": "N2", "K": "W1", "n": "N1", "S": "W5"})
    # scorch soot rising above it
    for i, (dx, dy) in enumerate([(-2, -8), (0, -9), (2, -8), (-1, -10), (1, -11)]):
        a[cy + dy, cx + dx, :3] = s.rgb("N2")
        m[cy + dy, cx + dx] = True
    return m


def brides_cards(a):
    """Critic A and B (nice to have): the table top as a Wine card cloth
    (Blood on its lit rim), three fanned Bone cards beside the ring and a
    Spark glint on the ring."""
    top = s.box([(128, 86, 228, 108)]) & s.mask_of(a, ["N2", "N3", "N4"])
    lit = s.box([(128, 86, 228, 108)]) & s.mask_of(a, ["N5", "N6"])
    a[top, :3] = s.rgb("F1")
    a[lit, :3] = s.rgb("F2")
    cards = [
        "..oo.......",
        ".oBBo.oo...",
        ".oBBooBBo..",
        "oBBBoBBBBo.",
        "oBrBoBBrBoo",
        "oBBBoBBBoBo",
        ".oBBooBBoBo",
        "..ooo.oooo.",
    ]
    m = s.draw(a, 150, 89, cards, {"o": "N2", "B": "N7", "r": "F2"})
    m |= s.draw(a, 176, 96, ["oSo"], {"o": "W4", "S": "F6"})
    return m


def lost_verse(a):
    """Critic A (nice to have): two coins folded into the scrap's edge."""
    coin = [".oo.", "oGGo", "oggo", ".oo."]
    m = s.draw(a, 47, 128, coin, {"o": "W2", "G": "F5", "g": "W4"})
    m |= s.draw(a, 54, 131, coin, {"o": "W2", "G": "F5", "g": "W4"})
    return m


def shorten_candle(a, box, by):
    """Moves the top of a candle (box x0, y0, x1, y1: flame and upper wax)
    down by `by` rows, shortening it to a stub; the vacated rows become
    Umbra wall for the courses to rebuild."""
    x0, y0, x1, y1 = box
    a[y0 + by:y1 + by, x0:x1] = a[y0:y1, x0:x1].copy()
    a[y0:y0 + by, x0:x1, :3] = s.rgb("N3")


def smiths_mark_pillar():
    """The Act 2 Tale plate of the Coalhand Lantern, repainted on the grid
    (critic A 2 and B 1: the weakest plate). A drowned colonnade fading into
    teal fog; one pillar stands whole in the middle, shaded as a cylinder lit
    from above (C1 at both sides, C2, C3, C4, a T5 band just right of the
    centre, brighter in the upper third), its drums cut by 1 px joints with a
    lit row under each. The hammer marks lead: three rows of notches in
    pairs with a rest ("two beats and a rest"), each 3 x 6 px, a Deep groove
    with a 1 px T6 lit lower lip. A broken 1 px T6 waterline cuts the
    pillar; below it the reflection is built from 2 px clusters that break
    up with depth, the reflected marks one step darker. A few thin ripple
    lines of light sit in the top third only. One warm Coalhand glint: a
    small lantern on a hook, Gold flame over Flame, and its broken
    reflection. Returns a new 256 x 192 RGBA array."""
    a = np.zeros((H, W, 4), np.uint8)
    a[..., 3] = 255
    yy, xx = np.mgrid[0:H, 0:W]
    WL = 132
    s.rect(a, 0, 0, W, H, "C1")
    # far colonnade: arches and columns, void between, fog low down
    cols_x = [(4, 22), (42, 60), (196, 214), (234, 252)]
    s.rect(a, 0, 0, W, 6, "N1")
    for (x0, x1) in cols_x:
        s.rect(a, x0, 22, x1, WL, "C2")
        s.rect(a, x0 + 3, 22, x0 + 5, WL, "C3")
        s.rect(a, x1 - 2, 22, x1, WL, "T1")
        s.rect(a, x0 - 2, 18, x1 + 2, 22, "C2")
        s.rect(a, x0 - 2, 18, x1 + 2, 19, "C3")
    # arches between neighbouring far columns (and off the edges)
    spans = [(-16, 4), (22, 42), (60, 80), (176, 196), (214, 234), (252, 272)]
    for (x0, x1) in spans:
        cx, rx = (x0 + x1) / 2.0, (x1 - x0) / 2.0 + 2
        for x in range(max(0, x0 - 2), min(W, x1 + 2)):
            u = (x - cx) / rx
            if abs(u) > 1:
                continue
            ytop = int(round(18 - 12 * math.sqrt(1 - u * u)))
            a[max(0, ytop - 5):ytop, x, :3] = s.rgb("C2")
            if ytop - 5 >= 0:
                a[ytop - 5, x, :3] = s.rgb("C3")
            a[ytop:18, x, :3] = s.rgb("N1")
    # fog: thin teal strands over the water, denser and paler low down
    for y in range(98, WL, 2):
        depth = (y - 98) / float(WL - 98)
        x = int(s._rand(y, 11) * 12) - 12
        while x < W:
            ln = 8 + int(s._rand(y, x, 12) * 30)
            if s._rand(y, x // 7, 13) < 0.25 + 0.6 * depth:
                tone = "T3" if depth > 0.7 and s._rand(y, x, 14) < 0.5 else "T2"
                s.rect(a, max(0, x), y, min(W, x + ln), y + 2, tone)
            x += ln + 4 + int(s._rand(y, x, 15) * 10)
    # the pillar
    cx, r = 128.0, 40.0
    u = (xx - cx) / r
    shaft = (np.abs(u) <= 1.0) & (yy >= 22) & (yy < WL)
    nz = np.sqrt(np.clip(1 - u ** 2, 0, 1))
    lit = np.clip(nz * 0.78 + u * 0.32, 0, 1)
    tones = ["C1", "C2", "C3", "C4", "T5"]
    cuts = [0.22, 0.45, 0.68, 0.88]
    tv = np.digitize(lit, cuts)
    # lit from above: the T5 band only in the upper third, C4 at most in
    # the middle, and the lower drums, wet from the water, one step darker
    tv = np.where((yy >= 58) & (tv == 4), 3, tv)
    tv = np.where((yy >= 95) & (tv > 1), tv - 1, tv)
    for i, cn in enumerate(tones):
        _put(a, shaft & (tv == i), cn)
    # drum joints, bowing down 4 px at the centre; lit row under each
    for j0 in (40, 58, 76, 94, 112):
        jy = j0 + np.round(4 * (1 - u ** 2)).astype(int)
        jm = shaft & (yy == jy)
        lm = shaft & (yy == jy + 1)
        for i, cn in enumerate(tones):
            _put(a, jm & (tv == i), tones[max(0, i - 1)] if i > 0 else "N1")
            _put(a, lm & (tv == i) & (tv < 4), tones[min(4, i + 1)] if i < 3 else "C4")
    # capital: abacus block and a rounded echinus
    s.rect(a, 82, 8, 175, 15, "C3")
    s.rect(a, 82, 8, 175, 9, "C5")
    s.rect(a, 82, 14, 175, 15, "C2")
    s.rect(a, 82, 8, 83, 15, "C2")
    s.rect(a, 174, 8, 175, 15, "C1")
    for y in range(15, 22):
        w_ = int(r + 6 - (y - 15) * 0.9)
        s.rect(a, int(cx - w_), y, int(cx + w_), y + 1, "C3" if y < 18 else "C2")
        a[y, int(cx - w_), :3] = s.rgb("C1")
        a[y, int(cx + w_) - 1, :3] = s.rgb("C1")
    s.rect(a, int(cx - 20), 15, int(cx + 26), 16, "C4")
    s.rect(a, 82, 0, 175, 8, "C1")
    s.rect(a, 76, 2, 181, 8, "C2")
    s.rect(a, 76, 2, 181, 3, "C3")
    # caustic ripple lines, top third only
    rip = [(98, 26, 10), (126, 30, 13), (150, 25, 8), (110, 46, 9), (140, 50, 12), (160, 44, 6)]
    for (x0, y0, ln) in rip:
        for k in range(ln):
            x = x0 + k
            y = y0 + int(round(1.2 * math.sin(k * 0.7)))
            if shaft[y, x]:
                a[y, x, :3] = s.rgb("T6" if k % 5 == 2 else "T5")
    # hammer marks: three rows of paired notches with a rest
    marks = np.zeros((H, W), bool)
    # struck by hand, so each row starts a little off the last and each
    # notch sits a pixel higher or lower
    for row_y, x_start in ((60, 101), (78, 105), (96, 99)):
        x = x_start
        while x + 8 <= 158:
            for nx_ in (x, x + 5):
                uu = (nx_ + 1 - cx) / r
                wdt = 3 if abs(uu) < 0.55 else 2
                # the rows wrap round the drum with the joints (4 px bow)
                ny = row_y + int(round(4 * (1 - uu ** 2))) + (1 if s._rand(nx_, row_y, 21) < 0.35 else 0)
                hgt = 5 if s._rand(nx_, row_y, 22) < 0.6 else 4
                s.rect(a, nx_, ny, nx_ + wdt, ny + hgt, "C1")
                s.rect(a, nx_, ny, nx_ + wdt, ny + 1, "N1")
                s.rect(a, nx_, ny + hgt, nx_ + wdt, ny + hgt + 1, "T6")
                marks[ny:ny + hgt + 1, nx_:nx_ + wdt] = True
            x += 14
    # base and waterline
    s.rect(a, 84, WL - 4, 173, WL, "C2")
    s.rect(a, 84, WL - 4, 173, WL - 3, "C3")
    # water
    s.rect(a, 0, WL, W, H, "C1")
    s.rect(a, 0, WL + 30, W, H, "T1")
    for x in range(W):
        y2 = WL + 30 + int(2 * math.sin(x * 0.19))
        a[WL + 30:y2 + 1, x, :3] = s.rgb("C1")
    # reflection of the pillar, clusters breaking up with depth
    src = a.copy()
    for y in range(WL + 1, H):
        sy = 2 * WL - y
        if sy < 0:
            continue
        depth = (y - WL) / (H - WL)
        band = (y - WL) // 2
        x = 84 + int(s._rand(band, 1) * 3)
        while x < 173:
            seg = 3 + int(s._rand(band, x, 2) * 7)
            keep = s._rand(band, x // 6, 3) < (0.97 - 0.62 * depth)
            dx = int(round(1.5 * math.sin(band * 1.3)))
            if keep:
                for xx_ in range(x, min(173, x + seg)):
                    sx = min(W - 1, max(0, xx_ - dx))
                    h_ = "%02X%02X%02X" % tuple(src[sy, sx, :3])
                    nm = s.NAME.get(h_, "C1")
                    order = ["N1", "C1", "C2", "C3", "C4", "T5", "T6"]
                    if nm in order:
                        i = order.index(nm)
                        a[y, xx_, :3] = s.rgb(order[max(1, i - 1)] if nm != "T6" else "C4")
            x += seg + (1 if keep else 2)
    # far columns' reflections: short dark dashes
    for (x0, x1) in cols_x:
        for y in range(WL + 2, WL + 40, 3):
            if s._rand(x0, y) < 0.6:
                ln = 3 + int(s._rand(x0, y, 1) * 8)
                s.rect(a, x0 + int(s._rand(y, x0) * 6), y, min(x1, x0 + ln + 2), y + 2, "C2")
    # waterline: broken 1 px T6 with a few longer glints by the pillar
    for x in range(78, 180):
        if s._rand(x // 3, 7) < 0.7:
            a[WL, x, :3] = s.rgb("T6")
    s.rect(a, 72, WL + 2, 80, WL + 3, "T4")
    s.rect(a, 176, WL + 2, 188, WL + 3, "T4")
    s.rect(a, 98, WL + 5, 104, WL + 6, "T5")
    s.rect(a, 150, WL + 6, 158, WL + 7, "T5")
    # ripple dashes across the open water
    for i in range(26):
        x0 = int(s._rand(i, 41) * 240)
        y0 = WL + 6 + int(s._rand(i, 42) * 52)
        if 80 < x0 < 176 and y0 < WL + 40:
            continue
        ln = 2 + int(s._rand(i, 43) * 6)
        s.rect(a, x0, y0, x0 + ln, y0 + 1, "T3" if y0 > WL + 28 else "T4")
    # verdigris streaks running down from the joints (Drowned Teal)
    for i in range(9):
        x = 96 + int(s._rand(i, 51) * 66)
        y0 = (40, 58, 76, 94, 112)[i % 5] + 3
        ln = 3 + int(s._rand(i, 52) * 7)
        for y in range(y0, min(WL - 5, y0 + ln)):
            if shaft[y, x] and not marks[y, x]:
                a[y, x, :3] = s.rgb("T3" if y < y0 + ln - 2 else "T2")
    # the Coalhand lantern on a hook on the pillar's left, its reflection
    s.line(a, 88, 44, 82, 44, "N4")
    s.line(a, 82, 44, 82, 47, "N4")
    lantern = [
        ".ooo.",
        "oNNNo",
        "oyFyo",
        "oFfFo",
        "oyfyo",
        "oNNNo",
        ".ooo.",
    ]
    s.draw(a, 80, 47, lantern, {"o": "N1", "N": "N4", "y": "N6", "F": "F5", "f": "F4"})
    for (yy0, ln) in ((WL + 3, 3), (WL + 7, 2), (WL + 12, 2)):
        s.rect(a, 81, yy0, 81 + ln, yy0 + 1, "F4")
    # the reflected marks, one step darker than the marks above
    for row_y in (60, 78, 96):
        ry = 2 * WL - row_y - 6
        if ry + 6 >= H:
            continue
        x = 101
        while x + 8 <= 157:
            for nx_ in (x, x + 5):
                if s._rand(row_y, nx_) < 0.75:
                    s.rect(a, nx_, ry, nx_ + 3, ry + 2, "N1")
                    s.rect(a, nx_, ry + 2, nx_ + 3, ry + 3, "T4")
            x += 14
    return a


def bell_reflections(a, bells, wl, bottom):
    """Critic A 3 and B 4 for the bell chamber: the striped reflections are
    erased and rebuilt from the bells themselves, mirrored below the
    waterline in 2 px clusters that break up and widen with depth (tones one
    step down), with 3 to 5 broken ripple dashes of varied length under each
    bell; the ruled dashed waterline becomes a few glints by the bell mouths
    only. bells: [(x0, y0, x1, y1, mouth_y)]."""
    src = a.copy()
    order = ["N1", "C1", "C2", "C3", "T3", "T4", "T5", "T6"]
    drawn = np.zeros((H, W), bool)
    for bi, (x0, y0, x1, y1, my) in enumerate(bells):
        cx = (x0 + x1) / 2.0
        for y in range(wl + 2, bottom):
            dy = y - wl
            sy = my - (dy - 2) * 0.8
            if sy < y0:
                break
            band = dy // 2
            spread = 1.0 + dy / 90.0
            x = int(cx - (cx - x0) * spread)
            xe = int(cx + (x1 - cx) * spread)
            while x < xe:
                seg = 3 + int(s._rand(bi, band, x // 4) * 6)
                keep = s._rand(bi, band, x // 5, 9) < (0.55 - 0.45 * dy / (bottom - wl))
                if keep:
                    for xx in range(x, min(xe, x + seg)):
                        sx = int(round(cx + (xx - cx) / spread))
                        h_ = "%02X%02X%02X" % tuple(src[int(sy), min(W - 1, max(0, sx)), :3])
                        nm = s.NAME.get(h_, "")
                        if nm in order and order.index(nm) >= 4:
                            a[y, xx, :3] = s.rgb(order[order.index(nm) - 2])
                            drawn[y, xx] = True
                x += seg + 2 + int(s._rand(bi, band, x) * 4)
        # ripple dashes under the bell, wider lower down
        for k in range(5):
            ry = wl + 8 + k * 10 + int(s._rand(bi, k) * 4)
            if ry >= bottom:
                break
            ln = 2 + int(s._rand(bi, k, 1) * 6) + k
            rx = int(cx - ln / 2 + (s._rand(bi, k, 2) - 0.5) * (x1 - x0) * 0.6)
            s.rect(a, rx, ry, rx + ln, ry + 1, "T5" if k < 2 else "T4")
            drawn[ry, rx:rx + ln] = True
        # glints at the waterline beside the mouth only
        for gx, gy, gl in ((x0 - 2, wl + 1, 3), (x1 - 1, wl, 2)):
            s.rect(a, gx, gy, gx + gl, gy + 1, "T6")
            drawn[gy, gx:gx + gl] = True
    return drawn


def _shift_rows(a, x0, x1, y0, y1, dy):
    """Moves the slice x0..x1, rows y0..y1 by dy rows (fills from the edge
    row it leaves behind)."""
    sl = a[y0:y1, x0:x1].copy()
    if dy > 0:
        a[y0 + dy:y1, x0:x1] = sl[:y1 - y0 - dy]
        a[y0:y0 + dy, x0:x1] = sl[0:1]
    elif dy < 0:
        k = -dy
        a[y0:y1 - k, x0:x1] = sl[k:]
        a[y1 - k:y1, x0:x1] = sl[-1:]


def hymn_choir(a):
    """Critic A 6: break the clone row. Two singers are mirrored (head tilt
    and hair fall the other way), four stand at different heights, three
    sing with wider open mouths, and the outermost singer on the right
    (x 233 to 256) is gone: a dark column stands there, so the row stops
    being a frieze. The dark gap figure at x 116 to 145 is untouched."""
    drawn = np.zeros((H, W), bool)
    for (x0, x1) in ((35, 66), (208, 233)):
        a[56:134, x0:x1] = a[56:134, x0:x1][:, ::-1].copy()
    for (x0, x1, dy) in ((4, 35, -3), (66, 97, 2), (146, 178, -2), (178, 208, 3)):
        _shift_rows(a, x0, x1, 50, 134, dy)
    # the outermost singer becomes a dark column with its broken reflection
    s.rect(a, 233, 40, 256, 134, "N1")
    s.rect(a, 238, 40, 252, 134, "C2")
    s.rect(a, 240, 40, 242, 134, "C3")
    s.rect(a, 250, 40, 252, 134, "C1")
    s.rect(a, 236, 36, 254, 40, "C2")
    s.rect(a, 236, 36, 254, 37, "C3")
    s.rect(a, 233, 134, 256, 186, "C1")
    for y in range(136, 184, 3):
        if s._rand(y, 233) < 0.7:
            ln = 3 + int(s._rand(y, 7) * 8)
            x = 236 + int(s._rand(y, 8) * 6)
            s.rect(a, x, y, min(256, x + ln), y + 2, "C2")
    drawn |= s.box([(233, 36, 256, 186)])
    for (cx, my) in ((24, 74), (74, 79), (193, 80)):
        drawn |= s.draw(a, cx - 1, my, [".oo.", "oNNo", "oNNo", ".oo."][1:3], {"o": "T2", "N": "N1"})
    return drawn


def reliquary(a):
    """Critic B 3: the light goes to the chest. The statue's forearm (three
    stacked bright ovals at x 136 to 158, y 48 to 124) is redrawn as one
    tapered stone limb in Steel and Damp with a fist closed round the chain;
    the chain is 2 px Pewter links from the lock to the fist; the chest lid
    gets a T5 caustic rim and a 2 x 2 Gold lock glint; bubbles rise from the
    lid as a short column of 2 x 2 Ice dots."""
    drawn = np.zeros((H, W), bool)
    # clear the old bright arm to the robe's shadow tone first
    old = s.box([(132, 44, 164, 128)]) & s.mask_of(a, ["T5", "T6", "C5", "C6", "T4"])
    a[old, :3] = s.rgb("C2")
    # a robe fold falls where the old arm hung
    for x in range(138, 160):
        for y in range(48, 112):
            if (x - 138) % 7 == 0 and s._rand(x, y // 9) < 0.7:
                a[y, x, :3] = s.rgb("C1")
    drawn |= relic_arm(a)
    # chain: 2 px links from the lock (about x 112, y 128) to the fist
    x, y = 112, 128
    tx, ty = 141, 118
    n = 8
    for i in range(n + 1):
        px = int(round(x + (tx - x) * i / n))
        py = int(round(y + (ty - y) * i / n))
        if i % 2 == 0:
            drawn |= s.draw(a, px - 2, py - 1, [".oo.", "oNNo", ".oo."], {"o": "N4", "N": "N6"})
        else:
            drawn |= s.draw(a, px - 1, py - 1, ["N", "N", "o"], {"o": "N4", "N": "N6"})
    # chest lid rim and lock glint
    lid = s.box([(52, 112, 122, 124)]) & s.mask_of(a, ["C2", "C3", "C4", "T3", "T4"])
    top = s.inner_edge(lid | s.box([(52, 124, 122, 130)]) & False, "top")
    ys, xs = np.nonzero(lid)
    if len(ys):
        for x_ in range(xs.min(), xs.max() + 1):
            col = np.nonzero(lid[:, x_])[0]
            if len(col):
                a[col.min(), x_, :3] = s.rgb("T5")
                drawn[col.min(), x_] = True
    drawn |= s.draw(a, 104, 129, ["oo", "GS", "GG"][1:], {"G": "F5", "S": "F6", "o": "W2"})
    # bubbles
    for (bx, by) in ((80, 104), (82, 97), (79, 90), (81, 83)):
        drawn |= s.draw(a, bx, by, ["II", "II"], {"I": "C6"})
    return drawn


def limb(a, p0, p1, w0, w1, lit="C4", mid="C3", dark="C2", edge="C1"):
    """A tapered limb from p0 to p1 (widths w0 to w1), shaded across its
    width: lit on the left third, mid, dark on the right, with a selective
    outline one step darker than the dark tone. Returns its mask."""
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    (x0, y0), (x1, y1) = p0, p1
    dx, dy = x1 - x0, y1 - y0
    L2 = dx * dx + dy * dy
    t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / L2, 0, 1)
    px, py = x0 + t * dx, y0 + t * dy
    dist = np.hypot(xx - px, yy - py)
    half = (w0 + (w1 - w0) * t) / 2.0
    m = dist <= half
    # signed side: negative is the left of the limb seen on screen
    side = ((xx - px) * (-dy) + (yy - py) * dx) / np.sqrt(L2)
    rel = side / np.maximum(half, 0.5)
    inner = ndimage.binary_erosion(m)
    a[m & (rel <= -0.3), :3] = s.rgb(lit)
    a[m & (rel > -0.3) & (rel < 0.4), :3] = s.rgb(mid)
    a[m & (rel >= 0.4), :3] = s.rgb(dark)
    a[m & ~inner, :3] = s.rgb(edge)
    return m


def relic_arm(a):
    """The statue's forearm from the elbow down to a fist on the chain."""
    m = limb(a, (166, 70), (147, 114), 11, 8)
    m |= s.draw(a, 140, 111, [
        "..ooooooo..",
        ".oCCCCccdo.",
        "oCcCcCcCcdo",
        "oCcccccccdo",
        "occcccccddo",
        ".oddddddoo.",
        "..ooooooo..",
    ], {"o": "C1", "C": "C4", "c": "C3", "d": "C2"})
    return m


def groom(a):
    """Critic B 6: a 1 px Frost cold rim down Rook's raised arm and his back
    with a Deep line outside it, so the coat leaves the background; the
    blobs right of him become two clear tables under cloths; his face in
    three skin tones (W2, W4, W5)."""
    drawn = np.zeros((H, W), bool)
    # background right: flat dark, two draped tables
    s.rect(a, 170, 52, 256, 150, "C1")
    for (x0, x1, top, drape) in ((178, 224, 92, 120), (220, 256, 106, 134)):
        s.rect(a, x0, top, x1, drape, "C2")
        s.rect(a, x0, top, x1, top + 1, "C3")
        for x in range(x0 + 3, x1 - 2, 6):
            s.rect(a, x, top + 3, x + 1, drape, "C1")
        s.rect(a, x0, drape, x1, drape + 1, "N1")
        s.rect(a, x0 + 4, drape + 1, x0 + 6, min(150, drape + 18), "N1")
        s.rect(a, x1 - 6, drape + 1, x1 - 4, min(150, drape + 18), "N1")
    # face to three tones
    face = s.box([(110, 42, 150, 92)])
    s.remap(a, [("W1", "W2"), ("W3", "W2"), ("W6", "W5")], face)
    fig = s.poly([(72, 36), (84, 34), (86, 50), (88, 70), (100, 78), (108, 72), (110, 52), (114, 42),
                  (126, 38), (140, 40), (148, 50), (148, 70), (160, 80), (166, 96), (168, 130), (170, 192),
                  (86, 192), (88, 160), (90, 120), (86, 92), (78, 78), (72, 62), (70, 48)])
    head = s.box([(104, 30, 152, 74), (66, 0, 92, 40)])
    lft = (s.inner_edge(fig, "left") | s.inner_edge(fig, "top")) & ~head & (np.mgrid[0:H, 0:W][1] < 120)
    rgt = s.inner_edge(fig, "right") & ~head & (np.mgrid[0:H, 0:W][1] > 140)
    out = s.outline(fig) & ~head
    a[out & ((np.mgrid[0:H, 0:W][1] < 120) | (np.mgrid[0:H, 0:W][1] > 140)), :3] = s.rgb("C1")
    a[lft | rgt, :3] = s.rgb("C5")
    drawn |= lft | rgt
    return drawn


def blob(a, cx, cy, rx, ry, base="C5", top="C6", low="C4", edge="N2"):
    """A lit ellipse: top rim row, base, a darker lower third and a
    selective outline one step under the low tone."""
    m = s.ellipse_mask(cx, cy, rx, ry)
    yy = np.mgrid[0:H, 0:W][0]
    a[m, :3] = s.rgb(base)
    a[m & (yy > cy + ry * 0.35), :3] = s.rgb(low)
    a[s.inner_edge(m, "top"), :3] = s.rgb(top)
    ring = m & ~ndimage.binary_erosion(m)
    a[ring & ~s.inner_edge(m, "top"), :3] = s.rgb(edge)
    return m


HAMMER = [
    "ooooooo",
    "ooooooo",
    "...o...",
    "...o...",
    "...o...",
    "...o...",
]


def coalhand_marks(a, spots):
    """Critic A 5: a small hammer glyph sunk into each of the nearest links:
    Ink groove with a Gold lower lip (top key light catches the cut's lower
    edge)."""
    drawn = np.zeros((H, W), bool)
    for (x0, y0) in spots:
        g = s.draw(a, x0, y0, HAMMER, {"o": "N1"})
        lip = np.zeros((H, W), bool)
        lip[1:, :] = g[:-1, :] & ~g[1:, :]
        a[lip, :3] = s.rgb("F5")
        drawn |= g | lip
    return drawn


def inpaint(a, m):
    """Fills a mask from the nearest unmasked pixels left and right in the
    same row (alternating sides, so the fill meets in the middle); used to
    take a prop out of a plate before the surface pass rebuilds the area."""
    ys, xs = np.nonzero(m)
    for y, x in zip(ys, xs):
        for dx in range(1, W):
            hit = None
            for xx in (x - dx, x + dx) if (x + y) % 2 else (x + dx, x - dx):
                if 0 <= xx < W and not m[y, xx]:
                    hit = xx
                    break
            if hit is not None:
                a[y, x, :3] = a[y, hit, :3]
                break


def clear_chandelier(a, box, chain=None):
    """Critic A 7: the shared Act 3 chandelier taken out. Only its own
    gilt and flame pixels (Oak, Gold, Spark) inside the box, and its chain
    box if given, are refilled from the nearest other pixel in the row, so
    the velvet halo and the statues either side keep their shapes."""
    m = s.box([box]) & s.mask_of(a, ["W1", "W2", "W3", "W4", "W5", "W6", "F4", "F5", "F6"])
    if chain is not None:
        m |= s.box([chain]) & ~s.mask_of(a, ["N1", "N2", "V1", "V2", "V3"])
    inpaint(a, m)
    return m

