"""Tell rhythm strip (art round 4, lane combat): picks frames from a
tell_strip_bench run (fixed 60 fps, every frame), crops each on the union of
the enemy's drawn boxes over the picked frames plus a margin, scales 2x
nearest, and labels game time, phase, rim colour step and width."""
import json, sys
from PIL import Image, ImageDraw
src, out = sys.argv[1], sys.argv[2]
rows = [json.loads(l) for l in open(src + '/frames.jsonl')]
def pick():
    sel = [0, 1, 2]
    wind = [r['i'] for r in rows if r['active'] and not r['imminent']]
    imm = [r['i'] for r in rows if r['imminent']]
    rel = [r['i'] for r in rows if not r['active']]
    sel += [wind[len(wind) // 2], wind[-1]]
    # imminent: every frame where the pulse changes beat, plus first and last
    last = None
    for i in imm:
        c = rows[i]['rim']
        if c != last:
            sel.append(i)
            last = c
    sel.append(imm[-1])
    sel += [rel[0], rel[min(5, len(rel) - 1)]]
    return sorted(set(sel))
idx = pick()
x0 = min(rows[i]['box'][0] for i in idx) - 40
y0 = min(rows[i]['box'][1] for i in idx) - 90
x1 = max(rows[i]['box'][2] for i in idx) + 40
y1 = max(rows[i]['box'][3] for i in idx) + 12
W, H, K = int(x1 - x0), int(y1 - y0), 2
step = {'b3322f': 'F3', 'e0602f': 'F4'}
per = (len(idx) + 1) // 2 if len(idx) > 6 else len(idx)  # two rows past six panels
nrows = (len(idx) + per - 1) // per
PH = H * K + 44
sheet = Image.new('RGB', (per * W * K, nrows * PH), (14, 10, 18))
d = ImageDraw.Draw(sheet)
for n, i in enumerate(idx):
    r = rows[i]
    im = Image.open('%s/f%02d.png' % (src, i)).convert('RGB')
    c = im.crop((int(x0), int(y0), int(x0) + W, int(y0) + H)).resize((W * K, H * K), Image.NEAREST)
    px, py = (n % per) * W * K, (n // per) * PH
    sheet.paste(c, (px, py))
    if r['flash']:
        ph = 'Candle flash'
    elif r['imminent']:
        ph = 'imminent %s %dpx' % (step.get(r['rim'], r['rim']), r['rim_px'])
    elif r['active']:
        ph = 'wind-up %s %dpx' % (step.get(r['rim'], r['rim']), r['rim_px'])
    else:
        ph = 'released'
    d.text((px + 6, py + H * K + 6), '%d ms (frame %d)' % (r['ms'], r['frame']), fill=(244, 237, 225))
    d.text((px + 6, py + H * K + 24), ph, fill=(244, 237, 225))
    d.line([(px, py), (px, py + PH)], fill=(14, 10, 18), width=3)
sheet.save(out)
print(out, sheet.size, idx)
