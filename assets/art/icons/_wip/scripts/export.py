"""Render every spec, write the 24 px icons (and 16 px HUD relics) into the
repo, plus previews."""
import sys, os, glob, json
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from pix import render, check
from build import load, preview
from small import small
REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
FIX16 = {}
fixp = os.path.join(os.path.dirname(__file__), "..", "specs", "fix16.py")
if os.path.exists(fixp):
    FIX16 = load(fixp)
def fname(kind, id_, size):
    return "icon_%s-%s_%dx%d.png" % (kind, id_.replace("_", "-"), size, size)
def main():
    specs = {}
    for f in sorted(glob.glob(os.path.join(os.path.dirname(__file__), "..", "specs", "*.py"))):
        if os.path.basename(f) in ("test_specs.py", "fix16.py"):
            continue
        specs.update(load(f))
    report = {}
    all24, all16 = [], []
    for key, spec in specs.items():
        kind, id_ = key.split("/")
        im = render(spec)
        d = os.path.join(REPO, kind + "s"); os.makedirs(d, exist_ok=True)
        Image.fromarray(im).save(os.path.join(d, fname(kind, id_, 24)))
        report[key] = check(im)
        all24.append((key, im))
        if kind == "relic":
            if key in FIX16:
                sm = render(dict(FIX16[key], size=16)) if "map" in FIX16[key] else small(im)
            else:
                sm = small(Image.fromarray(im))
            Image.fromarray(sm).save(os.path.join(d, fname(kind, id_, 16)))
            all16.append((key, sm))
    print(len(all24), "icons;", len(all16), "hud icons")
    bad = {k: v for k, v in report.items() if v["off"] or v["alpha_bad"] or len(v["ramps"]) > 1}
    print("checks:", bad or "all on palette, binary alpha, at most one ramp")
    json.dump(report, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "check.json"), "w"), indent=1)
    return all24, all16
if __name__ == "__main__":
    main()
