"""Builds every boss-arena prop sprite into assets/art/sprites/arena_*/ (round 9). Strips that sprite.json no longer lists are removed (lib.prune).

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
        "frame and the only burst frame with the hazard read: the F3 rim outside an ale crown of four rounded points "
        "(about 60 px wide, the damage footprint) round the squashed cask; in frames 1 and 2 the crown rises and falls back "
        "(round 7: amber ale, F5 body, W6 lit top edge and crests, W5 floor rows, W4 outer lip, Ink line, no rim) while the "
        "staves fly as curved slats with a 1 px Ink line all round and iron hoop scraps at their ends, and the hoop "
        "(N6 with an N7 top inside its Ink) arcs up off the right (frame 2 at the top of its arc); frame 3 (round 7) is the slump, the crown "
        "sinking into four low humps over the spreading pool; frames 4 and 5 the held pool (round 8: a flat ellipse 44 x 5, rows 50 to 54, "
        "every end step 2 px; a W6 lit band over the middle 60% of its top, F5 body, W5 lowest row and ends, one 2 px N8 glint, "
        "an Ink line round it and an Ink underline on the floor row 55, so it never fuses with a warm lit floor lip) with "
        "the two middle staves lying on it 1 px proud of its top (their Ink line crossing the ale) in their own oak tones; "
        "the spray in burst 1 to 3 is 2 px drops and every crown line steps in 2 px runs; the hoop lower in frame 3, rolling on its rim in frame 4 and flat in frame 5; it holds frame 5. shadow is the creak tell on the floor (an ellipse 20 x 5 "
        "growing to 38 x 8 inside an Ink line: a 2 px F3 rim with an F4 inner row on its upper arc, an N5 fill "
        "with an N6 centre, and an F3 tick with an F4 core at each end, 6 px tall growing to 9): play it with creak, "
        "at the cask's x, under everything, and hold frame 3 until the cask lands."))
    i, c, b = shelf.anims()
    infos.append(write_sprite("arena_shelf", "prop_arena-shelf", (shelf.CW, shelf.CH), (0, 14), [
        ("idle", i, [200], True), ("creak", c, [250] * 6, False), ("break", b, [80] * 3 + [70, 70, 60, 60, 80, 100, 140], False)], "M",
        "anchor: the plank's top-left corner (platform convention, an exception to the hanging and floor props). "
        "The walking surface is row 14, x 0 to 159, a 2 px lit lip with no Ink, like the Act 1 plank tiles; "
        "collision is the 160 x 6 plank. The plank sits on two iron knee braces on wall plates (x 7 to 23 and 137 to "
        "153) with a fish plate under the centre joint. creak is one shot, 6 x 250 ms = the 1.5 s PHASE_SHIFT: the "
        "plank bows on a stepped curve, one crack at the joint, and it holds its last frame; break plays when the "
        "shift ends and is drawn in place: tween the whole sprite from the perch down to the floor while it plays. "
        "The joint snaps and the halves sag (frames 0 to 4), the brackets tear out; round 7: frame 5 each half snaps "
        "again, frame 6 the pieces mid-drop, frame 7 the impact (dust, light stock bouncing), frame 8 the settle, "
        "frame 9 the wreck at rest; the falling boards carry an Ink line from frame 0. The stock tips and tumbles but "
        "stays inside the cell (2 px clear of every edge from break frame 2). Frames 7 to 9 are the wreck pile the "
        "game lands on the floor: put cell row 61 (anchor y + 47) on the floor surface. The pile is oak planks darker than the shelf (a 1 px W4 top "
        "edge, a W3 row, a W2 body with one W3 grain row, a W1 underside, ragged broken ends, an Ink line, no lit lip); one "
        "keg lies on its side (hoops upright, head to the right), the other stands upright on the planks; bottle glints and "
        "the keg head are the pile's bright accents. In break frame 4 the steep halves keep a 1 px W5 top edge and a W2 "
        "underside. No collision from break "
        "frame 0). Break is 10 frames, 820 ms (round 6: 9 frames, 790 ms). Cell 160 x 64 (round 3 was 160 x 52) for the hinge room; the anchor is unchanged."))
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
        ("idle", i, [160] * 4, True), ("topple", t, [80, 80, 80, 70, 70, 60, 80, 60, 80, 70, 120], False)], "T",
        FLOOR + ". Cosmetic, blocks nothing. Round 6: the dry stone carries the cistern temperature (C3 and C2 shadows, "
        "N5 and N6 lights, C1 recesses); the tilted topple frames are re-lit from the top of the cell. A tall carved drum on a two-step plinth with a short "
        "stone stair and iron hand rail up its left side, the lectern and hymnal on top (72 x 84 with the stair; "
        "cell and anchor unchanged, the drum centred on the anchor, the stair to its left). idle loops 4 x 160 ms: "
        "a drip forms under each end of the cornice, falls and splashes (the two ends half a loop apart) while the "
        "moss sways 1 px. topple plays when P1 ends and holds its last frame: frames 0 and 1 crack the wet drum, "
        "2 to 4 tip it to the right, frame 5 is the contact (60 ms, the top at 45 degrees, its foot in the water, "
        "vertical spray 8 to 14 px tall either side), frame 6 is the break-up (round 7: one body, one seam: the lectern, "
        "desk and hymnal snap off along the top of the cornice and hinge further, spray up to 14 px), frame 7 (round 7, "
        "new) the mid-fall (the body half way down, the hymnal thrown clear), frame 8 the body down on its side and half "
        "sunk with the hymnal lying open on it and the spray broken into rounded drops, frame 9 sinking half way, frame 10 "
        "the wreck sunk (no fallen stone over 16 px above the floor, the open hymnal on it; the stair, its rail and the "
        "plinth stay standing; no water slab: the runtime water surface covers the sunk wreck). Topple is 11 frames, "
        "850 ms (round 6: 10 frames, 790 ms). Round 8: the lectern and the hymnal's gutter are cold drowned oak (N2 and N3 "
        "with a C1 line, no warm W pixels in the Act 2 basin); from frame 7 the lectern is an upturned wedge 24 x 15 (the desk "
        "3 px thick at one end and 7 px at the other, an N6 lit edge, the post standing up out of it) whose Ink line stands "
        "13 px over the floor in frames 8 to 10, so it breaks the phase 2 water line; past 45 degrees each flute keeps a C2 "
        "shadow line; the tilted mouldings sit flush with the drum; frame 5's 45 degree edges and spray step in 2 px runs. "
        "Round 9: the splash in frames 5 to 7 is a crown of tapering water spikes (T5 body, T6 crests and lit edges, T4 "
        "surface rows, Ink line) thrown up round the strike and leaning out, tallest in frame 6, broken into 2 x 2 drops in "
        "frame 7 that fall back in 8 to 10; the tipped drum's foot is a straight cut (one rigid piece, no ragged flute skirt) "
        "and frames 0 to 2 carry no loose flecks; the upturned lectern has a full-width N6 lit edge over a C4 wet face row; "
        "in the held wreck the hymnal lies at the left of the sunk body and the lectern beside it, so the cornice end stands "
        "5 px proud of the slab at the right, clear of both; every Ink line steps in 2 px runs (no 1 px diagonal steps)."))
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
        ("fall", f, [80, 80], True), ("burst", b, [60, 60, 60, 70, 70, 70, 80, 120], False)], "V",
        FLOOR + ". One stack of nine chips from the gallery to the pile. fall loops two in-flight frames of the nine chips, the "
        "second stretched 4 px along the drop (move it from the gallery to the marked spot). burst frame 0 (60 ms) is the contact "
        "frame and the damaging one, all nine chips; it and fall carry the F3 hazard rim, which on frame 0 also closes under the "
        "impact puff on the floor row. Frame 1 is the squash (the nine chips upright, 3 px shorter and 2 px wider each side; the "
        "puff in an Ink line). Round 9: the tower tips, then sheds, as one rigid body: frame 2 (new, 60 ms) is the tip onset, the "
        "upper six turned 8 degrees about the top right corner of the third chip with the top two lifting a further 6; frame 3 "
        "four chips turned 30 degrees as one block about that corner (bands parallel to the tilt, the block's underside a tone "
        "down) with two shed; frame 4 the last two at 56 degrees going over; frame 5 one chip hanging off the edge; frame 6 the "
        "landing; frame 7 holds the three-chip pile (Bone base, Gold middle, a Velvet top a tone up: V5 band and face, V6 lip) "
        "with the six shed chips round it, four lying face up, one flat, one on its rim. Every loose chip is an Ink-lined cluster "
        "at least 2 px each way. Burst is 8 frames, 590 ms (round 8: 7 frames, 530 ms)."))
    return infos


if __name__ == "__main__":
    for inf in build():
        print(inf["eid"], inf["cell"], inf["anchor"],
              {k: (len(v["frames"]), v["colours"], v["off_palette"], v["alpha_ok"]) for k, v in inf["anims"].items()})
