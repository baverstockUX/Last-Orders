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
    place(img, an["break"][-1], js["anchor"], 400, FLOOR_Y - 1 - 47)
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
    place(img, an["burst"][-1], js["anchor"], 560, FLOOR_Y - 1)   # round 9: the held pile is frame 7; burst 3 is the 30 degree lean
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


BG_DOM = {1: (0x0E, 0x0A, 0x12), 2: (0x02, 0x09, 0x0C), 3: (0x0A, 0x03, 0x0C)}


def body_bg_lines():
    """Per-anim, per-frame median / p90 body:bg ratios (observations only)."""
    import qa
    out = []
    for eid, act, ramp in PROPS:
        if eid in ("arena_cask", "arena_die", "arena_bell"):
            continue
        lb = qa.lum(list(BG_DOM[act]))
        js, an = load_sprite(eid)
        for name, frs in an.items():
            cells = []
            for f in frs:
                a = np.array(f)
                op = a[..., 3] > 0
                px = [tuple(c) for c in a[op][:, :3].tolist() if tuple(c) != RGB["N1"]]
                if not px:
                    cells.append("n/a")
                    continue
                r = sorted((qa.lum(list(c)) + 0.05) / (lb + 0.05) for c in px)
                cells.append(f"{r[len(r) // 2]:.2f} / {r[int(len(r) * 0.9)]:.2f}")
            out.append(f"- {eid} {name}: " + "; ".join(cells))
    return out


def singles_lines():
    out = []
    for eid, anim in (("arena_cask_fall", "burst"), ("arena_chips", "burst"), ("arena_pulpit", "topple")):
        js, an = load_sprite(eid)
        cells = []
        for f in an[anim]:
            a = np.array(f)
            op = a[..., 3] > 0
            c = a[..., :3].astype(np.int64)
            key = np.where(op, (c[..., 0] << 16) | (c[..., 1] << 8) | c[..., 2], -1)
            kp = np.pad(key, 1, constant_values=-2)
            same = (kp[:-2, 1:-1] == key) | (kp[2:, 1:-1] == key) | (kp[1:-1, :-2] == key) | (kp[1:-1, 2:] == key)
            cells.append(f"{int((op & ~same).sum())}/{int(op.sum())}")
        out.append(f"- {eid} {anim} (single / opaque): " + ", ".join(cells))
    return out


def metrics():
    L = ["# Boss-arena props: metrics (round 9)", "",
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
    # round 6 interior orphans and lowest body:bg median, from critic-r6-B.md's table
    R2 = {"arena_cask": "0, 5.07", "arena_cask_fall": "0, 3.19 (shadow) / 5.07 (burst)", "arena_shelf": "0, 3.09",
          "arena_bell": "0, 3.86", "arena_pulpit": "0, 3.28", "arena_die": "2 to 3, 11.33",
          "arena_chips": "0, 2.98 (burst 5)"}
    L += ["", "## Critic method: orphans, Ink edge, 3:1 share", "",
          "Measured with `qa.py`, the round 1 critics' method (critic-r1-B.md, Method and calibration): orphans are "
          "interior opaque pixels with no same-colour 4-neighbour, per 100 opaque pixels, over all frames of the "
          "anim; Ink edge is the share of outer edge pixels that are Ink N1; 3:1 is the share of opaque pixels whose "
          "colour reaches 3:1 against the median luminance of the act's `mid.png`. Bottom rows are per frame. "
          "Calibration from critic B: tavern props 0.0 to 0.9 orphans per 100 px, Act 1 tiles 0.6. Platform pixels "
          "(the shelf plank) carry no Ink by rule, and the hazard frames end in an F3 rim outside the Ink line, so "
          "their Ink edge share is low by design.", "",
          "| Sprite | Anim | Orphans /100 px | Orphans | Ink edge | 3:1 share | Colours | Bottom row per frame | "
          "Round 1 frame 0 (orphans /100, 3:1) | Round 6 (critic B: interior orphans, lowest body:bg median) |",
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
          "Round 6 changes (critic-r5-A.md and critic-r5-B.md): arena_pulpit topple is now 10 frames, was 9 "
          "(an in-between frame 8 where the drum sinks half way between the old frames 7 and 8); frame_ms 80, 80, 80, "
          "70, 70, 60, 80, 80, 70, 120 = 790 ms, was 750 ms; strip renamed to _strip10. arena_cask_fall burst: the F3 "
          "hazard rim is now on the contact frame 0 only (round 5 had it on frames 0 to 2). arena_chips: the fall "
          "frames now carry the nine chips the contact frame lands (round 5 fell nine and landed seven); no frame-count "
          "or timing change. No cell, anchor, frame-count or timing change for arena_shelf, arena_cask_fall or "
          "arena_chips. arena_cask, arena_die and arena_bell are frozen and were not touched.",
          "",
          "## Round 7 changes", "",
          "From critic-r6-A.md and critic-r6-B.md. arena_cask, arena_die and arena_bell are frozen and were not "
          "touched (their strips are byte-identical to round 6).", "",
          "- arena_cask_fall: the ale is its own material, amber, not the stave wood. Crown (burst 0 to 2): Gold F5 "
          "body, Straw W6 lit top edge and crests, Honey W5 floor rows, Tan W4 outer lip, Ink line (the F3 rim still "
          "on burst 0 only); flying drops F5 over W5. Burst 3 is now the slump: the crown sinks into four low humps "
          "(half height, sliding outward) over the spreading pool, so burst 2 to 3 is no longer a crown-to-flat "
          "step. Burst 3 to 5: the pool is a flat ellipse 44 x 3 (rows 53 to 55, the ends rounded) with a W6 lit top "
          "band, F5 body, W5 floor row and ends, one 2 px Candle N8 glint and an Ink line over it; the four staves "
          "lie on it in their own Tan, Oak and Dark oak with their undersides kept (only their floor row sinks), so "
          "dark wood sits on light ale. No frame-count, timing, cell or anchor change.",
          "- arena_shelf: break is now 10 frames, was 9 (strip renamed _strip10); frame_ms 80, 80, 80, 70, 70, 60, "
          "60, 80, 100, 140 = 820 ms, was 790 ms. Frame 5 (new) is the second snap: each half breaks in two, the "
          "outer pieces still hang steep off the tearing brackets while the inner pieces drop flat. Frame 6 is the "
          "mid-drop: the outer pieces torn off and flattening, the stock 9 px over its rest places. Frame 7 is the "
          "impact: the planks in their pile places, dust bursting out low at both ends and under the middle, the "
          "glass and pewter bouncing 1 to 2 rows clear. Frame 8 is the settle: dust lifting and thinning, the lying "
          "keg rocked 1 px, the standing keg tipped back 6 degrees, loose glass 1 to 2 px short of its place. Frame "
          "9 is the wreck at rest (cell row 61 on the floor, as before). The falling boards carry a 1 px Ink line "
          "from break frame 0 (when collision goes) to the pile, under the W5 top edge in frame 4. Idle and creak "
          "are unchanged and the platform plank still has no Ink.",
          "- arena_chips: the nine chips are now, bottom-up, the three that stay as the pile (Velvet, Gold, Bone) and "
          "the six that shed (counts and colours match from the fall to the held frame). The held pile: the bottom "
          "chip a tone down with a full Ink base, the Gold chip in the middle, the top Bone chip a tone up under its "
          "N7 cap with a 3 x 2 Candle N8 highlight. Every shed chip's top edge is step 6 of its ramp (V6 on Velvet); "
          "two of them come to rest face up (9 x 5 ovals with a 2 x 2 insert). The edge inserts are 2 px wide and the "
          "full height of the band, on alternating chips, Bone N7 on the lit side and Pewter N6 on the shadow side "
          "(the grey N5 spot is gone). Held frame body:bg median 4.58, was 2.98. No frame-count, timing, cell or "
          "anchor change.",
          "- arena_pulpit: topple is now 11 frames, was 10 (strip renamed _strip11); frame_ms 80, 80, 80, 70, 70, "
          "60, 80, 60, 80, 70, 120 = 850 ms, was 790 ms. The tilted frames (topple 2 to 6) are redrawn cleaner: the "
          "hanging weed becomes 3 x 3 clumps clinging under the cornice (a strand cannot hang along a tilted drum), "
          "the 1 px lyre becomes a 2 x 2 lit boss in the roundel, still re-lit from the top. Frame 6 is one body "
          "breaking at one seam: the drum and cornice at the 63 degree pose, the lectern, desk and hymnal snapped off "
          "along the top of the cornice and hinged 13 degrees further about the post's lower corner, a clean wedge "
          "between them (round 6 drew two overlapping halves of the arched panel). Frame 7 (new) is the mid-fall: "
          "the body at 76 degrees half way down, the lectern turning on past it, the hymnal thrown clear, spray at "
          "its tallest. Frames 8 to 10 (round 6 frames 7 to 9): the body on its side sinking, the lectern upturned "
          "in the water, and the hymnal lying open on the body (24 x 5, Bone pages with a Candle cluster each, a Char "
          "gutter, an Ink line) in every frame to the held wreck, so the wreck still says pulpit. The hymnal's top "
          "is 22 px over the floor in the held frame; the stone stays under 16 px.",
          "",
          "## Round 8 changes", "",
          "From critic-r7-A.md and critic-r7-B.md. arena_shelf now ships and, with arena_cask, arena_die and arena_bell, "
          "was not touched (their strips and sprite.json are byte-identical to round 7, checked with md5).", "",
          "- arena_cask_fall: the held pool (burst 4 and 5, and under the slump in burst 3) is 5 rows, was 3: a flat "
          "ellipse 44 x 5 on rows 50 to 54, its ends stepped 6, 4, 2 px (every step 2 px), F5 body, W5 lowest row and "
          "ends, one 2 px N8 glint, and the Straw W6 lit band now only over the middle 60% of its top. Under it, on the "
          "floor row 55, a 1 px Ink underline the pool's full width, so the amber ale stands off the cellar's warm lit "
          "floor lip. The two middle staves lie on the pool with their W4 top 1 px above its top row, their Ink line "
          "crossing the ale (round 7 sank their floor row into it). Burst 1 to 3: the flying drops are full 4 x 3 or "
          "2 x 2 clusters inside an Ink line, and every Ink pixel that met the line only at a corner now has a neighbour, "
          "so the crown and spray step in 2 px runs. No frame-count, timing, cell or anchor change.",
          "- arena_chips: burst is now 7 frames, was 6 (strip renamed _strip07); frame_ms 60, 60, 70, 70, 70, 80, 120 = "
          "530 ms, was 450 ms. The tower topples: the stack runs 9, 9, 7, 5, 4, 3, 3 over burst 0 to 6, the upper chips "
          "of the column leaning and sliding right off the three that stay (each slid 2 to 3 px further than the one "
          "under it), with two chips in the air in burst 2 (the old frame 2 had six), then four, five, and the last "
          "landing in burst 5. Loose chips are redrawn from hand-keyed tone maps: flat 9 x 3, face up 9 x 5 (ends "
          "stepped 2 px), on the rim 4 x 6, tumbling 9 x 4 with a 2 px step, each in a 1 px Ink line, so no chip is "
          "under 2 px in either direction and the line has no lone corner pixels. The pile is Velvet, Gold, Velvet "
          "(the shed six are Bone, Gold, Velvet, Bone, Velvet, Bone: the same nine colours as before, reordered so the "
          "pile's top is a Velvet face, not a white cap); the top chip's face is a flat ellipse two rows deep over a "
          "darker rim row, and the Ink notch between chips is 2 px deep, so each chip edge reads. Cell and anchor "
          "unchanged.",
          "- arena_pulpit: the lectern (post and desk) and the hymnal's gutter are recoloured from warm oak W1 and W2 to "
          "cold N2 and N3 with a C1 line (4.4: in Act 2 only the player, loot and Hearth nodes are warm); the strips "
          "now carry no W pixel. From topple 7 the lectern is an upturned wedge 24 x 15 (the desk board 3 px thick at "
          "its left end and 7 px at its right, an N6 lit top edge, the post standing up out of it), its Ink line 13 px "
          "over the floor in frames 8 to 10, so it breaks the phase 2 water surface (12 px) by a row; round 7 drew a "
          "1 to 2 row sliver on the floor. Tilted, the two mouldings sit flush with the drum, so its long edges step in "
          "even runs with no 1 px bumps; past 45 degrees each flute keeps a 1 px C2 shadow line on the side away from "
          "the key; on the steep cornice the outer weed clump is dropped, so the corner is one step, not two. Frame 5 "
          "(contact): the 45 degree edges are closed to 2 px Ink runs and the spray is in 2 px clusters (columns "
          "stepped 2 px at the crown and foot, drops full 4 x 3). No frame-count, timing, cell or anchor change.",
          "",
          "## Round 9 changes", "",
          "From critic-r8-A.md and critic-r8-B.md. arena_cask_fall now ships and, with arena_cask, arena_shelf, "
          "arena_die and arena_bell, was not touched (their strips and sprite.json are byte-identical to round 8, "
          "checked with md5).", "",
          "- arena_chips: burst is now 8 frames, was 7 (strip renamed _strip08); frame_ms 60, 60, 60, 70, 70, 70, 80, "
          "120 = 590 ms, was 530 ms. The lean is a rigid rotation, not a shear: the chips that tip are drawn as one "
          "block turned about the top right corner of the third (staying) chip, each cell pixel mapped back into the "
          "upright column and shaded in screen space from the top key (lit row on every up-facing edge, the turn tone "
          "on the block's underside, the 2 px groove between chips), so the bands stay parallel to the tilt and the "
          "long Ink edges step evenly. Burst 2 (new, 60 ms) is the tip onset: the upper six at 8 degrees, the top two "
          "lifting a further 6. Burst 3: four chips at 30 degrees as one block, two shed. Burst 4: the last two at 56 "
          "degrees going over. Burst 5: one chip hanging off the edge at 16 degrees. The white impact puff is closed "
          "on the floor row too: F3 under it on burst 0 (the rim), Ink on burst 1 (the squash, where the puff is now in "
          "an Ink line, not the rim). The pile is now Bone, Gold, Velvet bottom-up (the stack alternates B G V B V G V B "
          "V, so no two Velvet chips touch), its Velvet top a tone up (V5 band and face, V6 lip) in every frame from "
          "burst 2; four of the six loose chips come to rest face up (9 x 5 ovals), one flat, one on its rim. Bone "
          "chips shade top to bottom (an N7 top band with an N8 highlight, an N6 lower band, only the 2 px right flank "
          "N5) instead of split lit and grey halves. Every Ink pixel that met the line only at a corner in burst 1 to 7 "
          "has a neighbour. Cell and anchor unchanged. The 23 non-Ink, non-F3 edge pixels on fall frame 0 that critic "
          "B attributed to the edge inserts are the N6 and N7 speed streaks above the stack (x 21, 27, 36, 42, rows 0 "
          "to 8), unlined by rule as on arena_cask_fall.",
          "- arena_pulpit: the contact splash in topple 5 to 7 is a crown of tapering water spikes, modelled on the "
          "shipped cask's ale crown: a low dome round the strike and four spikes per frame, each a capsule from a 2.6 "
          "to 3 px root to a 0.8 px tip, leaning outward (T5 body, T6 on every up-facing edge and over each tip, T4 on "
          "the two surface rows, Ink line). Frame 5 rises 11 to 16 px, frame 6 is the tallest (15 to 23 px, the first "
          "two 2 x 2 drops leaving), frame 7 breaks to low stubs and six 2 x 2 drops arcing out; the drops in 8 to 10 "
          "are 2 x 2 (T6 over T5, Ink line), falling back. The upturned lectern keeps its 22 px N6 lit edge (its two "
          "end pixels stay Ink, closing the line) over a new C4 wet face row the full width. Frames 0 to 2 carry no "
          "loose flecks. Tipped, the drum's foot is a straight cut (pre-transform row 83), so in frame 2 the fluted "
          "base is part of one rigid drum stepping in even runs with the panel above, not a ragged skirt. The held "
          "wreck (frames 8 to 10): the hymnal lies at the left of the sunk body (x 72 to 95) and the lectern beside "
          "it (x 95 to 118), so the cornice end (x 128 to 134) stands 5 px proud of the slab, lit N7, clear of both: "
          "the pulpit cue. Every Ink pixel that met the line only at a corner (the stair rail, the tilted outlines) "
          "now has a neighbour in idle and topple, which takes the tilted frames' single-colour pixels from 20 to 46 "
          "down to 0 to 3. No frame-count, timing, cell or anchor change.",
          "",
          "Single-colour pixels per frame (critic B's proxy: opaque pixels with no 4-neighbour of the same colour), "
          "round 9:", ""] + singles_lines() + [
          "",
          "Body:bg contrast, critic B's method (critic-r5-B.md, Method): WCAG ratio of the median and 90th percentile "
          "luminance of the non-Ink opaque pixels against the act's dominant background (cellar #0E0A12, basin "
          "#02090C, ring #0A030C), per frame:",
          ""] + body_bg_lines() + [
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
