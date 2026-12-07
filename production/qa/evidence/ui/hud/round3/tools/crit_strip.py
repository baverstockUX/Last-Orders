"""Crit starburst: vfx_hit-spark_crit_strip07.png, 7 frames of 48 x 48.

Hand-specified per frame (art bible 7 Feedback VFX): a Candle core with the 4
upright rays (frames 0 to 1), all 8 rays with 2 px diagonals (2 to 3), then
the rays break away from the core and shrink to Gold dots (4 to 6).
Colours: Gold F5, Spark F6, Flame F4 (ray roots' shade, lower edges), Candle N8.
"""
import sys
from PIL import Image
sys.path.insert(0, '/tmp/hud_r3')
from pal import rgba, check

S = 48
C = 24  # centre pixel
G, K, F, W = rgba('F5'), rgba('F6'), rgba('F4'), rgba('N8')

def put(im, x, y, col):
    if 0 <= x < S and 0 <= y < S:
        im.putpixel((x, y), col)

def ortho(im, start, length, widths, cols, gap_until=0):
    """Four upright rays. widths[i] is the width at step i from the centre
    (1 or 3; 2 is drawn as 3 with clear sides alternating is avoided).
    cols(i, side) gives the colour: side 0 centre line, 1 the side pixels."""
    for d in [(0, -1), (1, 0), (0, 1), (-1, 0)]:
        px, py = -d[1], d[0]  # perpendicular
        for i in range(start, length + 1):
            if i < gap_until:
                continue
            w = widths(i)
            if w <= 0:
                continue
            x, y = C + d[0] * i, C + d[1] * i
            put(im, x, y, cols(i, 0, d, 0))
            if w >= 3:
                put(im, x + px, y + py, cols(i, 1, d, py if py != 0 else 1))
                put(im, x - px, y - py, cols(i, 1, d, -py if py != 0 else 1))

def diag(im, start, length, widths, cols, gap_until=0):
    """Four diagonal rays, 2 px wide as a staircase: at step i the pixel
    (i, i) plus, where the width is 2, the pixel beside it towards the
    upright axis on alternate sides so the ray stays symmetric."""
    for d in [(1, -1), (1, 1), (-1, 1), (-1, -1)]:
        for i in range(start, length + 1):
            if i < gap_until:
                continue
            w = widths(i)
            if w <= 0:
                continue
            x, y = C + d[0] * i, C + d[1] * i
            put(im, x, y, cols(i, 0, d, 0))
            if w >= 2:
                # the second pixel steps along x towards the centre line,
                # so the ray reads 2 px thick in a clean 1:1 stair.
                put(im, x - d[0], y, cols(i, 1, d, 1))
            if w >= 3:
                put(im, x, y - d[1], cols(i, 1, d, 1))

def core(im, r_candle, r_spark, r_gold):
    for y in range(S):
        for x in range(S):
            m = abs(x - C) + abs(y - C)
            if m <= r_candle:
                put(im, x, y, W)
            elif m <= r_spark:
                put(im, x, y, K)
            elif m <= r_gold:
                put(im, x, y, G)

def lower(d, sg=0):
    # The down ray's sides and the lower side of a sideways ray take the
    # Flame shade (light from the top, art bible 4.6).
    return d[1] > 0 or (d[1] == 0 and sg > 0)

frames = []

# F0: flash. Candle diamond, short upright rays.
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
ortho(im, 0, 9, lambda i: 3 if i <= 5 else 1,
      lambda i, s, d, sg=0: W if i <= 4 and s == 0 else (K if i <= 7 else G))
core(im, 3, 4, 5)
frames.append(im)

# F1: rays shoot out; diagonal stubs appear.
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
diag(im, 3, 7, lambda i: 2 if i <= 6 else 1,
     lambda i, s, d, sg=0: K if (i <= 5 and s == 0) else G)
ortho(im, 0, 15, lambda i: 3 if i <= 9 else 1,
      lambda i, s, d, sg=0: (W if i <= 6 else K) if s == 0 else (F if lower(d, sg) and i > 6 else (K if i <= 6 else G)))
core(im, 3, 5, 6)
frames.append(im)

# F2: all 8 rays at full strength.
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
diag(im, 3, 13, lambda i: 1 if i >= 12 else 2,
     lambda i, s, d, sg=0: (K if i <= 9 else G) if s == 0 else (F if lower(d, sg) and i > 6 else G))
ortho(im, 0, 21, lambda i: 3 if i <= 9 else 1,
      lambda i, s, d, sg=0: (W if i <= 4 else (K if i <= 16 else G)) if s == 0 else (F if lower(d, sg) and i > 5 else G))
core(im, 2, 4, 5)
frames.append(im)

# F3: widest reach, rays thinning, core shrinking.
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
diag(im, 4, 15, lambda i: 1 if (i >= 13 or i <= 5) else 2,
     lambda i, s, d, sg=0: (K if i <= 10 else G) if s == 0 else (F if lower(d, sg) else G))
ortho(im, 2, 23, lambda i: 3 if i <= 8 else 1,
      lambda i, s, d, sg=0: (K if i <= 17 else G) if s == 0 else (F if lower(d, sg) else G))
core(im, 1, 2, 3)
frames.append(im)

# F4: break-up. Rays leave the core.
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
diag(im, 8, 15, lambda i: 2 if 9 <= i <= 12 else 1,
     lambda i, s, d, sg=0: (K if i <= 11 else G) if s == 0 else (F if lower(d, sg) else G))
ortho(im, 9, 23, lambda i: 3 if 10 <= i <= 12 else 1,
      lambda i, s, d, sg=0: (K if i <= 19 else G) if s == 0 else (F if lower(d, sg) else G))
frames.append(im)

# F5: dashes near the tips.
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
diag(im, 12, 15, lambda i: 2 if i in (13, 14) else 1,
     lambda i, s, d, sg=0: G if s == 0 else (F if lower(d, sg) else G))
ortho(im, 16, 22, lambda i: 1,
      lambda i, s, d, sg=0: K if i in (18, 19) else G)
frames.append(im)

# F6: last Gold dots.
im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
diag(im, 15, 16, lambda i: 2 if i == 15 else 0, lambda i, s, d, sg=0: G)
ortho(im, 21, 22, lambda i: 1, lambda i, s, d, sg=0: G)
frames.append(im)

strip = Image.new('RGBA', (S * len(frames), S), (0, 0, 0, 0))
for i, f in enumerate(frames):
    strip.paste(f, (i * S, 0))
out = sys.argv[1] if len(sys.argv) > 1 else '/tmp/hud_r3/art/vfx_hit-spark_crit_strip07.png'
strip.save(out)
print('saved', out, strip.size, 'bad', check(strip))
cols = set(p[:3] for p in strip.getdata() if p[3] == 255)
print('colours', len(cols))
