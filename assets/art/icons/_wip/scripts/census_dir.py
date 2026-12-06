"""Census of the shipped icon PNGs under a folder (default: the repo icons).
Usage: census_dir.py [root] [--json out.json]"""
import sys, os, glob, json
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from census import census
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))

def run(root):
    rows = {}
    for p in sorted(glob.glob(os.path.join(root, "*s", "icon_*.png"))):
        im = np.array(Image.open(p).convert("RGBA"))
        rows[os.path.basename(p)[5:-4]] = census(im)
    return rows

if __name__ == "__main__":
    root = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith("--") else ROOT
    rows = run(root)
    if "--json" in sys.argv:
        json.dump(rows, open(sys.argv[sys.argv.index("--json") + 1], "w"), indent=1)
    n16 = [k for k in rows if k.endswith("16x16")]
    print("files", len(rows))
    print("16px over 8 colours:", [(k, v["colours"]) for k, v in rows.items() if k.endswith("16x16") and v["colours"] > 8])
    print("trio:", [k for k, v in rows.items() if v["trio"]])
    print("F3:", [(k, v["f3"]) for k, v in rows.items() if v["f3"]])
    print("edge cut:", [(k, len(v["edge"])) for k, v in rows.items() if v["edge"]])
    print("specks 16:", sorted([(v["specks"], k) for k, v in rows.items() if k.endswith("16x16")], reverse=True)[:12])
    print("specks 24:", sorted([(v["specks"], k) for k, v in rows.items() if k.endswith("24x24")], reverse=True)[:12])
