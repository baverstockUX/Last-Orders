"""preview.py: one card's figure end at 4x for self-review (not shipped).
    python3 preview.py <card id> [<card id> ...] -> /tmp/6d/prev.png"""
import sys
from PIL import Image
import build, kit
ims = []
for cid in sys.argv[1:]:
    mod, variant, letter, stripe, fam = build.CARDS[cid]
    im = build.compose(kit.backdrop(letter, stripe, stripe is not None), mod.build(variant), build.WALL[letter])
    ims.append(im.crop((0, 0, 176, im.height)))
w = sum(i.width for i in ims)
s = Image.new("RGBA", (w, ims[0].height))
x = 0
for i in ims:
    s.paste(i, (x, 0)); x += i.width
k = 4 if len(ims) <= 2 else 3
s.resize((s.width * k, s.height * k), Image.NEAREST).save("/tmp/6d/prev.png")
