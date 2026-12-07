#!/usr/bin/env python3
"""Observations for the Act 3 veteran normals (no verdicts):
per anim, isolated-pixel share (opaque pixels with no same-colour
4-neighbour), colour-group totals, V6 pixels whose lower neighbour is
outside the figure (underside rim), frame-to-frame changed pixels, and the
windup glint centre (Candle pixel ringed by F3) against anchor + params.glint.

  python3 metrics_a3.py chip_golem loan_shark [--md out.md]
"""
import json
import os
import sys
from collections import Counter

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.abspath(os.path.join(HERE, "..", "acts23")))
import pix  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
INV = {v: k for k, v in pix.RGB.items()}


def keys(fr):
    h, w, _ = fr.shape
    out = np.full((h, w), "", dtype=object)
    op = fr[..., 3] == 255
    for y, x in zip(*np.where(op)):
        out[y, x] = INV.get(tuple(fr[y, x, :3].tolist()), "?")
    return out


def iso(k):
    op = k != ""
    p = np.pad(k, 1, constant_values="")
    same = (p[:-2, 1:-1] == k) | (p[2:, 1:-1] == k) | (p[1:-1, :-2] == k) | (p[1:-1, 2:] == k)
    return int((op & ~same).sum()), int(op.sum())


def report(eid):
    folder = os.path.join(ROOT, "assets", "art", "sprites", eid)
    js = json.load(open(os.path.join(folder, "sprite.json")))
    data = json.load(open(os.path.join(ROOT, "data", "enemies.json")))
    ent = [e for e in data["enemies"] if e["id"] == eid][0]
    cw, ch = js["cell"]
    ax, ay = js["anchor"]
    gx, gy = ent["params"]["glint"]
    lines = ["## %s" % eid, "", "| anim | frame | height | isolated % | under-rim V6 | changed px vs previous |", "|:-|-:|-:|-:|-:|-:|"]
    total = Counter()
    iso_all = [0, 0]
    for anim, a in js["anims"].items():
        st = np.array(Image.open(os.path.join(folder, a["file"])).convert("RGBA"))
        prev = None
        for i in range(a["frames"]):
            fr = st[:, i * cw:(i + 1) * cw]
            k = keys(fr)
            n_iso, n_op = iso(k)
            iso_all[0] += n_iso
            iso_all[1] += n_op
            total.update(k[k != ""].tolist())
            p = np.pad(k, 1, constant_values="")
            below_out = (p[2:, 1:-1] == "") | (p[2:, 1:-1] == "N1")
            above_in = (p[:-2, 1:-1] != "") & (p[:-2, 1:-1] != "N1") & (p[:-2, 1:-1] != "V6")
            under = int(((k == "V6") & below_out & above_in).sum())
            ys = np.where((k != "").any(axis=1))[0]
            hgt = int(ys[-1] - ys[0] + 1) if len(ys) else 0
            diff = "" if prev is None else str(int((prev != k).sum()))
            lines.append("| %s | %d | %d | %.1f | %d | %s |" % (anim, i, hgt, 100.0 * n_iso / max(n_op, 1), under, diff))
            prev = k
            if anim == "windup" and i == a["frames"] - 1:
                c = None
                for y, x in zip(*np.where(k == "N8")):
                    if all(0 <= y + dy < ch and 0 <= x + dx < cw and k[y + dy, x + dx] == "F3" for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                        c = (int(x), int(y))
                lines.append("")
                lines.append("Windup glint centre: %s; anchor + params.glint = (%d, %d)." % (c, ax + gx, ay + gy))
                lines.append("")
    op_total = sum(v for kk, v in total.items() if kk != "N1")
    grp = Counter()
    for kk, v in total.items():
        grp[kk] += v
    lines.append("Isolated pixels over the whole sheet: %.1f%% of opaque pixels." % (100.0 * iso_all[0] / iso_all[1]))
    lines.append("")
    lines.append("Colour totals (whole sheet, non-Ink share): " + ", ".join(
        "%s %d (%.1f%%)" % (kk, v, 100.0 * v / op_total) for kk, v in sorted(grp.items(), key=lambda t: -t[1]) if kk != "N1"))
    lines.append("")
    return "\n".join(lines)


if __name__ == "__main__":
    args = sys.argv[1:]
    out = None
    if "--md" in args:
        i = args.index("--md")
        out = args[i + 1]
        args = args[:i] + args[i + 2:]
    txt = "\n".join(report(e) for e in args)
    print(txt)
    if out:
        open(out, "w").write(txt + "\n")
