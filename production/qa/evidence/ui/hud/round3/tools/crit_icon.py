"""icon_crit-star_16x16.png: the crit glyph beside "NAT 20! CRIT".
Hand-placed 8-ray star (art bible 4.3): upright rays 1 px Spark with Gold
tips, diagonals 2 px stairs, a Candle heart in a Spark diamond, Flame on
the lower diagonals (light from the top), 1 px Ink outline."""
import sys
from PIL import Image
sys.path.insert(0, '/tmp/hud_r3')
from pal import rgba, check
N = 15; C = 7
px = {}
def mirror(x, y, ch, ch_low=None):
    for sx in (1, -1):
        for sy in (1, -1):
            c = ch if sy > 0 or ch_low is None else ch_low
            px[(C + sx * (x - C), C + sy * (y - C))] = c
# core
for y in range(N):
    for x in range(N):
        m = abs(x - C) + abs(y - C)
        if m <= 1: px[(x, y)] = 'w'
        elif m == 2: px[(x, y)] = 'S'
# upright rays (up/down) and sideways rays
for (x, y, ch) in [(7, 1, 'G'), (7, 2, 'S'), (7, 3, 'S'), (7, 4, 'S')]:
    px[(x, y)] = ch; px[(x, 2 * C - y)] = ch
    px[(y, x)] = ch; px[(2 * C - y, x)] = ch
# diagonals: 2 px stair, inner pixel Spark, outer Gold (Flame below)
for (x, y, ch, low) in [(5, 5, 'S', 'S'), (4, 5, 'G', 'F'), (4, 4, 'S', 'S'), (3, 4, 'G', 'F'), (3, 3, 'G', 'G'), (2, 3, 'G', 'F'), (2, 2, 'G', 'F')]:
    mirror(x, y, ch, low)
g = [['.'] * N for _ in range(N)]
for (x, y), ch in px.items():
    g[y][x] = ch
out = [row[:] for row in g]
for y in range(N):
    for x in range(N):
        if g[y][x] != '.': continue
        for dx, dy in ((1,0),(-1,0),(0,1),(0,-1)):
            nx, ny = x + dx, y + dy
            if 0 <= nx < N and 0 <= ny < N and g[ny][nx] != '.':
                out[y][x] = 'k'; break
        if x in (0, N - 1) or y in (0, N - 1):
            pass
# the ray tips sit on the edge: close them with Ink beyond the tip
for row in out: print(''.join(row))
KEY = {'k': 'N1', 'G': 'F5', 'S': 'F6', 'w': 'N8', 'F': 'F4'}
im = Image.new('RGBA', (16, 16), (0, 0, 0, 0))
for y in range(N):
    for x in range(N):
        ch = out[y][x]
        if ch in KEY: im.putpixel((x, y), rgba(KEY[ch]))
im.save(sys.argv[1] if len(sys.argv) > 1 else '/tmp/hud_r3/art/icon_crit-star_16x16.png')
print('bad', check(im))
