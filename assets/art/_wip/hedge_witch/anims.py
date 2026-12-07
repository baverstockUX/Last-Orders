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
    """Round 3 (A W7, B 1): one key pose; on the breath in (frames 2 to 4)
    the shoulders and hood rise 1 px as a block (nothing above the chest
    is redrawn, so the hood does not boil); the cloak tail drifts back and
    returns and the front fold of the hem lifts 1 px, out of phase with the
    breath; the lantern settles 1 px down and back on frames 2 and 3, as a
    hinge would."""
    out = []
    breath = [0, -1, -1, -1, 0, 0]
    wind = [0.0, 1.3, 2.4, 3.0, 2.2, 1.0]
    flut = [0.0, 1.0, 2.1, 3.1, 4.2, 5.2]
    hem = [0.0, 0.0, 1.0, 1.0, 1.0, 0.0]
    lift = [0.0, 0.0, 1.0, 2.0, 2.0, 1.0]
    sway = [0, 0, -1, 0, 0, 1]
    drop = [0, 1, 1, 1, 0, 0]
    cut = 47
    for i in range(6):
        out.append((pose(hip=(HX, HY), head=(0, 0), staff=(73.0, 55.0, -90.0, 33.0),
                         hands=((57.5, 61.5), (73.0, 55.0)), swing=0, lantern_dx=sway[i], lantern_dy=drop[i],
                         flutter=flut[i], wind=wind[i], hood_wind=0.0, hood_flut=0.0, hood_lift=0.0,
                         hem_up=hem[i], skirt=hem[i] * 0.6, lift=lift[i], flut_amp=1.5,
                         shift_upper=(cut, breath[i], 71) if breath[i] else None), {}))
    return out


# Round 3 (A W2): the run as authored foot tracks. Ankle x per frame for
# one leg; the other leg runs 4 frames behind. Planted on frames 0 to 2 and
# travelling back 12 px a frame (150 px/s at 80 ms), toe-off on 3, then
# the swing forward. Stride (front contact to toe-off) is 30 px with the
# boot: toe at about x 78 on contact, heel at about x 48 at toe-off.
RUN_X = [74.0, 62.0, 50.0, 46.0, 53.0, 63.0, 71.0, 76.0]
RUN_LIFT = [0.0, 0.0, 0.0, 3.0, 8.0, 9.0, 5.0, 1.5]


def run():
    """Round 3 (A W2, B): a 30 px stride with the planted foot moving back
    12 px a frame; on the passing frames (1, 5) the hem splits at the
    front so the leading boot and shin show below it; the staff tip rises
    1 px on contact and drops 1 px on passing with the body bob; the
    lantern lags a frame (lag_lantern)."""
    out = []
    for i in range(8):
        ph = i / 8 * 2 * math.pi
        feet = []
        for k in (0, 1):
            j = (i + (4 if k == 0 else 0)) % 8
            feet.append((RUN_X[j], GROUND, RUN_LIFT[j]))
        # contact (0, 4) low, passing (1, 5) and push-off high
        bob = {0: 1, 1: -1, 2: -1, 3: 0, 4: 1, 5: -1, 6: -1, 7: 0}[i]
        hip = (HX + 1.0, HY + 2.0 + bob)
        arm_x = 4.0 * math.cos(ph)
        gx = 72.0 + 1.6 * math.sin(ph)
        # tip up on contact, down on passing: the grip moves against the bob
        gy = 55.0 + bob - 2.0 * bob
        passing = i in (1, 5)
        out.append((pose(hip=hip, lean=13.0 + 1.5 * math.sin(ph), feet=tuple(feet), knee=1.0,
                         staff=(gx, gy, -35.0 + 3.0 * math.cos(ph), 26.0), staff_len=50.0,
                         hands=((57.0 - arm_x, 60.0 + bob), (gx, gy)), swing=-14 + round(5 * math.sin(ph)),
                         wind=6.0 + 1.0 * math.sin(2 * ph), flutter=ph * 2, lift=1.0,
                         hem_up=6.0 if passing else 3.5, hem_split=passing), {}))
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
    """Round 3 (B 4): the cloak tail and the hood point flap between an up
    and a down beat (4 to 5 px at the tips), the hem rises with the up
    beat, and the lantern lifts 1 px against the fall on the up beat."""
    return [
        (pose(hip=(HX, HY), lean=2, feet=((57, GROUND - 1, 1), (66, GROUND, 0)), staff=(71, 52, -68, 27),
              hands=((53, 50), (71, 52)), swing=10, wind=4, lift=1.0, flutter=0.0, flut_amp=1.4,
              hood_wind=2.0, hood_lift=0.0, hood_flut=-1.0), {}),
        (pose(hip=(HX, HY), lean=2, feet=((57, GROUND - 1, 1), (66, GROUND, 0)), staff=(71, 52, -68, 27),
              hands=((53, 49), (71, 52)), swing=18, wind=9, lift=6.0, flutter=2.8, flut_amp=1.4,
              hood_wind=4.5, hood_lift=7.0, hood_flut=1.4, lantern_dy=-1.0), {}),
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
        cy_ = cy + info.get("dy", 0.0)
        outer = c.ellipse(cx, cy_, r, r * 0.35)
        inner = c.ellipse(cx, cy_ - 0.3, r - 1.6, r * 0.35 - 0.9)
        ring = outer & ~inner
        return [(ring, "W6"), (ring & (c.X > cx - r * 0.55) & (c.X < cx + r * 0.55) & (c.Y < cy_), "N8")]
    return fx


def double_jump():
    return [
        (pose(hip=(HX, HY), lean=20, feet=((60, 70, 0), (67, 69, 0)), staff=(71, 50, -50, 26),
              hands=((55, 52), (71, 50)), swing=-25, wind=3, lift=-5, flutter=0.5), dict(effects=_puff(7, 72.5))),
        # round 3 (A W9): the tuck. Knees 4 px higher than round 2 on
        # frames 1 and 2, the hem lifted with them
        (pose(hip=(HX, HY), lean=24, feet=((60, 65, 0), (68, 64, 0)), knee=1.0, staff=(71, 49, -45, 26),
              hands=((55, 51), (71, 49)), swing=-30, wind=4, lift=-2, hem_up=4.0, flutter=1.5),
         dict(effects=_puff(10, 73.0))),
        (pose(hip=(HX, HY), lean=12, feet=((58, 69, 0), (67, 67, 0)), staff=(71, 50, -60, 27),
              hands=((56, 54), (71, 50)), swing=-12, wind=3, lift=0, hem_up=3.0, flutter=2.5), {}),
        (pose(hip=(HX, HY), lean=6, feet=((57, 77, 0), (65, 76, 0)), staff=(71, 51, -66, 27),
              hands=((55, 55), (71, 51)), swing=0, wind=2, lift=1, flutter=3.5), {}),
    ]


def air_dash():
    return [
        (pose(hip=(HX, HY + 2), lean=40, feet=((52, 76, 0), (60, 78, 0)), staff=(76, 54, -12, 30),
              hands=((70, 57), (76, 54)), two_hand=True, back_grip=8, swing=-35, wind=10, lift=-1, flutter=0.0), {}),
        (pose(hip=(HX, HY + 4), lean=58, feet=((46, 72, 0), (53, 76, 0)), staff=(80, 58, -4, 30),
              hands=((72, 60), (80, 58)), two_hand=True, back_grip=8, swing=-70, swing_fix=True, wind=14, lift=-2, flutter=1.5), {}),
        (pose(hip=(HX, HY + 2), lean=34, feet=((52, 76, 0), (61, 78, 0)), staff=(76, 54, -20, 29),
              hands=((70, 57), (76, 54)), two_hand=True, back_grip=8, swing=-25, wind=9, lift=-1, flutter=3.0), {}),
    ]


def roll():
    out = []
    # dive
    out.append((pose(hip=(HX, HY + 8), lean=45, feet=((52, GROUND, 0), (64, GROUND, 0)), staff=(76, 66, -8, 30),
                     hands=((70, 66), (76, 66)), two_hand=True, swing=-30, wind=6, lift=-1), {}))
    # round 2 (A 6, B 10): the staff turns 45 degrees a frame with the ball;
    # the lantern trails the turn
    for k, (th, cd, sw) in enumerate(((10, 180, 20), (100, 225, 35), (190, 270, 30), (280, 315, -10))):
        out.append(("ball", dict(theta=th, crook_dir=cd, swing=sw, flutter=k * 1.3, show_face=(k in (0, 3)))))
    out.append((pose(hip=(HX, HY + 7), lean=24, feet=((55, GROUND, 0), (69, GROUND, 0)), staff=(74, 62, -40, 27),
                     hands=((60, 64), (74, 62)), swing=-8, wind=3, lift=-1, flutter=4.0), {}))
    return out


def _sm(cen, ro, ri, a0, a1):
    return dict(smear_spec=(cen, ro, ri, a0, a1))


def attack_1():
    """Overhead-forward swing: crook from behind the shoulder down in front.
    Round 3 (B 3): the body commits. Frame 0 turns the shoulders and hood
    back (lean -14, head back 2 px); the smear frame drops the hips 2 px and
    leans the torso into the swing; the cloak swings forward on frame 2
    (forward wind) and settles back on frame 3."""
    return [
        (pose(hip=(HX - 2, HY + 1), lean=-14, head=(-2, 0), head_ang=-10, feet=((55, GROUND, 0), (68, GROUND, 0)),
              staff=(57, 46, -140, 26), hands=((55, 49), (57, 46)), two_hand=True, back_grip=7, elbow=(1, 1), swing=-20,
              wind=2, lift=0, flutter=0.5), {}),
        (pose(hip=(HX + 3, HY + 5), lean=22, feet=((55, GROUND, 0), (73, GROUND, 0)), staff=(75, 56, 12, 26),
              hands=((72, 57), (75, 56)), two_hand=True, back_grip=7, swing=55, wind=6, lift=0, flutter=1.5),
         _sm((65, 52), 31, 25, 235, 20)),
        (pose(hip=(HX + 3, HY + 4), lean=18, feet=((55, GROUND, 0), (73, GROUND, 0)), staff=(75, 59, 22, 25),
              hands=((71, 59), (75, 59)), two_hand=True, back_grip=7, swing=30, wind=-2.5, hood_wind=1.0, lift=1,
              flutter=2.5, flut_amp=1.4), {}),
        (pose(hip=(HX, HY + 1), lean=8, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(72, 54, -55, 26),
              hands=((60, 60), (72, 54)), swing=8, wind=1.5, lift=0, flutter=3.5), {}),
    ]


def attack_2():
    """Rising swing (the opposite arc): crook from low behind up in front."""
    return [
        (pose(hip=(HX - 1, HY + 3), lean=18, feet=((55, GROUND, 0), (68, GROUND, 0)), staff=(64, 60, 165, 24),
              hands=((60, 61), (64, 60)), two_hand=True, back_grip=7, swing=10, wind=1, lift=-1, flutter=0.5), {}),
        (pose(hip=(HX + 2, HY + 2), lean=8, feet=((55, GROUND, 0), (71, GROUND, 0)), staff=(73, 52, -40, 26),
              hands=((68, 56), (73, 52)), two_hand=True, back_grip=7, swing=-45, wind=6, lift=1, flutter=1.5),
         _sm((64, 50), 32, 26, 330, 62)),
        (pose(hip=(HX + 1, HY + 1), lean=2, feet=((55, GROUND, 0), (71, GROUND, 0)), staff=(71, 46, -70, 26),
              hands=((66, 51), (71, 46)), two_hand=True, back_grip=7, swing=-25, wind=2, lift=1, flutter=2.5), {}),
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
        # round 3 (B 2): a true wind-back. The staff is drawn in until the
        # crook and lantern sit at her chest, the butt trailing behind; the
        # hips are 6 px back over the back foot, the torso leans back and the
        # hood drops 1 px
        (pose(hip=(HX - 6, HY + 2), lean=-14, head=(0, 1), head_ang=-6,
              feet=((50, GROUND, 0), (65, GROUND, 0)), staff=(53, 59, -9, 15),
              hands=((46, 60), (53, 59)), two_hand=True, back_grip=7, swing=12, wind=-1, lift=0, flutter=0.5), {}),
        # the lunge covers 11 px at the hip and 36 px at the crook
        (pose(hip=(HX + 5, HY + 4), lean=26, feet=((50, GROUND, 0), (80, GROUND, 0)), staff=(88, 55, -2, 31),
              hands=((80, 56), (88, 55)), two_hand=True, back_grip=8, swing=-45, wind=7, lift=-1, flutter=1.5),
         dict(effects=_thrust_streak)),
        # the snap: the staff comes back 4 px, the lantern swings down and back
        (pose(hip=(HX + 4, HY + 4), lean=22, feet=((50, GROUND, 0), (80, GROUND, 0)), staff=(84, 56, -5, 31),
              hands=((76, 57), (84, 56)), two_hand=True, back_grip=8, swing=-5, wind=4, lift=0, flutter=2.5), {}),
        (pose(hip=(HX + 2, HY + 2), lean=12, feet=((52, GROUND, 0), (74, GROUND, 0)), staff=(78, 55, -20, 29),
              hands=((70, 57), (78, 55)), two_hand=True, back_grip=8, swing=10, wind=2, lift=0, flutter=3.5), {}),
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
        (pose(hip=(HX - 1, HY + 1), lean=-4, feet=((55, GROUND, 0), (68, GROUND, 0)), staff=(73, 51, -93, 31),
              hands=((70, 58), (73, 51)), elbow=(1, 1), swing=-8, wind=1, lift=0, flutter=1.0, **th), {}),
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
        # round 2 (A 9): 2 px of anticipation, knees bent and the staff dipped
        (pose(hip=(HX - 1, HY + 3), lean=2, feet=((56, GROUND, 0), (68, GROUND, 0)), staff=(71, 50, -80, 28),
              hands=((63, 57), (71, 50)), swing=-6, wind=0.5, lift=0, glow=1, flutter=0.5), {}),
        (pose(hip=(HX, HY + 1), lean=6, feet=((56, GROUND, 0), (69, GROUND, 0)), staff=(75, 44, -62, 29),
              hands=((60, 55), (75, 44)), swing=-12, wind=1.5, lift=0, glow=2, flutter=1.5), {}),
        # heels lift as the light peaks
        (pose(hip=(HX, HY), lean=6, feet=((56, GROUND, 1), (69, GROUND, 1)), staff=(75, 43, -62, 29),
              hands=((60, 54), (75, 43)), swing=-4, wind=1.0, lift=0, glow=3, flutter=2.5), {}),
    ]


def hurt():
    return [
        (pose(hip=(HX - 2, HY + 1), lean=-14, head=(-1, 0), feet=((55, GROUND, 0), (67, GROUND, 1)), staff=(70, 54, -98, 27),
              hands=((54, 58), (70, 54)), swing=-25, wind=-2, lift=1, flutter=0.5), dict(flash=True)),
        # round 2 (A 7, B 12): a real recoil, 4 px back with the head thrown
        # back, then a crouch 5 px lower
        # round 3 (A W3): back on model. The lantern hangs from the hook as
        # in idle and swings 2 px forward with the knock-back (fixed, not
        # lagged back into the staff); the head tips 8 degrees, not 20, so
        # the face stays the idle profile; the hood keeps its curl
        (pose(hip=(HX - 6, HY + 1), lean=-20, head_ang=-8, head=(-1, -1), feet=((51, GROUND, 0), (63, GROUND, 2)),
              staff=(67, 54, -98, 27), hands=((49, 57), (67, 54)), swing=16, swing_fix=True, wind=1, hood_wind=1.5,
              lift=1, flutter=1.0), {}),
        (pose(hip=(HX - 5, HY + 5), lean=6, feet=((50, GROUND, 0), (65, GROUND, 0)), staff=(71, 59, -90, 27),
              hands=((53, 64), (71, 59)), swing=10, swing_fix=True, wind=0.5, hood_wind=1.0, lift=-1, flutter=1.6), {}),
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
    out.append(("lying", dict(stage=0, lit=True)))
    out.append(("lying", dict(stage=1, lit="low")))
    out.append(("lying", dict(stage=2, lit=False)))
    return out


def _top(p):
    gx, gy, ang, s_top = p["staff"]
    a = math.radians(ang)
    return gx + math.cos(a) * s_top, gy + math.sin(a) * s_top


def lag_lantern(entries, loop):
    """Round 2 (A 4, B 4): the lantern hangs on a hinge, so it lags the
    staff tip by a frame or two (her equivalent of the Newcomer's scarf).
    Each frame's swing blends the authored swing of the frame before with
    its own and adds a trail opposite the tip's motion since that frame."""
    idx = [i for i, (p, kw) in enumerate(entries) if isinstance(p, dict) and not p.get("lantern_at")
           and not p.get("swing_fix")]
    if len(idx) < 2:
        return entries
    auth = {i: entries[i][0]["swing"] for i in idx}
    tops = {i: _top(entries[i][0]) for i in idx}
    out = list(entries)
    for n, i in enumerate(idx):
        j = idx[n - 1] if (n > 0 or loop) else i
        vx = tops[i][0] - tops[j][0]
        sw = 0.5 * auth[j] + 0.5 * auth[i] - 1.6 * vx
        p = dict(entries[i][0])
        p["swing"] = max(-65.0, min(65.0, sw))
        out[i] = (p, entries[i][1])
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


def shift_pose(p, dy):
    """Moves every absolute point of a pose dy px vertically."""
    q = dict(p)
    q["hip"] = (p["hip"][0], p["hip"][1] + dy)
    q["piv"] = (p["piv"][0], p["piv"][1] + dy)
    q["feet"] = tuple((x, y + dy, l) for x, y, l in p["feet"])
    q["hands"] = tuple((x, y + dy) for x, y in p["hands"])
    gx, gy, ang, st = p["staff"]
    q["staff"] = (gx, gy + dy, ang, st)
    q["dy"] = p.get("dy", 0.0) + dy
    return q


def render_all(name):
    """Renders one animation; airborne ones are drawn unclipped."""
    import witch
    out = []
    entries = ALL[name]()
    if name != "idle":
        entries = lag_lantern(entries, TIMING[name][1])
    for p, kw in entries:
        if p == "ball":
            out.append(witch.draw_ball(**kw))
        elif p == "lying":
            out.append(witch.draw_lying(**kw))
        else:
            kw = dict(kw)
            if name in AIRBORNE:
                kw.setdefault("floor", None)
                # round 3 (A W1): drawn 8 px higher so no cloak hem is cut
                # by the canvas edge before build.to_floor sets it down;
                # the outline then closes under the lowest pixel
                p = shift_pose(dict(p, staff_len=50.0), -8.0)
            out.append(witch.draw(p, **kw))
    return out
