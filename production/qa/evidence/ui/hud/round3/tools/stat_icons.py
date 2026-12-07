"""Stat icons for the save card's modifier tags, 9 x 9, hand placed:
fist (Might, Flame), feather (Finesse, Frost), eye (Wits, Arcane), tankard
(Charm, Honey); art bible 4.3 stat colours, lit from the top, Ink outline."""
import sys
from PIL import Image
sys.path.insert(0, '/tmp/hud_r3')
from pal import rgba, check
KEY = {'R': 'F3', 'k': 'N1', 'F': 'F4', 'G': 'F5', 'r': 'F3', 'f': 'C5', 'i': 'C6', 'e': 'C3',
       'a': 'A2', 'A': 'A3', 'b': 'N7', 'w': 'N8', 'h': 'W5', 's': 'W6', 'o': 'W3', 'n': 'W2'}
ICONS = {
 'icon_stat-might_9x9': [
    '.kk.kk.k.',
    'kGGkGGkGk',
    'kFFkFFkFk',
    'kRRkRRkRk',
    'kkkkkkkkk',
    'kGGGGGkFk',
    'kFFFFFkRk',
    '.kRRRRRk.',
    '..kkkkk..',
 ],
 'icon_stat-finesse_9x9': [
    '......kk.',
    '....kkifk',
    '...kiffk.',
    '..kiffek.',
    '.kiffek..',
    '.kffek...',
    '.kfek....',
    'k.kk.....',
    '.........',
 ],
 'icon_stat-wits_9x9': [
    '.........',
    '..kkkkk..',
    '.kbbabbk.',
    'kbbaAabbk',
    'kbbakabbk',
    '.kbbabbk.',
    '..kkkkk..',
    '.........',
    '.........',
 ],
 'icon_stat-charm_9x9': [
    '.kkkkk...',
    'kwwwwwk..',
    'kshhhskkk',
    'khohhhk.k',
    'khohhhk.k',
    'khohhhkkk',
    'kohhhok..',
    '.kkkkk...',
    '.........',
 ],
}
out = sys.argv[1] if len(sys.argv) > 1 else '/tmp/hud_r3/art'
sheet = Image.new('RGBA', (4 * 12, 12), (46, 37, 54, 255))
for i, (name, rows) in enumerate(ICONS.items()):
    im = Image.new('RGBA', (9, 9), (0, 0, 0, 0))
    for y, r in enumerate(rows):
        assert len(r) == 9, (name, y, r)
        for x, ch in enumerate(r):
            if ch != '.':
                im.putpixel((x, y), rgba(KEY[ch]))
    im.save('%s/%s.png' % (out, name))
    print(name, 'bad', check(im))
    sheet.alpha_composite(im, (i * 12 + 1, 1))
sheet.resize((sheet.size[0] * 12, sheet.size[1] * 12), Image.NEAREST).save('/tmp/hud_r3/art/stat_icons_x12.png')
