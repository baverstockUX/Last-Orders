import json, sys
from PIL import Image, ImageDraw
src, out, n = sys.argv[1], sys.argv[2], int(sys.argv[3])
rows = [json.loads(l) for l in open(src + '/frames.jsonl')]
W, H, K = 130, 230, 2
cx, cy = int(rows[0]['x']), int(rows[0]['y'])
sheet = Image.new('RGB', (n * W * K, H * K + 34), (14, 10, 18))
d = ImageDraw.Draw(sheet)
for i in range(n):
    r = rows[i]
    im = Image.open('%s/f%02d.png' % (src, i)).convert('RGB')
    c = im.crop((cx - 80, cy - 210, cx - 80 + W, cy - 210 + H)).resize((W * K, H * K), Image.NEAREST)
    sheet.paste(c, (i * W * K, 0))
    lab = '%d ms  %s' % (r['ms'], ('imminent %dpx' % r['rim_px']) if r['imminent'] else (('tell %dpx' % r['rim_px']) if r['active'] else 'released'))
    d.text((i * W * K + 6, H * K + 8), lab, fill=(244, 237, 225))
    d.line([(i * W * K, 0), (i * W * K, H * K + 34)], fill=(14, 10, 18), width=2)
sheet.save(out)
