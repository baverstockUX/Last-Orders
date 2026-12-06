#!/usr/bin/env python3
"""Builds the event vignettes (assets/art/events/<event_id>.png, 256 x 192).

Sources: gpt-image-2.5-sunburst generations on ElevenLabs flow
0UyvxoXSk6WfiZa7FTRM (16:9, 1024 x 576 preview), saved in raw/ with the
generation id in the name. Prompts: prompts/style_block.txt + the event's
subject file + the act file + prompts/negatives.txt (prompts/mkprompt.sh
prints one).
Every plate is a 768 x 576 crop of its source (an exact 3:1 downscale) run
through vigpix.build with its act's material preset:

- act1 (cellars): stone on Neutrals, wood and skin on Oak with Ink below,
  mould on Cellar Mould (M); lights only from the flame boxes.
- act2 (cistern): stone on Ink plus Stone-and-night (C), verdigris and water
  on Drowned Teal (T), wood on dark Oak; no lights (bible 4.4).
- act3 (vault): cloth on Neutrals, velvet on Velvet (V), gilt on Oak plus
  Gold and Spark; lights only from the chandelier and candle boxes.
- ember (Ember Wedding, a Tale intrusion): Neutrals, Oak, fire on Hearthlight.
- act2l and act2p: act2 plus a loot gold (coins, a gilt casket; bible 4.4
  lets loot keep its warmth) or a paper material on Neutrals.
- ember2 (the groom's toast, an Ember Wedding intrusion into the cistern):
  act2 stone and water with the Hearthlight fire ramp.
- any (events of every act): master palette only, warm candle.

Usage: python3 build_events.py [event_id ...]   (no ids: build all)
"""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import vigpix as v  # noqa: E402

OUT = os.path.abspath(os.path.join(HERE, ".."))
RAW = os.path.join(HERE, "raw")
R = v.RAMPS
N = R["N"].split()
INKW = ["0E0A12"] + R["W"].split()
LOOT = ["3A1F1A", "85502F", "B07444", "F7A13B", "FFE27A"]
FLAME = R["F"].split()[:4]


def act1_mats(warm_c=9, red=False):
    """Act 1 materials. warm_c: the chroma a pixel needs to read as Oak, so
    grey rats and dusty cloth stay on Neutrals; red: banners, capes and wax
    seals keep the master palette's Flame reds."""
    m = [("stone", N, None)]
    if red:
        m.append(("red", FLAME, (5, 45, 32)))
    return m + [("warm", INKW, (25, 95, warm_c)), ("mould", R["M"].split()[:5], (95, 150, 8))]


def act3_mats(paper_c=30):
    """Act 3 materials. paper_c: how warm ivory (deeds, bone tokens) may get
    and still read as paper rather than gold."""
    return [("cloth", N, None), ("paper", N[4:], (40, 115, 3, paper_c, 70, 101)),
            ("velvet", R["V"].split()[:5], (300, 48, 14)),
            ("gold", ["3A1F1A", "5C3324", "85502F", "B07444", "F7A13B", "FFE27A"], (48, 110, 26, 999, 0, 90))]


def _paper_rule(lab, chroma, hue):
    """Act 2 paper: warm ivory, or any near-grey that is not dark (the
    cistern's cool stone always carries some blue)."""
    warm = (hue >= 35) & (hue <= 120) & (chroma >= 3) & (chroma <= 60) & (lab[..., 0] >= 35)
    return warm | ((chroma < 8) & (lab[..., 0] >= 40))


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
    "act3": dict(ramps=("N", "V", "F"), materials=act3_mats()),
    "ember": dict(ramps=("N", "W", "H"), light_hex=["E07B23", "FFB54D", "FFE8B0", "F4EDE1"], materials=[
        ("stone", N, None), ("fire", R["H"].split(), (40, 80, 45)), ("warm", INKW, (20, 95, 9))]),
    "ember2": dict(ramps=("C", "T", "W", "H"), light_hex=["E07B23", "FFB54D", "FFE8B0"], materials=[
        ("stone", ["0E0A12"] + R["C"].split(), None), ("fire", R["H"].split(), (40, 80, 45)),
        ("teal", R["T"].split(), (150, 232, 7)), ("wood", INKW[:5], (20, 95, 8))]),
    "any": dict(ramps=("N", "W"), materials=[("stone", N, None), ("warm", INKW, (20, 100, 9))]),
}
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
    "a1_ratcatcher": ("a1_ratcatcher_v2_7m0E.jpg", "act1", dict(
        light_boxes=[(685, 238, 732, 296)], detail_boxes=[(120, 92, 146, 122)])),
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
    "a2_ledger": ("a2_ledger_v2_UWV7.jpg", "act2p", dict(detail_boxes=[(86, 140, 120, 166)])),
    "a2_bell_chamber": ("a2_bell_chamber_v2_EDSf.jpg", "act2", dict()),
    # Act 3, the vault
    "a3_faceless_dealer": ("a3_faceless_dealer_v2_Sklh.jpg", "act3", dict(
        span=(0, 0.95), light_boxes=[(242, 0, 532, 75), (10, 38, 50, 58), (720, 38, 760, 58)],
        detail_boxes=[(102, 103, 156, 127), (118, 32, 140, 64), (80, 130, 166, 154)])),
    "a3_forged_chit": ("a3_forged_chit_v2_CwVN.jpg", "act3", dict(
        light_boxes=[(288, 0, 488, 66)], detail_boxes=[(102, 58, 134, 82), (110, 92, 160, 110)])),
    "a3_smiths_mark": ("a3_smiths_mark_v2_JhMJ.jpg", "act3", dict(
        light_boxes=[(288, 0, 472, 96), (308, 152, 328, 192), (428, 152, 448, 192)])),
    "a3_ysolde_token": ("a3_ysolde_token_v2_ua7v.jpg", "act3", dict(
        materials=act3_mats(48),
        light_boxes=[(308, 0, 468, 96)], detail_boxes=[(110, 104, 152, 150)])),
    # any act
    "any_lost_verse": ("any_lost_verse_v2_BpVJ.jpg", "any", dict(
        light_boxes=[(498, 62, 552, 168)], detail_boxes=[(80, 78, 152, 132)])),
    "quiet_corner": ("quiet_corner_v2_aKqz.jpg", "any", dict(
        light_boxes=[(608, 262, 638, 328)], detail_boxes=[(70, 92, 140, 128)])),
    # Tales
    "brewer_barrels": ("brewer_barrels_v1_sDUP.jpg", "act1", dict(
        gamma=1.15, span=(0, 0.92), light_boxes=[(455, 70, 520, 160)],
        detail_boxes=[(100, 18, 148, 60), (64, 30, 98, 62), (4, 130, 44, 170), (70, 150, 110, 185),
                      (180, 150, 225, 190)])),
    "rat_court_audience": ("rat_court_audience_v2_vnW7.jpg", "act1", dict(
        materials=act1_mats(16, red=True),
        light_boxes=[(452, 32, 478, 78), (488, 88, 512, 136)], detail_boxes=[(112, 22, 146, 48)])),
    "collectors_notice": ("collectors_notice_v2_BtSj.jpg", "act1", dict(
        materials=act1_mats(red=True),
        light_boxes=[(598, 232, 642, 298)], detail_boxes=[(100, 105, 132, 145)])),
    "edrics_cellar": ("edrics_cellar_v2_qVvP.jpg", "act1", dict(
        light_boxes=[(152, 400, 218, 500)])),
    "song_drowned_hymn": ("song_drowned_hymn_v2_fNui.jpg", "act2", dict(
        detail_boxes=[(4, 64, 252, 92)])),
    "smiths_mark": ("smiths_mark_v2_JnBp.jpg", "act2", dict(
        light_boxes=[(645, 240, 690, 296)], light_hex=["E07B23", "FFB54D", "FFE8B0"],
        detail_boxes=[(46, 108, 72, 140)])),
    "brides_ring": ("brides_ring_v2_0bqz.jpg", "ember", dict(
        materials=[("stone", N, None), ("fire", R["H"].split(), (40, 80, 45)), ("warm", INKW, (20, 95, 18))],
        light_boxes=[(604, 90, 706, 200)],
        detail_boxes=[(115, 32, 146, 64), (150, 84, 166, 96), (172, 94, 186, 104), (180, 90, 214, 104)])),
    "grooms_toast": ("grooms_toast_v2_KEvU.jpg", "ember2", dict(
        light_boxes=[(262, 22, 302, 98)], detail_boxes=[(105, 34, 136, 64)])),
    "dealers_table": ("dealers_table_v2_N9sd.jpg", "act3", dict(
        light_boxes=[(262, 0, 502, 66), (248, 112, 272, 152), (498, 112, 522, 152)],
        detail_boxes=[(118, 60, 134, 80), (120, 84, 146, 102), (70, 108, 190, 128)])),
    "deed_room": ("deed_room_v2_MT5e.jpg", "act3", dict(
        materials=act3_mats(48),
        light_boxes=[(272, 28, 492, 156)], detail_boxes=[(70, 72, 190, 120)])),
}


def build(eid):
    raw, preset, over = EVENTS[eid]
    kw = dict(PRESETS[preset])
    kw.update(over)
    if "crop" not in kw:
        kw["crop"] = (128, 0, 896, 576)
    img, info = v.build(os.path.join(RAW, raw), **kw)
    a = np.array(img)
    a[..., 3] = 255
    Image.fromarray(a, "RGBA").save(os.path.join(OUT, eid + ".png"))
    return info


if __name__ == "__main__":
    ids = sys.argv[1:] or list(EVENTS)
    for eid in ids:
        if not os.path.exists(os.path.join(RAW, EVENTS[eid][0])):
            print(eid, "missing raw", EVENTS[eid][0])
            continue
        print(eid, build(eid))
