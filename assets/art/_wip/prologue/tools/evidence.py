"""Critic evidence (round from PROLOGUE_ROUND, default round4): 1x and 2x (nearest) of every still and
composite, the props sheet at 1x and 4x, the arrival on the title exterior
and the traveller strip at 6x.
Usage: python3 tools/evidence.py"""
import os
import sys

from PIL import Image, ImageOps

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import composite  # noqa: E402

ROOT = composite.ROOT
SC = composite.SC
EV = os.path.join(ROOT, "production", "qa", "evidence", "prologue", "critics", os.environ.get("PROLOGUE_ROUND", "round4"))


def save(im, name, scales=(1, 2)):
    for s in scales:
        out = im if s == 1 else im.resize((im.width * s, im.height * s), Image.NEAREST)
        out.save(os.path.join(EV, "%s_%dx.png" % (name, s)))


def props_sheet():
    names = ["cart", "shrine", "signpost", "tree", "waymark-7", "waymark-5", "waymark-3", "waymark-1", "farlight",
             "waymark-1-wet", "signpost-wet", "tree-wet"]
    ims = [Image.open(composite.NC).convert("RGBA").crop((40, 0, 88, 80))]
    ims += [Image.open(os.path.join(SC, "prop_prologue-%s.png" % n)).convert("RGBA") for n in names]
    w = sum(i.width for i in ims) + 6 * (len(ims) + 1)
    h = max(i.height for i in ims) + 8
    bg = Image.new("RGBA", (w, h), (0x1F, 0x35, 0x50, 255))      # Slate C2, the dusk sky
    x = 6
    for i in ims:
        bg.alpha_composite(i, (x, h - 4 - i.height))
        x += i.width + 6
    bg.save(os.path.join(EV, "props_1x.png"))
    bg.resize((w * 4, h * 4), Image.NEAREST).save(os.path.join(EV, "props_4x.png"))


def arrival():
    far = Image.open(os.path.join(ROOT, "assets", "art", "backgrounds", "title", "far.png")).convert("RGBA")
    strip = Image.open(os.path.join(SC, "char_prologue-traveller-small_walk_strip04.png")).convert("RGBA")
    idle = Image.open(os.path.join(SC, "char_prologue-traveller-small_idle.png")).convert("RGBA")
    bg = far.copy()
    # Flipped, as the game draws it: walking left along the lane to the door.
    walk = ImageOps.mirror(strip.crop((0, 0, 48, 48)))
    bg.alpha_composite(walk, (360 - 24, 306 - 47))
    bg.alpha_composite(ImageOps.mirror(strip.crop((96, 0, 144, 48))), (290 - 24, 306 - 47))
    bg.alpha_composite(ImageOps.mirror(idle), (226 - 24, 304 - 47))
    save(bg, "arrival")
    crop = bg.crop((180, 230, 420, 320))
    crop.resize((crop.width * 4, crop.height * 4), Image.NEAREST).save(os.path.join(EV, "arrival_crop4x.png"))


def traveller_strip():
    strip = Image.open(os.path.join(SC, "char_prologue-traveller-small_walk_strip04.png")).convert("RGBA")
    idle = Image.open(os.path.join(SC, "char_prologue-traveller-small_idle.png")).convert("RGBA")
    bg = Image.new("RGBA", (48 * 5 + 6, 48), (0x46, 0x3B, 0x4F, 255))
    bg.alpha_composite(strip, (0, 0))
    bg.alpha_composite(idle, (48 * 4 + 6, 0))
    bg.resize((bg.width * 6, bg.height * 6), Image.NEAREST).save(os.path.join(EV, "traveller-small_strip_6x.png"))


def main():
    os.makedirs(EV, exist_ok=True)
    for name in ("inn", "coin-a", "coin-b", "door", "door-open"):
        save(Image.open(os.path.join(SC, "bg_prologue-%s_640x360.png" % name)).convert("RGBA"), name)
    save(composite.road(False), "road")
    save(composite.road(True), "road-wet")
    props_sheet()
    arrival()
    traveller_strip()


if __name__ == "__main__":
    main()
