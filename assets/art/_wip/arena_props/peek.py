"""Writes /tmp/peek_<eid>.png: every anim of a built sprite at k x on its act colour."""
import sys
from PIL import Image
from lib import RGB, load_sprite

ACT = {"arena_cask": "N2", "arena_cask_fall": "N2", "arena_shelf": "N2", "arena_bell": "T1", "arena_pulpit": "T1",
       "arena_die": "V1", "arena_chips": "V1"}
eid = sys.argv[1]
k = int(sys.argv[2]) if len(sys.argv) > 2 else 4
only = sys.argv[3].split(",") if len(sys.argv) > 3 else None
js, an = load_sprite(eid)
cw, ch = js["cell"]
rows = [(n, f) for n, f in an.items() if not only or n in only]
W = max(len(f) for n, f in rows) * (cw + 2) * k
H = len(rows) * (ch + 2) * k
out = Image.new("RGBA", (W, H), (90, 90, 90, 255))
for r, (n, frs) in enumerate(rows):
    for i, f in enumerate(frs):
        t = Image.new("RGBA", (cw, ch), RGB[ACT[eid]] + (255,))
        t.alpha_composite(f)
        out.paste(t.resize((cw * k, ch * k), Image.NEAREST), (i * (cw + 2) * k, r * (ch + 2) * k))
out.save(f"/tmp/peek_{eid}.png")
print(out.size)
