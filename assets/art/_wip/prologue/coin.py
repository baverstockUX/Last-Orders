#!/usr/bin/env python3
"""Round 4 (critics/round3, items 2a and 2b): the coin 62 px across with a
thin edge and a worn, struck face; the old footprint repainted as table;
the hand shaded by planes; the trail a sheen in both frames; coin-b's
revealed table (and the hand's shadow, now inside the mask) repainted as
calm grain; the die face scaled with a solid pip; no Bone in the window.

The coin, two full-screen stills (opening-story.md Scene 2, as amended:
the insert becomes two 640 x 360 stills). Round 3 answers critic A items 2a
and 2b and critic B items 2a and 2b of round 2, and structural decision 4.

coin-a: the tinker's hand pushes ONE coin across the wet table, flagon face
up. coin-b: the same frame a moment later, the hand gone, the same coin now
lying die face up, his chair empty and his ale untouched.

Sources: raw/coina_9lEL0wemsx7GljVIYApi.png (generated) and
raw/coinb_NISrOXFT6uhYaKmNaDwt.png (an image edit of it with the hand
removed). Round 3 reframes closer: both are cropped to CROP (1024 x 576 of
the 1280 x 720 source, a 1.25x push in) so the coin sits nearer the centre
and larger, the mug is a partial edge at the right and only the top strip
of the window remains.

Both are quantised material by material (tools/bandq.py). Then, identically
in both: the table calmed (grain runs merged along the planks, short Ink
cracks dropped), the chair behind the table redrawn flat (Char body, Dark
oak faces, an Oak top edge where the window catches it), the window's Bone
kept to its top rows, the foam held at Pewter, the mug one step darker, and
the wet trail of the push painted behind the coin. The hand (coin-a only)
is one step darker than round 2 with a Honey rim only along the top edge of
the fingers and knuckles. The coin is drawn by hand: tarnished silver, a
thin milled edge, Bone only on its top rim, so it is the lightest thing in
the frame.

coin-b is coin-a pixel for pixel outside one mask round the hand, arm and
coin (MASK_B). Inside the mask the table comes from the edit, the wall is
flat dark plaster continuing coin-a's, the chair is completed in coin-a's
flat values, and the coin shows the die face. build() checks the lock on
every run and prints the count.
"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
import bandq  # noqa: E402
from pal import rgba, sweep, RGB, isolated  # noqa: E402

RAW = os.path.join(HERE, "raw")
OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))
SRC_A = os.path.join(RAW, "coina_9lEL0wemsx7GljVIYApi.png")
SRC_B_EDIT = os.path.join(RAW, "coinb_NISrOXFT6uhYaKmNaDwt.png")
W, H = 640, 360
CROP = (54, 60, 1078, 636)

# Coin geometry on the 640 x 360 grid.
CX, CY, RA, RB, THICK = 284, 232, 31, 16, 2
# Where round 3's coin (and the source's coin with its brown underside)
# lay: repainted as table before the smaller coin is drawn.
OLD_COIN = (300, 248, 58, 36)
OLD_SHIFT = (0, 70)


def table_mask():
    yy, xx = np.mgrid[0:H, 0:W]
    return yy > (121 - 0.045 * xx)


def cup_mask():
    return bandq.poly_mask(H, W, [(531, 40), (544, 21), (579, 12), (629, 9), (685, 12), (716, 21), (729, 35),
                                  (766, 45), (766, 240), (726, 250), (721, 290), (691, 302), (616, 308),
                                  (554, 300), (535, 285), (531, 262)])


def load(path):
    return bandq.small(Image.open(path).convert("RGB").crop(CROP))


def materials(arr, with_hand):
    L, hu, ch = bandq.hue_chroma(arr)
    table = table_mask()
    cup = cup_mask()
    handbox = bandq.box(H, W, 0, 0, 340, 236) & with_hand
    skin = handbox & (ch > 9) & (hu > 20) & (hu < 75) & (L > 18)
    if skin.any():
        # Only the hand itself: components under 200 px are table glints.
        from scipy import ndimage
        lab, n = ndimage.label(skin)
        sizes = ndimage.sum(skin, lab, range(1, n + 1))
        skin = np.isin(lab, 1 + np.nonzero(sizes >= 200)[0])
    window = bandq.box(H, W, 379, 0, 554, 28) & (L > 30)
    mats = [
        # The hand one step darker than round 2 (no Honey from the
        # quantiser; the rim is drawn).
        {"name": "skin", "mask": skin, "ramp": ["W1", "W2", "W3", "W4"], "lo": 3, "hi": 99.5,
         "stops": [0.0, 0.32, 0.66, 0.98]},
        {"name": "cup_iron", "mask": cup & (ch < 3.6) & (L < 40), "ramp": ["N1", "N3", "N4", "N5"], "lo": 2, "hi": 99},
        {"name": "foam", "mask": cup & (L >= 40), "ramp": ["N5", "N6"], "lo": 0, "hi": 100},
        {"name": "cup", "mask": cup, "ramp": ["N1", "W1", "W2"], "lo": 2, "hi": 99, "stops": [0.0, 0.4, 0.85]},
        {"name": "window", "mask": window, "ramp": ["N4", "N5", "N6", "N7"], "lo": 2, "hi": 99},
        {"name": "table", "mask": table, "ramp": ["N1", "W1", "W2", "W3", "N5", "N6"], "lo": 1, "hi": 99.7,
         "stops": [0.0, 0.24, 0.55, 0.86, 0.95, 1.02]},
        {"name": "room", "mask": np.ones((H, W), bool), "ramp": ["N1", "N2", "N3", "N4", "N5"], "lo": 1, "hi": 99.5,
         "stops": [0.0, 0.22, 0.48, 0.75, 1.0]},
    ]
    return mats, skin


def is_col(a, names):
    m = np.zeros((H, W), bool)
    for n in names:
        m |= np.all(a[..., :3] == RGB[n], -1)
    return m


def calm_hand(a, skin):
    """Critic A 2a (cleanliness): the hand's wrinkle noise merged into
    larger planes by a 5 x 5 mode filter on its tones."""
    from scipy import ndimage
    names = ["W1", "W2", "W3", "W4"]
    lab = np.full((H, W), -1)
    for i, n in enumerate(names):
        lab[is_col(a, [n]) & skin] = i
    votes = [ndimage.convolve((lab == i).astype(float), np.ones((5, 5)), mode="nearest") for i in range(4)]
    best = np.argmax(np.stack(votes), 0)
    m = skin & (lab >= 0)
    for i, n in enumerate(names):
        a[m & (best == i)] = rgba(n)


def calm_table(a, keep, crack=30):
    """Critic A 2a fix 4: merge the table's streaks into longer grain runs
    (a 1 x 9 mode filter along the planks) and drop the short Ink cracks
    (components under 30 px go to Char), keeping the long plank seams."""
    from scipy import ndimage
    table = table_mask() & ~cup_mask() & ~keep
    names = ["N1", "W1", "W2", "W3", "N5", "N6"]
    lab = np.full((H, W), -1)
    for i, n in enumerate(names):
        lab[is_col(a, [n]) & table] = i
    votes = []
    k = np.ones((1, 9))
    for i in range(len(names)):
        votes.append(ndimage.convolve((lab == i).astype(float), k, mode="nearest"))
    best = np.argmax(np.stack(votes), 0)
    # Keep glints (N5, N6) and seams as they are; merge the wood tones.
    wood = table & np.isin(lab, [1, 2, 3])
    for i, n in enumerate(names):
        if i in (1, 2, 3):
            a[wood & (best == i)] = rgba(n)
    ink = is_col(a, ["N1"]) & table
    cl, n = ndimage.label(ink, structure=np.ones((3, 3)))
    if n:
        sizes = ndimage.sum(ink, cl, range(1, n + 1))
        small = np.isin(cl, 1 + np.nonzero(sizes < crack)[0])
        a[small] = rgba("W1")


CHAIR = dict(lpost=(142, 158), rpost=(300, 320), top=8, rail=(10, 44), slats=((182, 192), (218, 228), (252, 262),
                                                                                (280, 290)))


def draw_chair(a, occluded):
    """The chair behind the table, flat and backlit by the window: a Soot
    body, Char on the posts' and slats' inner faces, a Dark oak W2 top edge
    where the window light catches it (critic B 2b fix 2: the empty seat must read). Drawn on
    pixels not in occluded (the arm in coin-a)."""
    tb = table_mask()
    m = np.zeros((H, W), bool)
    face = np.zeros((H, W), bool)
    lit = np.zeros((H, W), bool)
    yy, xx = np.mgrid[0:H, 0:W]
    for (x0, x1) in (CHAIR["lpost"], CHAIR["rpost"]):
        m |= (xx >= x0) & (xx < x1) & (yy >= CHAIR["top"])
        face |= (xx >= x0 + 2) & (xx < x0 + 6) & (yy >= CHAIR["top"] + 2)
        lit |= (xx >= x0) & (xx < x1) & (yy >= CHAIR["top"]) & (yy < CHAIR["top"] + 2)
    # The crest rail, a shallow arch.
    r0, r1 = CHAIR["rail"]
    arch = np.round(3 * np.sin(np.pi * np.clip((xx - 158) / 142.0, 0, 1))).astype(int)
    rail = (xx >= 158) & (xx < 300) & (yy >= r0 - arch) & (yy < r1 - arch // 2)
    m |= rail
    lit |= rail & (yy < r0 - arch + 2)
    face |= rail & (yy >= r1 - arch // 2 - 4)
    for (x0, x1) in CHAIR["slats"]:
        s = (xx >= x0) & (xx < x1) & (yy >= r1 - 2)
        m |= s
        face |= s & (xx < x0 + 3)
    m &= ~tb
    draw = m & ~occluded
    a[draw] = rgba("N2")
    a[draw & face] = rgba("W1")
    a[draw & lit] = rgba("W2")
    return m


def window_step(a):
    """Critic A 2a fix 1; round 4: the window has no Bone left at all (it
    is Pewter at most), so the coin's Bone rim and relief are the only
    Bone in coin-a and the coin is the brightest thing in the frame. Done
    identically in both frames, so the lock holds."""
    box = bandq.box(H, W, 379, 0, 554, 28)
    a[box & is_col(a, ["N7"])] = rgba("N6")


KNUCKLES = (140, 60, 262, 122)


def hand_rim(a, skin):
    """Honey rim only along the top edge of the fingers and knuckles (the
    window behind catches them); the back of the hand stays W2 to W4."""
    up = np.zeros_like(skin)
    up[1:] = skin[:-1]
    top = skin & ~up
    zone = bandq.box(H, W, *KNUCKLES)
    a[top & zone] = rgba("W5")
    # A second rim pixel under the first on the knuckle ridge, so it never
    # leaves a lone pixel.
    top2 = np.zeros_like(top)
    top2[1:] = (top & zone)[:-1]
    a[top2 & skin & is_col(a, ["W4"])] = rgba("W5")
    return top | top2


def wet_trail(a, protect):
    """Round 5 (critic A 2a fix 2, critic B 2a fix 2): the wet trail of the
    push is a broad, broken smear of darker wet wood, not a thread. It runs
    about 40 px back from the coin's left edge, 5 px tall by the coin and
    3 px at its far end, with ragged top and bottom edges (a fixed per-column
    pattern) and two short gaps where the wood dried; the wet wood is Char
    (W1) laid over the board, so it is one step darker than the Dark oak
    round it, and its upper 1 to 2 rows hold the window's grey (Umbra, a
    cool tone the dry board never has), broken every 11 px. No 1 px core and no alternating dashes: only three sparse cool
    glints (Ash, 4 to 6 px) on its upper edge where the window catches the
    water. Identical in both frames (only the hand's skin is protected in
    coin-a). Returns the pixels it drew, so the orphan sweep keeps them."""
    x_end = CX - RA - 1
    done = np.zeros((H, W), bool)

    def put(x, y, col):
        if not protect[y, x]:
            a[y, x] = rgba(col)
            done[y, x] = True
    top_j = (0, 0, 1, 0, -1, 0, 0, 1, 1, 0, 0, -1, 0, 1, 0, 0, 0, 1)
    bot_j = (0, 1, 0, 0, 0, -1, 0, 0, 1, 0, -1, 0, 0, 0, 1, 0, 0, -1)
    for k in range(0, TRAIL_LEN):
        if k in TRAIL_GAPS:
            continue
        x = x_end - k
        yc = CY + 4 - k // 7
        h = trail_h(k)
        # Round 6 (critic B 2a fix 3): the first TRAIL_SOLID px from the
        # coin are one unbroken smear, 6 px tall, its Umbra upper line
        # continuous (no top jitter, no breaks); then it breaks up.
        y0 = yc - h // 2 + (0 if k < TRAIL_SOLID else top_j[k % len(top_j)])
        y1 = yc - h // 2 + h + bot_j[(k * 7) % len(bot_j)]
        for y in range(y0, y1):
            if tuple(a[y, x, :3]) != RGB["N1"] or k < TRAIL_SOLID:
                # The upper rows hold the grey of the window in the water
                # (Umbra, cool); the rest is soaked wood (Char).
                cool = (y - y0) < (2 if h >= 4 else 1) and (k < TRAIL_SOLID or k % 11 not in (5, 6))
                put(x, y, "N3" if cool else "W1")
    # Round 6 (critic A 2a fix 3): two joined glints on one row each, a
    # 4 px Ash run by the coin and a 3 px Dusk run further back.
    for (k0, n, col) in TRAIL_GLINTS:
        yc = CY + 4 - k0 // 7
        y = yc - trail_h(k0) // 2
        for k in range(k0, k0 + n):
            put(x_end - k, y, col)
    return done


def trail_h(k):
    return 6 if k < TRAIL_SOLID else (4 if k < 30 else 3)


TRAIL_LEN = 40
TRAIL_GAPS = (23, 24, 34)
# (start px from the coin, length, colour): glints on the smear's upper edge.
TRAIL_GLINTS = ((2, 4, "N5"), (13, 3, "N4"))
TRAIL_SOLID = 20

# Round 5 (critic A 2a fix 1, critic B 2a fix 1): the relief is a tankard
# silhouette, not a boxed glyph: a foam lip overhanging the rim (Bone),
# an Ash line under the foam, a tapering body lit Bone on its left half and
# Pewter on its right, a 1 px Ash right edge with a Dusk cast shadow, an
# open D-handle on the right (Bone top, Pewter loop, Ash outer edge) round
# a 2 x 3 Char hole, and a flared foot. No frame round it: it stands on
# the coin's own Pewter face.
FLAGON = [
    "..L.LL.LL.L.......",
    ".LLLLLLLLLLLL.....",
    "LLLLLLLLLLLLLA....",
    ".AAAAAAAAAAAAD....",
    ".LLLLLLPPPPALLA...",
    ".LLLLLLPPPPAPPPA..",
    ".LLLLLLPPPPARRPAD.",
    "..LLLLLPPPPARRPAD.",
    "..LLLLLPPPPARRPAD.",
    "..LLLLLPPPPAPPAAD.",
    "..LLLLLPPPPAAADD..",
    "..LLLLLPPPPAD.....",
    ".LLLLLLPPPPPAD....",
    ".AAAAAAAAAAAAD....",
]
FLAGON_AT = (CX - 8, CY - 5)


def flagon_relief(a, protect):
    key = {"L": "N7", "P": "N6", "A": "N5", "D": "N4", "R": "W1"}
    ox, oy = FLAGON_AT
    for dy, line in enumerate(FLAGON):
        for dx, ch in enumerate(line):
            if ch in key and not protect[oy + dy, ox + dx]:
                a[oy + dy, ox + dx] = rgba(key[ch])


def ellipse_mask(cx, cy, ra, rb):
    yy, xx = np.mgrid[0:H, 0:W]
    return ((xx - cx + 0.5) / ra) ** 2 + ((yy - cy + 0.5) / rb) ** 2 <= 1.0


def draw_coin(a, face, protect):
    """Round 4 (critic A 2a fix 1, critic B 2a fixes 1 and 2): the coin
    scaled to the hand, 62 px across (about three fingertips), under the
    index and middle fingertips. A thin edge: 2 px of milled Ash (Dusk
    ticks every third column) over a 1 px Ink contact shadow, 3 to 4 px in
    all; round 3's brown underside band is gone (repaint_old_coin). The
    face is worn tarnished silver: Pewter, a Bone upper rim and an Ash
    lower rim, a broken Dark oak tarnish arc in the lower third, four Ash
    scuffs, and the relief struck (Bone on its upper-left edges, Ash on
    its lower-right, Pewter fill), so the coin's Bone is the brightest
    mark in coin-a."""
    top = ellipse_mask(CX, CY, RA, RB)
    side = np.zeros_like(top)
    for k in range(1, THICK + 1):
        side |= ellipse_mask(CX, CY + k, RA, RB)
    side &= ~top
    allm = top | side
    pad = np.pad(allm, 1)
    ring = (pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]) & ~allm

    def paint(mask, col):
        a[mask & ~protect] = rgba(col)
    paint(ring, "N1")
    yy, xx = np.mgrid[0:H, 0:W]
    paint(side, "N5")
    paint(side & ((xx % 3) == 0), "N4")
    paint(top, "N6")
    inner = ellipse_mask(CX, CY, RA - 3, RB - 2)
    rimband = top & ~inner
    paint(rimband & (yy >= CY + 2), "N5")
    paint(rimband & (yy < CY - 6), "N7")
    # A soft Ash crescent inside the lower rim: the face is slightly dished.
    paint(inner & ~ellipse_mask(CX, CY - 3, RA - 4, RB - 3) & (yy > CY + 4), "N5")
    # The tarnish arc, broken, in the lower third.
    t_in = ellipse_mask(CX, CY, RA - 6, RB - 4)
    tring = ellipse_mask(CX, CY, RA - 5, RB - 3) & ~t_in
    paint(tring & (yy > CY + 3) & ((xx // 4) % 3 != 0), "W2")
    if face == "flagon":
        flagon_relief(a, protect)
    else:
        die_face(a, protect)
    # Ash scuffs across the face (short diagonal strokes).
    for (x, y, n) in SCUFFS:
        for k in range(n):
            if top[y + k // 2, x + k] and not protect[y + k // 2, x + k] and \
                    tuple(a[y + k // 2, x + k, :3]) == RGB["N6"]:
                a[y + k // 2, x + k] = rgba("N5")
    return allm | ring


SCUFFS = ((CX - 24, CY - 4, 4), (CX + 14, CY - 9, 3), (CX + 16, CY + 3, 4), (CX - 18, CY + 5, 3))


def die_face(a, protect):
    """Critic A 2b fix 1 and critic B 2b fix 1: a die face struck in relief,
    a square turned about 18 degrees on the coin and foreshortened to its
    ellipse: round 4 scales it with the coin to a parallelogram about
    18 x 11 (corners (4,0), (18,1), (16,10), (1,9) from its box), clean straight edges. A Bone face; the lower and
    right edges bevelled Ash over Pewter (the faces turned from the light),
    so it stands up off the coin like a cube face set in it; a Char recess
    round it; one solid 3 x 2 Ink pip."""
    from PIL import ImageDraw
    im = Image.new("L", (W, H), 0)
    ox, oy = CX - 9, CY - 6
    ImageDraw.Draw(im).polygon([(ox + 4, oy), (ox + 18, oy + 1), (ox + 16, oy + 10), (ox + 1, oy + 9)], fill=1)
    face = np.asarray(im) > 0
    pad = np.pad(face, 1)
    recess = (pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]) & ~face
    down_edge = face & ~pad[2:, 1:-1]
    right_edge = face & ~pad[1:-1, 2:]
    down2 = face & np.roll(down_edge, -1, 0) & ~down_edge

    def paint(m, col):
        a[m & ~protect] = rgba(col)
    paint(recess, "W1")
    paint(face, "N7")
    paint(down2 | right_edge, "N6")
    paint(down_edge, "N5")
    # Round 4 (critic A 2b fix 3): a solid 3 x 2 Ink pip.
    px, py = ox + 8, oy + 4
    a[py:py + 2, px:px + 3] = rgba("N1")


def repaint_old_coin(a, keep):
    """Round 4 (critic B 2a fix 1): the source's coin was twice the size,
    with a brown underside band. Its whole footprint (OLD_COIN) is
    repainted as table, copied from the board OLD_SHIFT below it (the
    nearest stretch with the fewest seams), before the smaller coin is drawn. Pixels in keep (the hand) are
    left alone."""
    cx, cy, ra, rb = OLD_COIN
    dx, dy = OLD_SHIFT
    zone = ellipse_mask(cx, cy, ra, rb) & table_mask() & ~keep
    ys, xs = np.nonzero(zone)
    a[ys, xs] = a[ys + dy, xs + dx]


def plane_hand(a, skin):
    """Round 4 (critic A 2a fix 2): the hand shaded by planes, not blots.
    The finger gaps (long Char runs in the calmed hand) become Dark oak
    lines; every finger and the back of the hand is then Oak, with a Tan
    top plane (the 4 rows under any edge or gap above it) and a Dark oak
    underside (the 2 rows over any edge below it), so no Tan blot floats
    free. The Honey rim (hand_rim) is limited to the knuckle tops."""
    from scipy import ndimage
    gap = skin & is_col(a, ["W1"])
    lab, n = ndimage.label(gap, structure=np.ones((3, 3)))
    creases = []
    if n:
        sizes = ndimage.sum(gap, lab, range(1, n + 1))
        # Round 6 (round 5 critic A 2a fix 1): the short dark pockets on
        # the fingers (14 to CREASE_MAX px) read as holes. They are filled
        # with the finger's planes and redrawn below as 1 px creases.
        for i in np.nonzero((sizes >= 14) & (sizes <= CREASE_MAX))[0]:
            ys, xs = np.nonzero(lab == i + 1)
            creases.append((ys.mean(), xs.mean(), np.cov(np.stack([ys, xs]))))
        gap = np.isin(lab, 1 + np.nonzero(sizes > CREASE_MAX)[0])
    solid = skin & ~gap
    # Small pockets of non-skin enclosed by the hand are hand too.
    shut = ndimage.binary_fill_holes(skin) & ~skin
    hl, hn = ndimage.label(shut)
    if hn:
        hs = ndimage.sum(shut, hl, range(1, hn + 1))
        for i in np.nonzero(hs <= CREASE_MAX)[0]:
            ys, xs = np.nonzero(hl == i + 1)
            if len(ys) >= 3:
                creases.append((ys.mean(), xs.mean(), np.cov(np.stack([ys, xs])) if len(ys) > 1 else np.eye(2)))
        solid |= np.isin(hl, 1 + np.nonzero(hs <= CREASE_MAX)[0])
    skin = skin | solid
    up = np.zeros_like(solid)
    for k in range(1, 5):
        sh = np.zeros_like(solid)
        sh[k:] = solid[:-k]
        up |= solid & ~sh
    down = np.zeros_like(solid)
    for k in range(1, 3):
        sh = np.zeros_like(solid)
        sh[:-k] = solid[k:]
        down |= solid & ~sh
    a[solid] = rgba("W3")
    a[solid & up] = rgba("W4")
    a[solid & down & ~up] = rgba("W2")
    a[gap] = rgba("W2")
    # The deepest part of each gap, where it meets the palm, stays Char.
    a[gap & ndimage.binary_erosion(gap, iterations=1)] = rgba("W1")
    # Clusters of 2 px or fewer inside the hand take the commonest hand
    # tone round them, so the planes stay whole.
    names = ["W1", "W2", "W3", "W4"]
    for _ in range(4):
        lab = np.full((H, W), -1)
        for i, nm in enumerate(names):
            lab[is_col(a, [nm]) & skin] = i
        small = np.zeros((H, W), bool)
        for i in range(4):
            cl, k = ndimage.label(lab == i)
            if k:
                sz = ndimage.sum(np.ones((H, W)), cl, range(1, k + 1))
                small |= np.isin(cl, 1 + np.nonzero(sz <= 2)[0])
        if not small.any():
            break
        votes = np.stack([ndimage.convolve(((lab == i) & ~small).astype(float), np.ones((3, 3)), mode="nearest")
                          for i in range(4)])
        best = np.argmax(votes, 0)
        for i, nm in enumerate(names):
            a[small & (votes.max(0) > 0) & (best == i)] = rgba(nm)
    # Round 6: each former pocket becomes a soft crease, a 1 px Dark oak
    # line 4 px long along the finger (the pocket's long axis), never a
    # dot, with one Honey pixel on its upper lip where it lies on the Tan
    # top plane. No Char and no Ink inside the fingers.
    drawn_c = np.zeros((H, W), bool)
    for (my, mx, cov) in creases:
        w, v = np.linalg.eigh(cov)
        dy, dx = v[:, int(np.argmax(w))]
        if dx < 0:
            dy, dx = -dy, -dx
        pts = []
        for t in (-1.5, -0.5, 0.5, 1.5):
            p = (int(round(my + dy * t)), int(round(mx + dx * t)))
            # 4-connected steps, so the orphan sweep keeps the line whole.
            if pts and p[0] != pts[-1][0] and p[1] != pts[-1][1]:
                pts.append((pts[-1][0], p[1]))
            if p not in pts:
                pts.append(p)
        if not all(solid[y, x] for (y, x) in pts):
            continue
        for (y, x) in pts:
            a[y, x] = rgba("W2")
            drawn_c[y, x] = True
        # Two Honey pixels side by side on the upper lip, on the Tan plane.
        lip = [(y - 1, x) for (y, x) in pts if solid[y - 1, x] and (y - 1, x) not in pts
               and tuple(a[y - 1, x, :3]) == RGB["W4"]]
        for i in range(len(lip) - 1):
            (y0, x0), (y1, x1) = lip[i], lip[i + 1]
            if y0 == y1 and abs(x0 - x1) == 1:
                for (y, x) in lip[i:i + 2]:
                    a[y, x] = rgba("W5")
                    drawn_c[y, x] = True
                break
    CREASES_DRAWN[0] = len(creases)
    return drawn_c


CREASE_MAX = 100
CREASES_DRAWN = [0]


def calm_revealed(b, mask, a_final):
    """Round 5 (critic A 2b fix 1, critic B 2b fix 1): the table revealed
    where the arm was is painted in coin-a's own hand. Every pixel of it is
    taken from coin-a's untouched table along the same plank line (slope
    GRAIN_SLOPE, down and to the right): the first clean run of coin-a's
    table to the right of the mask on that line is mirrored back across the
    mask (ping-pong), so plank tones, blotch shapes and grain continue
    without a seam, and coin-a's Ink board seams run on across the revealed
    board at their own slope. The coin, the trail and the mug are never
    sampled. Then x < FALLOFF_X drops one step (Oak to Dark oak, Dark oak
    to Char, glints to Ash/Dark oak), so the left falls off as in coin-a.
    Returns the number of plank lines that had no clean run (kept as
    they were)."""
    table = table_mask() & mask & ~cup_mask()
    clean = table_mask() & ~mask & ~cup_mask() & ~dilate(ellipse_mask(CX, CY + 2, RA + 2, RB + 4), 3)
    clean &= ~bandq.box(H, W, 0, 0, CX + RA + 6, CY + 12)  # the trail and anything near the coin
    xs = np.arange(W)
    rx = np.round(GRAIN_SLOPE * xs).astype(int)
    missing = 0
    for c0 in range(-int(GRAIN_SLOPE * W) - 2, H):
        ys = c0 + rx
        inside = (ys >= 0) & (ys < H)
        if not inside.any():
            continue
        yv = np.clip(ys, 0, H - 1)
        tgt = table[yv, xs] & inside
        if not tgt.any():
            continue
        ok = clean[yv, xs] & inside
        last_t = np.nonzero(tgt)[0].max()
        cand = np.nonzero(ok & (xs > last_t))[0]
        # Prefer a run at least 16 px long.
        x_e, L = None, 0
        for x0 in cand:
            if x_e is not None and x0 < x_e + L:
                continue
            n = 0
            while x0 + n < W and ok[x0 + n] and n < 160:
                n += 1
            if x_e is None or n > L:
                x_e, L = x0, n
            if L >= 16:
                break
        if x_e is None:
            missing += 1
            continue
        for x in np.nonzero(tgt)[0]:
            t = x_e - x
            u = (t - 1) % (2 * L)
            if u >= L:
                u = 2 * L - 1 - u
            b[ys[x], x] = a_final[ys[x_e + u], x_e + u]
    # The fall-off to the left, with a ragged edge along the planks.
    yy, xx = np.mgrid[0:H, 0:W]
    edge = FALLOFF_X + 6 * np.sin((yy - GRAIN_SLOPE * xx) * 0.7)
    dark = table & (xx < edge)
    step = {"W3": "W2", "W2": "W1", "N5": "W2", "N6": "N5"}
    old = b.copy()
    for k, v in step.items():
        b[dark & is_col(old, [k])] = rgba(v)
    return missing


FALLOFF_X = 112


def wainscot(b, wall):
    """Round 5 (critic A 2b fix 2, critic B 2b fix 3): the wall where the
    arm was reads as a room, not an unfinished block: Umbra plaster above a
    rail (a Dusk top edge over a Soot shadow), then Soot wainscot boards
    below it with an Ink joint and an Umbra lit edge every 13 px, all at or
    under Dusk, sloping with the room (-0.045)."""
    yy, xx = np.mgrid[0:H, 0:W]
    r = np.round(RAIL_Y - 0.045 * xx).astype(int)
    b[wall] = rgba("N3")
    b[wall & (yy == r)] = rgba("N4")
    b[wall & (yy == r + 1)] = rgba("N4")
    b[wall & (yy == r + 2)] = rgba("N2")
    low = wall & (yy > r + 2)
    b[low] = rgba("N2")
    jx = np.cumsum((0,) + JOINTS * 3)
    jx = jx[jx < W]
    b[low & np.isin(xx, jx)] = rgba("N1")
    b[low & np.isin(xx, jx + 1)] = rgba("N3")
    # A peg board with two cloaks hung on it, dim Soot silhouettes with a
    # Dusk top edge where the window catches the shoulders, so the plaster
    # is a room's wall, not a flat field.
    peg_y = PEG_Y
    b[wall & (yy == peg_y) & (xx < 140)] = rgba("N2")
    b[wall & (yy == peg_y + 1) & (xx < 140)] = rgba("N4")
    for (cx, drop, hgt, hem_long) in CLOAKS:
        cloak(b, wall, cx, peg_y + 2, drop, hgt, hem_long)


def cloak(b, wall, cx, y_peg, drop, hgt, hem_long):
    """Round 6 (round 5 critic B 2b fix 1): a cloak hung on a peg by its
    collar, not a bell. The collar is gathered to 3 px at the peg, the
    shoulders slope out at once to 6 px each side, then the cloth falls,
    flaring a little to an uneven hem (hem_long: +1 the right side hangs
    3 px longer, -1 the left). The hood hangs down its back as a pointed
    flap under the collar, lit Umbra on its left edge and Ink on its right
    and under its point where it lifts off the cloth. Two Umbra folds start
    under the hood and spread to the hem; the shadowed right edge and the
    hem are Ink; a 1 px Dusk top light runs down the left shoulder. drop
    hangs it lower on a longer strap."""
    def put(x, y, col):
        if 0 <= x < W and 0 <= y < H and wall[y, x]:
            b[y, x] = rgba(col)
    top = y_peg + drop
    for y in range(y_peg, top):
        put(cx, y, "N1")
    halves = [1, 2, 3, 4, 5, 6, 6]
    while len(halves) < hgt:
        k = len(halves) - 7
        halves.append(6 + int(round(2 * k / max(1, hgt - 8))))
    rows = []
    for dy, hf in enumerate(halves):
        rows.append((cx - hf, cx + hf))
        for x in range(cx - hf, cx + hf + 1):
            put(x, top + dy, "N2")
    x0, x1 = rows[-1]
    hem = {}
    for x in range(x0, x1 + 1):
        t = (x - x0) / max(1, x1 - x0)
        extra = int(round(3 * (t if hem_long > 0 else 1 - t)))
        for e in range(1, extra + 1):
            put(x, top + hgt - 1 + e, "N2")
        hem[x] = top + hgt + extra
        put(x, hem[x], "N1")
    for dy in range(1, hgt):
        put(rows[dy][1], top + dy, "N1")
    # Dusk top light down the left shoulder, 4-connected steps.
    for dy in range(0, 6):
        put(rows[dy][0], top + dy, "N4")
        if dy:
            put(rows[dy][0] + 1, top + dy, "N4")
    put(cx, top - 1 if drop else top, "N4")
    # The hood: a pointed flap under the collar.
    hood = [2, 3, 4, 4, 4, 4, 3, 3, 2, 1]
    for k, hf in enumerate(hood):
        y = top + 2 + k
        put(cx - hf, y, "N3")
        put(cx - hf + 1 if hf > 1 else cx, y, "N3" if k < 2 else "N2")
        put(cx + hf, y, "N1")
    y_tip = top + 2 + len(hood)
    put(cx, y_tip, "N1")
    put(cx + 1, y_tip, "N1")
    put(cx - 1, y_tip - 1, "N1")
    # Two folds from under the hood to the hem.
    for dy in range(len(hood) + 4, hgt):
        t = (dy - len(hood) - 4) / max(1, hgt - len(hood) - 5)
        put(cx - 2 - int(round(3 * t)), top + dy, "N3")
        put(cx + 2 + int(round(2 * t)), top + dy, "N3")


RAIL_Y = 70
PEG_Y = 14
# (centre x, strap drop, height, which hem side hangs longer)
CLOAKS = ((40, 0, 44, 1), (100, 5, 40, -1))
# Round 6 (critic B 2b fix 3): wainscot joints at uneven spacing.
JOINTS = (11, 14, 12, 15, 13, 11, 14)


def slope_mode(a, region, names, half=4):
    """A 1 x (2 half + 1) mode filter along the plank slope (GRAIN_SLOPE)
    over the wood tones in region (critic B 2a fix 3)."""
    lab = np.full((H, W), -1)
    for i, n in enumerate(names):
        lab[is_col(a, [n]) & region] = i
    votes = []
    for i in range(len(names)):
        m = (lab == i).astype(float)
        v = np.zeros_like(m)
        for k in range(-half, half + 1):
            v += np.roll(np.roll(m, k, 1), int(round(GRAIN_SLOPE * k)), 0)
        votes.append(v)
    best = np.argmax(np.stack(votes), 0)
    m = region & (lab >= 0)
    for i, n in enumerate(names):
        a[m & (best == i)] = rgba(n)


def arm_mask(src_a, src_e):
    """The hand and sleeve in coin-a: where the edit differs from the
    source in the upper left, grown by 3 px, plus the skin."""
    a = np.asarray(src_a).astype(np.int32)
    e = np.asarray(src_e).astype(np.int32)
    d = (np.abs(a - e).sum(-1) > 60).astype(np.uint8) * 255
    m = Image.fromarray(d).filter(ImageFilter.GaussianBlur(8))
    m = np.asarray(m.resize((W, H), Image.BOX)) > 40
    m &= bandq.box(H, W, 0, 0, 345, 250)
    # The sleeve in the top left corner, which the edit barely changed.
    m |= bandq.poly_mask(H, W, [(0, 0), (205, 0), (212, 45), (110, 100), (60, 140), (20, 162), (0, 162)])
    return m


def dilate(m, n=1):
    for _ in range(n):
        p = np.pad(m, 1)
        m = m | p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
    return m


def build_a():
    arr = load(SRC_A)
    mats, skin = materials(arr, np.ones((H, W), bool))
    a = bandq.quantise(arr, mats, min_size=3)
    repaint_old_coin(a, skin)
    calm_table(a, skin)
    calm_hand(a, skin)
    creased = plane_hand(a, skin)
    window_step(a)
    # Round 5 (critic B 2a fix 3): the right-hand table calmed along the
    # planks, and the stray Ink squiggle by the mug's far side removed.
    slope_mode(a, bandq.box(H, W, *RIGHT_TABLE) & table_mask() & ~cup_mask() & ~skin, ["W1", "W2", "W3"])
    sq = bandq.box(H, W, *SQUIGGLE) & is_col(a, ["N1"])
    a[sq] = rgba("W1")
    draw_chair(a, occluded=dilate(skin | ARM[0], 1))
    drawn = hand_rim(a, skin) | creased
    coin_zone = ellipse_mask(CX, CY + 2, RA + 2, RB + 4)
    protect = skin & coin_zone
    drawn |= wet_trail(a, skin)
    drawn |= draw_coin(a, "flagon", protect)
    a = sweep(a, passes=3, keep=drawn)
    return sweep(a, passes=4), skin


ARM = [np.zeros((H, W), bool)]
RIGHT_TABLE = (330, 130, 530, 300)
SQUIGGLE = (420, 100, 456, 122)


def build_b(a_final, skin_a):
    arr = load(SRC_B_EDIT)
    mats, _ = materials(arr, np.zeros((H, W), bool))
    b = bandq.quantise(arr, mats, min_size=3)
    repaint_old_coin(b, np.zeros((H, W), bool))
    # The table under the hand is the edit's, which carries heavier cracks:
    # cull them harder (only the long plank seams stay).
    calm_table(b, np.zeros((H, W), bool), crack=250)
    window_step(b)
    table = table_mask()
    # Round 4: the mask takes in the hand's cast shadow on the table too
    # (critic A 2b: a shadow with no hand is a light-logic error).
    mask = dilate(ARM[0] | skin_a, 3) | (dilate(ARM[0] | skin_a, SHADOW_REACH) & table_mask())
    mask |= bandq.box(H, W, *HEEL_SHADOW) & table_mask()
    # The wall where the arm was: flat dark plaster, as coin-a's wall round
    # the chair, Umbra with a Soot band low down in the table's shadow.
    wall = mask & ~table
    wainscot(b, wall)
    SEAMS[0] = calm_revealed(b, mask, a_final)
    # Round 6 (critic B 2b fix 2): the copy brought coin-a's wet glints
    # (Ash and Pewter flecks by the tankard) onto the dry left table. Every
    # grey there (DRY_LEFT, inside the mask), outside the trail's own box
    # (NEAR_TRAIL), takes the wood tone under it, voted along the planks.
    dry = table & mask & bandq.box(H, W, *DRY_LEFT) & ~bandq.box(H, W, *NEAR_TRAIL)
    stray = dry & is_col(b, ["N4", "N5", "N6"])
    STRAY[0] = int(stray.sum())
    wood = ["N1", "W1", "W2", "W3"]
    votes = []
    for nm in wood:
        m = (is_col(b, [nm]) & ~stray).astype(float)
        v = np.zeros_like(m)
        for k in range(-6, 7):
            v += np.roll(np.roll(m, k, 1), int(round(GRAIN_SLOPE * k)), 0) * (0.5 if nm == "N1" else 1.0)
        votes.append(v)
    best = np.argmax(np.stack(votes), 0)
    for i, nm in enumerate(wood):
        b[stray & (best == i)] = rgba(nm)
    draw_chair(b, occluded=np.zeros((H, W), bool))
    trail = wet_trail(b, np.zeros((H, W), bool))
    coin_m = draw_coin(b, "die", np.zeros((H, W), bool))
    drawn = coin_m | trail
    b = sweep(b, passes=3, keep=drawn)
    b = sweep(b, passes=4)
    # The lock: outside MASK_B every pixel is coin-a's.
    M = mask | dilate(coin_m, 2)
    out = a_final.copy()
    out[M] = b[M]
    out = sweep(out, passes=4, keep=~M)
    for _ in range(4):
        iso = isolated(out)
        if not iso.any():
            break
        M = M | dilate(iso, 1)
        out[M] = b[M]
        out = sweep(out, passes=2, keep=~M)
    MASK_B[0] = M
    return out


MASK_B = [None]
SHADOW_REACH = 18
GRAIN_SLOPE = 0.27
GRAIN_PCT = (84, 98)
# The shadow of the heel of the hand at the left edge of the frame.
HEEL_SHADOW = (0, 140, 130, 228)
SEAMS = [0]
STRAY = [0]
DRY_LEFT = (0, 115, 262, 225)
NEAR_TRAIL = (204, 216, 262, 250)


def main():
    os.makedirs(OUT, exist_ok=True)
    ia = Image.open(SRC_A).convert("RGB").crop(CROP)
    ie = Image.open(SRC_B_EDIT).convert("RGB").crop(CROP)
    ARM[0] = arm_mask(ia, ie)
    a, skin = build_a()
    Image.fromarray(a, "RGBA").save(os.path.join(OUT, "bg_prologue-coin-a_640x360.png"))
    b = build_b(a, skin)
    Image.fromarray(b, "RGBA").save(os.path.join(OUT, "bg_prologue-coin-b_640x360.png"))
    diff = np.any(a != b, -1)
    M = MASK_B[0]
    ys, xs = np.nonzero(M)
    print("plank lines in the revealed table with no clean source run: %d" % SEAMS[0])
    print("knuckle pockets redrawn as creases: %d" % CREASES_DRAWN[0])
    print("stray greys cleared from coin-b's dry left table: %d px" % STRAY[0])
    print("coin-b differs from coin-a in %d px; outside the mask: %d px; mask bbox x %d..%d, y %d..%d (%d px)"
          % (int(diff.sum()), int((diff & ~M).sum()), xs.min(), xs.max(), ys.min(), ys.max(), int(M.sum())))


if __name__ == "__main__":
    main()
