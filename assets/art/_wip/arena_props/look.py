"""Quick look: frames of every anim of a prop at k x over two backgrounds."""
import sys
from PIL import Image
from lib import RGB


def sheet(anims, k=4, bgs=("N3", "T2")):
    rows = []
    for name, frs in anims.items():
        w, h = frs[0].size
        row = Image.new("RGBA", ((w + 2) * len(frs) * k, (h + 2) * k * len(bgs)), (0, 0, 0, 255))
        for j, bg in enumerate(bgs):
            for i, f in enumerate(frs):
                tile = Image.new("RGBA", (w, h), RGB[bg] + (255,))
                tile.alpha_composite(f)
                row.paste(tile.resize((w * k, h * k), Image.NEAREST), (i * (w + 2) * k, j * (h + 2) * k))
        rows.append(row)
    W = max(r.width for r in rows)
    H = sum(r.height + 4 for r in rows)
    out = Image.new("RGBA", (W, H), (60, 60, 60, 255))
    y = 0
    for r in rows:
        out.paste(r, (0, y))
        y += r.height + 4
    return out


def column(frames, k=4, bg="N3"):
    w, h = frames[0].size
    out = Image.new("RGBA", (w * k, (h + 2) * k * len(frames)), (0, 0, 0, 255))
    for i, f in enumerate(frames):
        t = Image.new("RGBA", (w, h), RGB[bg] + (255,))
        t.alpha_composite(f)
        out.paste(t.resize((w * k, h * k), Image.NEAREST), (0, i * (h + 2) * k))
    return out
