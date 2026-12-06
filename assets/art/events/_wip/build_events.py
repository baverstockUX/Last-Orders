#!/usr/bin/env python3
"""Builds the event vignettes (256 x 192), as inputs to the round 3 passes
(r3/base/<event_id>.png; r3_plates.py writes the shipped plates).

Sources: gpt-image-2.5-sunburst generations on ElevenLabs flow
0UyvxoXSk6WfiZa7FTRM (16:9, 1024 x 576 preview), saved in raw/ with the
generation id in the name (generations.log is round 1, generations_r2.log
round 2). Prompts: prompts/style_block.txt + the event's subject file + the
act file + prompts/negatives.txt (prompts/mkprompt.sh prints one); round 2
prompts and edit prompts are in prompts/r2/.
Every plate is a 768 x 576 crop of its source (an exact 3:1 downscale) run
through vigpix.build with its act's material preset, then the round 2 post
passes (plate_passes.py, plate_fixes.py): the act pass, the plate's hand
fixes, the 2 x 2 checker flatten and an orphan sweep. Round 2 dropped the
baked edge rings (critics: a stepped vignette breaks bible 4.6 rule 5); the
event page darkens the plate edges at run time instead (EventPlate).

- act1 (cellars): stone on Neutrals, wood and skin on Oak with Ink below,
  mould on Cellar Mould (M); lights only from the flame boxes. Post pass:
  mould streaks and cool shadows away from the light (bible 4.4).
- act2 (cistern): stone on Ink plus Stone-and-night (C), verdigris and water
  on Drowned Teal (T), wood on dark Oak; no lights (bible 4.4).
- act3 (vault): cloth on Neutrals up to Bone N7, velvet on Velvet (V), gilt
  on Oak plus Gold with a Straw top; ivory on N5 to N7. No Candle N8 and no
  Spark on gilt, so Gold, Spark and Candle never meet outside the d20.
- ember (Ember Wedding in the cellars, a Tale intrusion): Neutrals, Oak, fire
  on Hearthlight (4.2 allows H in Ember Wedding rooms).
- act2l, act2p and act2pl: act2 plus a loot gold (coins, a gilt casket, gilt
  page edges; bible 4.4 lets loot keep its warmth) and/or paper on Neutrals.
- ember2 (the groom's toast, an Ember Wedding intrusion into the cistern):
  act2 stone and water with fire on the master Ember ramp (F), not
  Hearthlight, so the plate keeps to one accent ramp (T).
- any (events of every act): master palette only, warm candle; post pass
  takes the wall beyond the candle pool to neutral dark.

Usage: python3 build_events.py [event_id ...]   (no ids: build all)
"""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import plate_passes as pp  # noqa: E402
import vigpix as v  # noqa: E402

# Round 3: this script now writes the pass inputs (r3/base/<event_id>.png);
# r3_plates.py finishes them and writes the shipped plates under their art
# bible 8.4 names. Rounds 1 and 2 wrote assets/art/events/<event_id>.png.
OUT = os.path.join(HERE, "r3", "base")
RAW = os.path.join(HERE, "raw")
R = v.RAMPS
N = R["N"].split()
INKW = ["0E0A12"] + R["W"].split()
LOOT = ["3A1F1A", "85502F", "B07444", "F7A13B", "FFE27A"]
FLAME = R["F"].split()[:4]
# Cellar Mould where the source painted olive damp (Lab hue 85 to 150, a
# little chroma), checked before Oak so the olive drips are not read as wood.
MOULD = R["M"].split()[:5]
MOULD_RULE = (85, 150, 6, 999, -1, 75)
# Carpets, banners and seals: Wine and Blood only, so Ember red F3 keeps its
# meaning (bible 4.3: hostile tells).
WINE_BLOOD = ["1C1622", "4A1420", "7A1F2B"]


def act1_mats(warm_c=9, red=False, red_ramp=None):
    """Act 1 materials. warm_c: the chroma a pixel needs to read as Oak, so
    grey rats and dusty cloth stay on Neutrals; red: banners, capes and wax
    seals keep the master palette's Flame reds (red_ramp narrows them, for
    example to Wine and Blood so Ember red F3 stays a hostile tell)."""
    m = [("stone", N, None)]
    if red:
        m.append(("red", red_ramp or FLAME, (5, 45, 32)))
    return m + [("mould", MOULD, MOULD_RULE), ("warm", INKW, (25, 95, warm_c))]


def act1_glass_mats(warm_c=9):
    """Act 1 with dark bottle glass on Moss (L1, L2) for the wine bays."""
    return [("stone", N, None), ("glass", ["0E0A12"] + R["L"].split()[:2], (150, 200, 6, 999, -1, 40)),
            ("mould", MOULD, MOULD_RULE), ("warm", INKW, (25, 95, warm_c))]


def boxed_rule(boxes, h0, h1, c0, c1=999.0):
    """A material rule (for vigpix.classify) that matches a Lab hue range and
    chroma only inside plate-pixel boxes, for one figure's local colour."""
    def rule(lab, chroma, hue):
        inb = np.zeros(lab.shape[:2], bool)
        for (x0, y0, x1, y1) in boxes:
            inb[y0:y1, x0:x1] = True
        return inb & (hue >= h0) & (hue <= h1) & (chroma >= c0) & (chroma <= c1)
    return rule


def act1_coat_mats(boxes, warm_c=9):
    """Act 1 with one figure's coat on Stone and night (C, master palette),
    so the rat-catcher no longer shares the hams' oak (critic fix)."""
    return [("stone", N, None), ("coat", ["0E0A12"] + R["C"].split()[:4], boxed_rule(boxes, 255, 300, 12)),
            ("mould", MOULD, MOULD_RULE), ("warm", INKW, (25, 95, warm_c))]


def act3_mats(paper_c=30):
    """Act 3 materials. paper_c: how warm ivory (deeds, bone tokens) may get
    and still read as paper rather than gold. No Candle N8 anywhere and the
    gilt tops out at Straw W6, not Spark (critics: the Gold, Spark and Candle
    trio belongs to the d20's natural 20)."""
    return [("cloth", N[:7], None), ("paper", N[4:7], (40, 115, 3, paper_c, 70, 101)),
            ("velvet", R["V"].split()[:5], (300, 48, 14)),
            ("gold", ["3A1F1A", "5C3324", "85502F", "B07444", "F7A13B", "F2CF8C"], (48, 110, 26, 999, 0, 90))]


def _paper_rule(lab, chroma, hue):
    """Act 2 paper: warm ivory, or any near-grey that is not dark (the
    cistern's cool stone always carries some blue)."""
    warm = (hue >= 35) & (hue <= 120) & (chroma >= 3) & (chroma <= 60) & (lab[..., 0] >= 35)
    return warm | ((chroma < 8) & (lab[..., 0] >= 40))


# A spectral figure (the forged chit's clerk): pale blue-grey on Steel,
# Deep to Ice, kept apart from the Neutral cloth by its cool hue.
# The near-white shirt sleeves have almost no chroma, so inside the figure's
# box any pale, nearly grey pixel joins the ghost as well.
def _ghost_rule(lab, chroma, hue):
    cool = (hue >= 200) & (hue <= 290) & (chroma >= 2.5) & (lab[..., 0] >= 35)
    pale = (chroma < 6) & (lab[..., 0] >= 50)
    fig = np.zeros(pale.shape, bool)
    fig[40:112, 60:240] = True
    return cool | (pale & fig)


GHOST = ("ghost", ["142033", "1F3550", "2F5470", "4C7F94", "7FB3B8", "C2E3DC"], _ghost_rule)


# Fire on the master Ember ramp (Dark oak, Oak, Flame, Gold, Spark).
FIRE_F = ["5C3324", "85502F", "E0602F", "F7A13B", "FFE27A"]
ACT3_LIGHTS = ["E0602F", "F7A13B", "FFE27A", "F2CF8C"]
PRESETS = {
    "act1": dict(ramps=("N", "W", "M", "F"), materials=act1_mats()),
    "act2": dict(ramps=("C", "T", "W"), light_boxes=None, materials=[
        ("stone", ["0E0A12"] + R["C"].split(), None), ("teal", R["T"].split(), (150, 232, 7)),
        ("wood", INKW[:5], (20, 95, 8))]),
    "act2l": dict(ramps=("C", "T", "W", "F"), light_boxes=None, materials=[
        ("stone", ["0E0A12"] + R["C"].split(), None), ("loot", LOOT, (60, 105, 22, 999, 40, 101)),
        ("teal", R["T"].split(), (150, 232, 7)), ("wood", INKW[:5], (20, 95, 8))]),
    "act2p": dict(ramps=("C", "T", "W", "N"), light_boxes=None, materials=[
        ("stone", ["0E0A12"] + R["C"].split(), None), ("paper", N[2:], _paper_rule),
        ("teal", R["T"].split(), (150, 232, 7)), ("wood", INKW[:5], (20, 95, 8))]),
    "act2pl": dict(ramps=("C", "T", "W", "N", "F"), light_boxes=None, materials=[
        ("stone", ["0E0A12"] + R["C"].split(), None), ("loot", LOOT, (60, 105, 30, 999, 40, 101)),
        ("paper", N[2:7], _paper_rule), ("teal", R["T"].split(), (150, 232, 7)), ("wood", INKW[:5], (20, 95, 8))]),
    "act3": dict(ramps=("N", "V", "F"), light_hex=ACT3_LIGHTS, materials=act3_mats()),
    "ember": dict(ramps=("N", "W", "H"), light_hex=["E07B23", "FFB54D", "FFE8B0", "F4EDE1"], materials=[
        ("stone", N, None), ("fire", R["H"].split(), (40, 80, 45)), ("warm", INKW, (20, 95, 9))]),
    "ember2": dict(ramps=("C", "T", "W", "F"), light_hex=["E0602F", "F7A13B", "FFE27A"], materials=[
        ("stone", ["0E0A12"] + R["C"].split(), None), ("fire", FIRE_F, (40, 80, 45)),
        ("teal", R["T"].split(), (150, 232, 7)), ("wood", INKW[:5], (20, 95, 8))]),
    "any": dict(ramps=("N", "W"), materials=[("stone", N, None), ("warm", INKW, (20, 100, 9))]),
}
# Which act pass each preset gets after the build (plate_passes.py).
ACT_PASS = {"act1": "act1", "act3": "act3", "any": "any"}
# event id: (raw file, preset, overrides). Light boxes are in crop pixels
# (the 768 x 576 crop), detail boxes in plate pixels (256 x 192).
EVENTS = {
    # Act 1, the cellars
    "a1_leaking_cask": ("a1_leaking_cask_v2_6IXC.jpg", "act1", dict(
        light_boxes=[(150, 75, 200, 150)])),
    "a1_rat_dice": ("a1_rat_dice_v2_v4dh.jpg", "act1", dict(
        materials=act1_mats(16),
        light_boxes=[(250, 200, 295, 262)],
        detail_boxes=[(58, 68, 80, 90), (110, 72, 136, 94), (149, 52, 173, 74), (169, 82, 193, 102),
                      (100, 100, 162, 124)])),
    "a1_strongbox": ("a1_strongbox_v2_UDi9.jpg", "act1", dict(
        light_boxes=[(655, 125, 705, 200)], detail_boxes=[(146, 88, 172, 122)])),
    "a1_ratcatcher": ("a1_ratcatcher_r2_XpnZ.jpg", "act1", dict(
        materials=act1_coat_mats([(100, 55, 150, 160)]),
        light_boxes=[(215, 75, 258, 140)], light_hex=["E0602F", "F7A13B"],
        detail_boxes=[(106, 96, 142, 136), (168, 136, 218, 168), (120, 20, 150, 40)])),
    "a1_candle_shrine": ("a1_candle_shrine_v2_wvGD.jpg", "act1", dict(
        light_boxes=[(278, 68, 312, 126), (368, 2, 408, 72), (472, 72, 508, 132)],
        detail_boxes=[(112, 82, 144, 134)])),
    # Act 2, the cistern (no warm light; loot may keep its gold)
    "a2_reliquary": ("a2_reliquary_v2_tpdH.jpg", "act2l", dict(
        detail_boxes=[(140, 18, 168, 58), (52, 110, 115, 160)])),
    "a2_audition": ("a2_audition_v2_QQey.jpg", "act2", dict(
        detail_boxes=[(36, 56, 58, 88), (76, 56, 98, 88), (115, 52, 138, 88), (160, 56, 182, 88),
                      (200, 56, 224, 90)])),
    "a2_drain_voice": ("a2_drain_voice_v2_wHby.jpg", "act2l", dict(
        detail_boxes=[(164, 52, 194, 70), (122, 90, 156, 112), (100, 140, 150, 165)])),
    "a2_ledger": ("a2_ledger_r2_OTjf.jpg", "act2pl", dict(
        detail_boxes=[(98, 64, 256, 120), (44, 140, 96, 168)])),
    "a2_bell_chamber": ("a2_bell_chamber_r2_Pnpw.jpg", "act2", dict(detail_boxes=[(0, 148, 60, 172)])),
    # Act 3, the vault
    "a3_faceless_dealer": ("a3_faceless_dealer_v2_Sklh.jpg", "act3", dict(
        span=(0, 0.95), light_boxes=[(242, 0, 532, 75), (10, 38, 50, 58), (720, 38, 760, 58)],
        detail_boxes=[(102, 103, 156, 127), (118, 32, 140, 64), (80, 130, 166, 154)])),
    # round 3: a fresh generation (prompts/r3/full_a3_forged_chit.txt) with
    # no chandelier and the clerk's head on his arm, quill in hand (critic A
    # 7, critic B 5); the ghost gets its own Steel material, the desk lamp
    # is the one light. Round 2 used a3_forged_chit_v2_CwVN.jpg.
    "a3_forged_chit": ("a3_forged_chit_r3_i2Vv.jpg", "act3", dict(
        crop=(80, 0, 848, 576), materials=act3_mats(48)[:1] + [GHOST] + act3_mats(48)[1:],
        light_boxes=[(100, 225, 160, 275)],
        detail_boxes=[(160, 50, 216, 100), (62, 84, 100, 124), (176, 114, 196, 136)])),
    "a3_smiths_mark": ("a3_smiths_mark_r2_FOg2.jpg", "act3", dict(
        light_boxes=[(290, 0, 475, 100), (305, 150, 335, 215), (420, 150, 450, 215)],
        detail_boxes=[(44, 86, 62, 108), (146, 122, 166, 146), (206, 92, 226, 114)])),
    "a3_ysolde_token": ("a3_ysolde_token_v2_ua7v.jpg", "act3", dict(
        materials=act3_mats(48),
        light_boxes=[(308, 0, 468, 96)], detail_boxes=[(110, 104, 152, 150)])),
    # any act
    "any_lost_verse": ("any_lost_verse_v2_BpVJ.jpg", "any", dict(
        # cropped in (672 x 504, 2.625:1) so the dead shadow under the shelf
        # shrinks (critic B)
        crop=(160, 0, 832, 504), pre=pp.pool_falloff(148, 89, 137, 91),
        light_boxes=[(466, 62, 520, 168)], detail_boxes=[(79, 89, 162, 151)])),
    "quiet_corner": ("quiet_corner_v2_aKqz.jpg", "any", dict(
        pre=pp.pool_falloff(165, 100, 125, 70),
        light_boxes=[(608, 262, 638, 328)], detail_boxes=[(70, 92, 140, 128)])),
    # Tales
    "brewer_barrels": ("brewer_barrels_v1_sDUP.jpg", "act1", dict(
        gamma=1.15, span=(0, 0.92), light_boxes=[(455, 70, 520, 160)],
        detail_boxes=[(100, 18, 148, 60), (64, 30, 98, 62), (4, 130, 44, 170), (70, 150, 110, 185),
                      (180, 150, 225, 190)])),
    "rat_court_audience": ("rat_court_audience_v2_vnW7.jpg", "act1", dict(
        materials=act1_mats(16, red=True, red_ramp=WINE_BLOOD),
        light_boxes=[(452, 32, 478, 78), (488, 88, 512, 136)], detail_boxes=[(112, 22, 146, 48)])),
    "collectors_notice": ("collectors_notice_v2_BtSj.jpg", "act1", dict(
        materials=act1_mats(red=True, red_ramp=WINE_BLOOD),
        light_boxes=[(598, 232, 642, 298)], detail_boxes=[(100, 105, 132, 145)])),
    "edrics_cellar": ("edrics_cellar_r2_97el.jpg", "act1", dict(
        materials=act1_glass_mats(), light_boxes=[(150, 385, 220, 500)],
        detail_boxes=[(118, 12, 152, 40)])),
    "song_drowned_hymn": ("song_drowned_hymn_v2_fNui.jpg", "act2", dict(
        detail_boxes=[(4, 64, 252, 92)])),
    "smiths_mark": ("smiths_mark_r2_qj5k.jpg", "act2", dict(detail_boxes=[(50, 60, 192, 92)])),
    "brides_ring": ("brides_ring_r2_HDlQ.jpg", "ember", dict(
        materials=[("stone", N, None), ("fire", R["H"].split(), (40, 80, 45)), ("warm", INKW, (20, 95, 18))],
        light_boxes=[(590, 95, 710, 215)],
        detail_boxes=[(102, 38, 132, 72), (128, 86, 204, 104)])),
    "grooms_toast": ("grooms_toast_r2_vfC0.jpg", "ember2", dict(
        light_boxes=[(232, 5, 292, 75)], detail_boxes=[(112, 38, 146, 76), (76, 2, 98, 40)])),
    "dealers_table": ("dealers_table_r2_FVlF.jpg", "act3", dict(
        materials=act3_mats(60), light_boxes=[(180, 310, 225, 400)],
        detail_boxes=[(78, 132, 180, 150), (124, 42, 140, 60), (104, 66, 146, 86)])),
    "deed_room": ("deed_room_v2_MT5e.jpg", "act3", dict(
        materials=act3_mats(48),
        light_boxes=[(272, 28, 492, 156)], detail_boxes=[(70, 72, 190, 120)])),
}


def lights_of(eid):
    """Flame points of a plate as [[x, y, r], ...] in plate pixels: the centre
    of each flame's pixels on the source and a glow radius of 1.6 x its larger
    side, kept between 8 and 36 (measure_lights.py prints these for
    data/balance/ui.json ui.events.plate_lights)."""
    from scipy import ndimage
    raw, preset, over = EVENTS[eid]
    kw = dict(PRESETS[preset])
    kw.update(over)
    boxes = kw.get("light_boxes")
    if not boxes:
        return []
    src, _ = v.load_square(os.path.join(RAW, raw), kw.get("crop", (128, 0, 896, 576)), 1)
    m = v.flame_mask(src, boxes, kw.get("light_rule"))
    lab, n = ndimage.label(ndimage.binary_dilation(m, iterations=6))
    pts = []
    for i in range(1, n + 1):
        ys, xs = np.nonzero((lab == i) & m)
        if len(xs) < 3:
            continue
        side = max(xs.max() - xs.min() + 1, ys.max() - ys.min() + 1)
        pts.append([int(round(xs.mean())), int(round(ys.mean())), int(min(36, max(8, round(side * 1.6))))])
    return sorted(pts)


def build(eid, out_dir=OUT):
    """Builds one plate: vigpix quantise (no edge rings), then the act pass,
    the plate's hand fixes, the checker flatten, the orphan sweep and the
    checker break on hand-drawn lines; info["left"] is (checkers, orphans)."""
    import plate_fixes as pf
    raw, preset, over = EVENTS[eid]
    kw = dict(PRESETS[preset])
    kw.update(over)
    if "crop" not in kw:
        kw["crop"] = (128, 0, 896, 576)
    kw["edges"] = False
    img, info = v.build(os.path.join(RAW, raw), **kw)
    a = np.array(img)
    lights = lights_of(eid)
    seed = sum(ord(c) * (i + 1) for i, c in enumerate(eid))
    act = ACT_PASS.get(preset)
    if eid in pf.ACT_PASS_OVERRIDE:
        act = pf.ACT_PASS_OVERRIDE[eid]
    if act == "act1":
        info["cooled"] = pp.cool_shadows(a, lights, exclude=pf.COOL_EXCLUDE.get(eid))
        info["mould"] = pp.mould(a, lights, seed, exclude=pf.MOULD_EXCLUDE.get(eid))
    elif act == "act3":
        info["candle_to_bone"] = pp.remap(a, [("F4EDE1", "CBBFB8")])
    keep = np.zeros(a.shape[:2], bool)
    fix = pf.FIXES.get(eid)
    if fix is not None:
        keep = fix(a, lights)
    flame = pp.light_mask(a) & pp.is_colour(a, "F", (4, 5, 6))
    info["checkers"] = pp.flatten_checkers(a, protect=flame | keep)
    info["orphans_fixed"] = pp.deorphan(a, protect=keep)
    sweep = None if eid in pf.SWEEP_DRAWN else keep
    info["dechecked"] = 0
    for _ in range(2):
        info["dechecked"] += pp.dechecker(a, keep)
        info["orphans_fixed"] += pp.deorphan(a, protect=sweep)
    info["left"] = (int(pp.checker_mask(a).sum()), int(pp.orphan_mask(a).sum()))
    a[..., 3] = 255
    Image.fromarray(a, "RGBA").save(os.path.join(out_dir, eid + ".png"))
    return info


if __name__ == "__main__":
    args = sys.argv[1:]
    out = OUT
    if args[:1] == ["--out"]:
        out = args[1]
        os.makedirs(out, exist_ok=True)
        args = args[2:]
    ids = args or list(EVENTS)
    for eid in ids:
        if not os.path.exists(os.path.join(RAW, EVENTS[eid][0])):
            print(eid, "missing raw", EVENTS[eid][0])
            continue
        print(eid, build(eid, out))
