#!/usr/bin/env python3
"""Lane B palette and strip checks (observations): pixelize.py check per
strip and strip_check.py per folder (Brenna with the Hearthlight ramp,
Ysolde with Hearthlight and, separately, Velvet, the ghost with no ramp),
then a colour census over each folder's strips by palette ID, the pixels
outside master plus Hearthlight, and the single-pixel same-colour clusters
per frame. Prints Markdown for production/qa/evidence/art/tavern_cast/
lane_b/palette_check.md."""
import json
import os
import subprocess
import sys

sys.dont_write_bytecode = True  # no __pycache__ in the _wip folders (lute/ is not ours)
from collections import Counter

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from cast_common import IDS  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "../../../../.."))
TOOLS = os.path.join(ROOT, "tools/asset-pipeline")
RAMPS = {"brenna": ["H"], "ysolde": ["H", "V"], "ghost": [None]}


def run(args):
    return subprocess.run([sys.executable] + args, capture_output=True, text=True, cwd=ROOT).stdout.strip()


def singles(a):
    """Single-pixel clusters: opaque pixels, Ink excluded, with no
    8-neighbour of the same colour."""
    h, w = a.shape[:2]
    n = 0
    for y in range(h):
        for x in range(w):
            if a[y, x, 3] == 0 or tuple(a[y, x, :3]) == (14, 10, 18):
                continue
            same = False
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    if (dx or dy) and 0 <= y + dy < h and 0 <= x + dx < w and a[y + dy, x + dx, 3] \
                            and tuple(a[y + dy, x + dx, :3]) == tuple(a[y, x, :3]):
                        same = True
            n += not same
    return n


print("# Tavern cast lane B: automated checks (observations)\n")
print("Built by `assets/art/_wip/tavern_cast/lane_b/build_all.py`; this file by `census.py` in the same")
print("folder. Commands: `tools/asset-pipeline/pixelize.py check` per strip and `strip_check.py` per")
print("folder, with the ramps noted; a colour census by palette ID; single-pixel same-colour clusters")
print("per frame (Ink excluded). Observations only.\n")
for art_id, ramps in RAMPS.items():
    folder = os.path.join("assets/art/sprites", art_id)
    spec = json.load(open(os.path.join(ROOT, folder, "sprite.json")))
    print(f"## {art_id}\n")
    print("```")
    for ramp in ramps:
        extra = ["--ramp", ramp] if ramp else []
        for a in spec["anims"].values():
            out = run([os.path.join(TOOLS, "pixelize.py"), "check", os.path.join(folder, a["file"])] + extra)
            print(f"{a['file']} (ramp {ramp}): {out}")
        print()
        print(run([os.path.join(TOOLS, "strip_check.py"), folder] + extra))
        print()
    print("```\n")
    census = Counter()
    single_counts = []
    for name, a in spec["anims"].items():
        im = np.array(Image.open(os.path.join(ROOT, folder, a["file"])).convert("RGBA"))
        alphas = set(np.unique(im[:, :, 3]).tolist())
        for px in im.reshape(-1, 4):
            if px[3]:
                census[IDS.get("%02X%02X%02X" % tuple(px[:3]), "off:" + "%02X%02X%02X" % tuple(px[:3]))] += 1
        cw = spec["cell"][0]
        single_counts.append(f"{name} " + ", ".join(str(singles(im[:, i * cw:(i + 1) * cw]))
                                                       for i in range(a["frames"])))
        print(f"- `{a['file']}`: alpha values {sorted(alphas)}")
    order = sorted(census, key=lambda k: (k[0], int(k[1:]) if k[1:].isdigit() else 0))
    print(f"- Colours ({len(census)}): " + ", ".join(f"{k} {census[k]}" for k in order))
    accents = sorted({k[0] for k in census if k[0] in "HMTV"})
    print(f"- Accent ramps used: {', '.join(accents) if accents else 'none'}")
    if art_id == "ysolde":
        v = {k: census[k] for k in census if k.startswith("V")}
        print(f"- Velvet pixels: {v} (hood lining and the Fortune die only; bible 5.3 allows her V3 and V4"
              " beside the patrons' Hearthlight rim, as her portrait does)")
    print("- Single-pixel clusters per frame: " + "; ".join(single_counts))
    print()
