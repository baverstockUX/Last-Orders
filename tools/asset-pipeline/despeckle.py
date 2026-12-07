#!/usr/bin/env python3
"""despeckle.py: gentle orphan clean-up for pixelize.py output.

cleanpix.py posterises and merges regions, which flattens small props
(plates, spigots, faces) into mud. This pass only replaces pixels that are
orphans: an opaque pixel whose colour matches none of its 4 neighbours is
set to the most common colour among its 8 neighbours (ties keep the darker).
Ink (N1) pixels on the silhouette edge are never touched, so the outline
survives. Repeats until nothing changes or --passes is reached.

Usage: despeckle.py IN OUT [--passes 2] [--protect HEX,HEX]
Prints how many pixels changed per pass (an observation, not a verdict).
"""
import argparse
from collections import Counter

from PIL import Image

INK = (0x0E, 0x0A, 0x12)


def luma(c):
    return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]


def run(img, passes=2, protect=()):
    w, h = img.size
    px = img.load()
    changes = []
    for _ in range(passes):
        out = img.copy()
        op = out.load()
        n = 0
        for y in range(h):
            for x in range(w):
                c = px[x, y]
                if c[3] == 0 or c[:3] in protect:
                    continue
                four = [px[x + dx, y + dy] if 0 <= x + dx < w and 0 <= y + dy < h else (0, 0, 0, 0)
                        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                if any(f[3] == 0 for f in four) and c[:3] == INK:
                    continue
                if any(f == c for f in four):
                    continue
                eight = [px[x + dx, y + dy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)
                         if (dx or dy) and 0 <= x + dx < w and 0 <= y + dy < h and px[x + dx, y + dy][3] == 255]
                if len(eight) < 5:
                    continue
                cnt = Counter(eight).most_common()
                best = max(cnt, key=lambda kv: (kv[1], -luma(kv[0])))[0]
                op[x, y] = best
                n += 1
        img = out
        px = img.load()
        changes.append(n)
        if n == 0:
            break
    return img, changes


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("input"); ap.add_argument("output")
    ap.add_argument("--passes", type=int, default=2)
    ap.add_argument("--protect", default="", help="comma-separated hex colours never changed (emissives)")
    a = ap.parse_args()
    prot = tuple(tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in a.protect.split(",") if h)
    img, ch = run(Image.open(a.input).convert("RGBA"), a.passes, prot)
    img.save(a.output)
    print("changed per pass:", ch)


if __name__ == "__main__":
    main()
