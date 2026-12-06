import sys, os, importlib.util
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from pix import render, check
def load(path):
    spec = importlib.util.spec_from_file_location(os.path.basename(path)[:-3], path)
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    return m.SPECS
def preview(imgs, out, scale=8, cols=8, bg=(0x1C, 0x16, 0x22, 255), bg2=(0x5C, 0x33, 0x24, 255)):
    n = len(imgs)
    cell = 24 * scale + 6
    rows = (n + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * cell + 6, rows * cell * 1 + 6), bg)
    for i, (k, im) in enumerate(imgs):
        p = Image.fromarray(im).resize((24 * scale, 24 * scale), Image.NEAREST)
        x, y = 6 + (i % cols) * cell, 6 + (i // cols) * cell
        sheet.alpha_composite(p, (x, y))
    sheet.save(out)
if __name__ == "__main__":
    outdir = sys.argv[1]; prev = sys.argv[2]
    os.makedirs(outdir, exist_ok=True)
    imgs = []
    for f in sys.argv[3:]:
        for k, spec in load(f).items():
            im = render(spec)
            ck = check(im)
            if ck["off"] or ck["alpha_bad"] or len(ck["ramps"]) > 1:
                print("CHECK", k, ck)
            Image.fromarray(im).save(os.path.join(outdir, k.replace("/", "__") + ".png"))
            imgs.append((k, im))
    preview(imgs, prev, 8, cols=min(8, len(imgs)))
