"""The Hedge Witch's map figure, hand-placed on the map's 1x grid like the
Newcomer's (hero.py; art bible 5.2 and 8.1: whole pixels, no scaling), in
the same 32 x 36 cell with the feet at the same anchor.

She is read from the silhouette of her sprite sheet
(assets/art/sprites/hedge_witch): a
pointed Moss hood whose tip curls back, a Moss cloak down her back, an
Arcane robe to the boots, and the lantern crook: an Oak staff as tall as she
is, its head bent forward into a hook. Each frame is built from parts, back
to front: the cloak, the far boot, the robe, the near boot, the hood and
face, the staff, and the near arm that holds it. Then a 1 px Ink outline
outside the whole silhouette.

The lantern is drawn by the game (map_view.gd), as for the Newcomer, but it
hangs from the crook's tip, not from her hand: HANDS holds the tip of each
frame (mirrored in MapArt.HERO_FIGURES).

Library only; gen_map_art.py writes the strips.
"""
from __future__ import annotations

from PIL import Image

import hero
import pix

CELL = hero.CELL
ANCHOR = hero.ANCHOR

#: Part ids, back to front.
CLOAK, FAR_BOOT, ROBE, NEAR_BOOT, HOOD, STAFF, NEAR_ARM = range(7)

# Hood and face, facing right (9 x 9): Lichen where the lantern lights it,
# Moss behind, Moss dark at the nape, a Straw rim along the whole top edge of
# the point, from its tip down to the brow (art bible 4.4: the player's rim
# light is Straw; an unbroken run, so the tidy pass keeps every pixel of it);
# Tan face with an Oak jaw and one Ink eye.
HOOD_ROWS = [
    "ss.......",
    "LLss.....",
    "mMLLs....",
    ".mMLLss..",
    ".mMMLLLs.",
    ".mMMLLtt.",
    ".mMMLtkt.",
    ".mMMLttt.",
    "..mMMoot.",
]
# Near boot (toe forward) and far boot, as hero.py draws them.
NEAR_BOOT_ROWS = ["oon.", "nnnn", "cccc"]
FAR_BOOT_ROWS = ["ccc.", "cccc", "cccc"]
NEAR_BOOT_UP = ["oon", "nnn", "cc."]
FAR_BOOT_UP = ["ccc", "ccc", "cc."]

#: Crook tips (cell px) per frame, filled as frames are built.
HANDS: dict[str, list[tuple[int, int]]] = {}


def _hood(f: hero.Fig, x: int, y: int) -> None:
    f.rows(x, y, HOOD_ROWS, HOOD)


def _cloak(f: hero.Fig, top: int, hem: int, sway: int) -> None:
    """The cloak hanging down her back from the shoulders at [top] to
    [hem], a pixel wider every five rows; the hem's corner drifts [sway] px
    back."""
    for y in range(top, hem + 1):
        k = (y - top) // 5
        left = 11 - k
        if y >= hem - 1:
            left -= sway
        for x in range(left, 14):
            c = "m" if x == left else ("L" if x == 13 and y < top + 6 else "M")
            f.put(x, y, c, CLOAK)


def _streamer(f: hero.Fig, root: tuple[int, int], angle: float, length: int, phase: float) -> None:
    """The cloak streaming behind a run or a drop: hero.py's rippling ribbon
    drawn three times, a row apart, recoloured to the cloak (Lichen on its
    lit face, Moss under, Moss dark on the lowest fold)."""
    for k, table in enumerate(({"h": "L", "n": "M"}, {"h": "M", "n": "M"}, {"h": "M", "n": "m"})):
        g = hero.Fig()
        hero._scarf(g, (root[0], root[1] + k * 2), angle, length - k, 1.0, phase, 8.0)
        for (x, y), c in g.code.items():
            f.put(x, y, table.get(c, c), CLOAK)


def _robe(f: hero.Fig, top: int, hem: int, back: int, front: int) -> None:
    """The robe from the shoulders at [top] to [hem]: Arcane, an Arcane
    light front edge on the chest only (the lantern hangs at the height of
    her hood, so the skirt's front stays Arcane and does not read as lit
    from the side), an Arcane deep fold at the back, a Dark oak belt with
    an Oak satchel. Below the belt the skirt runs out to [back] and [front]
    at the hem (a stride spreads it)."""
    belt = top + 5
    for y in range(top, hem + 1):
        if y <= belt:
            x0, x1 = 13, 18
        else:
            t = (y - belt) / max(hem - belt, 1)
            x0 = int(round(13 + (back - 13) * t))
            x1 = int(round(18 + (front - 18) * t))
        for x in range(x0, x1 + 1):
            if y == belt:
                c = "o" if x in (x0, x0 + 1) else "n"
            elif y == belt + 1 and x in (x0, x0 + 1):
                c = "o"
            elif x == x1 and y < belt:
                c = "A"
            elif x == x0 or y == hem:
                c = "q"
            else:
                c = "Q"
            f.put(x, y, c, ROBE)


def _boot(f: hero.Fig, ankle: tuple[int, int], near: bool, toe: int = 1) -> None:
    rows = (NEAR_BOOT_ROWS if toe else NEAR_BOOT_UP) if near else (FAR_BOOT_ROWS if toe else FAR_BOOT_UP)
    f.rows(ankle[0] - 1, ankle[1], rows, NEAR_BOOT if near else FAR_BOOT)


def _staff(f: hero.Fig, x: int, top: int, foot: int) -> tuple[int, int]:
    """The lantern crook: a 1 px Oak shaft from [foot] up to [top], Tan
    where the lantern lights its head, bent forward into a hook whose top
    carries a Honey rim. Returns the hook's tip, which stays Tan (the
    lantern's bail hangs from the pixel under it)."""
    for y in range(top + 1, foot + 1):
        f.put(x, y, "t" if y < top + 5 else "o", STAFF)
    for dx, dy, c in ((0, 0, "t"), (1, -1, "h"), (2, -1, "h"), (3, -1, "h"), (4, 0, "t")):
        f.put(x + dx, top + dy, c, STAFF)
    return (x + 4, top)


def _arm(f: hero.Fig, shoulder: tuple[int, int], hand: tuple[int, int]) -> None:
    """The near arm: an Arcane sleeve lit along the top, and a 2 x 2 Tan
    hand closed round the staff."""
    f.limb(shoulder, (hand[0] - 2, hand[1]), 2, ["A", "Q"], NEAR_ARM)
    hx, hy = hand
    for dx, dy, c in ((-1, -1, "t"), (0, -1, "t"), (-1, 0, "o"), (0, 0, "t")):
        f.put(hx + dx, hy + dy, c, NEAR_ARM)


def _trim(f: hero.Fig) -> None:
    """Clean the streaming cloak's outer edge (art bible 5.4, no
    single-pixel noise) so that it steps in runs. First the 1 px spikes go:
    a cloak pixel that the figure touches along one side only (one pass, so
    a thin tail loses its last pixel and no more). Then the stray tufts: a
    cloak pixel that nothing touches along a side, hanging off the edge by
    a corner or cut loose by the outline, repeated until none is left."""
    sides = ((1, 0), (-1, 0), (0, 1), (0, -1))

    def touching(q: tuple[int, int]) -> int:
        return sum((q[0] + dx, q[1] + dy) in f.code for dx, dy in sides)

    limit = 1
    while True:
        stray = [q for q, part in f.part.items() if part == CLOAK and touching(q) <= limit]
        if not stray and limit == 0:
            return
        for q in stray:
            del f.code[q]
            del f.part[q]
        limit = 0


def _finish(f: hero.Fig, tip: tuple[int, int]) -> pix.Canvas:
    """Trim the cloak's stray tufts, tidy single pixels (the eye and the
    crook's Tan [tip] stay), then the outer Ink outline."""
    _trim(f)
    keep = {q for q, c in f.code.items() if c == "k" and f.part[q] == HOOD}
    keep.add(tip)
    hero._tidy(f, keep)
    cv = f.canvas()
    cv.outline("k")
    return cv


def idle_frames() -> list[pix.Canvas]:
    """4 frames at 150 ms: breathing (hood and shoulders drop 1 px on
    frames 2 and 3) and the cloak's hem drifting; the crook stays planted."""
    out = []
    tips = []
    sway = [0, 1, 1, 0]
    for i in range(4):
        f = hero.Fig()
        bob = 1 if i in (2, 3) else 0
        _cloak(f, 14 + bob, 32, sway[i])
        _boot(f, (14, 32), False)
        _robe(f, 14 + bob, 31, 13, 19)
        _boot(f, (17, 32), True)
        _hood(f, 10, 5 + bob)
        tip = _staff(f, 23, 6, 34)
        _arm(f, (17, 16 + bob), (23, 19 + bob))
        tips.append(tip)
        out.append(_finish(f, tip))
    HANDS["idle"] = tips
    return out


# Run cycle: (bob, near ankle, near toe, far ankle, far toe, cloak phase),
# the strides of hero.RUN with the knees hidden by the skirt.
RUN = [
    (0, (20, 31), 1, (10, 30), 0, 0.0),
    (1, (17, 32), 1, (11, 29), 0, 0.25),
    (0, (15, 32), 1, (14, 29), 0, 0.5),
    (-1, (12, 30), 0, (19, 30), 1, 0.75),
    (0, (10, 30), 0, (20, 31), 1, 1.0),
    (1, (11, 29), 0, (17, 32), 1, 1.25),
    (0, (14, 29), 0, (15, 32), 1, 1.5),
    (-1, (19, 30), 1, (12, 30), 0, 1.75),
]


def run_frames() -> list[pix.Canvas]:
    """8 frames at 80 ms: two strides under the skirt, the body bobbing a
    pixel, the cloak streaming back, the crook carried upright off the
    floor."""
    out = []
    tips = []
    for bob, na, nt, fa, ft, ph in RUN:
        f = hero.Fig()
        _streamer(f, (12, 15 + bob), 172, 10, ph * 0.5)
        _boot(f, fa, False, ft)
        back = min(na[0], fa[0]) - 1
        front = max(na[0], fa[0]) + 1
        _robe(f, 14 + bob, min(na[1], fa[1]) - 1, max(back, 10), min(front, 21))
        _boot(f, na, True, nt)
        _hood(f, 11, 5 + bob)
        tip = _staff(f, 24, 6 + bob, 30 + bob)
        _arm(f, (18, 16 + bob), (24, 19 + bob))
        tips.append(tip)
        out.append(_finish(f, tip))
    HANDS["run"] = tips
    return out


def fall_frames() -> list[pix.Canvas]:
    """2 frames: dropping down a ladder or rope, the boots tucked, the
    skirt flared and the cloak streaming up and back."""
    out = []
    tips = []
    for i in range(2):
        f = hero.Fig()
        _streamer(f, (12, 15), 222 + i * 6, 10, i * 0.5)
        _boot(f, (13, 29 + i), False, 0)
        _robe(f, 14, 28, 11 - i, 20 + i)
        _boot(f, (18, 30 - i), True, 1)
        _hood(f, 10, 5)
        tip = _staff(f, 23, 6, 31)
        _arm(f, (17, 16), (23, 19))
        tips.append(tip)
        out.append(_finish(f, tip))
    HANDS["fall"] = tips
    return out


#: Animation name: frame builder. Timings live in MapArt.HERO_FIGURES.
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
