"""HUD bar pieces and the save card, hand placed on the pixel grid.

Bars (24 px sources, caps 3 columns each side, the middle 18 tile):
  ui_hud-bar-frame_hp_24x10   oak frame (Tan lit top, Oak face, Dark oak
                              underside), mirrored brass caps with one Spark
                              pixel, Ink backing with a 1 px Wine lip
  ui_hud-bar-fill_hp_24x10    Flame top row, Ember red body, Blood bottom row
  ui_hud-bar-fill_chip_24x10  damage trail: Tan top, Oak body, Dark oak bottom
  ui_hud-bar-frame_mana_24x6  slim: Tan lip kept, Slate lip over Deep backing
  ui_hud-bar-fill_mana_24x6   Frost top, Damp body, Steel bottom
  ui_hud-bar-fill_chip_24x6
Save card (9-slice 24 x 16, margins 5/3/5/3): chamfered oak tag with wide
oak ends that carry brass studs (studs drawn by the game at the ends'
vertical middle): ui_hud-card-save_normal_24x16.
Tick and cross 12 x 12, both 2 px with an Ink outline:
  icon_save-tick_12x12, icon_save-cross_12x12.
"""
import sys
from PIL import Image
sys.path.insert(0, '/tmp/hud_r3')
from pal import rgba, check

OUT = sys.argv[1] if len(sys.argv) > 1 else '/tmp/hud_r3/art'
CLEAR = (0, 0, 0, 0)

def img_from(rows, key):
    h = len(rows); w = len(rows[0])
    im = Image.new('RGBA', (w, h), CLEAR)
    for y, r in enumerate(rows):
        assert len(r) == w, (y, r, len(r), w)
        for x, ch in enumerate(r):
            if ch != '.':
                im.putpixel((x, y), rgba(key[ch]))
    return im

KEY = {'k': 'N1', 'S': 'F6', 'G': 'F5', '4': 'H4', '3': 'H3', '2': 'H2',
       't': 'W4', 'o': 'W3', 'n': 'W2', 'c': 'W1', 'w': 'F1', 'F': 'F4', 'R': 'F3', 'B': 'F2',
       'f': 'C5', 'd': 'C4', 'e': 'C3', 'l': 'C2', 'p': 'C1', 'x': 'N2', 'L': 'L3', 'W': 'N8'}

def bar(mid_rows, cap_outer, cap_inner, top_bottom_ink=True):
    """mid_rows: list of 18-char strings for the middle (rows 1..h-2);
    cap_outer/inner: colour chars per row 1..h-2. Rows 0 and h-1 Ink with
    the corner pixels clear."""
    h = len(mid_rows) + 2
    rows = ['.' + 'k' * 22 + '.']
    for i, m in enumerate(mid_rows):
        assert len(m) == 18
        rows.append('k' + cap_outer[i] + cap_inner[i] + m + cap_inner[i] + cap_outer[i] + 'k')
    rows.append('.' + 'k' * 22 + '.')
    return rows

def fill(mid_rows_by_index, h):
    rows = []
    for y in range(h):
        if y in mid_rows_by_index:
            rows.append('...' + mid_rows_by_index[y] * 18 + '...')
        else:
            rows.append('.' * 24)
    return rows

# HP frame: rows 1 Tan, 2 Oak (a Dark oak grain dash), 3 Wine lip, 4-7 Ink, 8 Dark oak.
hp_mid = [
    't' * 18,
    'o' * 18,
    'w' * 18,
    'k' * 18, 'k' * 18, 'k' * 18, 'k' * 18,
    'n' * 18,
]
hp_cap_outer = 'SGGGG433'
hp_cap_inner = 'G4443322'
frames = {
    'ui_hud-bar-frame_hp_24x10': img_from(bar(hp_mid, hp_cap_outer, hp_cap_inner), KEY),
    'ui_hud-bar-fill_hp_24x10': img_from(fill({3: 'F', 4: 'R', 5: 'R', 6: 'R', 7: 'B'}, 10), KEY),
    'ui_hud-bar-fill_chip_24x10': img_from(fill({3: 't', 4: 'o', 5: 'o', 6: 'o', 7: 'n'}, 10), KEY),
}
# Mana (slim): rows 1 Tan, 2 Slate lip, 3-4 Deep.
mana_mid = ['t' * 18, 'l' * 18, 'p' * 18, 'p' * 18]
frames['ui_hud-bar-frame_mana_24x6'] = img_from(bar(mana_mid, 'SG43', 'G432'), KEY)
frames['ui_hud-bar-fill_mana_24x6'] = img_from(fill({2: 'f', 3: 'd', 4: 'e'}, 6), KEY)
frames['ui_hud-bar-fill_chip_24x6'] = img_from(fill({2: 't', 3: 'o', 4: 'n'}, 6), KEY)

# Save card 24 x 16: 2-step chamfered corners, Tan lit top, Char base,
# 3 px oak ends (lit left band Tan, Oak, Dark oak; right band Oak, Dark
# oak, Dark oak) inside the Ink outline, an Ink inner line round the Soot.
card = ['..' + 'k' * 20 + '..', '.k' + 't' * 20 + 'k.', 'k' + 'ton' + 'k' * 16 + 'onn' + 'k']
card += ['k' + 'ton' + 'k' + 'x' * 14 + 'k' + 'onn' + 'k'] * 10
card += ['k' + 'ton' + 'k' * 16 + 'onn' + 'k', '.k' + 'c' * 20 + 'k.', '..' + 'k' * 20 + '..']
for r in card:
    assert len(r) == 24, (r, len(r))
frames['ui_hud-card-save_normal_24x16'] = img_from(card, KEY)

tick = [
    '............',
    '.........kk.',
    '........kLLk',
    '.......kLLk.',
    '.kk...kLLk..',
    'kLLk.kLLk...',
    '.kLLkLLk....',
    '..kLLLLk....',
    '...kLLk.....',
    '....kk......',
    '............',
    '............',
]
cross = [
    '............',
    '.kk......kk.',
    'kRRk....kRRk',
    '.kRRk..kRRk.',
    '..kRRkkRRk..',
    '...kRRRRk...',
    '...kRRRRk...',
    '..kRRkkRRk..',
    '.kRRk..kRRk.',
    'kRRk....kRRk',
    '.kk......kk.',
    '............',
]
frames['icon_save-tick_12x12'] = img_from(tick, KEY)
frames['icon_save-cross_12x12'] = img_from(cross, KEY)

for name, im in frames.items():
    im.save('%s/%s.png' % (OUT, name))
    print(name, im.size, 'bad', check(im))
