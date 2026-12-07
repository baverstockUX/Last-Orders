"""QA evidence for the boss-arena props: contact sheet (2x), in-context mocks
(1x plus 3x crops), GIFs (3x) and metrics.md, written to
production/qa/evidence/art/arena_props/. Observations only, no verdicts."""
from __future__ import annotations

import json
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from lib import ROOT, EVID, RGB, load_sprite, paste, blank  # noqa: E402
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pix  # noqa: E402

ART = os.path.join(ROOT, "assets", "art")
PROPS = [("arena_cask", 1, "M"), ("arena_cask_fall", 1, "M"), ("arena_shelf", 1, "M"), ("arena_bell", 2, "T"),
         ("arena_pulpit", 2, "T"), ("arena_die", 3, "V"), ("arena_chips", 3, "V")]
ACT_BG = {1: "N2", 2: "T1", 3: "V1"}
STONE = {"M": ["1C1622", "2E2536", "463B4F", "6A5E6E", "988C94"],
         "T": ["08181C", "142033", "1F3550", "2F5470", "4C7F94"],
         "V": ["1A0B1E", "2E2536", "3A1238", "463B4F", "6A5E6E"]}
FLOOR_Y = 328


def hexrgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def bg(act):
    f = Image.open(os.path.join(ART, "backgrounds", f"act{act}", "far.png")).convert("RGBA")
    m = Image.open(os.path.join(ART, "backgrounds", f"act{act}", "mid.png")).convert("RGBA")
    f.alpha_composite(m)
    return f


def brick_tile(ramp, variant, lip):
    """A 16 px brick tile in the fallback style of RoomTileset.paint_atlas."""
    st = STONE[ramp]
    im = Image.new("RGBA", (16, 16), hexrgb(st[0]))
    lift = 1 if lip else 0
    for course in range(2):
        y0 = course * 8
        shift = (4 + variant % 3 * 2) if course == 1 else (variant % 2) * 2
        for b in range(-1, 2):
            x0 = b * 8 + shift
            x1 = x0 + 7
            face = st[min(4, (2 if (variant + course + b) % 4 else 1) + lift)]
            for x in range(max(x0, 0), min(x1, 16)):
                for y in range(y0, y0 + 7):
                    cc = face
                    if y == y0:
                        cc = st[min(4, 3 + lift)]
                    elif y == y0 + 6 or x == x1 - 1:
                        cc = st[min(4, 1 + lift)]
                    im.putpixel((x, y), hexrgb(cc))
    if lip:
        ramp_rgb = {k: v for k, v in pix.HEX.items() if k[0] == ramp}
        for x in range(16):
            im.putpixel((x, 0), hexrgb(ramp_rgb[ramp + "6"]))
            im.putpixel((x, 1), hexrgb(ramp_rgb[ramp + "5"]))
            im.putpixel((x, 2), hexrgb(ramp_rgb[ramp + "5"]))
            im.putpixel((x, 3), hexrgb(ramp_rgb[ramp + "3"]))
    return im


def tiles(act, ramp):
    if act == 1:
        t = Image.open(os.path.join(ART, "tiles", "act1", "tiles.png")).convert("RGBA")
        top = [t.crop((i * 16, 0, i * 16 + 16, 16)) for i in range(8)]
        fill = [t.crop((i * 16, 16, i * 16 + 16, 32)) for i in range(8)]
        plank = [t.crop((i * 16, 32, i * 16 + 16, 48)) for i in range(3)]
    else:
        top = [brick_tile(ramp, i, True) for i in range(8)]
        fill = [brick_tile(ramp, i + 8, False) for i in range(8)]
        plank = None
    return top, fill, plank


def floor(img, act, ramp, y=FLOOR_Y, x0=0, x1=640):
    top, fill, _ = tiles(act, ramp)
    for i, x in enumerate(range(x0, x1, 16)):
        img.alpha_composite(top[(i * 3) % 8], (x, y))
        for r, yy in enumerate(range(y + 16, 360, 16)):
            img.alpha_composite(fill[(i * 5 + r) % 8], (x, yy))


def ceiling(img, act, ramp, y1, x0=0, x1=640):
    _, fill, _ = tiles(act, ramp)
    for i, x in enumerate(range(x0, x1, 16)):
        for r, yy in enumerate(range(y1 - 16, -16, -16)):
            img.alpha_composite(fill[(i * 7 + r) % 8], (x, yy))


def place(img, frame, anchor, x, y):
    """Places a frame so its anchor pixel sits at (x, y)."""
    img.alpha_composite(frame, (x - anchor[0], y - anchor[1]))


def newcomer(img, x, y=FLOOR_Y):
    js, an = load_sprite("newcomer")
    place(img, an["idle"][0], js["anchor"], x, y - 1)


def boss(img, eid, x, y=FLOOR_Y):
    js, an = load_sprite(eid)
    place(img, an["idle"][0], js["anchor"], x, y - 1)


def label(img, text, x, y, key="N8"):
    d = ImageDraw.Draw(img)
    d.text((x, y), text, fill=RGB[key] + (255,))


def up(im, k):
    return im.resize((im.width * k, im.height * k), Image.NEAREST)


# --------------------------------------------------------------- contact sheet
def contact():
    rows = []
    for eid, act, ramp in PROPS:
        js, an = load_sprite(eid)
        cw, ch = js["cell"]
        for name, frs in an.items():
            a = js["anims"][name]
            w = 150 + len(frs) * (cw * 2 + 4)
            row = Image.new("RGBA", (w, ch * 2 + 8), RGB["N1"] + (255,))
            label(row, eid, 4, 4)
            label(row, f"{name}  {a['frames']}f  {a['frame_ms'][0]} ms" + ("  loop" if a["loop"] else ""), 4, 18, "N6")
            label(row, f"cell {cw}x{ch} anchor {js['anchor']}", 4, 32, "N5")
            for i, f in enumerate(frs):
                t = Image.new("RGBA", (cw, ch), RGB[ACT_BG[act]] + (255,))
                t.alpha_composite(f)
                ax, ay = js["anchor"]
                t.putpixel((min(ax, cw - 1), min(ay, ch - 1)), RGB["F3"] + (255,)) if i == 0 and False else None
                row.alpha_composite(up(t, 2), (150 + i * (cw * 2 + 4), 4))
            rows.append(row)
    W = max(r.width for r in rows)
    H = sum(r.height + 2 for r in rows)
    out = Image.new("RGBA", (W, H), RGB["N3"] + (255,))
    y = 0
    for r in rows:
        out.alpha_composite(r, (0, y))
        y += r.height + 2
    out.save(os.path.join(EVID, "contact_sheet_2x.png"))


# --------------------------------------------------------------- mocks
def mock_cask():
    img = bg(1)
    ceiling(img, 1, "M", 32)
    floor(img, 1, "M")
    js, an = load_sprite("arena_cask")
    jf, af = load_sprite("arena_cask_fall")
    place(img, an["idle"][1], js["anchor"], 120, 32)
    place(img, an["creak"][2], js["anchor"], 350, 32)
    place(img, af["shadow"][3], jf["anchor"], 350, FLOOR_Y - 1)
    place(img, an["rearm"][3], js["anchor"], 213, 32)
    place(img, an["rearm_wait"][2], js["anchor"], 300, 32)
    place(img, af["fall"][0], jf["anchor"], 540, 250)
    place(img, af["burst"][2], jf["anchor"], 560, FLOOR_Y - 1)
    place(img, af["burst"][5], jf["anchor"], 70, FLOOR_Y - 1)   # round 5: the held ale pool
    newcomer(img, 160)
    boss(img, "cellar_warden", 440)
    return img, [(60, 0, 340, 120), (300, 180, 620, 340), (20, 260, 200, 340)]


def mock_shelf():
    img = bg(1)
    floor(img, 1, "M")
    _, _, plank = tiles(1, "M")
    py = 200
    for x0, x1 in ((48, 176), (464, 592)):
        for x in range(x0, x1, 16):
            p = plank[0] if x == x0 else (plank[2] if x == x1 - 16 else plank[1])
            img.alpha_composite(p, (x, py))
    js, an = load_sprite("arena_shelf")
    place(img, an["idle"][0], js["anchor"], 240, py)
    place(img, an["creak"][5], js["anchor"], 240, py + 70)
    # round 5: the break's wreck pile where the game lands it (cell row 61,
    # anchor y + 47, on the floor surface)
    place(img, an["break"][8], js["anchor"], 400, FLOOR_Y - 1 - 47)
    newcomer(img, 300, py)
    newcomer(img, 120, FLOOR_Y)
    return img, [(160, 150, 480, 300), (380, 250, 580, 340)]


def mock_bell():
    img = bg(2)
    floor(img, 2, "T")
    # side ledges
    for x0, x1 in ((0, 176), (464, 640)):
        floor_piece(img, 2, "T", x0, x1, 120)
    js, an = load_sprite("arena_bell")
    place(img, an["idle"][1], js["anchor"], 120, 152)
    place(img, an["recharge"][0], js["anchor"], 520, 152)
    place(img, an["recharge"][1], js["anchor"], 600, 152)
    place(img, an["toll"][3], js["anchor"], 320, 60)
    newcomer(img, 200)
    newcomer(img, 80, 120)
    return img, [(40, 100, 240, 240), (440, 100, 640, 240)]


def floor_piece(img, act, ramp, x0, x1, y):
    top, fill, _ = tiles(act, ramp)
    for i, x in enumerate(range(x0, x1, 16)):
        img.alpha_composite(top[(i * 3) % 8], (x, y))
        img.alpha_composite(fill[(i * 5) % 8], (x, y + 16))


def mock_pulpit():
    img = bg(2)
    floor(img, 2, "T")
    boss(img, "drowned_choirmaster", 400, FLOOR_Y + 0)
    js, an = load_sprite("arena_pulpit")
    place(img, an["idle"][0], js["anchor"], 400, FLOOR_Y - 1)
    newcomer(img, 220)
    place(img, an["topple"][-1], js["anchor"], 120, FLOOR_Y - 1)
    return img, [(300, 140, 520, 340)]


def mock_die():
    img = bg(3)
    floor(img, 3, "V")
    js, an = load_sprite("arena_die")
    place(img, an["idle"][0], js["anchor"], 213, FLOOR_Y - 1)
    place(img, an["cracked1"][0], js["anchor"], 400, FLOOR_Y - 1)
    place(img, an["cracked2"][0], js["anchor"], 460, FLOOR_Y - 1)
    newcomer(img, 260)
    boss(img, "croupiers_champion", 540)
    return img, [(160, 240, 480, 340)]


def mock_chips():
    img = bg(3)
    floor(img, 3, "V")
    js, an = load_sprite("arena_chips")
    place(img, an["fall"][0], js["anchor"], 300, 230)
    place(img, an["burst"][0], js["anchor"], 390, FLOOR_Y - 1)
    place(img, an["burst"][3], js["anchor"], 470, FLOOR_Y - 1)
    place(img, an["burst"][5], js["anchor"], 560, FLOOR_Y - 1)
    newcomer(img, 220)
    return img, [(180, 170, 620, 340)]


def mocks():
    for name, fn in (("cask", mock_cask), ("shelf", mock_shelf), ("bell", mock_bell), ("pulpit", mock_pulpit),
                     ("die", mock_die), ("chips", mock_chips)):
        img, crops = fn()
        img.save(os.path.join(EVID, f"mock_{name}_1x.png"))
        for i, box in enumerate(crops):
            up(img.crop(box), 3).save(os.path.join(EVID, f"mock_{name}_crop{i + 1}_3x.png"))


# --------------------------------------------------------------- gifs
GIFS = [("arena_cask", ["idle", "creak", "rearm_wait", "rearm"]), ("arena_cask_fall", ["fall", "burst", "shadow"]),
        ("arena_shelf", ["creak", "break"]), ("arena_bell", ["idle", "toll", "recharge"]),
        ("arena_pulpit", ["idle", "topple"]), ("arena_die", ["hit", "hit2", "break", "form"]),
        ("arena_chips", ["fall", "burst"])]


def gifs():
    acts = {e: a for e, a, r in PROPS}
    for eid, names in GIFS:
        js, an = load_sprite(eid)
        for n in names:
            a = js["anims"][n]
            frs, ms = [], []
            for f, d in zip(an[n], [min(d_, 600) for d_ in a["frame_ms"]]):
                t = Image.new("RGBA", f.size, RGB[ACT_BG[acts[eid]]] + (255,))
                t.alpha_composite(f)
                frs.append(up(t, 3).convert("RGB"))
                ms.append(d)
            if not a["loop"]:
                ms[-1] = ms[-1] + 700
            frs[0].save(os.path.join(EVID, f"gif_{eid}_{n}_3x.gif"), save_all=True, append_images=frs[1:],
                        duration=ms, loop=0, disposal=1)


# --------------------------------------------------------------- metrics
def shadow_c3():
    import qa
    js, an = load_sprite("arena_cask_fall")
    return [qa.frame_stats(f, 1)["c3"] for f in an["shadow"]]


def change(eid, anim):
    js, an = load_sprite(eid)
    fs = an[anim]
    return [100 * np.any(np.array(a) != np.array(b), axis=-1).mean() for a, b in zip(fs, fs[1:])]


def metrics():
    L = ["# Boss-arena props: metrics (round 5)", "",
         "Observations from `assets/art/_wip/arena_props/evidence.py` (and `tools/asset-pipeline/strip_check.py`, "
         "appended per sprite). Colours are counted per strip; the palette is the master 32 plus the one accent "
         "ramp named. Change is the share of the cell's pixels that differ from the previous frame.", ""]
    L += ["| Sprite | Ramp | Cell | Anchor | Anim | Frames | ms | Loop | Colours | Off-palette | Alpha binary | "
          "Figure bbox (frame 0) | Change per frame (%) |", "|:-|:-|:-|:-|:-|-:|:-|:-|-:|-:|:-|:-|:-|"]
    for eid, act, ramp in PROPS:
        js, an = load_sprite(eid)
        allowed = pix.allowed(ramp)
        cw, ch = js["cell"]
        for name, frs in an.items():
            a = js["anims"][name]
            s = np.concatenate([np.array(f) for f in frs], axis=1)
            op = s[..., 3] > 0
            cols = {tuple(c) for c in s[op][:, :3].tolist()}
            off = sum(1 for c in cols if c not in allowed)
            binary = set(np.unique(s[..., 3]).tolist()) <= {0, 255}
            bb = frs[0].getbbox()
            ch_ = []
            for f0, f1 in zip(frs, frs[1:]):
                d = np.any(np.array(f0) != np.array(f1), axis=-1)
                ch_.append(f"{100 * d.mean():.0f}")
            bbs = f"{bb[2] - bb[0]}x{bb[3] - bb[1]} at {bb[0]},{bb[1]}" if bb else "empty"
            L.append(f"| {eid} | {ramp} | {cw}x{ch} | {js['anchor']} | {name} | {a['frames']} | "
                     f"{a['frame_ms'][0]} | {a['loop']} | {len(cols)} | {off} | {binary} | {bbs} | "
                     f"{', '.join(ch_) if ch_ else 'n/a'} |")
    import qa
    R1 = {"arena_cask": (5.3, 29), "arena_cask_fall": (6.5, 28), "arena_shelf": (3.5, 12), "arena_bell": (1.4, 30),
          "arena_pulpit": (1.6, 23), "arena_die": (2.2, 71), "arena_chips": (2.2, 55)}
    # round 2 worst-anim orphans /100 and 3:1 share, from critic-r2-B.md's table
    # round 4 worst-anim orphans /100 and 3:1 share, from critic-r4-B.md's table
    R2 = {"arena_cask": "0.06, 47 to 48%", "arena_cask_fall": "0.09, 36 to 45%", "arena_shelf": "0.0, 35 to 36%",
          "arena_bell": "0.09, 34 to 57%", "arena_pulpit": "0.01, 26 to 30%", "arena_die": "0.27, 49 to 58%",
          "arena_chips": "0.0, 56 to 57%"}
    L += ["", "## Critic method: orphans, Ink edge, 3:1 share", "",
          "Measured with `qa.py`, the round 1 critics' method (critic-r1-B.md, Method and calibration): orphans are "
          "interior opaque pixels with no same-colour 4-neighbour, per 100 opaque pixels, over all frames of the "
          "anim; Ink edge is the share of outer edge pixels that are Ink N1; 3:1 is the share of opaque pixels whose "
          "colour reaches 3:1 against the median luminance of the act's `mid.png`. Bottom rows are per frame. "
          "Calibration from critic B: tavern props 0.0 to 0.9 orphans per 100 px, Act 1 tiles 0.6. Platform pixels "
          "(the shelf plank) carry no Ink by rule, and the hazard frames end in an F3 rim outside the Ink line, so "
          "their Ink edge share is low by design.", "",
          "| Sprite | Anim | Orphans /100 px | Orphans | Ink edge | 3:1 share | Colours | Bottom row per frame | "
          "Round 1 frame 0 (orphans /100, 3:1) | Round 4 (critic B: worst orphans /100, 3:1) |",
          "|:-|:-|-:|-:|-:|-:|-:|:-|:-|:-|"]
    for eid, act, ramp in PROPS:
        js, st = qa.sprite_stats(eid, act)
        for name, v in st.items():
            r1 = R1[eid]
            L.append(f"| {eid} | {name} | {v['orph100']:.1f} | {v['orph']} | {100 * v['ink_edge']:.0f}% | "
                     f"{100 * v['c3']:.0f}% | {v['colours']} | {', '.join(str(b) for b in v['bottoms'])} | "
                     f"{r1[0]}, {r1[1]}% | {R2[eid]} |")
    js, an = load_sprite("arena_shelf")
    f = an["idle"][0].crop((0, 14, 160, 20))
    ps = qa.frame_stats(f, 1)
    L += ["", f"Shelf walking plank alone (idle, rows 14 to 19, x 0 to 159): {100 * ps['c3']:.0f}% of its pixels "
          f"reach 3:1 against the Act 1 mid layer; Ink on the plank: "
          f"{int((np.array(f)[..., :3] == RGB['N1']).all(-1).sum())} px.",
          "",
          "Notes: every frame passes through `lib.despeckle` as a last step (an orphan takes its most common "
          "4-neighbour's colour; the F3 hazard rim, C6 glass glints, F5 glints and F6 sparkles are protected where "
          "a prop needs them; the shelf now protects nothing). The pulpit's lower 3:1 share is deliberate: it stays "
          "under the boss. The cask_fall shadow is a ground telegraph (art bible 4.3): an ellipse 20 x 5 growing to "
          "38 x 8, a 2 px F3 rim inside an Ink line with an F4 inner row on the upper arc, an N5 fill with an N6 "
          "centre, and a 4 px F3 tick with a 2 px F4 core at each end; per frame 3:1 share "
          + ", ".join(f"{100 * s_:.0f}%" for s_ in shadow_c3()) + ".",
          "",
          "Recharge (arena_bell) change per frame, as a share of the 84 x 70 cell: "
          + ", ".join(f"{c_:.0f}%" for c_ in change("arena_bell", "recharge")) + ".",
          "",
          "Round 5 changes (critic-r4-A.md and critic-r4-B.md, lead decisions): arena_chips fall is now two "
          "frames (80 ms each, the second stretched 4 px), was one frame of 100 ms. arena_shelf break keeps 9 frames "
          "and its timings but is drawn in place for the game's tween to the floor; its last two frames are the "
          "wreck pile, lowest row 61 (anchor y + 47 on the floor). arena_pulpit keeps cell 144 x 96 and anchor "
          "[72, 95] with a new tall-drum form and stair. No cell, anchor or frame-count change for arena_bell or "
          "arena_cask_fall. arena_cask and arena_die are frozen and byte-identical to round 4.",
          "",
          "Per-frame figure bounding boxes, break and topple (x0, y0, x1, y1, exclusive):",
          ""] + [f"- {eid} {anim}: " + "; ".join(str(f.getbbox()) for f in load_sprite(eid)[1][anim])
                 for eid, anim in (("arena_shelf", "break"), ("arena_pulpit", "topple"), ("arena_cask_fall", "burst"),
                                   ("arena_chips", "burst"))]
    L += ["", "## strip_check.py output", ""]
    for eid, act, ramp in PROPS:
        out = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "asset-pipeline", "strip_check.py"),
                              os.path.join(ROOT, "assets", "art", "sprites", eid), "--ramp", ramp],
                             capture_output=True, text=True).stdout
        L += ["```", out.strip().replace(ROOT + "/", ""), "```", ""]
    open(os.path.join(EVID, "metrics.md"), "w").write("\n".join(L) + "\n")


if __name__ == "__main__":
    os.makedirs(EVID, exist_ok=True)
    contact()
    mocks()
    gifs()
    metrics()
    print("ok")
