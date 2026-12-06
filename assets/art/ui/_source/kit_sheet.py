"""Contact sheets of the UI kit art for evidence.

Draws every PNG under assets/art/ui/frames/ and assets/art/ui/widgets/ on a
Soot ground at a whole-number scale, each labelled with its file name, so a
reviewer can see the whole kit at 1x and zoomed. With --old DIR (a copy of an
earlier frames/ and widgets/), it also draws a before and after sheet of every
piece whose name exists in both.

    python3 -I assets/art/ui/_source/kit_sheet.py --out DIR [--old DIR]

Writes DIR/sheet_kit_1x.png, DIR/sheet_kit_4x.png and, with --old,
DIR/sheet_before_after_4x.png. Labels use Pillow's own font: they are notes
on the sheet, not game art.
"""
import argparse
import os
import sys

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.dirname(HERE)
FOLDERS = ("frames", "widgets")
GROUND = (28, 22, 34, 255)    # Soot N2
CELL = (46, 37, 54, 255)      # Umbra N3, behind each piece so its edge shows
LABEL = (203, 191, 184, 255)  # Bone N7


def kit_files(root):
    out = []
    for folder in FOLDERS:
        d = os.path.join(root, folder)
        if not os.path.isdir(d):
            continue
        for name in sorted(os.listdir(d)):
            if name.endswith(".png"):
                out.append((folder, name))
    return out


def font(size):
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


# Old piece keys that were renamed, mapped to their new keys.
RENAMED = {"ui_tab_hovered": "ui_tab_hover", "ui_tab_unselected": "ui_tab_normal"}


def piece_key(name):
    """ui_btn_hover_96x24.png -> ui_btn_hover (art bible 8.4 names)."""
    stem = name[:-4]
    head, _, tail = stem.rpartition("_")
    return head if "x" in tail and tail.replace("x", "").isdigit() else stem


def label_of(name):
    return name[3:-4] if name.startswith("ui_") else name[:-4]


def sheet(items, scale, width, label_size):
    """items: list of (label, [Image, ...]). Flow layout, left to right."""
    f = font(label_size)
    pad = 6 * max(1, scale // 2)
    gap = 4 * scale if scale > 1 else 4
    cells = []
    for text, images in items:
        iw = sum(im.width * scale for im in images) + gap * (len(images) - 1) + 2 * pad
        ih = max(im.height * scale for im in images) + 2 * pad
        tw = int(f.getlength(text)) + 4
        cells.append((text, images, max(iw, tw), ih + label_size + 6))
    x = y = 8
    row_h = 0
    places = []
    for cell in cells:
        if x + cell[2] > width - 8 and x > 8:
            x = 8
            y += row_h + 8
            row_h = 0
        places.append((x, y))
        x += cell[2] + 8
        row_h = max(row_h, cell[3])
    out = Image.new("RGBA", (width, y + row_h + 8), GROUND)
    draw = ImageDraw.Draw(out)
    for (text, images, cw, ch), (px, py) in zip(cells, places):
        draw.text((px + 2, py), text, fill=LABEL, font=f)
        top = py + label_size + 6
        ih = ch - label_size - 6
        draw.rectangle((px, top, px + cw - 1, top + ih - 1), fill=CELL)
        ix = px + pad
        for im in images:
            big = im.resize((im.width * scale, im.height * scale), Image.NEAREST)
            out.alpha_composite(big, (ix, top + pad))
            ix += big.width + gap
    return out


def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", required=True)
    ap.add_argument("--old")
    args = ap.parse_args(argv)
    os.makedirs(args.out, exist_ok=True)
    files = kit_files(ART)
    items = []
    for folder, name in files:
        items.append((label_of(name), [Image.open(os.path.join(ART, folder, name)).convert("RGBA")]))
    sheet(items, 1, 1280, 10).save(os.path.join(args.out, "sheet_kit_1x.png"))
    sheet(items, 4, 2400, 18).save(os.path.join(args.out, "sheet_kit_4x.png"))
    print("sheets: %d pieces" % len(items))
    if args.old:
        # Match pieces by name and state, ignoring the size suffix, so a
        # piece that grew (buttons 48 to 96 wide) or a renamed tab state
        # still pairs with its old self.
        old_by_key = {}
        for folder, name in kit_files(args.old):
            key = piece_key(name)
            old_by_key[RENAMED.get(key, key)] = os.path.join(args.old, folder, name)
        pairs = []
        for folder, name in files:
            old = old_by_key.get(piece_key(name))
            if old:
                pairs.append(("%s (before, after)" % label_of(name),
                              [Image.open(old).convert("RGBA"),
                               Image.open(os.path.join(ART, folder, name)).convert("RGBA")]))
        sheet(pairs, 4, 2400, 18).save(os.path.join(args.out, "sheet_before_after_4x.png"))
        print("before and after: %d pieces" % len(pairs))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
