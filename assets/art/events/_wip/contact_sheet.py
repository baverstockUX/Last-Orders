#!/usr/bin/env python3
"""Contact sheet of the event plates in data/events.json order, with the
event id over each plate. Usage: contact_sheet.py OUT.png [scale] [dir]
(scale 1 or 2, nearest neighbour; dir defaults to assets/art/events)."""
import json
import os
import sys

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import plate_names  # noqa: E402
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))


def order():
    d = json.load(open(os.path.join(ROOT, "data", "events.json")))
    evs = d.get("events", d) if isinstance(d, dict) else d
    ids = list(evs.keys()) if isinstance(evs, dict) else [e["id"] for e in evs]
    return ids


def main():
    out = sys.argv[1]
    sc = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    src = sys.argv[3] if len(sys.argv) > 3 else os.path.join(ROOT, "assets", "art", "events")
    ids = [i for i in order() if plate_names.find(src, i)]
    cols = 4
    pw, ph, lab, gap = 256 * sc, 192 * sc, 12, 6
    rows = (len(ids) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * (pw + gap) + gap, rows * (ph + lab + gap) + gap), (28, 22, 34))
    d = ImageDraw.Draw(sheet)
    for n, i in enumerate(ids):
        x = gap + (n % cols) * (pw + gap)
        y = gap + (n // cols) * (ph + lab + gap)
        d.text((x, y), i, fill=(203, 191, 184))
        im = Image.open(plate_names.find(src, i)).convert("RGB")
        sheet.paste(im.resize((pw, ph), Image.NEAREST), (x, y + lab))
    sheet.save(out)
    print(out, len(ids), "plates")


if __name__ == "__main__":
    main()
