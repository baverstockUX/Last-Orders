"""Small HUD stills: icon_crit-star_16x16.png and icon_level-up_16x16.png,
hand placed row by row (k Ink, G Gold, S Spark, w Candle, F Flame,
h Honey, s Straw, t Tan, o Oak)."""
import sys
from PIL import Image
sys.path.insert(0, '/tmp/hud_r3')
from pal import rgba, check

KEY = {'k': 'N1', 'G': 'F5', 'S': 'F6', 'w': 'N8', 'F': 'F4', 'h': 'W5', 's': 'W6', 't': 'W4', 'o': 'W3', 'n': 'W2', 'H': 'H3'}

def from_rows(rows):
    h = len(rows); w = max(len(r) for r in rows)
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in KEY:
                im.putpixel((x, y), rgba(KEY[ch]))
    return im

# 8-ray crit star: upright rays 3 px at the root tapering to 1, diagonals
# 2 px stairs, Candle heart, Flame on the lower edges, 1 px Ink outline.
CRIT = [
    "......kk k......",
    ".......kSk......",
    ".k.....kSk.....k",
    "kGk....kSk....kG",
    ".kGk..kGSGk..kGk",
    "..kSGkGSSSGkGSk.",
    "...kSGSwwwSGSk..",
    "kkkkGSwwwwwSGkkk",
    "kSSSSwwwwwwwSSSS",
    "kkkkFSwwwwwSFkkk",
    "...kSFSwwwSFSk..",
    "..kSFkFSSSFkFSk.",
    ".kFk..kFSFk..kFk",
    "kFk....kSk....kF",
    ".k.....kSk.....k",
    ".......kSk......",
]
