#!/usr/bin/env python3
"""The inn, Scene 1 (opening-story.md). Round 4 (critics/round3, item 1):
the purse lies flat and empty with its drawstring to the Newcomer's
fingers, the tinker wears a battered round hat and carries a pot, the
scarf is folded in three tones and a highlight, the window is stepped down
to Ash, and small clusters are merged (despeckle). Earlier: round 2 fixes from
production/qa/evidence/prologue/critics/round1, item 1; round 3 fixes from
critics/round2: the purse redrawn as an upright slumped pouch, the
Newcomer's coat as three fold shapes with the elbow claw removed, the
tinker given a face and a white beard, the window's lower half one step
down, the background drinkers flattened into silhouette masses with four
hand-placed faces).

Source: raw/inn2_zG7RDOeHgUVW9E8hIrPd.png, an image edit of the round 1 pick
(inn_CmknTSH6CLXtT3hDqS7g) asking for flat grey window daylight, a readable
empty purse, clean hands and faces, a dry board floor and steam off the
coats. No runtime tint is applied to this still, so it has to read as
delivered: values sit one to two steps higher than round 1 (Ash N5 and
Pewter N6 carry the room), Ink N1 is kept for outlines and the foreground.

Quantised material by material (tools/bandq.py):
- the Newcomer: coat Slate C2 shadow, Steel C3 body, Damp C4 top light;
  scarf Oak W3, Tan W4, Honey W5 with a Straw W6 rim on the knot (art bible
  5.2 and 4.6 rule 3); dark crop of hair in Soot and Umbra;
- wood (beams, tables, benches, barrel): Char W1, Dark oak W2, Oak W3;
- the green coat on the tinker's listener: Moss dark L1 and Moss L2;
- everything else on the neutral ramp N1 to N7 (no teal, no Ember);
- the two lights (the tinker's lantern and the hearth): Flame F4 and Gold
  F5 only, no Spark F6 and no Candle N8, so the d20 trio is never present.

Then hand passes on the 640 x 360 grid: Ink outlines on the tinker and the
Newcomer, the empty purse redrawn (slack leather, open drawstring), a small
mean fire in the hearth, steam wisps off the pegged coats, and an orphan
sweep.
"""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "tools"))
import bandq  # noqa: E402
from pal import rgba, sweep, RGB  # noqa: E402

SRC = os.path.join(HERE, "raw", "inn2_zG7RDOeHgUVW9E8hIrPd.png")
OUT = os.path.abspath(os.path.join(HERE, "..", "..", "scenes", "prologue"))
W, H = 640, 360

NEWCOMER = (428, 128, 612, 360)      # x0, y0, x1, y1 on the 640 grid
TINKER = (172, 82, 262, 176)
LANTERN = (198, 0, 232, 75)

HEARTH = (600, 104, 640, 178)


def masks(arr):
    L, hu, ch = bandq.hue_chroma(arr)
    nb = bandq.box(H, W, *NEWCOMER)
    blue = (hu > 200) & (hu < 300) & (ch > 7)
    scarf = nb & (hu > 45) & (hu < 100) & (ch > 18)
    coat = nb & blue & ~scarf
    warm = (hu > 15) & (hu < 95) & (ch > 7)
    green = (hu > 100) & (hu < 190) & (ch > 8)
    return L, scarf, coat, warm, green


def build():
    arr = bandq.small(SRC)
    L, scarf, coat, warm, green = masks(arr)
    import scenepix
    lights = scenepix.emissive_mask(np.asarray(Image.open(SRC).convert("RGB")))
    lights = np.asarray(Image.fromarray(lights.astype(np.uint8) * 255).resize((W, H), Image.BOX)) > 100
    # Only the lantern counts as a light; the faces it lights stay skin.
    lights &= bandq.box(H, W, *LANTERN)
    mats = [
        {"name": "light", "mask": lights, "ramp": ["F4", "F5"], "lo": 0, "hi": 100},
        {"name": "scarf", "mask": scarf, "ramp": ["W2", "W3", "W4", "W5"], "quota": [12, 30, 34, 24]},
        {"name": "coat", "mask": coat, "ramp": ["N2", "C2", "C3", "C4"], "quota": [10, 30, 45, 15]},
        {"name": "green", "mask": green, "ramp": ["N2", "L1", "L2"], "quota": [15, 50, 35]},
        {"name": "wood", "mask": warm, "ramp": ["N2", "W1", "W2", "W3", "W4"], "quota": [10, 26, 38, 22, 4]},
        {"name": "room", "mask": np.ones((H, W), bool), "ramp": ["N1", "N2", "N3", "N4", "N5", "N6", "N7"],
         "quota": [7, 12, 20, 24, 21, 12, 4]},
    ]
    a = bandq.quantise(arr, mats, min_size=3, keep=lights)
    drawn = np.zeros((H, W), bool)
    crowd(a, drawn)
    newcomer_pass(a, arr, drawn)
    coat_folds(a, drawn)
    scarf_folds(a, drawn)
    tinker_outline(a, drawn)
    tinker_face(a, drawn)
    tinker_hat(a, drawn)
    tinker_pot(a, drawn)
    window_step(a, drawn)
    purse(a, drawn)
    hearth(a, drawn)
    steam(a, drawn)
    despeckle(a, drawn)
    floor_clean(a, drawn)
    a = sweep(a, passes=3, keep=drawn)
    return sweep(a, passes=4)


def is_col(a, names):
    m = np.zeros((H, W), bool)
    for n in names:
        m |= np.all(a[..., :3] == RGB[n], -1)
    return m


def edge_ring(fig):
    """Pixels outside fig that touch it (4-connected)."""
    pad = np.pad(fig, 1)
    nb = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    return nb & ~fig


def newcomer_pass(a, arr, drawn):
    """Steel coat with a Damp top light on the shoulders, scarf with a Straw
    rim on the knot, a dark crop of hair, and an Ink outline round the
    figure where it meets the room."""
    nb = bandq.box(H, W, *NEWCOMER)
    coat = nb & is_col(a, ["C2", "C3", "C4"])
    scarf = nb & is_col(a, ["W2", "W3", "W4", "W5"]) & bandq.box(H, W, 480, 165, 600, 360)
    L = bandq.luma(arr)
    hair = bandq.box(H, W, 470, 128, 548, 184) & (L < 60) & ~scarf
    a[hair] = rgba("N2")
    a[hair & (L < 34)] = rgba("N1")
    # Hair top light (Umbra), the crop's crown.
    up = hair & ~np.roll(hair, 1, 0)
    a[up] = rgba("N3")
    # Shoulder top light: the top 2 rows of the coat in Damp.
    top = coat & ~np.roll(coat, 1, 0)
    top2 = top | (coat & np.roll(top, 1, 0))
    a[top2 & bandq.box(H, W, 428, 150, 600, 240)] = rgba("C4")
    # Scarf rim: Straw on the upper edge of the scarf round the knot.
    srim = scarf & ~np.roll(scarf, 1, 0) & bandq.box(H, W, 480, 160, 600, 215)
    a[srim] = rgba("W6")
    fig = coat | scarf | hair
    ring = edge_ring(fig) & nb & is_col(a, ["N3", "N4", "N5", "N6", "N7", "W2", "W3", "W4"])
    a[ring] = rgba("N1")
    drawn |= ring | srim | top2


def tinker_outline(a, drawn):
    """Ink outline round the tinker (hat, beard, coat) against the room."""
    tb = bandq.box(H, W, *TINKER)
    fig = tb & ~is_col(a, ["N3", "N4", "N5", "N6"])
    # The beard is Bone and Pewter: keep it inside the figure.
    beard = bandq.poly_mask(H, W, [(196, 104), (214, 104), (216, 150), (204, 156), (194, 138)])
    fig |= beard & tb
    from scipy import ndimage
    fig = ndimage.binary_opening(fig, iterations=1)
    lab, n = ndimage.label(fig)
    if n:
        sizes = ndimage.sum(fig, lab, range(1, n + 1))
        fig = lab == (1 + int(np.argmax(sizes)))
    ring = edge_ring(fig) & tb & is_col(a, ["N4", "N5", "N6", "N7"])
    a[ring] = rgba("N1")
    drawn |= ring


def purse(a, drawn):
    """Round 4 (critic A item 1.2, critic B item 1.1): the purse reads as
    EMPTY. It lies flat on its side, deflated, about 22 x 12 with its
    shadow: a Dark oak top face with a Tan top light along its upper edge and
    one Pewter glint on the fold, a Dark oak front, Char under it and a
    Char cast shadow on the board, extending 2 px past its right end. The
    gathered neck is at the right end (two Ink pleats) and the mouth beyond
    it gapes as an open Ink slit between two lips. No frill. The Honey
    drawstring runs from the mouth straight along the board, with a 1 px
    sag, to the Newcomer's fingers, which rest on the table's edge."""
    for (x0, y0, x1, y1) in PURSE_ZONES:
        for y in range(y0, y1):
            a[y, x0:x1] = a[y, PURSE_ZONES[0][0] - 2]
    # Round 6 (round 5 critic A 1.1, critic B 1.1 and 1.3): ONE low, slack
    # lobe, not two. The top line is a single shallow curve (4 px of rise),
    # the body is wider at the bottom than the top and sags towards the
    # neck, with three Oak crease lines running from the neck back across
    # the Tan. The neck is gathered (Ink pleats) and the mouth flares at the
    # right end, turned towards the camera: a 3 x 2 Ink void on the top face
    # with a 3 px Honey far lip and an Oak near lip, ringed in Ink. Honey is
    # on the far lip only. Char cast shadow under it. Every pixel has a
    # 4-connected neighbour of its own colour, so the orphan sweep cannot
    # eat the outline or the creases.
    art = [
        "...................KKKKKK.",
        "...................K5554K.",
        "........KKKKKKKK..KK###4K.",
        ".....KKKK4444444KKKK###3K.",
        "...KKK44444444433K3K##33K.",
        "..KK444444443344KK333333K.",
        ".KK444444433444333KKK33KK.",
        "KK4444443344443333K.KKKK..",
        "K44444433444333333K.......",
        "K3333333333333333K........",
        "KKKKKKKKKKKKKKKKKK........",
        ".111111111111111111.......",
    ]
    key = {"K": "N1", "#": "N1", "1": "W1", "2": "W2", "3": "W3", "4": "W4", "5": "W5", "G": "N6"}
    ox, oy = PURSE_AT
    for dy, line in enumerate(art):
        for dx, ch in enumerate(line):
            if ch in key:
                a[oy + dy, ox + dx] = rgba(key[ch])
                drawn[oy + dy, ox + dx] = True
    # Round 6 (critic B 1.3): the cord ends on cloth, not on a stub of a
    # hand. The Newcomer's Steel sleeve reaches the table from the coat:
    # a Damp top light, Slate underside, Ink outline open on the coat side.
    cuff = [
        "...KKKKKKK",
        ".KKUUUUUUT",
        "KKUTTTTTTT",
        "KTTTTTTTTT",
        "KKTTTTTTTT",
        ".KSSSSSSSS",
        "..KKKKKKKK",
    ]
    ckey = {"K": "N1", "U": "C4", "T": "C3", "S": "C2"}
    cx, cy = CUFF_AT
    for dy, line in enumerate(cuff):
        for dx, ch in enumerate(line):
            if ch in ckey:
                a[cy + dy, cx + dx] = rgba(ckey[ch])
                drawn[cy + dy, cx + dx] = True
    # The drawstring: from the mouth along the board, with a 1 px sag, to
    # the cuff, where it ends in a small Tan loop over the sleeve.
    x0, y0 = ox + 25, oy + 4
    x1, y1 = cx + 1, cy + 3
    for x in range(x0, x1 + 1):
        t = (x - x0) / max(1, x1 - x0)
        y = int(round(y0 + (y1 - y0) * t + 1.0 * np.sin(np.pi * t)))
        a[y, x] = rgba("W5")
        drawn[y, x] = True
    # The loop: a 4 x 3 Tan ring round two Steel pixels, all 4-connected
    # so the orphan sweep keeps it.
    for dx in range(2, 6):
        for dy in (2, 4):
            a[cy + dy, cx + dx] = rgba("W4")
    for dx in (2, 5):
        a[cy + 3, cx + dx] = rgba("W4")


PURSE_AT = (372, 264)
CUFF_AT = (421, 266)
PURSE_ZONES = ((350, 252, 400, 290), (400, 269, 421, 290), (421, 273, 427, 290))


def crowd(a, drawn):
    """Critic B item 3, critic A item 5: the background drinkers become
    flat silhouette masses, N3 or N4 each, with one N5 step on their top
    edge, so the tinker and the Newcomer are the only places with detail.
    Then a few faces are hand-placed on the masses that face the room:
    a 3 x 3 Oak cluster with a Tan top row and a Soot brim."""
    from scipy import ndimage
    L = np.zeros((H, W))
    for k, v in RGB.items():
        if k[0] == "N":
            L[np.all(a[..., :3] == v, -1)] = int(k[1])
    neutral = L > 0
    zone = np.zeros((H, W), bool)
    for b in CROWD:
        zone |= bandq.box(H, W, *b)
    # The figure pixels: neutral and at or below Dusk, smoothed into masses.
    med = ndimage.median_filter(np.where(neutral, L, 9), size=5)
    fig = zone & (med <= 4) & ~is_col(a, ["W1", "W2", "W3", "W4", "W5", "F4", "F5", "L1", "L2"])
    fig = ndimage.binary_closing(fig, iterations=2) & zone
    fig = ndimage.binary_fill_holes(fig)
    fig = ndimage.binary_opening(fig, iterations=2)
    lab, n = ndimage.label(fig)
    for i in range(1, n + 1):
        m = lab == i
        if m.sum() < 60:
            continue
        tone = "N3" if np.median(L[m]) <= 3.5 else "N4"
        m &= ~is_col(a, ["W1", "W2", "W3", "W4", "W5", "F4", "F5"])
        a[m] = rgba(tone)
        top = m & ~np.roll(m, 1, 0)
        a[top] = rgba("N5")
        drawn |= m
    face = ["NNNNN", ".444.", ".333.", ".333."]
    key = {"N": "N2", "4": "W4", "3": "W3"}
    warm = is_col(a, ["W2", "W3", "W4", "W5"])
    for (x0, y0, x1, y1) in FACE_BLOBS:
        # The quantised face blob goes back into its mass; a clean face is
        # stamped at its centre.
        box = bandq.box(H, W, x0, y0, x1, y1) & warm
        a[box] = rgba("N4")
        drawn |= box
    for (fx, fy) in [((x0 + x1) // 2 - 2, (y0 + y1) // 2 - 2) for (x0, y0, x1, y1) in FACE_BLOBS]:
        for dy, line in enumerate(face):
            for dx, ch in enumerate(line):
                if ch in key:
                    a[fy + dy, fx + dx] = rgba(key[ch])
                    drawn[fy + dy, fx + dx] = True


# Crowd boxes: the bar staff, the drinkers by the shelves, the far table
# group and the group under the coats (the Newcomer is masked out by
# colour: his coat and scarf are not neutral).
CROWD = ((55, 52, 200, 140), (236, 58, 330, 108), (330, 92, 470, 200), (470, 96, 560, 128))
FACE_BLOBS = ((88, 70, 100, 79), (418, 107, 431, 117), (370, 108, 377, 114), (509, 108, 518, 120))


def coat_folds(a, drawn):
    """Critic A item 2: the Newcomer's coat as three deliberate shapes,
    not blots. Steel body; a Slate shadow down the spine and one under
    the left arm (between the arm and the back); Damp only on the shoulder
    tops (the existing 2 rows); the Ink claw at the left elbow repainted
    as coat."""
    nb = bandq.box(H, W, *NEWCOMER)
    coat = nb & is_col(a, ["C2", "C3", "C4"])
    claw = bandq.box(H, W, *CLAW) & is_col(a, ["N1", "N2"])
    from scipy import ndimage
    near = ndimage.uniform_filter(coat.astype(float), 7) > 0.25
    claw &= near
    coat |= claw
    # Ink seam strokes inside the coat (not on its silhouette) become Slate.
    inner = nb & is_col(a, ["N1", "N2"]) & (ndimage.uniform_filter(coat.astype(float), 5) > 0.6)
    inner &= bandq.box(H, W, 428, 196, 600, 360)
    coat |= inner
    keep_top = coat & is_col(a, ["C4"]) & bandq.box(H, W, 428, 150, 600, 240)
    yy, xx = np.mgrid[0:H, 0:W]
    a[coat & ~keep_top] = rgba("C3")
    spine = coat & (abs(xx - (SPINE_X + (yy - 200) * 0.04)) <= 2 + (yy - 200) // 40) & (yy >= 204)
    arm = coat & (abs(xx - (ARM_X0 + (yy - 214) * 0.22)) <= 2) & (yy >= 214) & (yy <= 290)
    under = coat & (yy >= 286) & (xx < 500)
    a[spine | arm] = rgba("C2")
    # The arm's underside: the bottom 2 rows of the sleeve where it meets
    # the table edge.
    sleeve_bot = coat & ~np.roll(coat, -1, 0) & (xx < 500) & (yy > 240)
    a[sleeve_bot | (np.roll(sleeve_bot, -1, 0) & coat)] = rgba("C2")
    a[under & ((yy - 286) % 40 < 3) & coat] = rgba("C2")
    drawn |= coat


CLAW = (454, 230, 492, 274)
SPINE_X = 512
ARM_X0 = 482


def tinker_face(a, drawn):
    """Critic A item 3, critic B item 2: the tinker gets a face. Tan
    cheek and nose on his lit side, Oak on the shadow plane, a Char brow
    under the brim with two Ink eyes beneath, and a white beard (Pewter
    mass, Bone moustache and strands, Ash on the shadow side) breaking the
    Tan; an Ink edge on his shadow side against the dark neighbour."""
    from scipy import ndimage
    box = bandq.box(H, W, *FACE_BOX)
    fm = box & is_col(a, ["W3", "W4"])
    fm = ndimage.binary_fill_holes(ndimage.binary_closing(fm, iterations=1)) & box
    lab, n = ndimage.label(fm)
    if n:
        sizes = ndimage.sum(fm, lab, range(1, n + 1))
        fm = lab == (1 + int(np.argmax(sizes)))
    yy, xx = np.mgrid[0:H, 0:W]
    skin = fm & (yy < BEARD_Y)
    beard = fm & (yy >= BEARD_Y)
    a[skin] = rgba("W4")
    left = np.full(H, W)
    for y in range(H):
        xs = np.nonzero(fm[y])[0]
        if len(xs):
            left[y] = xs.min()
    shadow = skin & (xx < left[:, None] + 5)
    a[shadow] = rgba("W3")
    by = BEARD_Y - 9
    a[by, 204:217][skin[by, 204:217]] = rgba("W1")
    a[by + 1, 203:206][skin[by + 1, 203:206]] = rgba("W1")
    for ex in (206, 213):
        a[by + 2, ex:ex + 2] = rgba("N1")
    # Nose: Tan bridge to a tip that stands off the cheek, Oak beneath.
    a[by + 2:by + 7, 217:219] = rgba("W4")
    a[by + 7, 215:219] = rgba("W3")
    a[by + 2:by + 7, 219] = rgba("N1")
    a[beard] = rgba("N6")
    a[beard & (xx < left[:, None] + 3)] = rgba("N5")
    a[beard & (yy < BEARD_Y + 2)] = rgba("N7")
    for sx, sy in ((207, BEARD_Y + 5), (212, BEARD_Y + 7), (215, BEARD_Y + 4), (209, BEARD_Y + 12)):
        m = beard & (xx == sx) & (yy >= sy) & (yy < sy + 4)
        a[m] = rgba("N7")
    a[BEARD_Y + 2, 210:213][beard[BEARD_Y + 2, 210:213]] = rgba("N3")
    # Ink on the shadow side where the face meets the dark neighbour.
    for y in range(FACE_BOX[1], FACE_BOX[3]):
        if left[y] < W and left[y] > 0:
            a[y, left[y] - 1] = rgba("N1")
            drawn[y, left[y] - 1] = True
    drawn |= fm | box & (xx >= 215) & (xx <= 219) & (yy >= by) & (yy <= by + 7)


FACE_BOX = (196, 98, 224, 138)
BEARD_Y = 111


def window_step(a, drawn):
    """Round 5 (critic A item 1.1): the window is a daylight source again,
    still dim. Round 4 stepped it to flat Ash and it read as a cupboard
    door. Now: the upper sash's panes are Pewter (N6) leaded into small
    lights by 1 px Ash cames, with one short Bone (N7) glint in the top
    left of a few lights; the lower sash, behind the crowd, stays Ash with
    Dusk cames. The mullion and transom are Dark oak with an Umbra shadow
    side, so it reads as a timber sash. Only pane pixels (Ash or Pewter)
    are repainted, so the heads in front keep their shapes. The lantern
    (F4/F5, warm) still wins: no Bone block, only GLINTS."""
    box = bandq.box(H, W, *WINDOW)
    pane = box & is_col(a, ["N5", "N6", "N7"])
    yy, xx = np.mgrid[0:H, 0:W]
    upper = pane & (yy < SASH_Y)
    lower = pane & (yy > SASH_Y + 2)
    a[upper] = rgba("N6")
    a[lower] = rgba("N5")
    for x in CAMES_X:
        a[upper & (xx == x)] = rgba("N5")
        a[lower & (xx == x)] = rgba("N4")
    for y in CAMES_Y_UP:
        a[upper & (yy == y)] = rgba("N5")
    for y in CAMES_Y_LOW:
        a[lower & (yy == y)] = rgba("N4")
    # Each glint is a small L (3 px along the top of a light, 2 px down
    # its left side), big enough to survive the despeckle.
    for (x, y) in GLINTS:
        for (dx, dy) in ((0, 0), (1, 0), (2, 0), (0, 1), (0, 2)):
            if upper[y + dy, x + dx] and tuple(a[y + dy, x + dx, :3]) == RGB["N6"]:
                a[y + dy, x + dx] = rgba("N7")
    # Timber sash: mullion and transom in Dark oak, Umbra on the shadow side.
    mull = pane & (xx >= MULLION[0]) & (xx <= MULLION[1])
    a[mull] = rgba("W2")
    a[pane & (xx == MULLION[1] + 1)] = rgba("N3")
    tr = pane & (yy >= SASH_Y) & (yy <= SASH_Y + 1)
    a[tr] = rgba("W2")
    a[pane & (yy == SASH_Y + 2)] = rgba("N3")
    a[box & is_col(a, ["N4"]) & (xx >= MULLION[0]) & (xx <= MULLION[1]) & (yy < SASH_Y)] = rgba("W2")
    # The sash is hand-drawn: the sweeps must not eat the glints or cames.
    drawn |= box & (yy < SASH_Y + 3)


SASH_Y = 82
MULLION = (358, 360)
CAMES_X = (345, 371, 382, 393)
CAMES_Y_UP = (50, 61, 72)
CAMES_Y_LOW = (96,)
GLINTS = ((336, 41), (347, 52), (363, 41), (384, 41), (373, 63), (395, 52))
WINDOW = (334, 38, 404, 112)
WINDOW_EDGE_X = (333, 357, 361, 404)
WINDOW_TOPS = (39, 83)


def tinker_hat(a, drawn):
    """Round 4 (critic B item 1.2): the tinker is a tinker, not a wizard.
    The pointed hat goes; the wall behind it is filled back from its
    neighbours. In its place a battered, round-crowned felt hat: a dented
    crown (an Ink crease), Oak top light where the lantern above catches
    it, a Char band, and a brim that droops at both ends with a nick in
    its left edge."""
    from scipy import ndimage
    old = np.zeros((H, W), bool)
    for b in HAT_ERASE:
        old |= bandq.box(H, W, *b) & ~is_col(a, ["N4", "N5", "N6", "N7"])
    good = ~old
    for _ in range(40):
        if not old.any():
            break
        votes = []
        names = ["N4", "N5", "N6"]
        for n in names:
            m = (is_col(a, [n]) & good).astype(float)
            votes.append(ndimage.convolve(m, np.ones((3, 3)), mode="nearest"))
        v = np.stack(votes)
        have = v.sum(0) > 0
        fill = old & have
        best = np.argmax(v, 0)
        for k, n in enumerate(names):
            a[fill & (best == k)] = rgba(n)
        good |= fill
        old &= ~fill
    art = [
        "..........KKKKKKKKKKKK..............",
        "........KK3344443333333KK...........",
        ".......K3333333K333333333K..........",
        "......K233333332K23333332K..........",
        "......K2233333322K2233332K..........",
        "......K22222222222222222222K........",
        "......K111111111111111111111K.......",
        "....KKK1111111111111111111111KKK....",
        "..KK33333222222222222222222333332KK.",
        ".K32222222222222222222222222222222K.",
        "K2211KKKKKKKKKKKKKKKKKKKKKK11222211K",
        ".KK.K......................KKK.KKK..",
        "............................K.......",
    ]
    key = {"K": "N1", "1": "W1", "2": "W2", "3": "W3", "4": "W4"}
    ox, oy = HAT_AT
    for dy, line in enumerate(art):
        for dx, ch in enumerate(line):
            if ch in key:
                a[oy + dy, ox + dx] = rgba(key[ch])
                drawn[oy + dy, ox + dx] = True


HAT_ERASE = ((184, 82, 236, 101), (182, 101, 198, 108))
HAT_AT = (186, 90)


def tinker_pot(a, drawn):
    """Round 4 (critic B item 1.2): a small pot hung from his shoulder
    strap, Ash and Dusk with a Pewter rim and a Bone glint where the
    lantern catches it. The strap is an Oak line over the shoulder."""
    pot = [
        "...KKK...",
        "..K...K..",
        "KKKKKKKKK",
        "K5666667K",
        "KK44445KK",
        ".K45556K.",
        ".K44556K.",
        ".K34455K.",
        "..KKKKK..",
    ]
    key = {"K": "N1", "3": "N3", "4": "N4", "5": "N5", "6": "N6", "7": "N7"}
    ox, oy = POT_AT
    for dy, line in enumerate(pot):
        for dx, ch in enumerate(line):
            if ch in key:
                a[oy + dy, ox + dx] = rgba(key[ch])
                drawn[oy + dy, ox + dx] = True
    for k in range(9):
        x, y = ox + 4 + k, oy - k
        a[y, x] = rgba("W3")
        a[y + 1, x] = rgba("N1")
        drawn[y:y + 2, x] = True


POT_AT = (180, 119)


def scarf_folds(a, drawn):
    """Round 4 (critic A items 1.1 and 1.5): the scarf as three tones and
    a highlight, in shapes, not a mottle. Where it wraps the neck: a Straw
    rim on its top edge only, Honey on the next two rows, Tan body, Oak in
    the bottom three rows under the knot. The hanging tail: four long
    vertical folds 10 to 15 px wide, each an Oak trough on its left, a Tan
    body and a 2 px Honey crest on its right (the room's light is to the right),
    phased from the tail's smoothed left edge so the folds run straight."""
    from scipy import ndimage
    x0, y0, x1, y1 = SCARF_BOX
    box = bandq.box(H, W, x0, y0, x1, y1)
    m = box & is_col(a, ["W2", "W3", "W4", "W5", "W6"])
    m = ndimage.binary_opening(m, iterations=1)
    lab, n = ndimage.label(m)
    if n:
        sizes = ndimage.sum(m, lab, range(1, n + 1))
        m = np.isin(lab, 1 + np.nonzero(sizes >= 300)[0])
    m = ndimage.binary_closing(m, iterations=1) & box
    m &= ~is_col(a, ["N1"]) | ndimage.binary_erosion(m, iterations=1)
    yy, xx = np.mgrid[0:H, 0:W]
    m = ndimage.binary_fill_holes(m)
    wrap = m & (yy < TAIL_Y)
    tail = m & (yy >= TAIL_Y) & (xx >= TAIL_X)
    rest = m & ~wrap & ~tail
    # Wrap: rows counted from the top edge of each column.
    first = np.argmax(wrap, 0)
    last = H - 1 - np.argmax(wrap[::-1], 0)
    d_top = yy - first[None, :]
    d_bot = last[None, :] - yy
    a[wrap] = rgba("W4")
    a[wrap & (d_top <= 2)] = rgba("W5")
    a[wrap & (d_bot <= 2) & (d_top > 2)] = rgba("W3")
    a[wrap & ~np.roll(wrap, 1, 0)] = rgba("W6")
    # The far side of the wrap turns away from the light, and two creases
    # run down from the knot (Oak, with Honey on their upper lip).
    wl = np.nonzero(wrap.any(0))[0]
    if len(wl):
        far = wrap & (xx < wl.min() + 10) & (d_top > 1)
        a[far] = rgba("W3")
    # Round 5 (lead item 6): the wrap is folded cloth, not a flat Tan
    # field. Each crease is an Oak trough 1 to 2 px wide running down and
    # round the neck at its own slope and length, with a 2 px Honey ridge
    # on its upper lip (the fabric bulging towards the light) and a Dark
    # oak pocket where it dives under the next turn.
    # Two long turn lines, where one turn of the scarf lies over the
    # next: a Honey ridge on top, an Oak shadow band 2 px under it, a Dark
    # oak core in the middle third, curving gently round the neck.
    for (tx0, tx1, ty0, slope, bow) in TURNS:
        for x in range(tx0, tx1):
            t = (x - tx0) / float(tx1 - tx0)
            y = int(round(ty0 + slope * (x - tx0) - bow * 4 * t * (1 - t)))
            if not (wrap[y, x] and d_top[y, x] > 2 and d_bot[y, x] > 1):
                continue
            a[y - 1, x] = rgba("W5")
            a[y, x] = rgba("W2") if 0.3 < t < 0.7 else rgba("W3")
            if wrap[y + 1, x] and d_bot[y + 1, x] > 1:
                a[y + 1, x] = rgba("W3")
            if wrap[y + 2, x] and d_bot[y + 2, x] > 1 and (x % 5) != 0:
                a[y + 2, x] = rgba("W3")
    for (cx, cy, n, run, wide) in CREASES:
        for k in range(n):
            x, y = cx + k, cy + k // run
            for yy2 in ((y, y + 1) if wide else (y,)):
                if wrap[yy2, x] and d_bot[yy2, x] > 1 and d_top[yy2, x] > 1:
                    a[yy2, x] = rgba("W3")
            for up in (1, 2):
                if wrap[y - up, x] and d_top[y - up, x] > 1:
                    a[y - up, x] = rgba("W5")
        ex, ey = cx + n - 1, cy + (n - 1) // run
        for (dx, dy) in ((0, 1), (1, 1), (0, 2)):
            if wrap[ey + dy, ex + dx] and d_bot[ey + dy, ex + dx] > 0:
                a[ey + dy, ex + dx] = rgba("W2")
    # Tail: folds phased from the smoothed left edge.
    left = np.full(H, -1.0)
    for y in range(TAIL_Y, H):
        xs = np.nonzero(tail[y])[0]
        if len(xs):
            left[y] = xs.min()
    ok = left >= 0
    sm = left.copy()
    if ok.any():
        sm[ok] = ndimage.median_filter(left[ok], size=21, mode="nearest")
        sm[ok] = ndimage.uniform_filter1d(sm[ok], 9, mode="nearest")
    off = xx - sm[:, None]
    a[tail] = rgba("W4")
    # Round 5 (critic A 1.3, critic B 1.3): the folds vary in width, start
    # at staggered rows, two Honey crests stop short of the hem, and one
    # diagonal Oak twist crosses two folds where the tail passes the chair.
    hem = np.full(W, -1)
    cols = np.nonzero(tail.any(0))[0]
    for x in cols:
        hem[x] = np.nonzero(tail[:, x])[0].max()
    hem_y = np.where(hem[None, :] >= 0, hem[None, :], H)
    for k in range(len(FOLDS) - 1):
        f0, f1 = FOLDS[k], FOLDS[k + 1]
        st, short = FOLD_STAGGER[k], FOLD_SHORT[k]
        live = (yy >= TAIL_Y + st)
        a[tail & live & (off >= f0) & (off < f0 + 3)] = rgba("W3")
        a[tail & live & (yy < hem_y - short) & (off >= f1 - 3) & (off < f1 - 1)] = rgba("W5")
    tw = tail & (np.abs((yy - TWIST[1]) - (xx - TWIST[0]) * 0.6) < 1.0) & (xx >= TWIST[0]) & (xx < TWIST[0] + TWIST[2])
    a[tw] = rgba("W3")
    a[np.roll(tw, -1, 0) & tail & ~tw] = rgba("W5")
    # The innermost fold (the tail's left edge) stays in shadow.
    a[tail & ((xx - sm[:, None]) < 2)] = rgba("W3")
    a[rest] = rgba("W3")
    drawn |= m


SCARF_BOX = (478, 160, 604, 360)
TAIL_Y = 200
TAIL_X = 536
# Fold edges, px from the tail's left edge: four folds of unequal width.
FOLDS = (0, 8, 22, 31, 47)
FOLD_STAGGER = (0, 6, 3, 8)
FOLD_SHORT = (0, 8, 0, 10)
TWIST = (556, 262, 18)
# (x0, x1, y at x0, slope, upward bow in px)
TURNS = ((496, 566, 184, 0.06, 3), (506, 560, 191, 0.04, 2))
# (x, y, length, rows per px of drop, 2 px wide)
CREASES = ((492, 184, 9, 3, False), (500, 178, 13, 3, True), (516, 186, 10, 4, False), (526, 181, 14, 3, True),
           (546, 178, 11, 2, True), (560, 185, 8, 3, False))


def despeckle(a, drawn):
    """Round 4 (critic A item 1.5, critic B item 1.3): the quantised
    paint-over still left clusters of 1 or 2 px in the floor, walls and
    hearth. Every same-colour cluster of 2 px or fewer (4-connected) that
    no hand pass drew takes the commonest colour round it; then the floor
    gets a 1 x 7 mode filter along the boards and the hearth stones a 3 x 3
    one, so they read as whole boards and stones."""
    from scipy import ndimage
    names = [k for k in RGB]

    def labels():
        lab = np.full((H, W), -1)
        for i, n in enumerate(names):
            lab[np.all(a[..., :3] == RGB[n], -1)] = i
        return lab

    def mode_in(zone, k):
        lab = labels()
        present = [i for i in range(len(names)) if (lab[zone] == i).any()]
        votes = np.stack([ndimage.convolve((lab == i).astype(float), k, mode="nearest") for i in present])
        best = np.array(present)[np.argmax(votes, 0)]
        for i in present:
            a[zone & (best == i)] = rgba(names[i])

    # Only the stamped details are kept; the material passes (coat, scarf,
    # crowd masses) are swept too.
    keep = np.zeros((H, W), bool)
    for b in STAMPS + tuple((x0 - 3, y0 - 3, x1 + 3, y1 + 3) for (x0, y0, x1, y1) in FACE_BLOBS):
        keep |= bandq.box(H, W, *b)
    floor = bandq.box(H, W, *FLOOR) & ~drawn & is_col(a, ["W1", "W2", "W3", "N4", "N5", "N6"])
    mode_in(floor, np.ones((1, 7)))
    hearth = bandq.box(H, W, *HEARTH_STONES) & ~drawn
    mode_in(hearth, np.ones((3, 3)))
    for _ in range(4):
        lab = labels()
        small = np.zeros((H, W), bool)
        for i in range(len(names)):
            cl, n = ndimage.label(lab == i)
            if n:
                sz = ndimage.sum(np.ones((H, W)), cl, range(1, n + 1))
                small |= np.isin(cl, 1 + np.nonzero(sz <= 2)[0])
        small &= ~keep
        if not small.any():
            break
        votes = np.stack([ndimage.convolve(((lab == i) & ~small).astype(float), np.ones((3, 3)), mode="nearest")
                          for i in range(len(names))])
        best = np.argmax(votes, 0)
        has = votes.max(0) > 0
        for i, n in enumerate(names):
            a[small & has & (best == i)] = rgba(n)


def floor_clean(a, drawn):
    """Round 6 (round 5 critic A 1.2, critic B 1.2): the mid floor between
    the tables, x 150 to 330, y 250 to 300 (above y 250 is furniture),
    still fizzed with Ash and Pewter flecks. Along each row (the boards run
    across), every Ash or Pewter run shorter than 4 px takes the board tone
    round it (the commonest wood or dark tone in the 15 px of row about it).
    Of the longer runs, only the SHEEN_KEEP nearest the window (largest x)
    stay, cut to 10 px, as worn sheen along the grain; the rest go to the
    board too. The window's light patch on the floor (x 255 up, y 285 down,
    and below the box) is left whole."""
    x0, y0, x1, y1 = FLOOR_MID
    grey = lambda y, x: tuple(a[y, x, :3]) in (RGB["N5"], RGB["N6"])
    board = ["W1", "W2", "W3", "N2", "N3", "N4"]
    runs = []
    for y in range(y0, y1):
        x = x0
        while x < x1:
            if grey(y, x) and not drawn[y, x]:
                s = x
                while x < x1 and grey(y, x) and not drawn[y, x]:
                    x += 1
                runs.append((y, s, x))
            else:
                x += 1
    # Grey shapes that reach up above the box (the barrel and the
    # tinker's kit) are furniture, not floor.
    from scipy import ndimage
    g = is_col(a, ["N5", "N6"])
    lab, _ = ndimage.label(g, np.ones((3, 3)))
    furn = np.isin(lab, np.unique(lab[y0 - 1, x0:x1][lab[y0 - 1, x0:x1] > 0]))
    for y in range(y0, y1):
        runs[:] = [r for r in runs if not (r[0] == y and furn[y, r[1]])]
    patch = lambda y, s, e: y >= 285 and e > 255
    long_runs = sorted([r for r in runs if r[2] - r[1] >= 4 and not patch(*r)], key=lambda r: -r[2])
    keep = set(long_runs[:SHEEN_KEEP])
    gone = 0
    for (y, s, e) in runs:
        if patch(y, s, e):
            continue
        if (y, s, e) in keep:
            e2 = min(e, s + 10)
            todo = range(e2, e)
        else:
            todo = range(s, e)
        for x in todo:
            c = {}
            for xx in range(max(0, x - 7), min(W, x + 8)):
                col = tuple(a[y, xx, :3])
                for n in board:
                    if col == RGB[n]:
                        c[n] = c.get(n, 0) + 1
            if c:
                a[y, x] = rgba(max(sorted(c), key=lambda n: c[n]))
                drawn[y, x] = True
                gone += 1
    FLOOR_GONE[0] = gone


FLOOR_MID = (150, 250, 330, 300)
SHEEN_KEEP = 6
FLOOR_GONE = [0]
FLOOR = (0, 250, 640, 360)
# purse and hand, hat, face and beard, pot, lantern, fire, steam
STAMPS = ((370, 262, 432, 280), (184, 86, 224, 140), (176, 108, 198, 130), LANTERN, (608, 164, 640, 178),
          (448, 38, 552, 56))
HEARTH_STONES = (556, 100, 640, 280)


def hearth(a, drawn):
    """A small, mean fire under the pot: the opening darkened, two Char
    logs, Ink coals, three short Flame tongues with Gold cores."""
    x0, y0, x1, y1 = HEARTH
    zone = bandq.box(H, W, x0, y0, x1, y1)
    dark = {"N4": "N3", "N5": "N4", "N6": "N5", "N7": "N5", "N3": "N2"}
    ms = {k: zone & is_col(a, [k]) for k in dark}
    for k, v in dark.items():
        a[ms[k]] = rgba(v)
    # A stepped warm pool on the hearth floor, two bands, small: the fire
    # warms nobody.
    for y in range(172, 178):
        for x in range(604, 640):
            d = abs(x - 622) / 2.5 + abs(y - 176)
            if d < 4:
                a[y, x] = rgba("W2")
            elif d < 7 and tuple(a[y, x, :3]) in (RGB["N2"], RGB["N3"]):
                a[y, x] = rgba("W1")
    fire = [
        "..........4.........",
        "....4.....45....4...",
        "....44...455...44...",
        "...445..4555..445...",
        "...4554.4554.4554...",
        "..KK4554K44K45544K..",
        ".K1111KKK1111KKK11K.",
        "K111111K111111K1111K",
    ]
    key = {"4": "F4", "5": "F5", "K": "N1", "1": "W1"}
    ox, oy = 612, 168
    for dy, line in enumerate(fire):
        for dx, ch in enumerate(line):
            if ch in key and ox + dx < W:
                a[oy + dy, ox + dx] = rgba(key[ch])
                drawn[oy + dy, ox + dx] = True


def steam(a, drawn):
    """Thin Pewter wisps rising off the pegged coats (2 px steps)."""
    wisps = [(452, 52), (520, 54), (546, 53)]
    for (x, y) in wisps:
        path = [(0, 0), (0, -1), (1, -2), (1, -3), (0, -4), (0, -5), (-1, -6), (-1, -7), (0, -8), (0, -9), (1, -10), (1, -11)]
        for dx, dy in path:
            a[y + dy, x + dx] = rgba("N7")
            a[y + dy, x + dx + 1] = rgba("N6")
            drawn[y + dy, x + dx:x + dx + 2] = True


def main():
    a = build()
    Image.fromarray(a, "RGBA").save(os.path.join(OUT, "bg_prologue-inn_640x360.png"))


if __name__ == "__main__":
    main()
