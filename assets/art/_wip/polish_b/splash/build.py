"""build.py: writes every boss splash card and its evidence sheets.

Run from the repo root:
    python3 assets/art/_wip/polish_b/splash/build.py [--only=<card id>]

Outputs (bible 8.4 names):
    assets/art/ui/splash/ui_splash-<id>_backdrop_384x96.png
    assets/art/ui/splash/ui_splash-<id>_figure_128x120.png
Evidence (production/qa/evidence/polish-b/p6-art/splash/):
    sheet_<family>_4x.png   each card of a boss and its forms on the room wall
    sheet_all_1x.png, sheet_all_2x.png   every card, as the player sees it
"""
from __future__ import annotations

import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", "..", ".."))
sys.path.insert(0, HERE)
import kit  # noqa: E402
import warden  # noqa: E402

try:
    import rat_king, choirmaster, lantern_keeper, champion, croupier  # noqa: E401,E402
except ImportError:
    rat_king = choirmaster = lantern_keeper = champion = croupier = None

OUT = os.path.join(ROOT, "assets", "art", "ui", "splash")
EVID = os.path.join(ROOT, "production", "qa", "evidence", "polish-b", "p6-art", "splash")

#: card id -> (module, variant, backdrop ramp, tint stripe key, family)
CARDS = {
    "cellar_warden": (warden, "base", "M", None, "cellar_warden"),
    "iron_warden": (warden, "iron_warden", "M", "N6", "cellar_warden"),
    "ratcatcher_warden": (warden, "ratcatcher_warden", "M", "W4", "cellar_warden"),
    "rat_king": (rat_king, "base", "M", None, "rat_king"),
    "plague_king": (rat_king, "plague_king", "M", "L2", "rat_king"),
    "gilded_king": (rat_king, "gilded_king", "M", "F5", "rat_king"),
    "drowned_choirmaster": (choirmaster, "base", "T", None, "drowned_choirmaster"),
    "tidal_choirmaster": (choirmaster, "tidal_choirmaster", "T", "C4", "drowned_choirmaster"),
    "bellwether": (choirmaster, "bellwether", "T", "N7", "drowned_choirmaster"),
    "lantern_keeper": (lantern_keeper, "base", "T", None, "lantern_keeper"),
    "croupiers_champion": (champion, "base", "V", None, "croupiers_champion"),
    "high_roller": (champion, "high_roller", "V", "V5", "croupiers_champion"),
    "loan_champion": (champion, "loan_champion", "V", "W5", "croupiers_champion"),
    "croupier": (croupier, "base", "V", None, "croupier"),
}
#: Room wall colours the cards are judged against (act ambience over brick).
WALL = {"M": (30, 24, 36), "T": (16, 30, 38), "V": (30, 16, 32)}


def names(card_id: str) -> tuple[str, str]:
    slug = card_id.replace("_", "-")
    return ("ui_splash-%s_backdrop_%dx%d.png" % (slug, kit.CARD_W, kit.CARD_H),
            "ui_splash-%s_figure_%dx%d.png" % (slug, kit.W, kit.H))


def compose(back: Image.Image, fig: Image.Image, wall) -> Image.Image:
    im = Image.new("RGBA", (kit.CARD_W + 16, kit.H + 12), wall + (255,))
    im.alpha_composite(back, (8, 6 + kit.BREAK_OUT))
    im.alpha_composite(fig, (8, 6))
    return im


def main() -> None:
    only = [a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--only=")]
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(EVID, exist_ok=True)
    comps: dict[str, Image.Image] = {}
    fams: dict[str, list[str]] = {}
    for cid, (mod, variant, letter, stripe, fam) in CARDS.items():
        if mod is None or (only and cid not in only):
            continue
        back = kit.backdrop(letter, stripe, veteran=stripe is not None)
        fig = mod.build(variant)
        assert fig.size == (kit.W, kit.H), cid
        n_b = kit.check_palette(back, letter, cid + " backdrop")
        n_f = kit.check_palette(fig, mod.ACCENT, cid + " figure")
        bn, fn = names(cid)
        back.save(os.path.join(OUT, bn))
        fig.save(os.path.join(OUT, fn))
        comps[cid] = compose(back, fig, WALL[letter])
        fams.setdefault(fam, []).append(cid)
        print("%-20s backdrop %2d colours, figure %2d colours, figure orphans %d" % (cid, n_b, n_f, kit.orphans(fig)))
    for fam, ids in fams.items():
        w, h = comps[ids[0]].size
        sheet = Image.new("RGBA", (w, h * len(ids)), (0, 0, 0, 255))
        for i, cid in enumerate(ids):
            sheet.paste(comps[cid], (0, i * h))
        sheet.resize((w * 4, h * len(ids) * 4), Image.NEAREST).save(os.path.join(EVID, "sheet_%s_4x.png" % fam))
    if comps and not only:
        ids = list(comps)
        w, h = comps[ids[0]].size
        cols = 2
        rows = (len(ids) + 1) // cols
        sheet = Image.new("RGBA", (w * cols, h * rows), (0, 0, 0, 255))
        for i, cid in enumerate(ids):
            sheet.paste(comps[cid], ((i % cols) * w, (i // cols) * h))
        sheet.save(os.path.join(EVID, "sheet_all_1x.png"))
        sheet.resize((w * cols * 2, h * rows * 2), Image.NEAREST).save(os.path.join(EVID, "sheet_all_2x.png"))


if __name__ == "__main__":
    main()
