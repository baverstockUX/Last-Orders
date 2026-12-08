"""Evidence for the in-hand weapon strips (production/qa/evidence/art/weapons_inhand/<round>/):
  <weapon>_4x.png    every attack strip of the weapon at 4x over Umbra N3, the Shortsword strip above each for reference
  <weapon>_1x_act1.png   the strips at 1x and 2x over the Act 1 background
  gif/<weapon>-<anim>_4x.gif   at the frame_ms timings
  check.md    observations: palette, alpha, off-cell, isolated pixels (not verdicts)
Usage: python3 evidence.py <round-label> [entity]"""
import json, os, sys
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
ENTITY = sys.argv[2] if len(sys.argv) > 2 else "newcomer"
SRC = os.path.join(ROOT, "assets/art/sprites", ENTITY)
# the Hedge Witch's rounds live in their own folder: hedge_witch/<round>
EV = os.path.join(ROOT, "production/qa/evidence/art/weapons_inhand", *([] if ENTITY == "newcomer" else [ENTITY]),
                  sys.argv[1] if len(sys.argv) > 1 else "r1")
sys.path.insert(0, HERE)
import weapons as wp
os.makedirs(os.path.join(EV, "gif"), exist_ok=True)
spec = json.load(open(os.path.join(SRC, "sprite.json")))
ALL = dict(spec.get("weapon_anims", {}), **spec.get("weapon_anims_pending", {}))
N3 = (46, 37, 54, 255)
PAL = {tuple(v) for v in wp.RGB.values()} | {(14, 10, 18), (28, 22, 34), (46, 37, 54), (70, 59, 79), (47, 84, 112), (31, 53, 80), (127, 179, 184), (76, 127, 148)}
# the master palette (acts23 pix) covers the Witch's Lichen and Arcane ramps
sys.path.insert(0, os.path.join(HERE, "..", "acts23"))
import pix  # noqa: E402
PAL |= {tuple(v) for v in pix.RGB.values()}
far = Image.open(os.path.join(ROOT, "assets/art/backgrounds/act1/far.png")).convert("RGBA")
mid = Image.open(os.path.join(ROOT, "assets/art/backgrounds/act1/mid.png")).convert("RGBA")
bg = far.copy(); bg.alpha_composite(mid)
lines = ["# In-hand weapon strips: observations (" + os.path.basename(EV) + ")", ""]
for wid, anims in ALL.items():
    rows = []
    for an, a in anims.items():
        ref = Image.open(os.path.join(SRC, spec["anims"][an]["file"])).convert("RGBA")
        im = Image.open(os.path.join(SRC, a["file"])).convert("RGBA")
        arr = np.array(im)
        al = set(np.unique(arr[..., 3]).tolist())
        cols = {tuple(c) for c in arr[arr[..., 3] > 0][:, :3].tolist()}
        off = len([c for c in cols if c not in PAL])
        edge = int((arr[0, :, 3] > 0).sum())
        for i in range(a["frames"]):
            edge += int((arr[:, i * 128, 3] > 0).sum() + (arr[:, i * 128 + 127, 3] > 0).sum())
        lines.append(f"- {wid} {an}: {a['frames']} frames, frame_ms {a['frame_ms']}, alpha values {sorted(al)}, colours {len(cols)}, off-palette {off}, opaque pixels on a left, right or top cell edge {edge} (the feet row y=79 is not counted)")
        for strip, tag in ((ref, "base " + an), (im, wid + " " + an)):
            b = Image.new("RGBA", strip.size, N3); b.alpha_composite(strip)
            b = b.resize((strip.width * 4, strip.height * 4), Image.NEAREST)
            ImageDraw.Draw(b).text((6, 6), tag, fill=(255, 200, 80))
            rows.append(b)
        frames = []
        for i in range(a["frames"]):
            c = Image.new("RGBA", (128, 80), N3); c.alpha_composite(im.crop((i * 128, 0, i * 128 + 128, 80)))
            frames.append(c.resize((512, 320), Image.NEAREST).convert("P"))
        frames[0].save(os.path.join(EV, "gif", f"{wid}-{an}_4x.gif"), save_all=True, append_images=frames[1:], duration=a["frame_ms"], loop=0)
    W = max(r.width for r in rows)
    sheet = Image.new("RGBA", (W, sum(r.height for r in rows)), (0, 0, 0, 255))
    y = 0
    for r in rows:
        sheet.paste(r, (0, y)); y += r.height
    sheet.save(os.path.join(EV, f"{wid}_4x.png"))
    # in scene, 1x row and 2x
    scene = bg.crop((0, 200, 640, 360)).copy()
    x = 0
    for an, a in anims.items():
        im = Image.open(os.path.join(SRC, a["file"])).convert("RGBA")
        for i in range(a["frames"]):
            if x + 60 > 640: break
            scene.alpha_composite(im.crop((i * 128 + 34, 0, i * 128 + 104, 80)), (x, 60))
            x += 44
    scene.resize((1280, 320), Image.NEAREST).save(os.path.join(EV, f"{wid}_act1_2x.png"))
    # the frames held through each hit, over the brick, so the heavy is judged in scene
    held = bg.crop((0, 200, 640, 360)).copy()
    x = 10
    for an, i in (("attack_1", 1), ("attack_2", 1), ("attack_3", 1), ("heavy", 2)):
        if an in anims:
            im = Image.open(os.path.join(SRC, anims[an]["file"])).convert("RGBA")
            held.alpha_composite(im.crop((i * 128, 0, i * 128 + 128, 80)), (x, 60))
            x += 140
    held.resize((1280, 320), Image.NEAREST).save(os.path.join(EV, f"{wid}_act1_held_2x.png"))
# 8x crops of the frame held through each hit (attack 1, heavy 2)
for wid, anims in ALL.items():
    tiles = []
    for an, a in anims.items():
        i = 2 if an == "heavy" else 1
        im = Image.open(os.path.join(SRC, a["file"])).convert("RGBA").crop((i * 128 + 16, 4, i * 128 + 128, 80))
        b = Image.new("RGBA", im.size, N3); b.alpha_composite(im)
        b = b.resize((im.width * 8, im.height * 8), Image.NEAREST)
        ImageDraw.Draw(b).text((6, 6), f"{wid} {an} frame {i}", fill=(255, 200, 80))
        tiles.append(b)
    sh = Image.new("RGBA", (tiles[0].width * 2 + 8, tiles[0].height * 2 + 8), (0, 0, 0, 255))
    for k, t in enumerate(tiles):
        sh.paste(t, ((k % 2) * (t.width + 8), (k // 2) * (t.height + 8)))
    sh.save(os.path.join(EV, f"{wid}_hit-frames_8x.png"))
open(os.path.join(EV, "check.md"), "w").write("\n".join(lines) + "\n")
print("\n".join(lines))

# close-ups: one sheet per anim, each frame cropped to x 8..120, y 12..80 at
# 6x, the Shortsword frame on the left and the new frame on the right, so a
# reviewer sees real pixels rather than a downscaled overview
os.makedirs(os.path.join(EV, "closeup"), exist_ok=True)
for wid, anims in ALL.items():
    for an, a in anims.items():
        ref = Image.open(os.path.join(SRC, spec["anims"][an]["file"])).convert("RGBA")
        im = Image.open(os.path.join(SRC, a["file"])).convert("RGBA")
        n = a["frames"]
        cw, ch = 112 * 6, 68 * 6
        sheet = Image.new("RGBA", (cw * 2 + 12, (ch + 20) * n), (20, 16, 24, 255))
        dr = ImageDraw.Draw(sheet)
        for i in range(n):
            j = min(i, spec["anims"][an]["frames"] - 1)
            for col, (src, k, tag) in enumerate(((ref, j, "base"), (im, i, wid))):
                cell = src.crop((k * 128 + 8, 12, k * 128 + 120, 80))
                b = Image.new("RGBA", cell.size, N3); b.alpha_composite(cell)
                sheet.paste(b.resize((cw, ch), Image.NEAREST), (col * (cw + 12), i * (ch + 20) + 20))
                dr.text((col * (cw + 12) + 4, i * (ch + 20) + 4), f"{tag} {an} frame {k if col == 0 else i}", fill=(255, 200, 80))
        sheet.save(os.path.join(EV, "closeup", f"{wid}_{an}_6x.png"))
