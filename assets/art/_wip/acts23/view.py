"""Preview helper: view.py ID anim:frame[,anim:frame...] [scale] -> /tmp/view_ID.png"""
import json, os, sys
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
import pix
root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))
eid = sys.argv[1]
sel = sys.argv[2].split(",")
scale = int(sys.argv[3]) if len(sys.argv) > 3 else 5
bgk = sys.argv[4] if len(sys.argv) > 4 else "N3"
d = os.path.join(root, "assets/art/sprites", eid)
js = json.load(open(os.path.join(d, "sprite.json")))
cw, ch = js["cell"]
crop = None
ims = []
for s in sel:
    a, i = s.split(":")
    st = Image.open(os.path.join(d, js["anims"][a]["file"]))
    ims.append(st.crop((int(i) * cw, 0, (int(i) + 1) * cw, ch)))
out = Image.new("RGBA", (cw * scale * len(ims), ch * scale), pix.RGB[bgk] + (255,))
for k, im in enumerate(ims):
    out.alpha_composite(im.resize((cw * scale, ch * scale), Image.NEAREST), (k * cw * scale, 0))
out.save("/tmp/view_%s.png" % eid)
print(out.size)
