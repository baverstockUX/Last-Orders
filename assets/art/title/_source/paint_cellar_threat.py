# paint_cellar_threat.py: technical-artist, Last Orders (2026-12-07).
# Paints the title screen's cellar threat (the bulkhead doors, their side wall, the
# barred cellar window, the light that leaks out, what looks out, eyes and rats) as
# character maps on the art's own 640 x 360 grid and writes them to
# src/ui/title/title_cellar_art.gd, where TitleCellarLayer bakes them into textures.
# Master palette plus the Cellar Mould ramp (art bible 4.1, 4.2); hard pixels only.
#   python3 assets/art/title/_source/paint_cellar_threat.py              writes the .gd
#   python3 assets/art/title/_source/paint_cellar_threat.py preview.png  also composes a preview
#     over assets/art/backgrounds/title/far.png (needs Pillow)
import sys, os, random, math
ROOT=os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','..','..'))
PAL={'K':'#0E0A12','S':'#1C1622','U':'#2E2536','D':'#463B4F','A':'#6A5E6E','P':'#988C94','B':'#CBBFB8','N':'#F4EDE1',
'C':'#3A1F1A','O':'#5C3324','W':'#85502F','T':'#B07444','Y':'#D9A066',
'R':'#B3322F','F':'#E0602F','Z':'#FFE27A','V':'#4A1420',

'1':'#25381F','2':'#4F6B2E','3':'#94B04A','4':'#B8B254','5':'#DCD98E','m':'#36341C','M':'#5C5A2A','q':'#1B1A10',
'e':'#142033','s':'#1F3550'}
# glow chars -> colour char per level 0..4
# Glow characters: the palette character each takes at glow level 0 to 4 ('.' unlit).
# g the seam and sill gap, b the plank gaps, i the cellar window, G the cellar behind the
# doors, w x y z the light on the ground (w lights first).
GLOW={'g':'K1234','b':'KKK12','i':'KK112','G':'12345','w':'.2345','x':'..123','y':'...12','z':'....1'}
def grid(w,h,c='.'): return [[c]*w for _ in range(h)]
def rect(g,x,y,w,h,c):
    for yy in range(y,y+h):
        for xx in range(x,x+w):
            if 0<=yy<len(g) and 0<=xx<len(g[0]): g[yy][xx]=c
def rows(g): return [''.join(r) for r in g]

def hatch_frame():
    g=grid(36,38)
    rect(g,1,0,34,1,'K'); rect(g,0,1,36,1,'K')
    rect(g,1,1,34,1,'W'); rect(g,1,2,34,1,'O'); rect(g,0,2,1,1,'K'); rect(g,35,2,1,1,'K')
    for x in (6,13,22,29): g[1][x]='T'
    rect(g,1,3,34,1,'K'); rect(g,5,3,26,1,'b')
    # posts
    rect(g,1,4,3,32,'K'); rect(g,2,4,1,32,'C')
    rect(g,32,4,3,32,'K'); rect(g,33,4,1,32,'O')
    for y in (6,12,19,26,31): g[y][33]='T'
    # interior behind the leaves (seen in the gaps and when the leaves lift)
    rect(g,4,4,28,31,'G')
    rect(g,4,35,28,1,'g')
    # sill
    rect(g,0,36,36,1,'K'); rect(g,1,36,34,1,'U'); rect(g,1,37,34,1,'K')
    for x in (4,9,10,17,24,25,30): g[36][x]='D'
    return rows(g)
def leaf(right):
    g=grid(13,31)
    base,grain,hi=('O','C','W') if right else ('C','S','O')
    rect(g,0,0,13,31,base)
    rect(g,0,0,13,1,hi)
    for x in (4,9): rect(g,x,0,1,31,'b')
    r=random.Random(7 if right else 3)
    for _ in range(16):
        x=r.randrange(13); y=r.randrange(2,30)
        if x in (4,9): continue
        g[y][x]=grain; 
        if y+1<31: g[y+1][x]=grain
    if right:
        for y in range(1,31):
            if y%5!=2: g[y][12]='W'
        for y in (3,4,14,15,22): g[y][12]='T'
    else:
        rect(g,0,1,1,30,'S')
    for y in (7,24):
        rect(g,0,y,13,1,'D'); rect(g,0,y+1,13,1,'U'); rect(g,0,y+2,13,1,'K')
        g[y][1]='A'; g[y][11]='A'; g[y][6]='A'
    # ring handle near the seam
    hx=9 if not right else 1
    rect(g,hx,14,3,4,'A'); g[15][hx+1]='K'; g[16][hx+1]='K'; rect(g,hx,18,3,1,'K')
    return rows(g)
def grate():
    g=grid(20,13)
    rect(g,3,0,14,1,'K'); rect(g,1,1,18,1,'K'); rect(g,0,2,20,11,'K')
    rect(g,3,1,14,1,'D'); rect(g,1,2,18,10,'U'); rect(g,2,2,16,1,'D'); rect(g,1,3,1,8,'D')
    for x in (5,10,14): g[1][x]='A'
    rect(g,3,3,14,9,'K'); rect(g,4,4,12,8,'i')
    g[4][4]='K'; g[4][15]='K'
    for x in (6,9,12): rect(g,x,4,1,8,'D'); g[5][x]='A'; rect(g,x+1,4,1,8,'K') if False else None
    rect(g,1,12,18,1,'K'); rect(g,2,11,16,1,'S') ; rect(g,4,11,12,1,'i')
    for x in (6,9,12): g[11][x]='D'
    return rows(g)

def pool():
    # light spilled on the grass under the doors: 'w' lights first (level 2), then b, c, d
    spec=[ # y, x from, x to, char, dither
        (0,6,37,'w',0),(1,5,38,'w',0),(2,4,39,'w',1),(2,8,35,'w',0),(3,3,40,'x',1),(3,9,34,'w',1),(3,13,30,'w',0),
        (4,4,39,'y',1),(4,8,35,'x',1),(5,6,37,'y',1),(5,12,31,'x',1),(6,9,34,'z',1),(6,14,29,'y',1),(7,13,30,'z',1)]
    g=grid(44,8)
    for y,x0,x1,c,d in spec:
        for x in range(x0,x1+1):
            if d and (x+y)%2: continue
            g[y][x]=c
    return rows(g)
def refl():
    # reflection dashes on the wet road, like the window reflections
    w,h=24,16; g=grid(w,h)
    spec=[(0,4,16,'w'),(1,6,12,'w'),(3,2,18,'x'),(4,7,10,'w'),(6,5,14,'x'),(7,8,8,'x'),(9,3,16,'y'),(10,9,7,'x'),(12,6,11,'y'),(14,8,8,'z'),(15,10,4,'z')]
    for y,x,ww,c in spec: rect(g,x,y,ww,1,c)
    return rows(g)
def cheek():
    # the bulkhead's stone side wall, left of the doors: a wedge that widens to the ground
    g=grid(7,36)
    for y in range(36):
        w=1+y*6//35
        rect(g,7-w,y,w,1,'U')
        g[y][7-w]='K'
        if w>2 and y%7 in (2,3): g[y][7-w+1]='D'
        if w>3 and y%9==5: rect(g,7-w+2,y,2,1,'S')
    return rows(g)
def peek_leaf(right):
    # a leaf swung ajar, seen foreshortened: its outer planks only (7 px)
    r=leaf(right)
    return [x[:7] if not right else x[6:] for x in r]
def lurker():
    # what looks out between the parted doors, over the lit interior: a bulk
    # too big for the doorway and one eye. 15 wide, 31 tall.
    g=grid(15,31)
    edge_l=[5,4,3,2,2,1,1,1,1,1,2,1,1,1,1,1,1,2,1,1,1,1,2,1,1,1,1,1,1,1,1]
    edge_r=[4,3,2,2,1,1,1,1,2,1,1,1,1,1,1,2,1,1,1,1,1,1,1,2,1,1,1,1,1,1,1]
    for y in range(31):
        rect(g,edge_l[y],y,15-edge_l[y]-edge_r[y],1,'K')
    g[0][4]='K'; g[0][3]='K'; g[1][3]='K'      # a horn stub against the light
    eye=[".RRRRR.","RFZKZFR","RFFKFFR",".RRRRR."]
    for y,r in enumerate(eye):
        for x,c in enumerate(r):
            if c!='.': g[8+y][4+x]=c
    return rows(g)
def claws(right):
    # three fingers hooked round a door's inner edge: 6 wide, pale claws
    g=grid(6,14)
    for y in (0,5,10):
        rect(g,0,y,6,3,'K')
        tip=5 if right else 0
        g[y+1][tip]='B'; g[y+2][tip]='B'; g[y+1][tip-1 if right else tip+1]='P'
        g[y+3 if y+3<14 else y][tip]='K'
    return rows(g)

EYES_HALF=["RR.RR","V...V"]
EYES_OPEN=["FZ.ZF","RF.FR"]
RAT_A=["...AAAA...","PAAAAAAA..","RADDDDDDTT","K..K...K.."]
RAT_B=["...AAAA...","PAAAAAAAT.","RADDDDDD.T",".K..K.K..."]
NAMES={'K':'Ink','S':'Soot','U':'Umbra','D':'Dusk','A':'Ash','P':'Pewter','B':'Bone','N':'Candle','C':'Char','O':'Dark oak','W':'Oak','T':'Tan','Y':'Honey',
'R':'Ember red','F':'Flame','Z':'Spark','V':'Wine','1':'Moss dark','2':'Moss','3':'Lichen','4':'Cellar Mould 5','5':'Cellar Mould 6'}
SPRITES=[('HATCH_FRAME',hatch_frame(),'The bulkhead: lintel, posts, the lit cellar behind the doors and the sill.'),
('LEAF_LEFT',leaf(False),'The left door.'),('LEAF_RIGHT',leaf(True),'The right door, nearer the lantern.'),
('PEEK_LEFT',peek_leaf(False),'The left door swung ajar (its outer planks).'),('PEEK_RIGHT',peek_leaf(True),'The right door swung ajar.'),
('LURKER',lurker(),'What looks out between the parted doors.'),
('CLAWS_LEFT',claws(False),'Fingers hooked round the left door.'),('CLAWS_RIGHT',claws(True),'Fingers hooked round the right door.'),
('CHEEK',cheek(),"The bulkhead's stone side wall."),
('POOL',pool(),'Cellar light spilled on the grass under the doors.'),('REFLECTION',refl(),'The same light on the wet road.'),
('GRATE',grate(),'The barred cellar window in the footing.'),
('EYES_HALF',EYES_HALF,'A pair of eyes half open.'),('EYES_OPEN',EYES_OPEN,'A pair of eyes.'),
('RAT_A',RAT_A,'A rat running left, frame 1.'),('RAT_B',RAT_B,'A rat running left, frame 2.')]
GD_TAIL = """
## [param map] as an image at glow [param level] (0 to [constant MAX_GLOW]).
static func image(map: PackedStringArray, level: int = 0) -> Image:
	var w: int = map[0].length() if not map.is_empty() else 1
	var img: Image = Image.create_empty(maxi(w, 1), maxi(map.size(), 1), false, Image.FORMAT_RGBA8)
	var lv: int = clampi(level, 0, MAX_GLOW)
	for y: int in map.size():
		var row: String = map[y]
		for x: int in row.length():
			var c: String = row[x]
			if GLOW.has(c):
				c = GLOW[c][lv]
			if PALETTE.has(c):
				img.set_pixel(x, y, PALETTE[c])
	return img


## [param map] as a texture at glow [param level].
static func texture(map: PackedStringArray, level: int = 0) -> ImageTexture:
	return ImageTexture.create_from_image(image(map, level))


## True when [param map] changes with the glow level.
static func glows(map: PackedStringArray) -> bool:
	for row: String in map:
		for i: int in row.length():
			if GLOW.has(row[i]):
				return true
	return false
"""
def write_gd():
    used=set(c for _,r,_ in SPRITES for row in r for c in row)|set(c for v in GLOW.values() for c in v)
    out=['class_name TitleCellarArt','extends RefCounted',
    "## The pixels of the title's cellar threat as character maps on the art's",
    "## own 640 x 360 grid: the bulkhead doors beside the outbuilding, their",
    "## stone side wall, the barred cellar window, the light that leaks out,",
    "## what looks out, eyes and rats. Master palette plus the Cellar Mould ramp",
    "## (art bible 4.1, 4.2). Written by",
    "## assets/art/title/_source/paint_cellar_threat.py: change the art there and",
    "## run it again. [TitleCellarLayer] bakes the maps into textures.",
    "## [codeblock]",
    "## var tex: ImageTexture = TitleCellarArt.texture(TitleCellarArt.GRATE, 3)",
    "## [/codeblock]","",
    "## Palette character to colour ('.' is transparent).",
    "const PALETTE: Dictionary[String, Color] = {"]
    for k in sorted(c for c in used if c in PAL and c not in GLOW):
        out.append('\t"%s": Color("%s"),  # %s'%(k,PAL[k],NAMES.get(k,'')))
    out+=["}",
    "## Glow character to the palette character it takes at glow level 0 to",
    "## [constant MAX_GLOW] ('.' unlit): g the seam and sill gap, b the plank",
    "## gaps, i the cellar window, G the cellar behind the doors, w x y z the",
    "## light on the ground (w lights first).",
    "const GLOW: Dictionary[String, String] = {"]
    for k,v in GLOW.items(): out.append('\t"%s": "%s",'%(k,v))
    out+=["}","## The brightest glow level.","const MAX_GLOW: int = 4",""]
    for name,r,doc in SPRITES:
        out.append('## %s %d x %d.'%(doc,len(r[0]),len(r)))
        out.append('const %s: PackedStringArray = ['%name)
        out+=['\t"%s",'%row for row in r]
        out+=["]"]
    open(os.path.join(ROOT,'src/ui/title/title_cellar_art.gd'),'w').write('\n'.join(out)+'\n\n'+GD_TAIL.lstrip('\n'))
def preview(path):
    from PIL import Image
    def hexc(h): return tuple(int(h[i:i+2],16) for i in (1,3,5))+(255,)
    def blit(im,r,ox,oy,level):
        px=im.load()
        for y,row in enumerate(r):
            for x,c in enumerate(row):
                if c in GLOW: c=GLOW[c][level]
                if c!='.' and 0<=ox+x<640 and 0<=oy+y<360: px[ox+x,oy+y]=hexc(PAL[c])
    out=Image.new('RGBA',(640*2,360*2))
    for i,(level,peek) in enumerate(((1,False),(2,False),(3,False),(4,True))):
        im=Image.open(os.path.join(ROOT,'assets/art/backgrounds/title/far.png')).convert('RGBA')
        blit(im,refl(),411,312,level); blit(im,hatch_frame(),404,261,level)
        if peek:
            blit(im,peek_leaf(False),408,265,level); blit(im,peek_leaf(True),430,265,level); blit(im,lurker(),415,265,level)
            blit(im,claws(False),412,281,level); blit(im,claws(True),427,273,level)
        else:
            blit(im,leaf(False),408,265,level); blit(im,leaf(True),423,265,level)
        blit(im,pool(),400,299,level); blit(im,cheek(),398,263,level); blit(im,grate(),320,270,level)
        blit(im,EYES_OPEN,327,275,level); blit(im,RAT_A,385,296,level)
        out.paste(im,((i%2)*640,(i//2)*360))
    out.save(path)
if __name__=='__main__':
    write_gd()
    if len(sys.argv)>1: preview(sys.argv[1])
