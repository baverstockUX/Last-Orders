#!/usr/bin/env python3
"""Ghost working view: raw cells, then tinted over the tavern wall with the
ghost table in front, at a zoom. gview.py OUT ZOOM CELL [CELL ...]"""
import os
import sys

sys.dont_write_bytecode = True  # no __pycache__ in the _wip folders (lute/ is not ours)
from PIL import Image
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from view import cell  # noqa: E402
import props  # noqa: E402

if __name__ == "__main__":
    out, z = sys.argv[1], int(sys.argv[2])
    cells = [cell(s) for s in sys.argv[3:]]
    W, H = 96, 80
    sheet = Image.new("RGBA", (len(cells) * (W * z + 4), 2 * (H * z + 4)), (0x1C, 0x16, 0x22, 255))
    for i, c in enumerate(cells):
        b = Image.new("RGBA", (W, H), (0x2E, 0x25, 0x36, 255))
        b.alpha_composite(c)
        sheet.paste(b.resize((W * z, H * z), Image.NEAREST), (i * (W * z + 4), 0))
        t = Image.new("RGBA", (W, H + 2), (0x3A, 0x1F, 0x1A, 255))
        t.alpha_composite(props.tint(c), (0, 0))
        props.ghost_table(t, 48 + 18, H + 2)
        sheet.paste(t.crop((0, 0, W, H)).resize((W * z, H * z), Image.NEAREST), (i * (W * z + 4), H * z + 4))
    sheet.save(out)
