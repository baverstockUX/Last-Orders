"""Shared last pass for the lane 6B rigs: merges lone pixels.

A lone pixel is an opaque pixel with no 8-neighbour of its own colour (Ink
outline excluded, as build.count_singles counts them). Each is recoloured
to the commonest colour among its opaque 4-neighbours that is not Ink
(8-neighbours next, Ink last). Kept on purpose: the spark inside an eye or
a tell glint (a lone pixel whose four neighbours are all Ember F3).
"""
from collections import Counter

import numpy as np
from PIL import Image

INK = (0x0E, 0x0A, 0x12)
EMBER = (0xB3, 0x32, 0x2F)


def merge_singles(img: Image.Image, passes: int = 4) -> Image.Image:
    arr = np.array(img)
    h, w = arr.shape[:2]
    for _ in range(passes):
        changed = False
        op = arr[..., 3] == 255
        for y in range(h):
            for x in range(w):
                if not op[y, x]:
                    continue
                col = tuple(arr[y, x, :3])
                if col == INK:
                    continue
                n4, n8, same = [], [], False
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        if not (dx or dy):
                            continue
                        yy, xx = y + dy, x + dx
                        if 0 <= yy < h and 0 <= xx < w and op[yy, xx]:
                            cc = tuple(arr[yy, xx, :3])
                            if cc == col:
                                same = True
                            (n4 if (dx == 0 or dy == 0) else n8).append(cc)
                if same:
                    continue
                if len(n4) == 4 and all(cc == EMBER for cc in n4):
                    continue
                pick = None
                for pool in (n4, n8):
                    cand = Counter(cc for cc in pool if cc != INK)
                    if cand:
                        pick = cand.most_common(1)[0][0]
                        break
                if pick is None:
                    pick = INK
                arr[y, x, :3] = pick
                changed = True
        if not changed:
            break
    return Image.fromarray(arr, "RGBA")


def clean(anims: dict) -> dict:
    return {k: [merge_singles(im) for im in v] for k, v in anims.items()}
