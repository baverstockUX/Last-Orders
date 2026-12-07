#!/usr/bin/env python3
"""Evidence for tavern cast lane A (Mara, Hal, Pip): contact sheets, gifs,
side-by-sides with Old Tobin and with the old placeholders, the in-scene
composite and the palette census. Observations only: it counts, it does
not judge.

python3 evidence.py OUT_DIR [PLACEHOLDER_DIR] [SHOTS_DIR]
  PLACEHOLDER_DIR: PNGs from placeholder_dump.gd (placeholder_<id>.png)
  SHOTS_DIR: in-game shots from talk_shot.gd (copied in as ingame_*)
"""
import json
import os
import shutil
import subprocess
import sys
from collections import Counter

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
SPR = os.path.join(ROOT, "assets", "art", "sprites")
TOOLS = os.path.join(ROOT, "tools", "asset-pipeline")
sys.path.insert(0, HERE)
import castlib as cl  # noqa: E402

IDS = ["mara", "hal", "pip"]
BG = (46, 37, 54, 255)          # N3 Umbra
NAMES = {}
for k, v in cl.PAL.items():
    NAMES.setdefault(v, k)
LABEL = {"0E0A12": "N1", "1C1622": "N2", "2E2536": "N3", "463B4F": "N4", "6A5E6E": "N5",
         "988C94": "N6", "CBBFB8": "N7", "F4EDE1": "N8", "3A1F1A": "W1", "5C3324": "W2",
         "85502F": "W3", "B07444": "W4", "D9A066": "W5", "F2CF8C": "W6", "4A1420": "F1",
         "7A1F2B": "F2", "B3322F": "F3", "E0602F": "F4", "F7A13B": "F5", "FFE27A": "F6",
         "142033": "C1", "1F3550": "C2", "2F5470": "C3", "4C7F94": "C4", "7FB3B8": "C5",
         "25381F": "L1", "4F6B2E": "L2", "2A140F": "H1", "5E2A12": "H2", "A84A18": "H3",
         "E07B23": "H4", "FFB54D": "H5", "FFE8B0": "H6"}


def spec(cid):
    with open(os.path.join(SPR, cid, "sprite.json")) as fh:
        return json.load(fh)


def frames(cid, anim):
    s = spec(cid)
    a = s["anims"][anim]
    strip = Image.open(os.path.join(SPR, cid, a["file"])).convert("RGBA")
    cw, ch = s["cell"]
    return [strip.crop((i * cw, 0, (i + 1) * cw, ch)) for i in range(a["frames"])], a


def on_bg(img, scale):
    bg = Image.new("RGBA", img.size, BG)
    bg.alpha_composite(img)
    return bg.resize((img.width * scale, img.height * scale), Image.NEAREST) if scale != 1 else bg


def contact(out, scale):
    """One row per animation per character, frames left to right, cropped to
    the lane's working band of the cell."""
    crop = (20, 24, 76, 80)
    rows = []
    for cid in IDS:
        for anim in spec(cid)["anims"]:
            cells, _ = frames(cid, anim)
            rows.append([c.crop(crop) for c in cells])
    w = crop[2] - crop[0]
    h = crop[3] - crop[1]
    n = max(len(r) for r in rows)
    sheet = Image.new("RGBA", (n * (w + 2), len(rows) * (h + 2)), BG)
    for j, r in enumerate(rows):
        for i, c in enumerate(r):
            sheet.alpha_composite(c, (i * (w + 2), j * (h + 2)))
    sheet.resize((sheet.width * scale, sheet.height * scale), Image.NEAREST).save(out)


def gif(cid, anim, out, scale=4, crop=(20, 24, 76, 80)):
    cells, a = frames(cid, anim)
    imgs = [on_bg(c.crop(crop), scale).convert("P", palette=Image.ADAPTIVE) for c in cells]
    imgs[0].save(out, save_all=True, append_images=imgs[1:], duration=a["frame_ms"], loop=0, disposal=2)


def tobin_frame():
    return frames("lute_player", "idle_play")[0][0]


def side_by_side(cid, out, scale=4):
    """Tobin's idle frame 0 and this character's idle frame 0 on one
    baseline (both cells anchor (48, 79))."""
    t = tobin_frame().crop((24, 20, 72, 80))
    c = frames(cid, "idle")[0][0].crop((20, 20, 76, 80))
    sheet = Image.new("RGBA", (t.width + c.width + 4, 60), BG)
    sheet.alpha_composite(t, (0, 0))
    sheet.alpha_composite(c, (t.width + 4, 0))
    sheet.resize((sheet.width * scale, sheet.height * scale), Image.NEAREST).save(out)


def before_after(cid, ph_dir, out, scale=4):
    """The old PixelFigures placeholder (feet on the same baseline, its
    origin on the anchor) beside the new idle frame 0."""
    ph = Image.open(os.path.join(ph_dir, "placeholder_%s.png" % cid)).convert("RGBA")
    cell = Image.new("RGBA", (96, 80), (0, 0, 0, 0))
    cell.alpha_composite(ph, (48 - 14, 80 - ph.height))   # offset (-14, -58) from the feet
    new = frames(cid, "idle")[0][0]
    a = cell.crop((20, 20, 76, 80))
    b = new.crop((20, 20, 76, 80))
    sheet = Image.new("RGBA", (a.width * 2 + 4, 60), BG)
    sheet.alpha_composite(a, (0, 0))
    sheet.alpha_composite(b, (a.width + 4, 0))
    sheet.resize((sheet.width * scale, sheet.height * scale), Image.NEAREST).save(out)


def lineup(out, scale):
    """Everyone in the lane beside Tobin and the Newcomer (hero idle frame
    0) on one floor line, cell anchors 60 px apart."""
    figs = [("lute_player", "idle_play")] + [(c, "idle") for c in IDS]
    hero = None
    hero_dir = os.path.join(SPR, "newcomer")
    if os.path.isdir(hero_dir):
        try:
            hero = frames("newcomer", "idle")[0][0]
        except (KeyError, FileNotFoundError):
            hero = None
    cells = ([hero] if hero is not None else []) + [frames(c, a)[0][0] for c, a in figs]
    sheet = Image.new("RGBA", (64 * len(cells) + 40, 64), BG)
    for i, c in enumerate(cells):
        x = 20 + i * 64 - (c.width // 2 - 32)
        sheet.alpha_composite(c, (x, 64 - c.height))
    sheet.resize((sheet.width * scale, sheet.height * scale), Image.NEAREST).save(out)


def frame_stats(img):
    a = np.array(img)
    al = a[..., 3]
    solid = al > 0
    h, w = al.shape
    key = (a[..., 0].astype(int) << 16) | (a[..., 1].astype(int) << 8) | a[..., 2].astype(int)
    single = 0
    singles = []
    interior_ink = 0
    for y, x in zip(*np.where(solid)):
        same = False
        open_ = False
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                if not (dx or dy):
                    continue
                yy, xx = y + dy, x + dx
                if not (0 <= yy < h and 0 <= xx < w) or not solid[yy, xx]:
                    open_ = True
                    continue
                if key[yy, xx] == key[y, x]:
                    same = True
        if not same:
            single += 1
            singles.append((int(x), int(y), "%06X" % key[y, x]))
        if key[y, x] == 0x0E0A12 and not open_:
            interior_ink += 1
    ys, xs = np.where(solid)
    return {"height": int(ys.max() - ys.min() + 1), "top": int(ys.min()), "bottom": int(ys.max()),
            "x0": int(xs.min()), "x1": int(xs.max()), "single": single, "singles": singles,
            "interior_ink": interior_ink}


def census_md(out):
    lines = ["# Tavern cast lane A: automated checks (observations)", "",
             "Mara, Hal and Pip (`assets/art/_wip/tavern_cast/lane_a/{mara,hal,pip}.py`, evidence by",
             "`evidence.py`). Commands: `pixelize.py check --ramp H` per strip and `strip_check.py --ramp H`",
             "per folder (the Hearthlight ramp is allowed, as for Old Tobin); a colour census per character",
             "over all its strips; per frame: single-pixel same-colour clusters (8-neighbour, Ink counted)",
             "and interior Ink pixels (Ink with no clear 8-neighbour). Observations only.", ""]
    lines.append("```")
    for cid in IDS:
        d = os.path.join(SPR, cid)
        for f in sorted(os.listdir(d)):
            if f.endswith(".png"):
                r = subprocess.run([sys.executable, os.path.join(TOOLS, "pixelize.py"), "check",
                                    os.path.join(d, f), "--ramp", "H"], capture_output=True, text=True)
                lines.append("%s: %s" % (f, (r.stdout + r.stderr).strip().splitlines()[-1]))
    lines.append("")
    for cid in IDS:
        r = subprocess.run([sys.executable, os.path.join(TOOLS, "strip_check.py"),
                            os.path.join(SPR, cid), "--ramp", "H"], capture_output=True, text=True)
        lines.append((r.stdout + r.stderr).strip().replace(ROOT + "/", ""))
        lines.append("")
    lines.append("```")
    lines.append("")
    for cid in IDS:
        cnt = Counter()
        lines.append("## %s" % cid)
        lines.append("")
        lines.append("Per frame: height, top and bottom row, x range, single-pixel clusters, interior Ink.")
        lines.append("")
        lines.append("```")
        for anim in spec(cid)["anims"]:
            cells, _ = frames(cid, anim)
            for i, c in enumerate(cells):
                s = frame_stats(c)
                extra = ""
                if s["singles"]:
                    extra = "  (" + ", ".join("%s at %d,%d" % (LABEL.get(k, k), x, y) for x, y, k in s["singles"]) + ")"
                lines.append("%-8s %d: height %d  rows %d..%d  x %d..%d  single-pixel %d  interior Ink %d%s" % (
                    anim, i, s["height"], s["top"], s["bottom"], s["x0"], s["x1"], s["single"],
                    s["interior_ink"], extra))
                a = np.array(c)
                for px in a[a[..., 3] > 0]:
                    cnt["%02X%02X%02X" % tuple(int(v) for v in px[:3])] += 1
        lines.append("```")
        lines.append("")
        lines.append("Colour census (all strips): %d colours" % len(cnt))
        lines.append("")
        lines.append("```")
        for k, v in cnt.most_common():
            lines.append("%-4s #%s  %d" % (LABEL.get(k, "??"), k, v))
        lines.append("```")
        lines.append("")
    with open(out, "w") as fh:
        fh.write("\n".join(lines))


def main():
    out = sys.argv[1]
    ph_dir = sys.argv[2] if len(sys.argv) > 2 else None
    shots = sys.argv[3] if len(sys.argv) > 3 else None
    os.makedirs(out, exist_ok=True)
    contact(os.path.join(out, "contact_1x.png"), 1)
    contact(os.path.join(out, "contact_4x.png"), 4)
    for cid in IDS:
        for anim in spec(cid)["anims"]:
            gif(cid, anim, os.path.join(out, "%s_%s_4x.gif" % (cid, anim)))
        side_by_side(cid, os.path.join(out, "side_by_side_tobin_%s.png" % cid))
        if ph_dir:
            before_after(cid, ph_dir, os.path.join(out, "before_after_placeholder_%s.png" % cid))
    lineup(os.path.join(out, "lineup_1x.png"), 1)
    lineup(os.path.join(out, "lineup_4x.png"), 4)
    census_md(os.path.join(out, "palette_check.md"))
    if shots:
        for f in sorted(os.listdir(shots)):
            if f.endswith(".png"):
                shutil.copy(os.path.join(shots, f), os.path.join(out, "ingame_" + f))
    print("evidence written to", out)


if __name__ == "__main__":
    main()
