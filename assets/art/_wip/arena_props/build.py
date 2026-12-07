"""Builds every boss-arena prop sprite into assets/art/sprites/arena_*/ (round 4). Strips that sprite.json no longer lists are removed (lib.prune).

Run from anywhere: python3 build.py   (then evidence.py for the QA sheets)
"""
from __future__ import annotations

import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import write_sprite  # noqa: E402
import bell  # noqa: E402
import cask  # noqa: E402
import chips  # noqa: E402
import die  # noqa: E402
import pulpit  # noqa: E402
import shelf  # noqa: E402

HANG = "anchor: the hook point, top centre of the cell; place it on the ceiling mount"
FLOOR = "anchor: bottom centre of the cell; place it on the floor surface"


def build():
    infos = []
    idle, creak, spent, wait, rearm = cask.anims_hanging()
    infos.append(write_sprite("arena_cask", "prop_arena-cask", (cask.CW, cask.CH), (16, 0), [
        ("idle", idle, [160] * 4, True), ("creak", creak, [150] * 4, False), ("spent", spent, [200], False),
        ("rearm_wait", wait, [4000] * 4, False), ("rearm", rearm, [150] * 6, False)], "M",
        HANG + ". idle and creak rotate about the hook bowl (pixel 16, 11); the hook never moves and is always "
        "drawn behind the rope and cask. creak is one shot, 4 x 150 ms = warning_s 0.6, then swap to "
        "arena_cask_fall. After the drop, rearm_wait is stepped by the game, not by time: show frame "
        "floor(4 * elapsed / (rearm_s - 0.9)) (frame 0 is the frayed stub, the same picture as spent; frames 1 to 3 "
        "coil a fresh rope on the hook, one more turn each quarter); frame_ms 4000 is the 16 s wait at the default "
        "rearm_s 18 less the 0.9 s rearm. Then rearm plays once (the new cask comes down from the hook and "
        "settles) and idle resumes. A phase change skips straight to rearm. Strike spot: the brass band and "
        "cradle ropes at the cask's top."))
    fall, burst, shadow = cask.anims_fall()
    infos.append(write_sprite("arena_cask_fall", "prop_arena-cask-fall", (cask.FW, cask.FH), (40, 55), [
        ("fall", fall, [80, 80], True), ("burst", burst, [60, 70, 70, 70, 90, 140], False),
        ("shadow", shadow, [150] * 4, False)],
        "M",
        FLOOR + ". fall loops two in-flight frames (the second stretched 4 px along the drop) while the game moves it "
        "from the hang point to the floor; it carries the F3 hazard rim. burst: frame 0 is the 60 ms contact "
        "frame; frames 0 to 2 carry the hazard read (F3 rim, jagged crown, about 56 px wide, the damage "
        "footprint, the F3 rim round a low ale slosh); in frames 1 and 2 the staves fly as curved Ink-outlined slats with iron hoop scraps at their ends while the hoop arcs up off the right (frame 2 at the top of its arc); from frame 3 the ale lies in a 40 x 4 pool (W3 edge, W5 body, W6 foam) with the staves lying in it, the hoop lower in frame 3, rolling on its rim in frame 4 and flat in frame 5; it holds frame 5. shadow is the creak tell on the floor (an ellipse 20 x 5 "
        "growing to 38 x 8 inside an Ink line: a 2 px F3 rim with an F4 inner row on its upper arc, an N5 fill "
        "with an N6 centre, and an F3 tick with an F4 core at each end, 6 px tall growing to 9): play it with creak, "
        "at the cask's x, under everything, and hold frame 3 until the cask lands."))
    i, c, b = shelf.anims()
    infos.append(write_sprite("arena_shelf", "prop_arena-shelf", (shelf.CW, shelf.CH), (0, 14), [
        ("idle", i, [200], True), ("creak", c, [250] * 6, False), ("break", b, [80] * 3 + [70, 70, 70, 80, 100, 140], False)], "M",
        "anchor: the plank's top-left corner (platform convention, an exception to the hanging and floor props). "
        "The walking surface is row 14, x 0 to 159, a 2 px lit lip with no Ink, like the Act 1 plank tiles; "
        "collision is the 160 x 6 plank. The plank sits on two iron knee braces on wall plates (x 7 to 23 and 137 to "
        "153) with a fish plate under the centre joint. creak is one shot, 6 x 250 ms = the 1.5 s PHASE_SHIFT: the "
        "plank bows on a stepped curve, one crack at the joint, and it holds its last frame; break plays when the "
        "shift ends and is drawn in place: tween the whole sprite from the perch down to the floor while it plays. "
        "The joint snaps and the halves sag, the brackets tear out, each half snaps again and the pieces drop into "
        "a low wreck pile; the stock tips and tumbles but stays inside the cell (2 px clear of every edge from "
        "break frame 2). Frames 7 and 8 are the wreck pile the game lands on the floor: put cell row 61 (anchor "
        "y + 47) on the floor surface. The pile is dark N3 and N4 planks with an Ink line, no lit lip, the kegs on "
        "their sides with hoops. No collision from break "
        "frame 0). Cell 160 x 64 (round 3 was 160 x 52) for the hinge room; the anchor is unchanged."))
    i, t, r = bell.anims()
    infos.append(write_sprite("arena_bell", "prop_arena-bell", (bell.CW, bell.CH), (bell.PX, 0), [
        ("idle", i, [160] * 8, True), ("toll", t, [60] * 6, False), ("recharge", r, [4000] * 4, False)], "T",
        HANG + ". idle swings up to 1.6 degrees about the hook, 1 px steps at the lip, 8 frames. toll is 6 x 60 ms = 0.36 s, matching the 0.35 s ring; frame 2 is the strike flash. After toll, recharge is stepped by the game, not by time: "
        "show frame floor(4 * elapsed / rearm_s) (frame 0 is the dull spent bell; frames 1 and 2 relight it in "
        "bands from the lip up, a third and two thirds, with a T6 charge line at the top of the lit band and a "
        "ring drawing in; frame 3 is fully lit with the ring closed tight); frame_ms is rearm_s / 4 at the default "
        "16 s. On re-arm return to idle. Cell 84 x 70, anchor [42, 0] (round 3 was 72 x 60, [36, 0]): the toll "
        "and recharge rings keep 2 px clear of every cell edge."))
    i, t = pulpit.anims()
    infos.append(write_sprite("arena_pulpit", "prop_arena-pulpit", (pulpit.CW, pulpit.CH), (72, 95), [
        ("idle", i, [160] * 4, True), ("topple", t, [80] * 5 + [60, 80, 90, 120], False)], "T",
        FLOOR + ". Cosmetic, blocks nothing. Round 5 form: a tall carved drum on a two-step plinth with a short "
        "stone stair and iron hand rail up its left side, the lectern and hymnal on top (72 x 84 with the stair; "
        "cell and anchor unchanged, the drum centred on the anchor, the stair to its left). idle loops 4 x 160 ms: "
        "a drip forms under each end of the cornice, falls and splashes (the two ends half a loop apart) while the "
        "moss sways 1 px. topple plays when P1 ends and holds its last frame: frames 0 and 1 crack the wet drum, "
        "2 to 4 tip it to the right, frame 5 is the contact (60 ms, the top at 45 degrees, its foot in the water, "
        "vertical spray 8 to 14 px tall either side), frame 6 is the break-up (the drum snaps under the roundel and "
        "the cornice splits, three pieces apart, spray up to 14 px), frame 7 the pieces down and half sunk with the "
        "spray broken into rounded drops, frame 8 the wreck sunk (no fallen piece over 16 px above the floor; the "
        "stair, its rail and the plinth stay standing; no water slab: the runtime water surface covers the sunk wreck)."))
    i, h, c1, h2, c2, b, f = die.anims()
    infos.append(write_sprite("arena_die", "prop_arena-die", (die.CW, die.CH), (28, 47), [
        ("idle", i, [200], True), ("hit", h, [60] * 3, False), ("cracked1", c1, [200], True),
        ("hit2", h2, [60] * 3, False), ("cracked2", c2, [200], True), ("break", b, [70] * 6, False),
        ("form", f, [80] * 6, False)], "V",
        FLOOR + ". Hip-high, 32 px tall (rows 16 to 47, two tiles, per the GDD): a wide casino block set in a brass "
        "cradle, collision 32 x 32 (2 x 2 tiles) centred on the anchor. The loaded detail is the lead plug in a gold "
        "seal on the front face. The cradle stays when the die breaks; the shards rest on it and the floor. Hit 1: hit then cracked1. Hit 2: hit2 then cracked2. Hit 3 or a charge: break (holds "
        "rubble). Phase change: form, then idle."))
    f, b = chips.anims()
    infos.append(write_sprite("arena_chips", "prop_arena-chips", (chips.CW, chips.CH), (32, 55), [
        ("fall", f, [80, 80], True), ("burst", b, [60, 60, 70, 70, 70, 120], False)], "V",
        FLOOR + ". fall loops two in-flight frames, the second stretched 4 px along the drop (move it from the gallery to the marked spot). burst frame 0 "
        "(60 ms) is the contact frame and the damaging one; it and fall carry the F3 hazard rim. Frame 1 is the squash "
        "(the stack upright, 3 px shorter and 2 px wider each side) before the chips scatter; frames 2 to 4 keep a short stack that "
        "settles into a small pile, and the last frame holds the pile with the scattered chips lying flat round it."))
    return infos


if __name__ == "__main__":
    for inf in build():
        print(inf["eid"], inf["cell"], inf["anchor"],
              {k: (len(v["frames"]), v["colours"], v["off_palette"], v["alpha_ok"]) for k, v in inf["anims"].items()})
