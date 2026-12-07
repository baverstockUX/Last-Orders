#!/usr/bin/env python3
"""Round 3 evidence for the Acts 2 and 3 lane (the art's second round):
backgrounds at 1x, before and after pairs, line-ups, the eel exposure trial,
in-game shots and a metrics dump. Observations only.

  python3 evidence_r3.py <before_dir> <shots_dir>

before_dir holds copies of the round 1 files (act2/, act3/, one folder per
enemy); shots_dir holds the 640 x 360 in-game captures.
"""
from __future__ import annotations

import io
import json
import os
import shutil
import sys
from contextlib import redirect_stdout

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import pix  # noqa: E402
import metrics_r3 as M  # noqa: E402

ROOT = M.ROOT
OUT = os.path.join(ROOT, "production", "qa", "evidence", "art", "acts23", "round2")
BG = M.BG
SPR = M.SPR
ENEMIES = ["drowned_thrall", "eel_lurker", "choir_wisp", "siren_matron", "hollow_cantor", "drowned_choirmaster",
           "debt_collector", "croupiers_champion"]
DEATHS = ["siren_matron", "hollow_cantor", "drowned_choirmaster", "debt_collector", "croupiers_champion"]


def comp(far, mid):
    out = Image.new("RGBA", far.size, (0, 0, 0, 255))
    out.alpha_composite(far)
    out.alpha_composite(mid)
    return out


def label(im, text, key="N7", bg="N1"):
    out = Image.new("RGBA", (im.width, im.height + 14), pix.RGB[bg] + (255,))
    out.alpha_composite(im.convert("RGBA"), (0, 14))
    ImageDraw.Draw(out).text((4, 2), text, fill=pix.RGB[key])
    return out


def stack(ims, gap=4, horiz=False, bg="N1"):
    if horiz:
        W = sum(i.width for i in ims) + gap * (len(ims) - 1)
        H = max(i.height for i in ims)
    else:
        W = max(i.width for i in ims)
        H = sum(i.height for i in ims) + gap * (len(ims) - 1)
    out = Image.new("RGBA", (W, H), pix.RGB[bg] + (255,))
    o = 0
    for i in ims:
        out.alpha_composite(i.convert("RGBA"), (o, 0) if horiz else (0, o))
        o += (i.width if horiz else i.height) + gap
    return out


def up(im, k):
    return im.resize((im.width * k, im.height * k), Image.NEAREST)


def strip_frames(folder, eid, anim):
    js = json.load(open(os.path.join(folder, "sprite.json")))
    cw, ch = js["cell"]
    st = Image.open(os.path.join(folder, js["anims"][anim]["file"])).convert("RGBA")
    return [st.crop((i * cw, 0, (i + 1) * cw, ch)) for i in range(js["anims"][anim]["frames"])], js


def on(bgkey, im):
    b = Image.new("RGBA", im.size, pix.RGB[bgkey] + (255,))
    b.alpha_composite(im)
    return b


def backgrounds(before):
    d = os.path.join(OUT, "backgrounds")
    os.makedirs(d, exist_ok=True)
    for act in (2, 3):
        for layer in ("far", "mid"):
            shutil.copy(os.path.join(BG, "act%d" % act, layer + ".png"), os.path.join(d, "act%d_%s_1x.png" % (act, layer)))
        far = Image.open(os.path.join(BG, "act%d" % act, "far.png")).convert("RGBA")
        mid = Image.open(os.path.join(BG, "act%d" % act, "mid.png")).convert("RGBA")
        comp(far, mid).save(os.path.join(d, "act%d_far+mid_1x.png" % act))
        # seam check: two periods side by side (the runtime repeats every 640 px)
        seam = Image.new("RGBA", (far.width * 2, far.height))
        seam.paste(far, (0, 0))
        seam.paste(far, (far.width, 0))
        seam.save(os.path.join(d, "act%d_far_tiled_x2_1x.png" % act))
        # before and after, 1x, far + mid
        bfar = Image.open(os.path.join(before, "act%d" % act, "far.png")).convert("RGBA")
        bmid = Image.open(os.path.join(before, "act%d" % act, "mid.png")).convert("RGBA")
        ba = stack([label(comp(bfar, bmid), "act %d far + mid, round 1 (before)" % act),
                    label(comp(far, mid), "act %d far + mid, round 2 (after)" % act)])
        ba.save(os.path.join(OUT, "before_after", "act%d_far+mid_before_after_1x.png" % act))
        for layer, a, b in (("far", bfar, far), ("mid", bmid, mid)):
            stack([label(a, "act %d %s before" % (act, layer)), label(b, "act %d %s after" % (act, layer))]).save(
                os.path.join(OUT, "before_after", "act%d_%s_before_after_1x.png" % (act, layer)))
    # act 3 far: the centre (vault door, chandelier, hoards) at 3x, before and after
    bfar = Image.open(os.path.join(before, "act3", "far.png")).convert("RGBA")
    far = Image.open(os.path.join(BG, "act3", "far.png")).convert("RGBA")
    box = (200, 20, 440, 340)
    stack([label(up(bfar.crop(box), 3), "act 3 far centre before (3x)"), label(up(far.crop(box), 3), "act 3 far centre after (3x)")],
          horiz=True).save(os.path.join(OUT, "before_after", "act3_far_centre_before_after_3x.png"))


def sprites(before):
    d = os.path.join(OUT, "before_after")
    # idle frame 0 at 2x on N3, and at 1x over the act backdrop
    cols = []
    for eid in ENEMIES:
        b, js = strip_frames(os.path.join(before, eid), eid, "idle")
        a, _ = strip_frames(os.path.join(SPR, eid), eid, "idle")
        k = 2 if js["cell"][0] >= 160 else 3
        pair = stack([label(up(on("N3", b[0]), k), "%s before" % eid), label(up(on("N3", a[0]), k), "after")], horiz=True)
        pair.save(os.path.join(d, "%s_idle_before_after.png" % eid))
        cols.append(pair)
    # deaths: whole strip, before over after, 1x and 2x
    for eid in DEATHS:
        b, _ = strip_frames(os.path.join(before, eid), eid, "death")
        a, _ = strip_frames(os.path.join(SPR, eid), eid, "death")
        rows = []
        for name, frs in (("before", b), ("after", a)):
            row = stack([on("N3", f) for f in frs], gap=2, horiz=True)
            rows.append(label(row, "%s death %s (%s)" % (eid, name, ", ".join(str(h) for h, _ in
                                                                           _hts(frs)) + " px")))
        st = stack(rows)
        st.save(os.path.join(d, "%s_death_before_after_1x.png" % eid))
        up(st, 2).save(os.path.join(d, "%s_death_before_after_2x.png" % eid))
    # value separation: before and after on the act backdrop at 1x (feet on the floor line)
    for act, ids in ((2, ["siren_matron", "hollow_cantor", "drowned_choirmaster"]), (3, ["debt_collector", "croupiers_champion"])):
        rows = []
        for tag, root in (("before", before), ("after", SPR)):
            bfar = Image.open(os.path.join(before if tag == "before" else BG, "act%d" % act, "far.png")).convert("RGBA")
            bmid = Image.open(os.path.join(before if tag == "before" else BG, "act%d" % act, "mid.png")).convert("RGBA")
            scene = comp(bfar, bmid)
            for k, eid in enumerate(ids):
                frs, js = strip_frames(os.path.join(root, eid), eid, "idle")
                ax, ay = js["anchor"]
                x = (160, 320, 480)[k] if len(ids) == 3 else (200, 420)[k]
                scene.alpha_composite(frs[0], (x - ax, M.FLOOR - ay))
            rows.append(label(scene, "act %d elites and boss on the room, %s (raw layers, no runtime shade)" % (act, tag)))
        stack(rows).save(os.path.join(d, "act%d_value_separation_before_after_1x.png" % act))


def _hts(frs):
    out = []
    for f in frs:
        a = np.array(f)[..., 3] == 255
        ys = np.where(a.any(1))[0]
        out.append((int(ys[-1] - ys[0] + 1) if len(ys) else 0, 0))
    return out


def lineups():
    for act, ids in ((2, ["drowned_thrall", "eel_lurker", "choir_wisp", "siren_matron", "hollow_cantor", "drowned_choirmaster"]),
                     (3, ["debt_collector", "croupiers_champion"])):
        far = Image.open(os.path.join(BG, "act%d" % act, "far.png")).convert("RGBA")
        mid = Image.open(os.path.join(BG, "act%d" % act, "mid.png")).convert("RGBA")
        scene = comp(far, mid)
        xs = {6: (40, 100, 160, 250, 360, 500), 2: (200, 420)}[len(ids)]
        for x, eid in zip(xs, ids):
            frs, js = strip_frames(os.path.join(SPR, eid), eid, "idle")
            ax, ay = js["anchor"]
            y = M.FLOOR - ay if eid != "choir_wisp" else 250 - ay
            scene.alpha_composite(frs[0], (x - ax, y))
        scene.save(os.path.join(OUT, "lineup_act%d_1x.png" % act))
        up(scene, 3).save(os.path.join(OUT, "lineup_act%d_3x.png" % act))


def eel_trial():
    from enemies import eel_lurker as E
    ims = []
    for h in (46, 22, 18, 16):
        im = E.draw(E.spine_up(h, 1), jaw=0.35, lure=1)
        a = np.array(im)[..., 3]
        ys = np.where(a.any(1))[0]
        ims.append(label(up(on("T2", im.crop((0, 96, 96, 176))), 3), "%d px above water%s" % (
            E.BASE_Y - ys[0], " (shipped)" if h == 46 else "")))
    stack(ims, horiz=True).save(os.path.join(OUT, "eel_exposure_trial_3x.png"))


def ingame(shots):
    d = os.path.join(OUT, "ingame")
    os.makedirs(d, exist_ok=True)
    pick = {
        "a2_fight_sluice_gate_t5.png": "act2_fight_sluice_gate_eels_1x.png",
        "a2_fight_sluice_gate_t9.png": "act2_fight_sluice_gate_eel_rising_1x.png",
        "a2_fight_colonnade_t9.png": "act2_fight_colonnade_thrall_wisp_1x.png",
        "a2_fight_colonnade_t5.png": "act2_fight_colonnade_thrall_attack_1x.png",
        "a2_elite_siren_pool_t5.png": "act2_elite_siren_pool_siren_1x.png",
        "a2_elite_siren_pool_t9.png": "act2_elite_siren_pool_siren_thrall_1x.png",
        "a2_elite_cantor_gallery_harness_t8.png": "act2_elite_cantor_gallery_cantor_1x.png",
        "a2_elite_cantor_gallery_harness_t11.png": "act2_elite_cantor_gallery_cantor_toll_1x.png",
        "a2_boss_choir_basin_t5.png": "act2_boss_choir_basin_choirmaster_1x.png",
        "a2_boss_choir_basin_t9.png": "act2_boss_choir_basin_choirmaster_wisp_1x.png",
        "a3_elite_collectors_office_t5.png": "act3_elite_collectors_office_collector_1x.png",
        "a3_elite_collectors_office_t9.png": "act3_elite_collectors_office_collector_ledger_1x.png",
        "a3_boss_champion_ring_t5.png": "act3_boss_champion_ring_champion_deal_1x.png",
        "a3_boss_champion_ring_t9.png": "act3_boss_champion_ring_champion_1x.png",
    }
    for src, dst in pick.items():
        p = os.path.join(shots, src)
        if os.path.exists(p):
            shutil.copy(p, os.path.join(d, dst))


def metrics():
    buf = io.StringIO()
    with redirect_stdout(buf):
        print("## Body against background (idle frame 0, feet on the floor line, three stage positions)\n")
        M.cmd_contrast()
        print("\n## Bounding heights per frame (px, b = lowest row)\n\n```")
        M.cmd_heights(ENEMIES)
        print("```\n\n## Pixels changed between consecutive frames (%; loops include last to first)\n\n```")
        M.cmd_dupes(ENEMIES)
        print("```\n\n## Background layers\n\n```")
        M.cmd_bg()
        print("```")
    with open(os.path.join(OUT, "metrics.md"), "w") as fh:
        fh.write("# Acts 2 and 3, round 2 metrics (observations, not verdicts)\n\n" + buf.getvalue())


if __name__ == "__main__":
    before, shots = sys.argv[1], sys.argv[2]
    os.makedirs(os.path.join(OUT, "before_after"), exist_ok=True)
    backgrounds(before)
    sprites(before)
    lineups()
    eel_trial()
    ingame(shots)
    metrics()
    print("evidence written to", OUT)
