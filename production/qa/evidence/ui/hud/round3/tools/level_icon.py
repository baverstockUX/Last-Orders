"""icon_level-up_16x16.png: the LEVEL UP glyph, a double up-chevron in the
XP colours (Straw W6 and Honey W5, art bible 4.3 keeps Gold, Spark and the
starburst for crits), lit from the top, 1 px Ink outline."""
import sys
from PIL import Image
sys.path.insert(0, '/tmp/hud_r3')
from pal import rgba, check
W, H = 16, 16; C = 7; HW = 5; T = 3
g = [['.'] * W for _ in range(H)]
def chevron(a, rows):
    for y in range(H):
        for x in range(W):
            dx = abs(x - C)
            if dx > HW: continue
            k = y - (a + dx)
            if 0 <= k < T:
                g[y][x] = rows[k]
chevron(1, ['s', 's', 'h'])
chevron(7, ['s', 'h', 'h'])
out = [r[:] for r in g]
for y in range(H):
    for x in range(W):
        if g[y][x] != '.': continue
        for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < W and 0 <= ny < H and g[ny][nx] != '.':
                out[y][x] = 'k'; break
for r in out: print(''.join(r))
KEY = {'k': 'N1', 's': 'W6', 'h': 'W5'}
im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
for y in range(H):
    for x in range(W):
        if out[y][x] in KEY: im.putpixel((x, y), rgba(KEY[out[y][x]]))
im.save(sys.argv[1] if len(sys.argv) > 1 else '/tmp/hud_r3/art/icon_level-up_16x16.png')
print('bad', check(im))
