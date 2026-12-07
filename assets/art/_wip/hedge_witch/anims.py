"""Hedge Witch animation table: the Newcomer's set, frame counts and frame_ms
(assets/art/sprites/newcomer/sprite.json), each frame a pose for witch.draw.

Returns {anim: [(pose, draw kwargs), ...]}. Airborne anims are moved down
in build.py so their lowest pixel sits on the anchor row, as the
Newcomer's are.
"""
from __future__ import annotations

import math

from witch import pose

HX, HY = 62.0, 60.0
GROUND = 79.0

TIMING = {
    "idle": ([150] * 6, True),
    "run": ([80] * 8, True),
    "jump": ([60, 60, 80, 80], False),
    "fall": ([80, 80], True),
    "land": ([50, 50], False),
    "double_jump": ([60, 60, 60, 60], False),
    "air_dash": ([40, 50, 50], False),
    "roll": ([50, 45, 45, 45, 45, 50], False),
    "attack_1": ([50, 80, 80, 80], False),
    "attack_2": ([50, 80, 80, 80], False),
    "attack_3": ([80, 100, 90, 90, 80], False),
    "heavy": ([90, 90, 80, 60, 60, 120, 110, 110], False),
    "cast": ([80, 120, 150], False),
    "hurt": ([50, 100, 100], False),
    "death": ([100] * 9 + [400], False),
}
FILES = {
    "attack_1": "staff-attack1", "attack_2": "staff-attack2", "attack_3": "staff-attack3",
    "heavy": "staff-heavy",
}
AIRBORNE = {"jump", "fall", "double_jump", "air_dash"}


def idle():
    out = []
    bob = [0, 0, 1, 1, 1, 0]
    for i in range(6):
        b = bob[i]
        ph = i / 6 * 2 * math.pi
        out.append((pose(hip=(HX, HY + b), head=(0, 0), staff=(73.0, 55.0 + b, -90.0, 27.0 + b),
                         hands=((57.5, 61.5 + b), (73.0, 55.0 + b)), swing=round(5 * math.sin(ph)),
                         flutter=ph, wind=0.6 * math.sin(ph)), {}))
    return out


def run():
    out = []
    for i in range(8):
        ph = i / 8 * 2 * math.pi
        feet = []
        for k in (0, 1):
            q = ph + (math.pi if k == 0 else 0.0)
            q %= 2 * math.pi
            x = HX + 2.0 + 8.5 * math.cos(q)
            lift = 0.0 if q <= math.pi else 7.5 * math.sin(q - math.pi)
            feet.append((x, GROUND, lift))
        bob = round(1.0 * math.cos(2 * ph))
        hip = (HX + 1.0, HY + 1.0 + bob)
        arm_x = 4.0 * math.cos(ph)
        out.append((pose(hip=hip, lean=13.0, feet=tuple(feet), staff=(72.0, 55.0 + bob, -28.0, 26.0),
                         hands=((57.0 - arm_x, 60.0 + bob), (72.0, 55.0 + bob)), swing=-18 + round(6 * math.sin(ph)),
                         wind=6.0 + 1.0 * math.sin(2 * ph), flutter=ph * 2, lift=1.0), {}))
    return out


def jump():
    return [
        (pose(hip=(HX, HY + 5), lean=14, feet=((57, GROUND, 0), (68, GROUND, 0)), staff=(72, 60, -55, 26),
              hands=((56, 64), (72, 60)), swing=-8, wind=1, lift=-1), dict(floor=79.0)),
        (pose(hip=(HX, HY - 3), lean=6, feet=((58, GROUND - 2, 1), (64, GROUND, 0)), staff=(71, 50, -70, 28),
              hands=((55, 52), (71, 50)), swing=-10, wind=2, lift=-3, flutter=1.0), {}),
        (pose(hip=(HX, HY), lean=6, feet=((57, GROUND - 3, 3), (65, GROUND - 1, 2)), staff=(71, 52, -65, 28),
              hands=((55, 55), (71, 52)), swing=-6, wind=2, lift=-2, flutter=2.0), {}),
        (pose(hip=(HX, HY), lean=8, feet=((58, GROUND - 6, 3), (66, GROUND - 4, 4)), staff=(71, 53, -60, 27),
              hands=((56, 57), (71, 53)), swing=4, wind=1, lift=2, flutter=3.0), {}),
    ]


def fall():
    return [
        (pose(hip=(HX, HY), lean=2, feet=((57, GROUND - 1, 1), (66, GROUND, 0)), staff=(71, 52, -68, 27),
              hands=((53, 50), (71, 52)), swing=12, wind=6, lift=3, flutter=0.0), {}),
        (pose(hip=(HX, HY), lean=2, feet=((57, GROUND - 1, 1), (66, GROUND, 0)), staff=(71, 52, -68, 27),
              hands=((53, 49), (71, 52)), swing=16, wind=7, lift=3.5, flutter=2.5), {}),
    ]


def land():
    return [
        (pose(hip=(HX, HY + 6), lean=16, feet=((55, GROUND, 0), (69, GROUND, 0)), staff=(73, 60, -78, 26),
              hands=((55, 64), (73, 60)), swing=12, wind=0, lift=-2, flutter=1.0), {}),
        (pose(hip=(HX, HY + 2), lean=8, feet=((57, GROUND, 0), (67, GROUND, 0)), staff=(73, 56, -86, 27),
              hands=((56, 62), (73, 56)), swing=6, wind=0, lift=-1, flutter=2.0), {}),
    ]


def _puff(r, cy):
    """Player-owned burst under the feet: a flat round ring, Straw and Candle."""
    def fx(c, info):
        cx = 62.0
        outer = c.ellipse(cx, cy, r, r * 0.35)
        inner = c.ellipse(cx, cy - 0.3, r - 1.6, r * 0.35 - 0.9)
        ring = outer & ~inner
        return [(ring, "W6"), (ring & (c.X > cx - r * 0.55) & (c.X < cx + r * 0.55) & (c.Y < cy), "N8")]
    return fx


def double_jump():
    return [
        (pose(hip=(HX, HY), lean=20, feet=((60, 70, 0), (67, 69, 0)), staff=(71, 50, -50, 26),
              hands=((60, 58), (71, 50)), swing=-25, wind=3, lift=-5, flutter=0.5), dict(effects=_puff(7, 72.5))),
        (pose(hip=(HX, HY), lean=24, feet=((61, 69, 0), (68, 68, 0)), staff=(71, 49, -45, 26),
              hands=((61, 57), (71, 49)), swing=-30, wind=4, lift=-6, flutter=1.5), dict(effects=_puff(10, 73.0))),
        (pose(hip=(HX, HY), lean=10, feet=((58, 74, 0), (66, 72, 0)), staff=(71, 50, -60, 27),
              hands=((56, 54), (71, 50)), swing=-12, wind=3, lift=-3, flutter=2.5), {}),
        (pose(hip=(HX, HY), lean=6, feet=((57, 77, 0), (65, 76, 0)), staff=(71, 51, -66, 27),
              hands=((55, 55), (71, 51)), swing=0, wind=2, lift=1, flutter=3.5), {}),
    ]


def air_dash():
    return [
        (pose(hip=(HX, HY + 2), lean=40, feet=((52, 76, 0), (60, 78, 0)), staff=(76, 54, -12, 30),
              hands=((70, 57), (76, 54)), two_hand=True, back_grip=8, swing=-35, wind=10, lift=-1, flutter=0.0), {}),
        (pose(hip=(HX, HY + 4), lean=58, feet=((46, 72, 0), (53, 76, 0)), staff=(80, 58, -4, 30),
              hands=((72, 60), (80, 58)), two_hand=True, back_grip=8, swing=-55, wind=14, lift=-2, flutter=1.5), {}),
        (pose(hip=(HX, HY + 2), lean=34, feet=((52, 76, 0), (61, 78, 0)), staff=(76, 54, -20, 29),
              hands=((70, 57), (76, 54)), two_hand=True, back_grip=8, swing=-25, wind=9, lift=-1, flutter=3.0), {}),
    ]


def roll():
    out = []
    # dive
    out.append((pose(hip=(HX, HY + 8), lean=45, feet=((52, GROUND, 0), (64, GROUND, 0)), staff=(76, 66, -8, 30),
                     hands=((70, 66), (76, 66)), two_hand=True, swing=-30, wind=6, lift=-1), {}))
    for k, th in enumerate((10, 100, 190, 280)):
        out.append(("ball", dict(theta=th, swing=-25 + k * 6, flutter=k * 1.3, show_face=(k in (0, 3)))))
    out.append((pose(hip=(HX, HY + 7), lean=24, feet=((55, GROUND, 0), (69, GROUND, 0)), staff=(74, 62, -40, 27),
                     hands=((60, 64), (74, 62)), swing=-8, wind=3, lift=-1, flutter=4.0), {}))
    return out


def _sm(cen, ro, ri, a0, a1):
    return dict(smear_spec=(cen, ro, ri, a0, a1))


def attack_1():
    """Overhead-forward swing: crook from behind the shoulder down in front."""
    return [
        (pose(hip=(HX - 1, HY + 1), lean=-6, feet=((56, GROUND, 0), (68, GROUND, 0)), staff=(58, 47, -140, 26),
              hands=((56, 50), (58, 47)), two_hand=True, back_grip=7, elbow=(1, 1), swing=-20, wind=1, lift=0, flutter=0.5), {}),
        (pose(hip=(HX + 1, HY + 2), lean=14, feet=((55, GROUND, 0), (70, GROUND, 0)), staff=(73, 53, 10, 26),
              hands=((70, 54), (73, 53)), two_hand=True, back_grip=7, swing=55, wind=4, lift=0, flutter=1.5),
         _sm((64, 50), 31, 25, 235, 20)),
        (pose(hip=(HX + 1, HY + 2), lean=16, feet=((55, GROUND, 0), (70, GROUND, 0)), staff=(73, 57, 22, 25),
              hands=((69, 57), (73, 57)), two_hand=True, back_grip=7, swing=30, wind=3, lift=0, flutter=2.5), {}),
        (pose(hip=(HX, HY + 1), lean=8, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(72, 54, -55, 26),
              hands=((60, 60), (72, 54)), swing=8, wind=1, lift=0, flutter=3.5), {}),
    ]


def attack_2():
    """Rising swing (the opposite arc): crook from low behind up in front."""
    return [
        (pose(hip=(HX - 1, HY + 3), lean=18, feet=((55, GROUND, 0), (68, GROUND, 0)), staff=(64, 60, 165, 24),
              hands=((60, 61), (64, 60)), two_hand=True, back_grip=7, swing=10, wind=1, lift=-1, flutter=0.5), {}),
        (pose(hip=(HX + 1, HY + 1), lean=6, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(72, 52, -40, 26),
              hands=((67, 56), (72, 52)), two_hand=True, back_grip=7, swing=-45, wind=3, lift=1, flutter=1.5),
         _sm((64, 52), 30, 24, 125, 312)),
        (pose(hip=(HX + 1, HY), lean=0, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(70, 46, -70, 26),
              hands=((65, 51), (70, 46)), two_hand=True, back_grip=7, swing=-25, wind=2, lift=1, flutter=2.5), {}),
        (pose(hip=(HX, HY + 1), lean=6, feet=((57, GROUND, 0), (68, GROUND, 0)), staff=(72, 54, -70, 26),
              hands=((59, 60), (72, 54)), swing=-6, wind=1, lift=0, flutter=3.5), {}),
    ]


def _thrust_streak(c, info):
    """Thrust smear: speed lines along the staff and a flare at the crook."""
    top = info["top"]
    x, y = top[0], top[1]
    lines = (c.line((x - 24, y - 3.5), (x - 6, y - 3.5), 1.0) | c.line((x - 18, y + 3.5), (x - 5, y + 3.5), 1.0)
             | c.line((x - 30, y - 6.5), (x - 16, y - 6.5), 1.0))
    flare = c.ellipse(x + 2.5, y, 2.6, 2.6) & ~c.ellipse(x + 2.5, y, 1.4, 1.4)
    return [(lines, "W6"), (c.line((x - 20, y - 3.5), (x - 9, y - 3.5), 1.0), "N8"), (flare, "W6")]


def attack_3():
    """Lunge thrust, crook first: the biggest reach of the combo."""
    return [
        (pose(hip=(HX - 3, HY + 2), lean=-8, feet=((53, GROUND, 0), (67, GROUND, 2)), staff=(62, 54, -4, 30),
              hands=((56, 56), (62, 54)), two_hand=True, back_grip=7, swing=-15, wind=1, lift=0, flutter=0.5), {}),
        (pose(hip=(HX + 3, HY + 4), lean=24, feet=((51, GROUND, 0), (76, GROUND, 0)), staff=(84, 55, -2, 32),
              hands=((76, 56), (84, 55)), two_hand=True, back_grip=8, swing=-45, wind=6, lift=-1, flutter=1.5),
         dict(effects=_thrust_streak)),
        (pose(hip=(HX + 3, HY + 4), lean=22, feet=((51, GROUND, 0), (76, GROUND, 0)), staff=(83, 55, -3, 32),
              hands=((75, 56), (83, 55)), two_hand=True, back_grip=8, swing=-20, wind=4, lift=0, flutter=2.5), {}),
        (pose(hip=(HX + 1, HY + 2), lean=12, feet=((53, GROUND, 0), (72, GROUND, 0)), staff=(77, 55, -20, 29),
              hands=((70, 57), (77, 55)), two_hand=True, back_grip=8, swing=10, wind=2, lift=0, flutter=3.5), {}),
        (pose(hip=(HX, HY + 1), lean=6, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(73, 55, -70, 27),
              hands=((59, 60), (73, 55)), swing=6, wind=1, lift=0, flutter=4.5), {}),
    ]


def _impact(c, info):
    x, y = info["top"][0] + 2, 78.0
    outer = c.ellipse(x, y, 9, 3.2) & (c.Y < 79)
    inner = c.ellipse(x, y + 0.4, 7, 2.2)
    ring = outer & ~inner
    sparks = c.empty()
    for dx, dy in ((-9, -6), (10, -5), (-4, -9), (5, -10)):
        sparks |= c.ellipse(x + dx, y + dy, 1.0, 1.0)
    return [(ring, "W6"), (ring & (c.Y < y - 1.5), "N8"), (sparks, "N8")]


def heavy():
    """Two-handed overhead slam: crouch, raise, flash (frame 3), slam, impact."""
    th = dict(two_hand=True, back_grip=8)
    return [
        (pose(hip=(HX - 1, HY + 4), lean=16, feet=((55, GROUND, 0), (68, GROUND, 0)), staff=(64, 60, 170, 24),
              hands=((59, 61), (64, 60)), swing=10, wind=1, lift=-1, flutter=0.3, **th), {}),
        (pose(hip=(HX - 1, HY + 1), lean=-4, feet=((55, GROUND, 0), (68, GROUND, 0)), staff=(64, 42, -95, 24),
              hands=((63, 50), (64, 42)), elbow=(1, 1), swing=-8, wind=1, lift=0, flutter=1.0, **th), {}),
        (pose(hip=(HX - 2, HY + 1), lean=-10, feet=((55, GROUND, 0), (68, GROUND, 0)), staff=(60, 40, -150, 24),
              hands=((63, 44), (60, 40)), elbow=(1, 1), swing=-30, wind=1, lift=0, flutter=1.7, staff_flash=True, **th), {}),
        (pose(hip=(HX + 1, HY + 4), lean=18, feet=((54, GROUND, 0), (70, GROUND, 0)), staff=(72, 52, -10, 27),
              hands=((68, 53), (72, 52)), swing=40, wind=4, lift=-1, flutter=2.4, **th), _sm((64, 50), 30, 24, 210, 5)),
        (pose(hip=(HX + 1, HY + 6), lean=26, feet=((54, GROUND, 0), (70, GROUND, 0)), staff=(74, 59, 36, 28),
              hands=((70, 58), (74, 59)), swing=75, wind=4, lift=-2, flutter=3.0, lantern_at=(103.5, 75.5), **th), dict(effects=_impact)),
        (pose(hip=(HX + 1, HY + 6), lean=26, feet=((54, GROUND, 0), (70, GROUND, 0)), staff=(74, 59, 36, 28),
              hands=((70, 58), (74, 59)), swing=62, wind=2, lift=-1, flutter=3.6, lantern_at=(103.5, 75.5), **th), {}),
        (pose(hip=(HX, HY + 4), lean=16, feet=((55, GROUND, 0), (69, GROUND, 0)), staff=(73, 58, -30, 27),
              hands=((66, 60), (73, 58)), swing=-5, wind=1, lift=0, flutter=4.2, **th), {}),
        (pose(hip=(HX, HY + 1), lean=7, feet=((56, GROUND, 0), (68, GROUND, 0)), staff=(73, 55, -78, 27),
              hands=((59, 60), (73, 55)), swing=-4, wind=0.5, lift=0, flutter=4.8), {}),
    ]


def cast():
    """Raises the lantern-staff; the lantern flares (Straw and Candle, round)."""
    return [
        (pose(hip=(HX - 1, HY + 1), lean=-2, feet=((56, GROUND, 0), (68, GROUND, 0)), staff=(71, 47, -78, 28),
              hands=((64, 54), (71, 47)), swing=-6, wind=0.5, lift=0, glow=1, flutter=0.5), {}),
        (pose(hip=(HX, HY + 1), lean=6, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(75, 44, -62, 29),
              hands=((60, 55), (75, 44)), swing=-12, wind=1.5, lift=0, glow=2, flutter=1.5), {}),
        (pose(hip=(HX, HY + 1), lean=6, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(75, 44, -62, 29),
              hands=((60, 55), (75, 44)), swing=-4, wind=1.0, lift=0, glow=3, flutter=2.5), {}),
    ]


def hurt():
    return [
        (pose(hip=(HX - 2, HY + 1), lean=-14, head=(-1, 0), feet=((55, GROUND, 0), (67, GROUND, 1)), staff=(70, 54, -98, 27),
              hands=((54, 58), (70, 54)), swing=-25, wind=-2, lift=1, flutter=0.5), dict(flash=True)),
        (pose(hip=(HX - 3, HY + 1), lean=-16, head=(-1, 0), feet=((54, GROUND, 0), (66, GROUND, 2)), staff=(69, 54, -100, 27),
              hands=((53, 57), (69, 54)), swing=-30, wind=-2, lift=1, flutter=1.0), {}),
        (pose(hip=(HX - 2, HY + 2), lean=-4, feet=((55, GROUND, 0), (67, GROUND, 0)), staff=(71, 56, -94, 27),
              hands=((56, 61), (71, 56)), swing=-10, wind=-1, lift=0, flutter=1.6), {}),
    ]


def death():
    out = []
    # stagger, buckle, kneel
    out.append((pose(hip=(HX - 2, HY + 1), lean=-12, head=(-1, 0), feet=((55, GROUND, 0), (67, GROUND, 1)),
                     staff=(70, 54, -98, 27), hands=((54, 58), (70, 54)), swing=-20, wind=-1, flutter=0.4), {}))
    out.append((pose(hip=(HX - 1, HY + 5), lean=4, feet=((54, GROUND, 0), (68, GROUND, 0)),
                     staff=(70, 58, -100, 27), hands=((56, 63), (70, 58)), swing=-6, wind=0, flutter=0.9), {}))
    out.append((pose(hip=(HX - 2, HY + 9), lean=10, head=(0, 1), feet=((52, GROUND, 0), (70, GROUND, 0)), knee=1,
                     staff=(71, 60, -88, 26), hands=((58, 66), (71, 60)), swing=0, wind=0, lift=-2, flutter=1.4), {}))
    out.append((pose(hip=(HX - 2, HY + 10), lean=24, head=(1, 2), feet=((52, GROUND, 0), (70, GROUND, 0)),
                     staff=(72, 62, -70, 26), hands=((60, 68), (72, 62)), swing=8, wind=0, lift=-2, flutter=1.8), {}))
    # the staff slips from her hand and falls forward
    kneel = dict(hip=(HX - 2, HY + 10), lean=30, head=(1, 3), feet=((52, GROUND, 0), (70, GROUND, 0)), lift=-2)
    out.append((pose(staff=(75, 64, -40, 26), hands=((62, 69), (69, 66)), staff_free=True, swing=25, flutter=2.2, **kneel), {}))
    out.append((pose(staff=(78, 77.0, -1, 26), lantern_at=(108.0, 76.0), hands=((62, 70), (68, 69)), staff_free=True, swing=0, flutter=2.6, **kneel), {}))
    # topples forward, then lies face down; the lantern gutters out last
    piv = (HX - 2, 76.0)
    for k, r in enumerate((34,)):
        out.append((pose(hip=(HX - 2, HY + 10), lean=30, head=(1, 3), feet=((52, GROUND, 0), (70, GROUND, 0)), lift=-2,
                         rot=r, piv=piv, staff=(78, 77.0, -1, 26), lantern_at=(108.0, 76.0),
                         hands=((70 + k * 6, 72 + k * 2), (76 + k * 8, 72 + k * 3)), staff_free=True,
                         swing=0, flutter=3.0 + k * 0.4, eye=False), {}))
    for k in range(2):
        out.append(("lying", dict(stage=k, lit=True)))
    out.append(("lying", dict(stage=2, lit=False)))
    return out


ALL = {
    "idle": idle, "run": run, "jump": jump, "fall": fall, "land": land, "double_jump": double_jump,
    "air_dash": air_dash, "roll": roll, "attack_1": attack_1, "attack_2": attack_2, "attack_3": attack_3,
    "heavy": heavy, "cast": cast, "hurt": hurt, "death": death,
}


def render(entry):
    """One frame entry -> PIL image (RGBA, 128 x 80)."""
    import witch
    p, kw = entry
    if p == "ball":
        return witch.draw_ball(**kw)
    if p == "lying":
        return witch.draw_lying(**kw)
    return witch.draw(p, **kw)


def render_all(name):
    """Renders one animation; airborne ones are drawn unclipped."""
    import witch
    out = []
    for p, kw in ALL[name]():
        if p == "ball":
            out.append(witch.draw_ball(**kw))
        elif p == "lying":
            out.append(witch.draw_lying(**kw))
        else:
            kw = dict(kw)
            if name in AIRBORNE:
                kw.setdefault("floor", None)
            out.append(witch.draw(p, **kw))
    return out
