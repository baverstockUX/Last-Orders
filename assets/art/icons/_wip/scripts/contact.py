"""Contact sheets of the shipped icons: 1x and 4x on Soot, Parchment, and a
card-circle backing, in data-file order with ids."""
import sys, os, json
from PIL import Image, ImageDraw
REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "..", ".."))
ORDER = []
for kind in ["relic", "perk", "consumable", "spell", "weapon"]:
    d = json.load(open(os.path.join(REPO, "data", kind + "s.json")))[kind + "s"]
    ORDER += [(kind, e["id"]) for e in d]
def path(kind, id_, size=24):
    return os.path.join(REPO, "assets/art/icons", kind + "s", "icon_%s-%s_%dx%d.png" % (kind, id_.replace("_", "-"), size, size))
def sheet(scale, out, cols=16, bg=(0x1C, 0x16, 0x22, 255), size=24, items=None, pad=None):
    items = items or ORDER
    pad = pad if pad is not None else max(2, scale * 2)
    cell = size * scale + pad
    rows = (len(items) + cols - 1) // cols
    im = Image.new("RGBA", (cols * cell + pad, rows * cell + pad), bg)
    for i, (k, d) in enumerate(items):
        p = path(k, d, size)
        if not os.path.exists(p):
            continue
        ic = Image.open(p).convert("RGBA")
        if scale != 1:
            ic = ic.resize((size * scale, size * scale), Image.NEAREST)
        im.alpha_composite(ic, (pad + (i % cols) * cell, pad + (i // cols) * cell))
    im.save(out)
    return im
if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    sheet(1, os.path.join(out, "contact_1x.png"))
    sheet(4, os.path.join(out, "contact_4x.png"))
    sheet(1, os.path.join(out, "contact_1x_parchment.png"), bg=(0xF2, 0xCF, 0x8C, 255))
    rel = [o for o in ORDER if o[0] == "relic"]
    sheet(1, os.path.join(out, "contact_hud16_1x.png"), size=16, items=rel)
    sheet(4, os.path.join(out, "contact_hud16_4x.png"), size=16, items=rel)
