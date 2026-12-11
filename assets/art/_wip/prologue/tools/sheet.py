"""Contact sheet of props at a scale over a background colour, beside the
Newcomer idle frame 0, ground-aligned. Usage: sheet.py OUT SCALE files..."""
import sys, os
from PIL import Image
out, sc = sys.argv[1], int(sys.argv[2])
files = sys.argv[3:]
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..', '..', '..'))
nc = Image.open(os.path.join(ROOT, 'assets/art/sprites/newcomer/char_newcomer_idle_strip06.png')).crop((40, 0, 88, 80))
ims = [nc] + [Image.open(f).convert('RGBA') for f in files]
W = sum(i.width for i in ims) + 6 * (len(ims) + 1)
Hh = max(i.height for i in ims) + 8
bg = Image.new('RGBA', (W, Hh), (31, 53, 80, 255))
x = 6
for i in ims:
    bg.alpha_composite(i, (x, Hh - 4 - i.height)); x += i.width + 6
bg.resize((W * sc, Hh * sc), Image.NEAREST).save(out)
