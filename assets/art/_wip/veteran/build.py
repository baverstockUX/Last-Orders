#!/usr/bin/env python3
"""Build the veteran-pool enemy sprites (chip_golem, loan_shark, rat_king)
with the Acts 2 and 3 rig (assets/art/_wip/acts23: pix.py, enemies/rig.py,
common.py) and write their evidence to production/qa/evidence/art/veteran/.

  python3 build.py chip_golem loan_shark rat_king

Per enemy: the strips and sprite.json in assets/art/sprites/<id>/ (common.build),
contact sheets, GIFs and check.md (common.evidence), then here: every strip
at 4x nearest neighbour on Umbra, and an in-context shot at 3x: the Act 3
(or Act 1) room, the Newcomer's idle frame, an existing enemy of the same
act and the new enemy (idle frame 0 and the windup tell frame), feet on the
floor line. Observations only, no verdicts.

rat_king is special: a sprite.json in assets/art/sprites/rat_king/ is picked
up by SpriteLibrary on its own and would hide the procedural throne (the
phase 1 state). Its json is written as sprite.pending.json; see the report.
"""
from __future__ import annotations

import json
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
RIG = os.path.abspath(os.path.join(HERE, "..", "acts23"))
sys.path.insert(0, RIG)
import common  # noqa: E402
import pix  # noqa: E402

ROOT = common.ROOT
EVID = os.path.join(ROOT, "production", "qa", "evidence", "art", "veteran")
common.EVID = EVID
SPR = os.path.join(ROOT, "assets", "art", "sprites")
BG = os.path.join(ROOT, "assets", "art", "backgrounds")
FLOOR = 328
CONTEXT = {"chip_golem": (3, "debt_collector"), "loan_shark": (3, "debt_collector"), "rat_king": (1, "cellar_warden")}
PENDING = {"rat_king"}


def frames_of(folder, anim, jsname="sprite.json"):
    js = json.load(open(os.path.join(folder, jsname)))
    cw, ch = js["cell"]
    a = js["anims"][anim]
    st = Image.open(os.path.join(folder, a["file"])).convert("RGBA")
    return [st.crop((i * cw, 0, (i + 1) * cw, ch)) for i in range(a["frames"])], js


def label(im, text):
    out = Image.new("RGBA", (im.width, im.height + 16), pix.RGB["N1"] + (255,))
    out.alpha_composite(im.convert("RGBA"), (0, 16))
    ImageDraw.Draw(out).text((4, 3), text, fill=pix.RGB["N7"])
    return out


def strips_4x(eid, js, folder, ev):
    for anim, a in js["anims"].items():
        st = Image.open(os.path.join(folder, a["file"])).convert("RGBA")
        bg = Image.new("RGBA", st.size, pix.RGB["N3"] + (255,))
        bg.alpha_composite(st)
        big = bg.resize((st.width * 4, st.height * 4), Image.NEAREST)
        d = ImageDraw.Draw(big)
        cw = js["cell"][0] * 4
        for i in range(1, a["frames"]):
            d.line([(i * cw, 0), (i * cw, big.height)], fill=pix.RGB["N4"])
        label(big, "%s %s: %d frames, frame_ms %s (4x)" % (eid, anim, a["frames"], a["frame_ms"])).save(
            os.path.join(ev, "strip_%s_4x.png" % anim))


def room(act):
    far = Image.open(os.path.join(BG, "act%d" % act, "far.png")).convert("RGBA")
    mid = Image.open(os.path.join(BG, "act%d" % act, "mid.png")).convert("RGBA")
    out = Image.new("RGBA", far.size, (0, 0, 0, 255))
    out.alpha_composite(far)
    out.alpha_composite(mid)
    return out


def context(eid, js, folder, ev):
    act, sib = CONTEXT[eid]
    hero, hjs = frames_of(os.path.join(SPR, "newcomer"), "idle")
    sibf, sjs = frames_of(os.path.join(SPR, sib), "idle")
    me, _ = frames_of(folder, "idle", js["_json"])
    tell, _ = frames_of(folder, "windup", js["_json"])
    scene = room(act)
    ax, ay = js["anchor"]
    if eid == "rat_king":
        xs = (110, 230, 470)
    else:
        xs = (150, 280, 400)
    for x, im, a in ((xs[0], hero[0], hjs["anchor"]), (xs[1], sibf[0], sjs["anchor"]), (xs[2], me[0], js["anchor"])):
        scene.alpha_composite(im, (x - a[0], FLOOR - a[1]))
    if eid != "rat_king":
        scene.alpha_composite(tell[3], (520 - ax, FLOOR - ay))
    crop_w = 640
    shot = scene.crop((0, 0, crop_w, 360))
    shot.save(os.path.join(ev, "context_act%d_1x.png" % act))
    big = shot.resize((shot.width * 3, shot.height * 3), Image.NEAREST)
    label(big, "%s in context, act %d room at 3x: Newcomer idle, %s idle, %s idle%s" % (
        eid, act, sib, eid, "" if eid == "rat_king" else " and windup tell frame 4")).save(
        os.path.join(ev, "context_act%d_3x.png" % act))
    # a tighter crop round the figures, 3x, so critics see pixels
    x0 = max(0, xs[0] - 70)
    x1 = min(640, (xs[2] + 120) if eid == "rat_king" else 580)
    tight = scene.crop((x0, FLOOR - 200 if eid == "rat_king" else FLOOR - 110, x1, 352))
    tight.resize((tight.width * 3, tight.height * 3), Image.NEAREST).save(os.path.join(ev, "context_act%d_tight_3x.png" % act))


def run(eid):
    js = common.build(eid)
    folder = os.path.join(SPR, eid)
    jsname = "sprite.json"
    if eid in PENDING:
        os.replace(os.path.join(folder, "sprite.json"), os.path.join(folder, "sprite.pending.json"))
        jsname = "sprite.pending.json"
    js["_json"] = jsname
    ev = os.path.join(EVID, eid)
    os.makedirs(ev, exist_ok=True)
    strips_4x(eid, js, folder, ev)
    context(eid, js, folder, ev)
    print("built", eid, {a: v["frames"] for a, v in js["anims"].items()})


if __name__ == "__main__":
    for e in sys.argv[1:]:
        run(e)
