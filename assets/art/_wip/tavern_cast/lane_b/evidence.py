#!/usr/bin/env python3
"""Lane B evidence (Brenna, Ysolde, the ghost regular): contact sheets at 1x
and 4x, a GIF per animation at its authored frame times (the ghost's also
under PatronView's tint over his table), side by sides with Old Tobin and
the Newcomer, before and after crops from in-game shots taken at the same
camera position, tavern composites at 1x and 3x with the props that stand
in front of them, and the in-game shots at 1x. Reads the finished strips
from assets/art/sprites/<id>/. In-game shots are taken separately (see
notes.md) into the folder given by --shots (default /tmp/laneb/game); the
old placeholder shots are read from --base (default /tmp/laneb/base).
Writes into production/qa/evidence/art/tavern_cast/lane_b/."""
import argparse
import json
import os
import sys

sys.dont_write_bytecode = True  # no __pycache__ in the _wip folders (lute/ is not ours)

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "../../lute"))
import props  # noqa: E402
import scene  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "../../../../.."))
SPR = os.path.join(ROOT, "assets/art/sprites")
EV = os.path.join(ROOT, "production/qa/evidence/art/tavern_cast/lane_b")
N3 = (0x2E, 0x25, 0x36, 255)
N2 = (0x1C, 0x16, 0x22, 255)
CANDLE = (0xF4, 0xED, 0xE1, 255)
IDS = ["brenna", "ysolde", "ghost"]
FLOOR = 304


def load(art_id):
    d = json.load(open(os.path.join(SPR, art_id, "sprite.json")))
    cw, ch = d["cell"]
    anims = {}
    for name, a in d["anims"].items():
        s = Image.open(os.path.join(SPR, art_id, a["file"])).convert("RGBA")
        anims[name] = ([s.crop((i * cw, 0, i * cw + cw, ch)) for i in range(a["frames"])], a["frame_ms"])
    return d, anims


def tobin0():
    s = Image.open(os.path.join(SPR, "lute_player/patron_lute-player_idle-play_strip08.png")).convert("RGBA")
    return s.crop((0, 0, 96, 80))


def newcomer0():
    s = Image.open(os.path.join(SPR, "newcomer/char_newcomer_idle_strip06.png")).convert("RGBA")
    return s.crop((16, 0, 112, 80))


def on(cell, bg=N3, z=1):
    c = Image.new("RGBA", cell.size, bg)
    c.alpha_composite(cell)
    return c.resize((cell.width * z, cell.height * z), Image.NEAREST) if z != 1 else c


def label(img, text, xy, fill=CANDLE):
    ImageDraw.Draw(img).text(xy, text, fill=fill)


def contact(data, z):
    rows = [(art_id, name, fr) for art_id in IDS for name, (fr, _) in data[art_id][1].items()]
    w = max(len(fr) for _, _, fr in rows) * 96 * z + 100
    h = len(rows) * (80 * z + 4)
    sheet = Image.new("RGBA", (w, h), N2)
    for r, (art_id, name, fr) in enumerate(rows):
        y = r * (80 * z + 4)
        label(sheet, f"{art_id}\n{name}\n{len(fr)} fr", (4, y + 4))
        for i, f in enumerate(fr):
            c = on(f)
            if art_id == "ghost":
                c = on(props.tint(f))
            sheet.paste(c.resize((96 * z, 80 * z), Image.NEAREST), (100 + i * 96 * z, y))
    return sheet


def gif(frames, ms, path, z=4, crop=(16, 14, 80, 80), bg=N3, tint=False, table=False):
    out = []
    for f in frames:
        c = Image.new("RGBA", (96, 82), (0x3A, 0x1F, 0x1A, 255) if table else bg)
        c.alpha_composite(props.tint(f) if tint else f)
        if table:
            props.ghost_table(c, 48 + 18, 82)
        c = c.crop(crop)
        out.append(c.resize((c.width * z, c.height * z), Image.NEAREST).convert("RGB"))
    out[0].save(path, save_all=True, append_images=out[1:], duration=ms, loop=0, disposal=1)


def side_by_side(data, art_id):
    """Newcomer, Tobin, then the character's idle and talk first frames:
    4x on Umbra above, 1x on the tavern floor band below."""
    fr = data[art_id][1]
    cells = [newcomer0(), tobin0(), fr["idle"][0][0], fr["talk"][0][0]]
    names = ["Newcomer", "Old Tobin", art_id + " idle", art_id + " talk"]
    if art_id == "ghost":
        cells += [props.tint(fr["idle"][0][0])]
        names += ["ghost, tinted"]
    crop = (16, 16, 80, 80)
    w, h = crop[2] - crop[0], crop[3] - crop[1]
    z = 4
    sheet = Image.new("RGBA", (len(cells) * (w * z + 4), h * z + 14 + h + 8), N2)
    bg = scene.base()
    for i, c in enumerate(cells):
        sheet.paste(on(c.crop(crop), z=z), (i * (w * z + 4), 0))
        label(sheet, names[i], (i * (w * z + 4) + 2, h * z + 1))
    strip = bg.crop((200, FLOOR - 66, 200 + len(cells) * w, FLOOR + 6))
    for i, c in enumerate(cells):
        strip.alpha_composite(c.crop((crop[0], 0, crop[2], 80)), (i * w, 66 - 79 - 1 + (2 if art_id == "ghost" and i >= 2 else 0)))
    sheet.paste(strip, (0, h * z + 14))
    return sheet


def place(c, cell, x, y_anchor):
    """Cell drawn as SpriteLibrary does: anchor pixel's row just above y."""
    c.alpha_composite(cell, (x - 48, y_anchor - 79 - 1))


def tavern(data, frame=0, which="idle"):
    """The cast in the tavern: Tobin and the Newcomer for scale, Brenna,
    Ysolde on her dais behind her table, the two ghosts at theirs (tinted,
    the right one flipped as recommended to lane A)."""
    c = scene.base()
    f = {a: data[a][1][which][0][frame % len(data[a][1][which][0])] for a in IDS}
    place(c, tobin0(), 70, FLOOR)
    place(c, f["brenna"], 190, FLOOR)
    place(c, newcomer0().transpose(Image.FLIP_LEFT_RIGHT), 236, FLOOR)
    place(c, f["ysolde"].transpose(Image.FLIP_LEFT_RIGHT), 340, FLOOR - 4)
    props.ysolde_table(c, 318, FLOOR)
    g = props.tint(f["ghost"])
    place(c, g, 482, FLOOR - 2)
    place(c, g.transpose(Image.FLIP_LEFT_RIGHT), 518, FLOOR - 2)
    props.ghost_table(c, 500, FLOOR)
    return c


def ingame(shots, base):
    """1x in-game frames and before/after crops at the same camera."""
    out = {}
    for x in (470, 900, 930):
        p = os.path.join(shots, f"x{x}.png")
        if os.path.exists(p):
            im = Image.open(p).convert("RGB")
            im.resize((640, 360), Image.NEAREST).save(os.path.join(EV, f"ingame_x{x}_1x.png"))
            out[x] = im
    pairs = {"brenna": (470, (760, 700, 1000, 930)), "ysolde": (900, (1060, 700, 1240, 930)),
             "ghost": (900, (40, 700, 280, 930))}
    for art_id, (x, box) in pairs.items():
        old = os.path.join(base, f"x{x}.png")
        if x not in out or not os.path.exists(old):
            continue
        a = Image.open(old).convert("RGB").crop(box)
        b = out[x].crop(box)
        w, h = a.size
        sheet = Image.new("RGB", (w * 2 * 2 + 8, h * 2 + 14), N2[:3])
        sheet.paste(a.resize((w * 2, h * 2), Image.NEAREST), (0, 14))
        sheet.paste(b.resize((w * 2, h * 2), Image.NEAREST), (w * 2 + 8, 14))
        label(sheet, "before (PixelFigures placeholder)", (2, 1))
        label(sheet, "after (lane B sprite)", (w * 2 + 10, 1))
        sheet.save(os.path.join(EV, f"before_after_ingame_{art_id}.png"))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--shots", default="/tmp/laneb/game")
    ap.add_argument("--base", default="/tmp/laneb/base")
    a = ap.parse_args()
    os.makedirs(EV, exist_ok=True)
    data = {art_id: load(art_id) for art_id in IDS}
    contact(data, 1).save(os.path.join(EV, "contact_1x.png"))
    contact(data, 4).save(os.path.join(EV, "contact_4x.png"))
    for art_id in IDS:
        for name, (fr, ms) in data[art_id][1].items():
            gif(fr, ms, os.path.join(EV, f"{art_id}_{name}_4x.gif"))
            if art_id == "ghost":
                gif(fr, ms, os.path.join(EV, f"ghost_{name}_tinted_at_table_4x.gif"), tint=True, table=True)
        side_by_side(data, art_id).save(os.path.join(EV, f"side_by_side_tobin_{art_id}.png"))
    t = tavern(data)
    t.save(os.path.join(EV, "tavern_composite_1x.png"))
    t.crop((150, 230, 560, 310)).resize((410 * 3, 80 * 3), Image.NEAREST).save(
        os.path.join(EV, "tavern_composite_3x.png"))
    tavern(data, 0, "talk").crop((150, 230, 560, 310)).resize((410 * 3, 80 * 3), Image.NEAREST).save(
        os.path.join(EV, "tavern_composite_talk_3x.png"))
    ingame(a.shots, a.base)
    print("evidence written to", EV)
