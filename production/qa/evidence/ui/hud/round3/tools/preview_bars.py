import sys
from PIL import Image
sys.path.insert(0, '/tmp/hud_r3')
from pal import rgba
A = '/tmp/hud_r3/art/'
def compose(src, width, left=3, right=3):
    w0, h = src.size
    out = Image.new('RGBA', (width, h), (0,0,0,0))
    out.paste(src.crop((0,0,left,h)), (0,0))
    out.paste(src.crop((w0-right,0,w0,h)), (width-right,0))
    x = left; mid = src.crop((left,0,w0-right,h))
    while x < width-right:
        n = min(mid.size[0], width-right-x)
        out.paste(mid.crop((0,0,n,h)), (x,0)); x += n
    return out
def barimg(kind, h, width, frac, chip=0.0):
    fr = Image.open(A+'ui_hud-bar-frame_%s_24x%d.png' % (kind, h))
    fi = Image.open(A+'ui_hud-bar-fill_%s_24x%d.png' % (kind, h))
    ch = Image.open(A+'ui_hud-bar-fill_chip_24x%d.png' % h)
    f = compose(fr, width); fill = compose(fi, width); c = compose(ch, width)
    inner = width - 6; fw = int(inner*frac); cw = int(inner*chip)
    if cw > fw:
        f.alpha_composite(c.crop((3+fw,0,3+cw,h)), (3+fw,0))
    f.alpha_composite(fill.crop((3,0,3+fw,h)), (3,0))
    if kind == 'hp' and fw > 0:
        for y in range(3,8): f.putpixel((3+fw-1,y), rgba('N8'))
    return f
bg = Image.new('RGBA', (160, 70), (46,37,54,255))
bg.alpha_composite(barimg('hp',10,120,0.6,0.8),(10,5))
bg.alpha_composite(barimg('mana',6,120,0.3),(10,20))
bg.alpha_composite(barimg('hp',10,120,0.12),(10,30))
card = Image.open(A+'ui_hud-card-save_normal_24x16.png')
bg.alpha_composite(compose(card, 90, 5, 5), (10, 44))
stud = Image.new('RGBA',(3,3)); 
for (x,y,c) in [(0,0,'F6'),(1,0,'F5'),(2,0,'F5'),(0,1,'F5'),(1,1,'F5'),(2,1,'F5'),(0,2,'F5'),(1,2,'F5'),(2,2,'H3')]: stud.putpixel((x,y),rgba(c))
bg.alpha_composite(stud,(11,50)); bg.alpha_composite(stud,(96,50))
bg.alpha_composite(Image.open(A+'icon_save-tick_12x12.png'),(120,44))
bg.alpha_composite(Image.open(A+'icon_save-cross_12x12.png'),(134,44))
bg.resize((960,420),Image.NEAREST).save('/tmp/hud_r3/art/bars_x6.png')
