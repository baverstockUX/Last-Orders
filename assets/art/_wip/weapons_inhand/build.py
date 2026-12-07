"""Builds the Newcomer's in-hand weapon strips for the Veteran weapons
(Chain Flail, Rapier, Butcher's Cleaver) from his Shortsword strips:
the sword is stripped out (clean.py), the new weapon drawn in the same
hand (weapons.py), and the strips plus a "weapon_anims" block are written
to assets/art/sprites/newcomer/. Usage: python3 build.py [--preview out.png]
"""
from __future__ import annotations
import json, math, os, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import clean  # noqa: E402
import weapons as wp  # noqa: E402
from detect import frames, SRC, CW, CH  # noqa: E402

# Hand and angle where the auto read is thrown by a smear joined to the blade.
HAND_FIX = {("attack_1", 1): ((72.5, 63.0), 31.0), ("attack_2", 1): ((78.5, 47.5), -42.0),
            ("heavy", 4): ((72.5, 64.5), 72.0), ("heavy", 2): ((58.5, 32.0), -100.0)}
FLASH = {("heavy", 2)}

# Recipes: anim -> list of (base anim, base frame, extras). Frame counts and
# smear indices match the Shortsword set (PlayerAnimator.SMEAR_FRAME holds
# frame 1 of a light and frame 2 of the heavy through the active window);
# playback is stretched to each weapon's own windows from data/weapons.json.
# Extras: da (blade angle change), dx (whole frame shift, a lunge), blade
# (rapier length), smear (arc: (sweep deg, r_in add, r_out add)), streak,
# flash, ball (flail head: (angle from the haft, chain length) or (x, y)).
def T(i, **kw):
    return ("attack_3", i, kw)


def F(a, i, **kw):
    return (a, i, kw)


RECIPES = {
    "rapier": {
        # a high line, a low line, a deeper step-in, then a coiled lunge;
        # the blade keeps one length, the lunge's reach comes from the step
        "attack_1": [T(0, da=-8), T(1, da=-14, streak=1), T(2, da=-14), T(3)],
        "attack_2": [T(3, da=10), T(1, da=24, streak=1), T(2, da=24), T(4, da=-15)],
        "attack_3": [T(0), T(1, dx=5, streak=1, glint=1), T(2, dx=5), T(3, dx=1), T(4)],
        "heavy": [T(0, da=-6), F("heavy", 1, ang=-30.0), T(1, dx=8, streak=1, flash=1, glint=2), T(2, dx=8),
                  T(2, dx=6), T(3, dx=3), T(3, dx=1), T(4)],
    },
    "cleaver": {
        # the cleaver is held in the near hand, so it is drawn over the body
        # except where it is raised behind the head
        "attack_1": [F("attack_1", 0), F("attack_1", 1, smear=(-100, 2, 12), front=1), F("attack_1", 2, front=1),
                     F("attack_1", 3, front=1)],
        # the second cut rises: low behind, an upward crescent, ending high
        "attack_2": [F("attack_2", 0, front=1), F("attack_2", 1, smear=(70, 3, 12)), F("attack_2", 2),
                     F("attack_2", 3, front=1)],
        "attack_3": [F("heavy", 3), F("heavy", 4, smear=(-110, 2, 12), front=1, da=-18), F("heavy", 5, front=1, da=-12),
                     F("heavy", 6, front=1), F("heavy", 7, front=1)],
        # the held frame (2) is the Candle-flashed impact with the one
        # smear; the raised wind-up moves to frame 1 and frame 3 follows through
        "heavy": [F("heavy", 1), F("heavy", 3), F("heavy", 4, smear=(-140, 2, 14), front=1, flash=1),
                  F("heavy", 4, front=1, da=8)] + [F("heavy", i, front=1) for i in range(5, 8)] + [F("heavy", 7, front=1)],
    },
    "chain_flail": {
        "attack_1": [F("attack_1", 0, ang=-150.0, ball=("abs", 150), erase=[(54, 36, 58, 40)]), F("attack_1", 1, ball=(-25, 15), smear=(-100, 0, 0)),
                     F("attack_1", 2, ball=(15, 14)), F("attack_1", 3, ball=(70, 12))],
        "attack_2": [F("attack_2", 0, ball=(-60, 12)), F("attack_2", 1, ball=(35, 15), smear=(95, 0, 0)),
                     F("attack_2", 2, ball=(70, 13)), F("attack_2", 3, ball=(80, 12))],
        # the finisher is a flat sidearm sweep at chest height, unlike
        # attack_1's overhead-to-low crescent
        "attack_3": [F("attack_3", 0, ball=("abs", 172), front=1), F("attack_3", 1, ball=(-12, 15), smear=(70, 0, 0), bow=1.5),
                     F("attack_3", 2, ball=(30, 14), bow=-2.0), F("attack_3", 3, ball=(60, 13)), F("attack_3", 4, ang=40.0, ball=("abs", 70), erase=[(74, 57, 79, 62)])],
        # same beat layout as the passed Cleaver: the overhead whirl is the
        # wind-up, the held active frame is the strike with its one smear
        "heavy": [F("heavy", 0, ball=("abs", 150)), F("heavy", 2, spin=1, ang=-20.0),
                  F("heavy", 4, ang=25.0, ball=("abs", 20), smear=(-120, 3, 0), front=1, flash=1, erase=[(65, 65, 68, 68)]),
                  F("heavy", 4, ang=30.0, ball=("abs", 15), erase=[(65, 65, 68, 68)]), F("heavy", 5, ang=35.0, ball=("abs", 5), dy=1),
                  F("heavy", 6, ang=55.0, ball=("abs", 60), bow=2.0), F("heavy", 7, ang=50.0, ball=("abs", 78)), F("heavy", 7, ang=45.0, ball=("abs", 68))],
    },
    "warhammer": {
        # two heavy blows (light_1 uses attack_1, the finisher attack_3); the
        # hammer is held in the near hand and drawn over the body
        "attack_1": [F("attack_1", 0, da=-10), F("attack_1", 1, smear=(-160, 3, 0), front=1), F("attack_1", 2, front=1, da=6),
                     F("attack_1", 3, front=1, da=10)],
        "attack_2": [F("attack_2", 0, front=1), F("attack_2", 1, smear=(80, 3, 0)), F("attack_2", 2),
                     F("attack_2", 3, front=1)],
        # the finisher is a flat sidearm sweep on the lunge, unlike the
        # heavy's overhead smash into the floor
        "attack_3": [T(0, ang=-80.0), T(1, ang=30.0, smear=(-150, 3, 0), front=1), T(2, ang=38.0, front=1),
                     T(3, ang=25.0, front=1), T(4, ang=40.0, front=1)],
        "heavy": [F("heavy", 1), F("heavy", 3), F("heavy", 4, smear=(-175, 5, 0), front=1, flash=1, da=-48),
                  F("heavy", 4, front=1, da=-44)] + [F("heavy", 5, front=1, da=-36), F("heavy", 6, front=1, da=10), F("heavy", 7, front=1, da=12), F("heavy", 7, front=1, da=16)],
    },
    "spear": {
        # thrusts on the rapier's lunge poses: a level jab, a low jab, then
        # the finisher rising with the longest smear; the head always leads
        "attack_1": [T(0, ang=15.0), T(1, da=-4, streak=1), T(2, da=-4), T(3)],
        "attack_2": [T(3, da=8), T(1, da=16, streak=1, streak_len=16.0), T(2, da=16), T(4, da=-15)],
        "attack_3": [T(0, ang=20.0), T(1, dx=3, da=-10, streak=1, streak_len=26.0), T(2, dx=3, da=-10), T(3, dx=1), T(4)],
        # the heavy: an overhead wind-up, then the longest, flattest lunge
        # with three speed lines, and a low pull-back to recover
        "heavy": [T(0, ang=15.0), F("heavy", 1, ang=-30.0), T(1, dx=6, da=-2, streak=3, streak_len=34.0, flash=1), T(2, dx=6, da=-2),
                  T(2, dx=3, da=10), T(3, dx=1, da=14), T(4, da=14), T(4, da=10)],
    },
    "twin_daggers": {
        # quick cuts with the near-hand dagger: a forehand cut (attack_1), a
        # rising backhand cut (attack_2), a lunging slash to finish; the
        # second dagger rides reverse-grip in the far hand at the chest, and
        # joins the heavy as a crossing second slash
        "attack_1": [F("attack_1", 0), F("attack_1", 1, smear=(-100, 5, 0), front=1), F("attack_1", 2, front=1),
                     F("attack_1", 3, front=1)],
        "attack_2": [F("attack_2", 0, front=1), F("attack_2", 1, smear=(95, 4, 0), front=1), F("attack_2", 2, front=1),
                     F("attack_2", 3, front=1)],
        "attack_3": [T(0), T(1, dx=3, smear=(-115, 5, 0), front=1, da=-6,
                        clear=[(79, 40, 80, 40), (79, 41, 79, 41), (92, 49, 92, 49), (92, 50, 96, 50), (98, 51, 99, 51), (86, 50, 86, 50),
                               (89, 43, 89, 43), (90, 44, 90, 44), (91, 46, 91, 46)]), T(2, dx=3, front=1), T(3, dx=1, front=1), T(4, front=1)],
        "heavy": [F("heavy", 1), F("heavy", 3), F("heavy", 4, smear=(-118, 3, 15), front=1, flash=1, cross=1,
                    clear=[(81, 56, 81, 56)], put=[(81, 68, "N1"), (80, 69, "N1"), (80, 70, "N1")]),
                  F("heavy", 4, front=1, da=8)] + [F("heavy", i, front=1) for i in range(5, 8)] + [F("heavy", 7, front=1)],
    },
}
LABEL = {"attack_1": "attack1", "attack_2": "attack2", "attack_3": "attack3", "heavy": "heavy"}
FILE_ID = {"rapier": "rapier", "cleaver": "cleaver", "chain_flail": "chain-flail", "warhammer": "warhammer",
           "spear": "spear", "twin_daggers": "twin-daggers"}




# Old-sword bits the cleaner cannot tell from the figure (a pommel drawn in
# Dusk N4): boxes (x0, y0, x1, y1) erased by hand before the redraw.
ERASE = {("attack_2", 2): [(80, 43, 85, 49)]}


CHAIN = 8.0
DETECT = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "detect.json")))


def geometry(base, i, f):
    if (base, i) in HAND_FIX:
        return HAND_FIX[(base, i)]
    hand, ang, _ = clean.geometry(f, clean.blade_component(f))
    return hand, ang


def shift(img, dx):
    if not dx:
        return img
    out = np.zeros_like(img)
    if dx > 0:
        out[:, dx:] = img[:, :-dx]
    else:
        out[:, :dx] = img[:, -dx:]
    return out


def draw(wid, base, i, f, ex):
    hand, ang = geometry(base, i, f)
    if "ang" in ex:
        ang = ex["ang"]
    ang += ex.get("da", 0.0)
    flash = bool(ex.get("flash"))
    bare, _, _ = clean.strip_weapon(f, hand)
    boxes = ERASE.get((base, i), []) + ex.get("erase", [])
    if boxes:
        for x0, y0, x1, y1 in boxes:
            bare[y0:y1, x0:x1] = 0
        bare = clean.reoutline(bare)
    c = DETECT[base][i]["centre"]
    far = (c[0] + ex.get("fx", 2.0), c[1] + ex.get("fy", -3.0))
    return paint(wid, bare, hand, ang, ex, far)


def paint(wid, bare, hand, ang, ex, far):
    """Draws weapon `wid` held at `hand` pointing at `ang` over the bare
    body (any hero), with the smear and effects named in `ex`. `far` is the
    off-hand fist (the second dagger)."""
    flash = bool(ex.get("flash"))
    behind = None
    L = wp.Layer()
    layers = []
    u = (math.cos(math.radians(ang)), math.sin(math.radians(ang)))
    pivot = (hand[0] - u[0] * 10.0, hand[1] - u[1] * 10.0)
    if wid == "rapier":
        wp.rapier(L, hand, ang, blade=float(ex.get("blade", 25.0)), smear=bool(ex.get("streak")), dark=bool(ex.get("dark")))
        if ex.get("glint"):
            layers.append(wp.tip_glint(hand, ang, float(ex.get("blade", 25.0)) + 1.5,
                                       3.6 if ex.get("glint") == 2 else 1.6))
        if ex.get("glint") == 2:
            layers.append(wp.thrust_trail(hand, ang))
    elif wid == "cleaver":
        wp.cleaver(L, hand, ang)
        if "smear" in ex:
            sweep, ri, ro = ex["smear"]
            layers.append(wp.arc_smear(pivot, ang + sweep, ang, 10.0 + ri, 10.0 + ro))
    elif wid == "warhammer":
        wp.warhammer(L, hand, ang, flash=flash)
        if "smear" in ex:
            sweep, ri, _ = ex["smear"]
            r = 6.0 + wp.WH_HAFT
            # the smear stops just short of the head so its outline holds
            layers.append(wp.arc_smear(hand, ang + sweep, ang, r - 6.0 - ri, r + 1.0))
    elif wid == "twin_daggers":
        wp.dagger(L, hand, ang, blade=float(ex.get("blade", 9.5)), reverse=bool(ex.get("rev")))
        if not ex.get("cross") and far is not None:
            # (in the crossing cut the far dagger is out in the X itself)
            if ex.get("behind"):
                # the off-hand dagger held low behind her body: only the
                # blade beyond her silhouette shows, no fist over the body
                L_far = wp.Layer()
                wp.dagger(L_far, far, float(ex.get("far_ang", 160.0)), blade=float(ex.get("blade", 9.5)))
                behind = wp.render(L_far)
            else:
                wp.far_dagger(L, far)
        if "smear" in ex and not ex.get("cross"):
            sweep, ri, _ = ex["smear"]
            a0 = ang + 180.0 if ex.get("rev") else ang
            ro = float(ex["smear"][2]) if ex["smear"][2] else 15.0
            layers.append(wp.arc_smear(hand, a0 + sweep, a0, 9.0 - ri, ro, point=True, tail="W6"))
        if ex.get("cross"):
            # the far dagger's crossing slash: a second, smaller crescent
            # sweeping the other way below the first
            # the far dagger's crossing slash: a straight tapered cut from
            # the far shoulder down through the main crescent, an X with it
            # two straight tapered cuts crossing in an X, as on the icon: the
            # far dagger's from the shoulder down and forwards, the near
            # dagger's from high in front down and back past the knee
            hx, hy = hand
            layers.append(wp.slash_line((hx + 8.5, hy - 8.5), (hx + 19.5, hy + 3.5), width=3.5))
            layers.append(wp.slash_line((hx + 20.5, hy - 9.5), (hx + 6.5, hy + 8.5), width=4.5))
    elif wid == "spear":
        shaft = float(ex.get("shaft", wp.SPEAR_SHAFT))
        wp.spear(L, hand, ang, shaft=shaft, flash=flash)
        if ex.get("streak"):
            layers.append(wp.spear_streak(hand, ang, shaft, length=float(ex.get("streak_len", 20.0)), lines=int(ex.get("streak", 1))))
        if ex.get("glint"):
            layers.append(wp.tip_glint(hand, ang, shaft + 9.5, 1.6))
    else:
        if ex.get("spin"):
            reach = wp.HAFT + CHAIN + 3.6
            centre = (hand[0] + 3.0, hand[1] - 5.5)
            ball = (centre[0] + reach * 0.95, centre[1] + 5.0 * 0.31)
            layers.append(wp.spin_ring(centre, reach, 5.0, clear=ball))
            wp.flail(L, hand, ang, ball, ball_front=True, sag=0.0, flash=bool(ex.get("flash")))
        else:
            # one chain length in every frame: the head hangs CHAIN px of
            # links beyond the ferrule, kept 4 px clear of the cell's floor row
            b = ex["ball"]
            a = math.radians(b[1] if b[0] == "abs" else ang + b[0])
            fer = (hand[0] + u[0] * wp.HAFT, hand[1] + u[1] * wp.HAFT)
            R = CHAIN + 3.6
            bx, by = fer[0] + math.cos(a) * R, fer[1] + math.sin(a) * R
            if by > 73.0:
                # the floor stops the head: keep the chain's length and let
                # it slide along the floor instead of shortening
                dy_ = max(0.0, 73.0 - fer[1])
                dx_ = math.sqrt(max(R * R - dy_ * dy_, 0.0))
                bx, by = fer[0] + (dx_ if math.cos(a) >= 0 else -dx_), 73.0
            ball = (bx, by)
            wp.flail(L, hand, ang, ball, sag=0.0 if ("smear" in ex or ex.get("sweep") or ex.get("taut")) else 1.0,
                     bow=float(ex.get("bow", 0.0)))
            if ex.get("sweep"):
                layers.append(wp.sweep_smear(hand, ball))
            if ex.get("impact"):
                layers.append(wp.impact_ticks(ball))
            if "smear" in ex:
                # a flail swings from the shoulder: arm plus chain
                pivot = (hand[0], hand[1])
                bang = math.degrees(math.atan2(ball[1] - pivot[1], ball[0] - pivot[0]))
                rb = math.hypot(ball[0] - pivot[0], ball[1] - pivot[1])
                layers.append(wp.arc_smear(pivot, bang + ex["smear"][0], bang + 5 * np.sign(ex["smear"][0]), rb - 5.0 - ex["smear"][1], rb + 3.0, tail="W6"))
    img, m, fm = wp.render(L, flash=flash)
    # weapon first, so a smear only fills the air behind it
    if ex.get("front"):
        fm = m
    if behind is not None:
        bare = wp.composite(bare, behind[0], behind[1])
    out = wp.composite(bare, img, m, fm)
    if ex.get("front"):
        fist = ((wp.PX - hand[0]) ** 2 + (wp.PY - hand[1]) ** 2 <= 2.6 ** 2) & (bare[..., 3] > 0)
        out[fist] = bare[fist]
    for lay in layers:
        out = wp.composite(out, *lay)
    if wid == "warhammer" and layers:
        # the hammer head sits in front of its own smear, outline whole
        out[m] = img[m]
    if wid == "chain_flail":
        out = wp.fill_pinholes(out)
    out = shift(out, int(ex.get("dx", 0)))
    if ex.get("dy"):
        # plant a hopping body on the feet row (the flail's weight keeps her down)
        dy = int(ex["dy"])
        out = np.concatenate([np.zeros_like(out[:dy]), out[:-dy]], axis=0)
    out = clean.drop_specks(out, max_px=3)
    # hand finishing from critic notes: pixels cleared or set in the final cell
    for x0, y0, x1, y1 in ex.get("clear", ()):
        out[y0:y1 + 1, x0:x1 + 1] = 0
    for x, y, c in ex.get("put", ()):
        out[y, x] = (*wp.RGB[c], 255)
    return out


# Weapons whose strips passed both Opus critics at 8/10 or more. Only these
# go in sprite.json "weapon_anims", which the game reads; the rest are kept
# under "weapon_anims_pending" (ignored by the game, read by evidence.py)
# until they pass.
SHIPPED = {"rapier", "cleaver", "chain_flail", "warhammer", "spear", "twin_daggers"}


def build(preview=None):
    spec, fr = frames()
    base_spec = spec["anims"]
    weapon_anims = {}
    rows = []
    for wid, rec in RECIPES.items():
        weapon_anims[wid] = {}
        for anim, recipe in rec.items():
            cells = [draw(wid, b, i, fr[b][i], ex) for b, i, ex in recipe]
            strip = np.concatenate(cells, axis=1)
            name = "char_newcomer_%s-%s_strip%02d.png" % (FILE_ID[wid], LABEL[anim], len(cells))
            ms = list(base_spec[anim]["frame_ms"])
            if len(ms) != len(cells):
                ms = [int(round(sum(ms) / len(cells)))] * len(cells)
            weapon_anims[wid][anim] = {"file": name, "frames": len(cells),
                                       "fps": round(1000.0 / (sum(ms) / len(ms)), 2), "loop": False, "frame_ms": ms}
            if preview is None:
                Image.fromarray(strip).save(os.path.join(SRC, name))
            rows.append(strip)
    if preview is None:
        path = os.path.join(SRC, "sprite.json")
        spec = json.load(open(path))
        spec["weapon_anims"] = {w: a for w, a in weapon_anims.items() if w in SHIPPED}
        pending = {w: a for w, a in weapon_anims.items() if w not in SHIPPED}
        if pending:
            spec["weapon_anims_pending"] = pending
        else:
            spec.pop("weapon_anims_pending", None)
        with open(path, "w") as fh:
            json.dump(spec, fh, indent=2)
            fh.write("\n")
    else:
        Z = 3
        W = max(r.shape[1] for r in rows)
        sheet = Image.new("RGBA", (W * Z, len(rows) * CH * Z), (40, 36, 44, 255))
        for j, r in enumerate(rows):
            sheet.alpha_composite(Image.fromarray(r).resize((r.shape[1] * Z, CH * Z), Image.NEAREST), (0, j * CH * Z))
        sheet.save(preview)


if __name__ == "__main__":
    build(sys.argv[2] if len(sys.argv) > 2 and sys.argv[1] == "--preview" else None)
