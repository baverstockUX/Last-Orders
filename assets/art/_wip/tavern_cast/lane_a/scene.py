#!/usr/bin/env python3
"""Tavern composite for iteration and evidence: the far, near and floor art
(Tobin's recipe, assets/art/_wip/lute/scene.py) with the Newcomer, Old Tobin
and lane A's patrons at their tavern_view.gd station x (mod the 640 px wall)."""
import json
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "../../../../.."))
import importlib.util  # noqa: E402
_spec = importlib.util.spec_from_file_location("lute_scene", os.path.join(ROOT, "assets/art/_wip/lute/scene.py"))
lute_scene = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(lute_scene)

FEET_Y = 303
SPRITES = os.path.join(ROOT, "assets/art/sprites")


def frame(art_id, anim="idle", i=0):
    d = json.load(open(os.path.join(SPRITES, art_id, "sprite.json")))
    cw, ch = d["cell"]
    s = Image.open(os.path.join(SPRITES, art_id, d["anims"][anim]["file"])).convert("RGBA")
    return s.crop((i * cw, 0, i * cw + cw, ch)), d["anchor"]


def place(c, spr, anchor, x, flip=False):
    if flip:
        spr = spr.transpose(Image.FLIP_LEFT_RIGHT)
        anchor = (spr.width - 1 - anchor[0], anchor[1])
    c.alpha_composite(spr, (x - anchor[0], FEET_Y - anchor[1]))


def compose(extra, hero_x=None, tobin=True):
    """extra: [(image, anchor, x, flip)] in the 640 px wall tile."""
    c = lute_scene.base()
    if tobin:
        t, ta = frame("lute_player", "idle_play")
        place(c, t, ta, 336)
    for img, anc, x, flip in extra:
        place(c, img, anc, x, flip)
    if hero_x is not None:
        h, ha = lute_scene.newcomer()
        place(c, h, ha, hero_x)
    return c
