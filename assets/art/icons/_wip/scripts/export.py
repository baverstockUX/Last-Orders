"""Render every spec into the repo: the 24 px icons from the item spec files
and the 16 px HUD relic icons from specs/hud16.py, each drawn at its own
size. Prints observations (palette, alpha, accent ramps, colour counts, the
gilded trio, Ember red, outline cut by the canvas edge) and writes them to
_wip/check.json. Fails if a relic has no 16 px drawing."""
import sys, os, glob, json
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from pix import render, check
from build import load
from census import census
REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
SPEC_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "specs")


def fname(kind, id_, size):
    return "icon_%s-%s_%dx%d.png" % (kind, id_.replace("_", "-"), size, size)


def load_all():
    """24 px specs and 16 px HUD specs. Round 3 redraws in specs/round3/
    load after the round 2 files and replace their entries: files named
    hud16*.py hold 16 px drawings, the rest 24 px ones."""
    specs, hud = {}, {}
    for d in (SPEC_DIR, os.path.join(SPEC_DIR, "round3")):
        for f in sorted(glob.glob(os.path.join(d, "*.py"))):
            b = os.path.basename(f)
            if b == "test_specs.py":
                continue
            (hud if b.startswith("hud16") else specs).update(load(f))
    return specs, hud


def main():
    specs, hud = load_all()
    report = {}
    all24, all16 = [], []
    for key, spec in specs.items():
        kind, id_ = key.split("/")
        im = render(spec)
        d = os.path.join(REPO, kind + "s"); os.makedirs(d, exist_ok=True)
        Image.fromarray(im).save(os.path.join(d, fname(kind, id_, 24)))
        report[fname(kind, id_, 24)] = dict(check(im), **census(im))
        all24.append((key, im))
        if kind == "relic":
            if key not in hud:
                raise SystemExit("no 16 px drawing for %s in specs/hud16.py" % key)
            sm = render(dict(hud[key], size=16))
            Image.fromarray(sm).save(os.path.join(d, fname(kind, id_, 16)))
            report[fname(kind, id_, 16)] = dict(check(sm), **census(sm))
            all16.append((key, sm))
    print(len(all24), "icons;", len(all16), "hud icons")
    bad = {k: v for k, v in report.items() if v["off"] or v["alpha_bad"] or len(v["ramps"]) > 1}
    print("palette, alpha, ramps:", bad or "all on palette, binary alpha, at most one ramp")
    print("16 px over 8 colours:", [k for k, v in report.items() if k.endswith("16x16.png") and v["colours"] > 8] or "none")
    print("gilded trio:", [k for k, v in report.items() if v["trio"]] or "none")
    print("Ember red F3:", [(k, v["f3"]) for k, v in report.items() if v["f3"]] or "none")
    print("outline cut by the edge:", [k for k, v in report.items() if v["edge"]] or "none")
    json.dump(report, open(os.path.join(SPEC_DIR, "..", "check.json"), "w"), indent=1, default=list)
    return all24, all16


if __name__ == "__main__":
    main()
