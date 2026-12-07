"""Tavern prop pass (thread "Replace tavern placeholder art and add tale book").

Replaces the hand-coded draw_rect props in src/meta/tavern/tavern_props.gd
with sprites. Two routes:

* Generated props (dresser, keg stack; Ysolde's table, the portrait and
  the ghost table are hand-drawn in props_hand.py): ElevenLabs gpt-image-2.5 previews in gen/ (prompts in
  prompts.md), pixelize.py (magenta key, box downscale, palette + one accent
  ramp, Ink outline), then despeckle.py (orphans only).
* Small props (bell, Tale notes, the Croupier's card): drawn here by hand
  on the px.py Canvas, master palette plus the ramp named per prop.

Run from the repo root:  python3 assets/art/_wip/tale_book/props.py
Writes assets/art/props/tavern/*.png.
"""
from __future__ import annotations

import os
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "art", "scenes", "_src"))
from px import Canvas  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(ROOT, "assets", "art", "props", "tavern")
PIPE = os.path.join(ROOT, "tools", "asset-pipeline")

# name: (source, height, ramp)
GENERATED = {
    "prop_tavern-dresser": ("dresser.jpg", 132, "H"),
    "prop_tavern-kegs": ("kegs.jpg", 66, "H"),
}


def generated() -> None:
    tmp = os.path.join(HERE, "out")
    os.makedirs(tmp, exist_ok=True)
    for name, (src, h, ramp) in GENERATED.items():
        pre = os.path.join(tmp, name)
        subprocess.run([sys.executable, os.path.join(PIPE, "pixelize.py"), "sprite",
                        os.path.join(HERE, "gen", src), pre, "--height", str(h), "--ramp", ramp,
                        "--min-area", "1500"], check=True, capture_output=True)
        from PIL import Image
        w = Image.open(pre + "_0.png").width
        dst = os.path.join(OUT, "%s_%dx%d.png" % (name, w, h))
        subprocess.run([sys.executable, os.path.join(PIPE, "despeckle.py"), pre + "_0.png", dst,
                        "--passes", "2"], check=True, capture_output=True)
        if name in TIDY:
            tidy(dst, *TIDY[name])
        print("wrote", os.path.relpath(dst, ROOT))


# Round 2 clean-up per generated prop: colour remaps (stray hues out, and
# the keg stack one value step down so it sits behind the cast), then
# clusters of this many pixels or fewer merge into their surroundings.
TIDY = {
    "prop_tavern-dresser": ({"f2": "w1", "H3": "w3"}, 3),
    "prop_tavern-kegs": ({"l1": "w1", "w3": "w2", "w4": "w3", "w5": "w4", "w6": "w5"}, 2),
}


def tidy(path: str, remap: dict, max_px: int) -> None:
    """Remaps colours, then merges small clusters (not Ink) into the most
    common colour round them, so the grain reads as deliberate bands."""
    import numpy as np
    from scipy import ndimage
    from px import IDX
    from PIL import Image
    im = Image.open(path).convert("RGBA")
    c = Canvas(im.width, im.height)
    c.image  # noqa: B018 (same palette as Canvas)
    rgba = np.asarray(im)
    from px import RGBA as PAL
    flat = rgba.reshape(-1, 4)
    idx = np.zeros(len(flat), np.uint8)
    for i, col in enumerate(PAL):
        if i == 0:
            continue
        m = (flat[:, 3] == 255) & np.all(flat[:, :3] == col[:3], axis=1)
        idx[m] = i
    a = idx.reshape(im.height, im.width)
    for k, v in remap.items():
        a[a == IDX[k]] = IDX[v]
    h, w = a.shape
    ink = IDX["n1"]
    for _ in range(3):
        pad = np.pad(a, 1)
        n8 = np.stack([pad[y:y + h, x:x + w] for y in range(3) for x in range(3) if (y, x) != (1, 1)])
        changed = 0
        for k in np.unique(a):
            if k in (0, ink):
                continue
            lab, n = ndimage.label(a == k, structure=np.ones((3, 3)))
            sizes = ndimage.sum(np.ones_like(lab), lab, index=np.arange(1, n + 1))
            small = np.isin(lab, np.nonzero(sizes <= max_px)[0] + 1)
            if not small.any():
                continue
            counts = np.zeros((len(PAL),) + a.shape, np.int16)
            for j in np.unique(n8):
                if j in (0, k):
                    continue
                counts[j] = (n8 == j).sum(axis=0)
            best = counts.argmax(axis=0)
            ok = small & (counts.max(axis=0) > 0)
            a = np.where(ok, best, a).astype(np.uint8)
            changed += int(ok.sum())
        if not changed:
            break
    c.a = a
    c.image().save(path)


def bell() -> Canvas:
    """The cellar bell on an iron wall bracket (14 x 18), lit from the
    top: brass Hearthlight ramp brightest on the shoulder, shaded on both
    flanks and under the lip; Ash iron bracket; Umbra clapper."""
    c = Canvas(14, 18)
    # Bracket: wall plate on the right, arm to the left, hanger down.
    c.rect(11, 0, 2, 6, "n4")
    c.hline(11, 12, 0, "n5")
    c.rect(2, 1, 10, 2, "n4")
    c.hline(2, 10, 1, "n5")
    c.vline(6, 3, 4, "n4")
    rows = [
        "....dddd....",
        "...dHHHHd...",
        "...dGHHGd...",
        "..dgGGGGgd..",
        "..dgGGGGgd..",
        "..dgGGGGgd..",
        ".dggGGGGggd.",
        ".dggGGGGggd.",
        "dhhhhhhhhhhd",
        "dddddddddddd",
    ]
    key = {"H": "H6", "G": "H5", "g": "H4", "h": "H3", "d": "H2"}
    c.stamp(1, 5, rows, key)
    c.rect(6, 15, 2, 2, "n3")
    c.outline()
    return c


# Word runs per line for each note variant: (start, length) pairs.
NOTE_WORDS = [
    [[(0, 3), (4, 4)], [(0, 2), (3, 4)], [(0, 4), (5, 2)], [(0, 3)]],
    [[(0, 4), (5, 3)], [(0, 3), (4, 3)], [(0, 2), (3, 5)], [(0, 5)]],
    [[(0, 2), (3, 5)], [(0, 5), (6, 2)], [(0, 3), (4, 3)], [(0, 2)]],
]


def note(variant: int, lit: bool) -> Canvas:
    """A Tale note pinned to the board (15 x 20): a parchment slip lit from
    the top (Straw face, Honey shade on its lower edge), four lines of
    hand-written words, a 2 px bite torn from the foot. [lit] marks the
    chosen Tale's note with a Candle line outside its Ink outline (art
    bible 4.3, selection). Pins are drawn at run time."""
    c = Canvas(15, 20)
    c.rect(2, 2, 11, 16, "w6")
    c.hline(2, 12, 17, "w5")
    c.vline(12, 3, 17, "w5")
    # Torn foot: two 2 px bites.
    bites = (3, 8) if variant != 1 else (5, 10)
    for b in bites:
        c.px(b, 17, ".")
        c.px(b + 1, 17, ".")
    lines = NOTE_WORDS[variant % 3]
    if variant % 3 == 1:
        # Folded down at the top-right corner.
        c.px(12, 2, ".")
        c.px(11, 2, "w4")
        c.px(12, 3, "w4")
        c.px(11, 3, "w4")
        c.px(10, 2, "w4")
    elif variant % 3 == 2:
        # Sealed at the foot with a blob of Blood wax; three lines only.
        lines = lines[:3]
        c.rect(6, 13, 3, 2, "f2")
        c.px(6, 13, "f3")
    for k, words in enumerate(lines):
        for (x0, ln) in words:
            c.hline(3 + x0, 3 + x0 + ln - 1, 5 + k * 3, "w2")
    c.outline()
    if lit:
        c.outline("n8")
    return c


def card() -> Canvas:
    """The Croupier's card nailed to the cellar door (12 x 16): a Velvet
    card back framed in Gold on all four sides (lit top and left, Velvet
    Wine shade bottom and right), a Gold diamond, an iron nail."""
    c = Canvas(12, 16)
    c.rect(1, 1, 10, 14, "V3")
    c.hline(2, 9, 2, "f5")
    c.vline(2, 2, 13, "f5")
    c.hline(2, 9, 13, "f1")
    c.vline(9, 2, 13, "f1")
    c.rect(3, 3, 6, 10, "V2")
    rows = [
        "..a..",
        ".aba.",
        "abbba",
        ".aba.",
        "..a..",
    ]
    c.stamp(4, 5, [r[:4] if False else r for r in rows], {"a": "f5", "b": "f6"})
    c.px(5, 1, "n6")
    c.px(6, 1, "n5")
    c.outline()
    return c


def save(c: Canvas, name: str) -> None:
    path = os.path.join(OUT, name)
    c.image().save(path)
    print("wrote", os.path.relpath(path, ROOT))


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    generated()
    save(bell(), "prop_cellar-bell_14x18.png")
    for v in range(3):
        save(note(v, False), "prop_tale-note_%d_15x20.png" % v)
        save(note(v, True), "prop_tale-note_%d-lit_15x20.png" % v)
    save(card(), "prop_croupier-card_12x16.png")


if __name__ == "__main__":
    main()
