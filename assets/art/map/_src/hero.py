"""The Newcomer's map figure, hand-placed on the map's 1x grid (art bible
5.2 and 8.1: whole pixels, no scaling). Round 3 replaces the 1.5x reduction
of the 48 px sprite: the reduction left speckle, an open outline and a scarf
that read as an arm.

Each frame is built from parts drawn in palette codes (pix.MASTER), back to
front: the scarf tail, the far leg and arm, the torso, the near leg, the
head and collar, and the near arm that holds the lantern. Then:
  - a 1 px Ink break wherever the scarf tail meets the body or an arm,
  - a 1 px Ink outline outside the whole silhouette (every opaque pixel that
    touches transparency is Ink; the Straw rim sits one pixel inside it),
  - a census of single pixels (no same-colour 8-neighbour) for the notes.

The scarf (art bible 5.2: amber Honey W5, trailing behind every motion) is a
1 to 3 px ribbon, Honey on its lit face and Dark oak W2 on its underside,
ending in a two-pronged swallowtail. Skin uses Tan W4 and Oak W3 only, so
the scarf shares no colour with the skin. The lantern is drawn by the game
(map_view.gd) from the hand anchor of each frame (HANDS, mirrored in
MapArt.HERO_HANDS).

Library only; gen_map_art.py writes the strips.
"""
from __future__ import annotations

import math

from PIL import Image

import pix

#: Map figure cell and its feet anchor (bottom centre).
CELL = (32, 36)
ANCHOR = (16, 35)

#: Part ids, back to front (later parts paint over earlier ones).
SCARF, FAR_LEG, FAR_ARM, TORSO, NEAR_LEG, HEAD, COLLAR, NEAR_ARM = range(8)
BODY_PARTS = {FAR_LEG, FAR_ARM, TORSO, NEAR_LEG, HEAD, NEAR_ARM}

# Head, facing right (7 x 6): Straw rim on the crown, Dusk hair with Umbra
# at the nape, Tan face with an Oak ear and jaw, one Ink eye, a 1 px nose.
HEAD_ROWS = [
    ".ssss..",
    "sdddds.",
    "ddddddt",
    "dduotkt",
    "duotttt",
    ".uuoott",
]
# Collar: the scarf wound round the neck (Honey, Straw top front, Dark oak
# under).
COLLAR_ROWS = [
    "hhhss",
    "nnhhh",
]
# Torso, 6 x 6: Steel tunic, Damp light at the front, Slate at the back; a
# Dark oak belt with an Oak buckle.
TORSO_ROWS = [
    "jlllee",
    "jlllee",
    "jjllll",
    "jjllll",
    "nnnnoo",
    "uddddd",
]


class Fig:
    """A frame under construction: code and part per pixel."""

    def __init__(self) -> None:
        self.code: dict[tuple[int, int], str] = {}
        self.part: dict[tuple[int, int], int] = {}

    def put(self, x: int, y: int, c: str, part: int) -> None:
        if 0 <= x < CELL[0] and 0 <= y < CELL[1] - 1:
            self.code[(x, y)] = c
            self.part[(x, y)] = part

    def rows(self, x: int, y: int, rows: list[str], part: int) -> None:
        for j, row in enumerate(rows):
            for i, ch in enumerate(row):
                if ch != ".":
                    self.put(x + i, y + j, ch, part)

    def limb(self, a: tuple[float, float], b: tuple[float, float], width: int, cols: list[str], part: int) -> None:
        """A limb from [a] to [b], [width] px across; cols[0] lights the
        top or front edge, cols[-1] shades the far edge."""
        ax, ay = a
        bx, by = b
        n = max(abs(bx - ax), abs(by - ay), 1.0)
        steps = int(math.ceil(n * 2)) + 1
        # Perpendicular, pointing up (or forward on a vertical limb).
        dx, dy = (bx - ax) / n, (by - ay) / n
        px_, py_ = dy, -dx
        if py_ > 0 or (abs(py_) < 1e-6 and px_ < 0):
            px_, py_ = -px_, -py_
        for s in range(steps):
            t = s / (steps - 1)
            cx = ax + (bx - ax) * t
            cy = ay + (by - ay) * t
            for w in range(width):
                off = w - (width - 1) / 2.0
                x = int(round(cx + px_ * off - 0.01))
                y = int(round(cy + py_ * off - 0.01))
                k = 0 if w == width - 1 else (len(cols) - 1 if w == 0 else 1)
                self.put(x, y, cols[min(k, len(cols) - 1)], part)

    def canvas(self) -> pix.Canvas:
        cv = pix.Canvas(*CELL)
        for (x, y), c in self.code.items():
            cv.px(x, y, c)
        return cv


def _scarf(f: Fig, root: tuple[int, int], angle: float, length: int, amp: float, phase: float, wave: float = 7.0) -> None:
    """The scarf tail: a ribbon leaving the knot at [root] in the direction
    [angle] (degrees, screen space: 180 is straight back, 135 back and down,
    225 back and up), [length] px long, rippling [amp] px either side in a
    travelling wave ([phase] 0..1, [wave] px long).

    It reads as cloth, not as a limb: it pinches to 1 px where it twists
    edge-on, widens towards its end like a pennant (an arm narrows to the
    wrist), shows Honey where its face turns to the light and a Dark oak
    underside where it turns away (no skin colour: the skin is Tan and
    Oak), and ends in a swallowtail notch."""
    th = math.radians(angle)
    dx, dy = math.cos(th), math.sin(th)
    # The ribbon's second pixel sits on the side away from the light.
    nx, ny = math.sin(th), -math.cos(th)
    if ny < 0 or (abs(ny) < 1e-6 and nx > 0):
        nx, ny = -nx, -ny
    seen: set[tuple[int, int]] = set()
    for i in range(length + 1):
        t = i / max(length, 1)
        ramp = min(1.0, i / 3.0)
        w = 2.0 * math.pi * (i / wave - phase)
        lat = amp * math.sin(w) * ramp
        cx = root[0] + dx * i + nx * lat
        cy = root[1] + dy * i + ny * lat
        lit = math.cos(w) * ramp >= -0.2
        under = "h" if lit else "n"
        if i < 2:
            # The knot.
            offs, cols = [-1.0, 0.0, 1.0], ["h", "h", "n"]
        elif i >= length - 1:
            # The swallowtail: two prongs spreading from a notch.
            k = i - (length - 1)
            offs, cols = [-1.0 - k, 1.0 + k], ["h", "h"]
        elif t > 0.55:
            offs, cols = [-1.0, 0.0, 1.0], ["h", "h", under]
        elif abs(math.cos(w)) < 0.3 and ramp >= 1.0:
            # Edge-on at the twist.
            offs, cols = [0.0], ["h"]
        else:
            offs, cols = [0.0, 1.0], ["h", under]
        for off, col in zip(offs, cols):
            x = int(round(cx + nx * off))
            y = int(round(cy + ny * off))
            if (x, y) in seen and col == "n":
                continue
            seen.add((x, y))
            f.put(x, y, col, SCARF)


def _head(f: Fig, x: int, y: int) -> None:
    f.rows(x, y, HEAD_ROWS, HEAD)


def _torso(f: Fig, x: int, y: int) -> None:
    f.rows(x, y, TORSO_ROWS, TORSO)
    f.rows(x + 1, y - 2, COLLAR_ROWS, COLLAR)


def _leg(f: Fig, hip: tuple[int, int], knee: tuple[int, int], ankle: tuple[int, int], near: bool, toe: int = 1) -> None:
    """A trouser leg and its boot; [toe] 1 points the boot forward, 0 down
    (a foot lifted behind)."""
    part = NEAR_LEG if near else FAR_LEG
    cols = ["a", "d", "u"] if near else ["u", "u", "x"]
    f.limb(hip, knee, 3, cols, part)
    f.limb(knee, ankle, 3 if near else 2, cols, part)
    ax, ay = ankle
    boot = (["nnn", "nnnn", "cccc"] if toe else ["nnn", "nnn", "cc."]) if near else (["ccc", "cccc", "cccc"] if toe else ["ccc", "ccc", "cc."])
    if near:
        boot[0] = "oon"
    for j, row in enumerate(boot):
        for i, ch in enumerate(row):
            if ch != ".":
                f.put(ax - 1 + i, ay + j, ch, part)


def _near_arm(f: Fig, shoulder: tuple[int, int], elbow: tuple[int, int], hand: tuple[int, int]) -> None:
    """The arm that holds the lantern: a Steel sleeve with a Straw rim on
    top, a Tan forearm, a 2 x 2 hand (its lower front pixel is the anchor)."""
    f.limb(shoulder, elbow, 2, ["s", "l"], NEAR_ARM)
    f.limb(elbow, hand, 2, ["t", "o"], NEAR_ARM)
    hx, hy = hand
    for dx, dy, c in ((-1, -1, "t"), (0, -1, "t"), (-1, 0, "o"), (0, 0, "t")):
        f.put(hx + dx, hy + dy, c, NEAR_ARM)


def _far_arm(f: Fig, shoulder: tuple[int, int], hand: tuple[int, int]) -> None:
    sx, sy = shoulder
    hx, hy = hand
    mid = ((sx + hx) / 2.0, (sy + hy) / 2.0 + 1.0)
    f.limb(shoulder, mid, 2, ["j", "j"], FAR_ARM)
    f.limb(mid, hand, 2, ["o", "c"], FAR_ARM)
    f.put(hx, hy, "o", FAR_ARM)


def _tidy(f: Fig, keep: set[tuple[int, int]]) -> None:
    """No single-pixel noise (art bible 5.4): a pixel with no same-colour
    8-neighbour in its own part takes its part's most common neighbour
    colour."""
    for _ in range(2):
        changes = {}
        for (x, y), c in f.code.items():
            if (x, y) in keep:
                continue
            part = f.part[(x, y)]
            same = False
            votes: dict[str, int] = {}
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    if not (dx or dy):
                        continue
                    q = (x + dx, y + dy)
                    if q not in f.code:
                        continue
                    if f.code[q] == c:
                        same = True
                        break
                    if f.part[q] == part and f.code[q] != "k":
                        votes[f.code[q]] = votes.get(f.code[q], 0) + 1
                if same:
                    break
            if not same and votes:
                changes[(x, y)] = max(votes.items(), key=lambda kv: kv[1])[0]
        for q, c in changes.items():
            f.code[q] = c


def _finish(f: Fig) -> pix.Canvas:
    """Tidy single pixels, Ink breaks between scarf and body, then the
    outer Ink outline."""
    eyes = {q for q, c in f.code.items() if c == "k" and f.part[q] == HEAD}
    # Fill pinholes (a transparent pixel closed in on three or four sides)
    # with the colour around them, so the outline never rings a 1 px hole.
    for y in range(CELL[1] - 1):
        for x in range(CELL[0]):
            if (x, y) in f.code:
                continue
            around = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if (x + dx, y + dy) in f.code]
            if len(around) >= 3:
                votes: dict[tuple[str, int], int] = {}
                for q in around:
                    key = (f.code[q], f.part[q])
                    votes[key] = votes.get(key, 0) + 1
                (c, part), _ = max(votes.items(), key=lambda kv: kv[1])
                f.put(x, y, c, part)
    _tidy(f, eyes)
    breaks = []
    for (x, y), part in f.part.items():
        if part != SCARF:
            continue
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = f.part.get((x + dx, y + dy))
            if q in BODY_PARTS:
                breaks.append((x, y))
                break
    for p in breaks:
        f.code[p] = "k"
    cv = f.canvas()
    cv.outline("k")
    return cv


# --- Frames -------------------------------------------------------------------

#: Hand anchors (cell px) per frame, filled as frames are built; MapArt keeps
#: the same values as offsets from the feet (cell - ANCHOR - (0, 1)).
HANDS: dict[str, list[tuple[int, int]]] = {}


def _body(f: Fig, bob: int, hand: tuple[int, int], elbow: tuple[int, int]) -> None:
    """Head, torso and the lantern arm at [bob] px down."""
    _torso(f, 13, 15 + bob)
    _head(f, 13, 7 + bob)
    _near_arm(f, (18, 15 + bob), elbow, hand)


def idle_frames() -> list[pix.Canvas]:
    """4 frames at 150 ms: breathing (the body drops 1 px on frames 2 and
    3) and the scarf drifting behind."""
    out = []
    hands = []
    drift = [(0, 0), (-1, 0), (-1, 1), (0, 1)]
    for i in range(4):
        f = Fig()
        bob = 1 if i in (2, 3) else 0
        dx, dy = drift[i]
        _scarf(f, (12, 13 + bob), 150 + (dx + dy) * 5, 6, 0.6, i * 0.25, 6.0)
        _leg(f, (14, 21), (13, 26), (13, 31), False)
        _leg(f, (16, 21), (17, 26), (17, 31), True)
        hand = (22, 21 + bob)
        _body(f, bob, hand, (20, 18 + bob))
        hands.append(hand)
        out.append(_finish(f))
    HANDS["idle"] = hands
    return out


# Run cycle: (bob, near knee, near ankle, near toe, far knee, far ankle, far
# toe, far hand, scarf wave phase), hips at (15, 21 + bob).
RUN = [
    (0, (18, 25), (20, 31), 1, (12, 25), (9, 29), 0, (10, 19), 0.0),
    (1, (17, 26), (16, 31), 1, (12, 25), (10, 27), 0, (12, 20), 0.25),
    (0, (16, 26), (15, 31), 1, (17, 24), (14, 28), 0, (16, 21), 0.5),
    (-1, (14, 26), (11, 29), 0, (19, 24), (20, 29), 1, (19, 19), 0.75),
    (0, (12, 25), (9, 29), 0, (18, 25), (20, 31), 1, (19, 18), 1.0),
    (1, (12, 25), (10, 27), 0, (17, 26), (16, 31), 1, (17, 20), 1.25),
    (0, (17, 24), (14, 28), 0, (16, 26), (15, 31), 1, (13, 21), 1.5),
    (-1, (19, 24), (20, 29), 1, (14, 26), (11, 29), 0, (10, 20), 1.75),
]


def run_frames() -> list[pix.Canvas]:
    """8 frames at 80 ms (art bible 5.5): two strides, the body bobbing a
    pixel, the far arm pumping, the lantern arm steady and the scarf
    streaming back in a travelling wave."""
    out = []
    hands = []
    for bob, nk, na, nt, fk, fa, ft, fh, ph in RUN:
        f = Fig()
        _scarf(f, (12, 13 + bob), 172, 11, 1.2, ph * 0.5, 7.0)
        hip_y = 21 + bob
        _far_arm(f, (15, 16 + bob), (fh[0], fh[1] + bob))
        _leg(f, (14, hip_y), (fk[0], fk[1] + bob // 2), fa, False, ft)
        _leg(f, (16, hip_y), (nk[0], nk[1] + bob // 2), na, True, nt)
        hand = (23, 20 + bob)
        _body(f, bob, hand, (21, 17 + bob))
        hands.append(hand)
        out.append(_finish(f))
    HANDS["run"] = hands
    return out


def fall_frames() -> list[pix.Canvas]:
    """2 frames: dropping down a ladder or rope, the far arm reaching up,
    the lantern held low, the legs tucked, the scarf streaming up and back
    at about 45 degrees."""
    out = []
    hands = []
    for i in range(2):
        f = Fig()
        up = i
        _scarf(f, (12, 13), 222 + up * 6, 11, 1.3, up * 0.5, 6.0)
        _far_arm(f, (16, 15), (21, 5 + up))
        _leg(f, (14, 21), (12, 25), (12, 29 + up), False, 0)
        _leg(f, (16, 21), (19, 25), (17, 30 - up), True, 1)
        hand = (22, 22)
        _body(f, 0, hand, (20, 19))
        hands.append(hand)
        out.append(_finish(f))
    HANDS["fall"] = hands
    return out


#: Animation name: frame builder. Timings live in MapArt.HERO_ANIMS.
ANIMS = {
    "idle": idle_frames,
    "run": run_frames,
    "fall": fall_frames,
}


def strip(anim: str) -> Image.Image:
    """The map strip of [anim]: frames side by side, CELL each."""
    frames = ANIMS[anim]()
    out = Image.new("RGBA", (CELL[0] * len(frames), CELL[1]), (0, 0, 0, 0))
    for k, cv in enumerate(frames):
        out.alpha_composite(cv.image(1), (k * CELL[0], 0))
    return out


def singles(im: Image.Image) -> int:
    """Opaque pixels with no same-colour 8-neighbour (speckle census)."""
    w, h = im.size
    p = im.load()
    n = 0
    for y in range(h):
        for x in range(w):
            c = p[x, y]
            if c[3] == 0:
                continue
            fx = x - x % CELL[0]
            if not any(fx <= x + dx < fx + CELL[0] and 0 <= y + dy < h and p[x + dx, y + dy] == c
                       for dx in (-1, 0, 1) for dy in (-1, 0, 1) if dx or dy):
                n += 1
    return n


def open_edge(im: Image.Image) -> int:
    """Opaque pixels that touch transparency (4-neighbour, or the cell edge)
    and are not Ink."""
    w, h = im.size
    p = im.load()
    ink = pix.hexrgb(pix.MASTER["k"])
    n = 0
    for y in range(h):
        for x in range(w):
            c = p[x, y]
            if c[3] == 0 or c == ink:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if not (0 <= xx < w and 0 <= yy < h) or p[xx, yy][3] == 0:
                    n += 1
                    break
    return n
