"""Builds the Hedge Witch's in-hand weapon strips for the six Veteran
weapons. Her frames are code-drawn (../hedge_witch/), so instead of
stripping a baked weapon (the Newcomer route) each frame is re-rendered
with bare hands (pose flag no_staff), set on the floor row by the same
offset as her staffed frame, and the weapon is painted at her staff grip
and angle by build.paint. A recipe entry may re-pose her for the weapon
("pose": one-handed weapons free her back hand). Writes the strips and a
"weapon_anims" block to assets/art/sprites/hedge_witch/.
Usage: python3 witch_build.py [--preview out.png]
"""
from __future__ import annotations
import json, math, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, HERE)
import build as nb  # noqa: E402  (the Newcomer build: paint, LABEL, FILE_ID)
sys.path.insert(0, os.path.join(HERE, "..", "hedge_witch"))
import anims  # noqa: E402
import witch  # noqa: E402
import importlib.util  # noqa: E402

_spec = importlib.util.spec_from_file_location("hw_build", os.path.join(HERE, "..", "hedge_witch", "build.py"))
hw = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(hw)
SRC = os.path.join(ROOT, "assets", "art", "sprites", "hedge_witch")
CH = 80
SHIPPED = {"rapier", "cleaver", "warhammer", "spear", "chain_flail", "twin_daggers"}

# one-handed weapons: the back hand rests at the hip, off the weapon
ONE = dict(two_hand=False)


def W(a, i, **kw):
    return (a, i, kw)


def _rest(p):
    """Back hand resting by the satchel for a one-handed weapon."""
    hx, hy = p["hip"]
    return dict(two_hand=False, hands=((hx - 4.0, hy + 1.0), p["hands"][1]))


# her wind-up (attack_1 frame 0) and heavy raise lift the weapon clear of
# the hood point: the staff poses put a short weapon behind her head
RAISE0 = dict(staff=(62.0, 36.0, -120.0, 26.0))
RAISE_H = dict(staff=(66.0, 33.0, -80.0, 24.0))
# Twin Daggers: the off hand rides reverse-grip at her chest, as on the Newcomer
DAG = dict(one=1, front=1, blade=11.5, behind=1)


def heavy_beats(base, impact=None, **strike):
    """Her heavy re-timed for a weapon: the game holds frame 2 through the
    active window, so frame 2 is the strike with its one smear (her staff
    slam's frame 3), the raise moves to frame 1, as on the Newcomer, and the
    landing (frame 3) has contact ticks."""
    b = dict(base)
    up = dict(b, pose=dict(RAISE_H), front=1)
    return [W("heavy", 0, **b), W("heavy", 2, **up), W("heavy", 3, flash=1, **strike, **b),
            W("heavy", 4, impact=impact, **b), W("heavy", 5, **b), W("heavy", 5, **dict(b, da=-8)),
            W("heavy", 6, **b), W("heavy", 7, **b)]


SP = dict(shaft=18.0)
RP = dict(one=1, blade=22.0, dark=1)
RECIPES = {
    "rapier": {
        # a rising line, a low line, then the lunge with the glint; the heavy
        # steps further in with the thrust trail
        "attack_1": [W("attack_3", 0, ang=-150.0, **RP), W("attack_3", 1, da=-10, streak=1, **RP), W("attack_3", 2, da=-10, **RP),
                     W("attack_3", 3, da=-6, **RP)],
        "attack_2": [W("attack_3", 0, da=30, **RP), W("attack_3", 1, da=14, streak=1, **RP), W("attack_3", 2, da=14, **RP),
                     W("attack_3", 4, da=60, **RP)],
        "attack_3": [W("attack_3", 0, da=8, **RP), W("attack_3", 1, streak=1, glint=1, **RP), W("attack_3", 2, **RP),
                     W("attack_3", 3, da=4, **RP), W("attack_3", 4, da=50, **RP)],
        "heavy": [W("heavy", 0, put=[(69, 58, "W4"), (70, 58, "W4"), (69, 59, "W3"), (70, 59, "W3")], **RP), W("heavy", 2, **dict(RP, pose=dict(staff=(66.0, 38.0, -70.0, 24.0)), front=1)),
                  W("attack_3", 1, dx=3, streak=1, flash=1, glint=2, clear=[(87, 50, 91, 51)],
                    # the heavy thrust: two speed lines a pixel clear of the blade
                    put=[(100, 51, 'N8'), (101, 51, 'N8'), (102, 51, 'N8'), (103, 51, 'N8'), (104, 51, 'N8'), (105, 51, 'N8'), (106, 51, 'N8'), (107, 51, 'N8'), (108, 51, 'N8'), (109, 51, 'N8'), (110, 51, 'N8'), (96, 51, 'W6'), (97, 51, 'W6'), (98, 51, 'W6'), (99, 51, 'W6'), (99, 58, 'N8'), (100, 58, 'N8'), (101, 58, 'N8'), (102, 58, 'N8'), (103, 58, 'N8'), (104, 58, 'N8'), (105, 58, 'N8'), (106, 58, 'N8'), (107, 58, 'N8'), (108, 58, 'N8'), (95, 58, 'W6'), (96, 58, 'W6'), (97, 58, 'W6'), (98, 58, 'W6'), (91, 51, 'N1')], **RP), W("attack_3", 2, dx=3, da=3, **RP),
                  W("attack_3", 2, dx=2, da=8, **RP), W("attack_3", 3, dx=1, da=14, **RP), W("attack_3", 4, da=35, **RP),
                  W("heavy", 7, **RP)],
    },
    "cleaver": {
        "attack_1": [W("attack_1", 0, one=1, front=1, pose=dict(RAISE0)), W("attack_1", 1, one=1, smear=(-130, 2, 12), front=1),
                     W("attack_1", 2, one=1, front=1), W("attack_1", 3, one=1, front=1)],
        "attack_2": [W("attack_2", 0, one=1, front=1), W("attack_2", 1, one=1, smear=(90, 3, 12)), W("attack_2", 2, one=1),
                     W("attack_2", 3, one=1, front=1)],
        "attack_3": [W("attack_3", i, one=1, front=1, smear=(-110, 2, 12) if i == 1 else None) for i in range(5)],
        "heavy": heavy_beats(dict(one=1, front=1), impact=16.0, smear=(-130, 2, 14)),
    },
    "warhammer": {
        "attack_1": [W("attack_1", 0, front=1, pose=dict(RAISE0)), W("attack_1", 1, smear=(-150, 3, 0), front=1),
                     W("attack_1", 2, front=1), W("attack_1", 3, front=1)],
        "attack_2": [W("attack_2", 0, front=1), W("attack_2", 1, smear=(90, 3, 0)), W("attack_2", 2), W("attack_2", 3, front=1)],
        "attack_3": [W("attack_3", i, front=1, smear=(-120, 3, 0) if i == 1 else None) for i in range(5)],
        # the head lands on the floor between its contact ticks, settles,
        # then lifts; the rest tilts it forward off the hood
        "heavy": [W("heavy", 0, front=1), W("heavy", 2, front=1, pose=dict(RAISE_H)), W("heavy", 3, front=1, flash=1, smear=(-125, 5, 0)),
                  W("heavy", 4, front=1, ang=58.0, impact=17.0), W("heavy", 5, front=1, ang=55.0), W("heavy", 5, front=1, ang=30.0),
                  W("heavy", 6, front=1), W("heavy", 7, front=1, da=28)],
    },
    "spear": {
        # a rising jab, a low jab from a drawn-in wind-up, then the level
        # lunge with the longest reach and streak; the shaft is shorter than
        # the Newcomer's so the head stays clear of the cell edge on her lunge
        "attack_1": [W("attack_3", 0, da=22, shaft=16.0), W("attack_3", 1, da=-12, streak=1, shaft=16.0), W("attack_3", 2, da=-12, shaft=16.0),
                     W("attack_3", 3, da=-8, shaft=16.0)],
        "attack_2": [W("attack_3", 0, da=34, shaft=16.0), W("attack_3", 1, da=16, streak=1, streak_len=16.0, shaft=16.0),
                     W("attack_3", 2, da=16, shaft=16.0), W("attack_3", 4, da=60, shaft=16.0)],
        "attack_3": [W("attack_3", 0, **SP), W("attack_3", 1, dx=2, streak=2, streak_len=28.0, glint=1, shaft=20.0), W("attack_3", 2, dx=2, shaft=20.0),
                     W("attack_3", 3, da=4, **SP), W("attack_3", 4, da=-8, **SP)],
        "heavy": [W("heavy", 0, **SP), W("heavy", 2, **dict(SP, pose=dict(staff=(66.0, 36.0, -70.0, 24.0)), front=1)),
                  W("attack_3", 1, streak=3, streak_len=34.0, flash=1, shaft=20.0), W("attack_3", 2, da=-3, glint=1, shaft=19.0),
                  W("attack_3", 2, da=6, **SP), W("attack_3", 3, da=12, **SP), W("attack_3", 4, da=30, **SP),
                  W("heavy", 7, da=12, **SP)],
    },
    "chain_flail": {
        "attack_1": [W("attack_1", 0, one=1, ball=("abs", 165), pose=dict(RAISE0)), W("attack_1", 1, one=1, ball=(-25, 15), smear=(-100, 0, 0)),
                     W("attack_1", 2, one=1, ball=(15, 14)), W("attack_1", 3, one=1, ball=(70, 12))],
        "attack_2": [W("attack_2", 0, one=1, ball=(-60, 12)), W("attack_2", 1, one=1, ball=(35, 15), smear=(95, 0, 0)),
                     W("attack_2", 2, one=1, ball=(70, 13)), W("attack_2", 3, one=1, ball=(80, 12))],
        "attack_3": [W("attack_3", 0, one=1, ball=("abs", 172), front=1), W("attack_3", 1, one=1, ball=(-12, 15), smear=(70, 0, 0)),
                     W("attack_3", 2, one=1, ball=(30, 14)), W("attack_3", 3, one=1, ball=(60, 13)), W("attack_3", 4, one=1, ball=("abs", 80))],
        "heavy": [W("heavy", 0, one=1, ball=("abs", 150)), W("heavy", 2, one=1, spin=1, ang=-20.0, pose=dict(staff=(66.0, 30.0, -80.0, 24.0))),
                  W("heavy", 3, one=1, ball=("abs", 20), smear=(-120, 3, 0), front=1, flash=1), W("heavy", 4, one=1, ball=("abs", 10), impact=1),
                  W("heavy", 5, one=1, ball=("abs", 5)), W("heavy", 5, one=1, ball=("abs", 15)), W("heavy", 6, one=1, ball=("abs", 60)),
                  W("heavy", 7, one=1, ball=("abs", 80))],
    },
    "twin_daggers": {
        "attack_1": [W("attack_1", 0, **dict(DAG, pose=dict(RAISE0))), W("attack_1", 1, smear=(-100, 5, 0), **DAG), W("attack_1", 2, **DAG),
                     W("attack_1", 3, **DAG)],
        "attack_2": [W("attack_2", 0, **dict(DAG, front=0)), W("attack_2", 1, smear=(95, 4, 0), **DAG), W("attack_2", 2, **DAG), W("attack_2", 3, **DAG)],
        # wind-ups tuck the near blade back over her shoulder, behind her,
        # so the two blades never stack across her chest
        "attack_3": [W("attack_3", 0, **dict(DAG, front=0, ang=-160.0))]
                    + [W("attack_3", i, smear=(-115, 5, 0) if i == 1 else None, **DAG) for i in range(1, 5)],
        "heavy": [W("heavy", 0, **dict(DAG, front=0, ang=-150.0))] + heavy_beats(dict(DAG), cross=1)[1:],
    },
}

_CACHE: dict = {}


def entries(anim):
    if anim not in _CACHE:
        e = anims.ALL[anim]()
        _CACHE[anim] = anims.lag_lantern(e, anims.TIMING[anim][1])
    return _CACHE[anim]


def floor_shift(img, row=79):
    a = np.array(img)[..., 3] > 0
    ys = np.where(a.any(axis=1))[0]
    return row - int(ys[-1]) if len(ys) else 0


def bare_frame(anim, i, pose_kw):
    """Her frame with bare hands, the staffed frame's floor offset, the grip
    (front hand), the weapon angle and the back hand."""
    p, kw = entries(anim)[i]
    staffed = witch.draw(p, **kw)
    d = floor_shift(staffed)
    q = dict(p, no_staff=True, glow=0, **pose_kw)
    img = witch.draw(q)
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img, (0, d))
    bare = np.array(hw.merge_singles(out))
    gx, gy, ang, _ = q["staff"]
    u = (math.cos(math.radians(ang)), math.sin(math.radians(ang)))
    if q["two_hand"]:
        back = (gx - u[0] * q["back_grip"], gy - u[1] * q["back_grip"] + d)
    else:
        back = (q["hands"][0][0], q["hands"][0][1] + d)
    return bare, (gx, gy + d), ang, back


def draw(wid, anim, i, ex):
    ex = {k: v for k, v in ex.items() if v is not None and v is not False}
    pose_kw = dict(ex.get("pose", {}))
    if ex.get("one"):
        p, _ = entries(anim)[i]
        rest = _rest(p)
        if ex.get("chest"):
            hx, hy = p["hip"]
            rest["hands"] = ((hx + 1.0, hy - 9.0), p["hands"][1])
        pose_kw = {**rest, **pose_kw}
    bare, hand, ang, back = bare_frame(anim, i, pose_kw)
    if "ang" in ex:
        ang = ex["ang"]
    ang += ex.get("da", 0.0)
    out = nb.paint(wid, bare, hand, ang, ex, back if wid == "twin_daggers" else None)
    if ex.get("impact") and wid != "chain_flail":
        # contact ticks either side of the head where the heavy lands
        r = float(ex["impact"])
        a = math.radians(ang)
        out = nb.wp.composite(out, *nb.wp.impact_ticks((hand[0] + math.cos(a) * r + ex.get("dx", 0), hand[1] + math.sin(a) * r)))
    return out


def build(preview=None):
    spec = json.load(open(os.path.join(SRC, "sprite.json")))
    weapon_anims, rows = {}, []
    for wid, rec in RECIPES.items():
        weapon_anims[wid] = {}
        for anim, recipe in rec.items():
            cells = [draw(wid, a, i, ex) for a, i, ex in recipe]
            strip = np.concatenate(cells, axis=1)
            name = "char_hedge-witch_%s-%s_strip%02d.png" % (nb.FILE_ID[wid], nb.LABEL[anim], len(cells))
            ms = list(spec["anims"][anim]["frame_ms"])
            if len(ms) != len(cells):
                ms = [int(round(sum(ms) / len(cells)))] * len(cells)
            weapon_anims[wid][anim] = {"file": name, "frames": len(cells),
                                       "fps": round(1000.0 / (sum(ms) / len(ms)), 2), "loop": False, "frame_ms": ms}
            if preview is None:
                Image.fromarray(strip).save(os.path.join(SRC, name))
            rows.append(strip)
    if preview is None:
        spec["weapon_anims"] = {w: a for w, a in weapon_anims.items() if w in SHIPPED}
        pending = {w: a for w, a in weapon_anims.items() if w not in SHIPPED}
        if pending:
            spec["weapon_anims_pending"] = pending
        else:
            spec.pop("weapon_anims_pending", None)
        if not spec["weapon_anims"]:
            spec.pop("weapon_anims")
        with open(os.path.join(SRC, "sprite.json"), "w") as fh:
            json.dump(spec, fh, indent=2)
            fh.write("\n")
    else:
        Z = 2
        Wd = max(r.shape[1] for r in rows)
        sheet = Image.new("RGBA", (Wd * Z, len(rows) * CH * Z), (40, 36, 44, 255))
        for j, r in enumerate(rows):
            sheet.alpha_composite(Image.fromarray(r).resize((r.shape[1] * Z, CH * Z), Image.NEAREST), (0, j * CH * Z))
        sheet.save(preview)


if __name__ == "__main__":
    build(sys.argv[2] if len(sys.argv) > 2 and sys.argv[1] == "--preview" else None)
