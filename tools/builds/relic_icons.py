"""Hand-drawn pixel icons for the build relics (design/gdd/scorecard/builds.md).

Round 6 (art critique production/qa/evidence/scorecard/critics/icons-round5.md),
after rounds 2 to 5 (icons-round1.md to icons-round4.md):
every icon is drawn by hand on a character grid at both sizes (24 card, 16
HUD); the 16 px versions are redrawn, never downscaled. Each icon has one
material shaded with 3 tones plus a highlight under the top key light
(art bible 4.6), one warm focal accent and one story detail, and keeps to
8 colours or fewer counting the Ink outline (art bible 7).

Grid legend (the same as assets/art/icons/_wip/scripts/grid.py):

  1-8  N1 Ink .. N8 Candle        a-f  W1 Char .. W6 Straw
  A-F  F1 Wine .. F6 Spark        g-l  C1 Deep .. C6 Ice
  m n o  L1 Moss dark, L2, L3     p q r  A1 Arcane deep, A2, A3

'.' is clear and gains the 1 px Ink outer outline when it touches a filled
pixel; ',' is clear and never outlined (a hole or a gap that must stay
open). Interior lines use the darkest tone of the local material, not Ink
(art bible 8.2).

    python3 tools/builds/relic_icons.py [out_dir]        # write the PNGs
    python3 tools/builds/relic_icons.py --check [dir]    # palette, alpha, colours, edges
    python3 tools/builds/relic_icons.py --sheet out.png  # 4x review sheet
"""
import sys
from PIL import Image

HEX = {
    "1": "0E0A12", "2": "1C1622", "3": "2E2536", "4": "463B4F", "5": "6A5E6E", "6": "988C94", "7": "CBBFB8", "8": "F4EDE1",
    "a": "3A1F1A", "b": "5C3324", "c": "85502F", "d": "B07444", "e": "D9A066", "f": "F2CF8C",
    "A": "4A1420", "B": "7A1F2B", "C": "B3322F", "D": "E0602F", "E": "F7A13B", "F": "FFE27A",
    "g": "142033", "h": "1F3550", "i": "2F5470", "j": "4C7F94", "k": "7FB3B8", "l": "C2E3DC",
    "m": "25381F", "n": "4F6B2E", "o": "94B04A", "p": "3D2459", "q": "6B3F8C", "r": "A574C9",
}
RGB = {k: tuple(int(v[i:i + 2], 16) for i in (0, 2, 4)) for k, v in HEX.items()}
INK = RGB["1"]
MAX_COLOURS = 8

ART = {}

# Brawler's Tankard: a dented pewter tankard (not the oak Tavern Tankard),
# handle on the left. One pewter ramp lit from the top left, two Dusk hoops,
# foam spilling over the right lip. Round 3: the dent is pushed into the right
# outline, the crack is Dusk with an Ash lip (damage, not a gold seam), and
# the ale leaks out of it as one 2 px Honey drip under the base.
ART["brawlers_tankard", 24] = [
"........................",
"........................",
"..........88888.........",
"........8888878888......",
".......888878888878.....",
".......7888888878888....",
".......7787777777788....",
".......677777777665.8...",
"........57666665544.8...",
"....6666454444444447....",
"...66555576666655447....",
"...65...57666665544.....",
"...65.,.5766666554......",
"...65.,.576666654.......",
"...65.,.5766664457......",
"...65.,.57666645546.....",
"...65...57666456544.....",
"...55444576664565544....",
"....4444576664566554....",
"........45444454444.....",
"........45555545544.....",
"...........e............",
"...........e............",
"........................",
]
ART["brawlers_tankard", 16] = [
"................",
"......8888......",
".....88878888...",
".....778777788..",
".....677777658..",
"......57665447..",
"...666454444....",
"..6...57664.....",
"..6.,.576645....",
"..6.,.5766456...",
"..6...5764544...",
"...555454444....",
"......455554....",
"..........e.....",
"..........e.....",
"................",
]

# Loose Cobble: a setts stone in 3/4 view with explicit planes (Bone top,
# Pewter front, Ash underside and shadow end), a moss tuft (Moss with one
# Lichen pixel on top) on the top-front edge, resting on a Dusk ground line.
# Round 6: the stone is 3 px shorter, its top an irregular low dome of
# facets (an Ash left face, a lit Bone top facet, a Pewter and Ash right
# facet whose corner drops 2 px), so it reads as cut stone and not a
# machined block. Its right end is lifted 1 px over a 1 px Ink shadow
# wedge, with a gold coin (Gold with a Honey rim, Ink both sides; no Spark,
# to stay within 8 colours) tucked into the gap; at 16 px the coin keeps
# its Honey rim pixel. Round 7: no straight brim (it read as a hat beside
# the Kettle Helm): the left end of the base is lifted 1 px and the bottom
# edge steps down 1 px under the coin, and an Ink crack with an Ash facet
# runs down the dome's right side so it reads as stone, not felt.
# Round 8 (icons-round7.md): no lone Ink pixel (it read as an eye over a
# beak); the crack is a 2 px Dusk diagonal from the Bone highlight down to
# the top right outline, and the coin lies under the stone's bottom edge,
# half hidden (a 4 x 2 Gold disc at 24, 3 x 2 at 16, one Spark glint).
# The moss is one green (L2) to stay within 8 colours.
ART["loose_cobble", 24] = [
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"..........777777........",
"........67777777........",
"......n6677777774655....",
".....nnn66677777746555..",
".....6nn66666666655555..",
".....66666666666665555..",
".....6666666666655555...",
"......555555555555555...",
".......5555555555555....",
"..............FEEE......",
"..............EEEE......",
"........................",
"........................",
"........................",
"........................",
]
ART["loose_cobble", 16] = [
"................",
"................",
"................",
"................",
"................",
"......7777......",
"....n677777.....",
"...nn66777545...",
"...66666666545..",
"...66666665555..",
"....5555555555..",
"..........FEE...",
"..........EEE...",
"................",
"................",
"................",
]

# Quake Gauntlet: a plate fist punching straight down. Round 7 (redrawn
# knuckles down, icons-round6.md): a short 3 px cuff with one lame line,
# narrower than the fist, over a lit back-of-hand plate and a Dusk knuckle
# crease; the 4 fingers are vertical lobes along the bottom edge (Bone lit
# side, Pewter, Ash shade, a Dusk joint line, Ink between them, the middle
# two longest), and the thumb lies across the front of them as a Candle and
# Bone block with an Ink edge below and at its tip. Under the knuckles a
# thin Ash ground line breaks at an Ink crack with a Flame ember, with Bone
# impact ticks to each side. Round 8: every fingertip ends in a 2 px
# rounded tip; at 16 px the cuff is one band (Bone over Ash) and the fist
# has three 2 px finger lobes, Bone top pixel each, with Ink between them
# only on the last 2 rows, so it never reads as a barred visor.
ART["quake_gauntlet", 24] = [
"........................",
".........7787776........",
".........5555554........",
".........7777665........",
".........6666554........",
".......7788777766.......",
"......677887777665......",
"......677777777655......",
".....56666666666554.....",
".....44444444444444.....",
"...8887776161765165.....",
"...7777765161765165.....",
"...5555554161765165.....",
"...1111111161765154.....",
".....54415441544144.....",
".....77617761765165.....",
"......65.6651654........",
"..........65.54.........",
"..7..................7..",
"...7................7...",
".5555555555D15555555555.",
"...........1............",
"........................",
"........................",
]
ART["quake_gauntlet", 16] = [
"................",
"......77777.....",
"......55555.....",
"....778877766...",
"....677777665...",
"...4444444444...",
"..88777716665...",
"..55555516655...",
"...1111115654...",
"....576576576...",
"....565165165...",
".....54154154...",
".......,..,.....",
".7............7.",
".55555D1555555..",
"................",
]

# Blood-Ink Quill: a goose quill (Bone vane with a ragged, notched edge round
# a Candle rachis) standing in a Dusk glass inkwell whose mouth is wet with
# Blood ink, one drip down the neck. Round 4: the inkwell makes it a writing
# kit at 1x; the round 3 lone diagonal quill read as a bloody knife.
ART["blood_ink_quill", 24] = [
"........................",
"...................86...",
"..................86....",
".................7866...",
"..............77786.....",
"..............77866.....",
".............777866.....",
"...........777786.......",
"...........777866.......",
"............77866.......",
"..........7778..........",
"............786.........",
"...........786..........",
"............8...........",
"...........6............",
".........4B6B4..........",
".........B5BB5..........",
"........4B66654.........",
".......456666654........",
".......455555554........",
".......454444444........",
"........4444444.........",
"........................",
"........................",
]
ART["blood_ink_quill", 16] = [
"................",
"...........86...",
"..........7866..",
"........77786...",
"........7786....",
"........7786....",
".......7786.....",
"........86......",
"........8.......",
".......6........",
".....4B6B4......",
".....B5665......",
"....4B66654.....",
"....4555554.....",
".....44444......",
"................",
]

# Gilded Tooth: a lost molar in Bone (Pewter shadow side), a gold cap with
# two cusps (an Ink dip in its top edge) and a Straw and Spark glint, an Oak
# decay line at the gumline, a crown wider than the roots, and two roots
# kept apart by a clear gap their whole length (never a mushroom).
ART["gilded_tooth", 24] = [
"........................",
"........................",
".........EEE.EEE........",
".......EfFEE.EEEc.......",
"......EfEEEEEEEEcc......",
"......cEEEEEEEEEcc......",
"......ccccccccccccc.....",
"......777777777766......",
"......777777777766......",
"......777777777766......",
"......777777777666......",
".......777777766c.......",
".......7776557766.......",
".......7776..7766.......",
".......7776..7666.......",
".......77c6..7666.......",
"......7766....7666......",
"......7766....7666......",
"......776......766......",
"......76.......66.......",
"........................",
"........................",
"........................",
"........................",
]
ART["gilded_tooth", 16] = [
"................",
"................",
"....EEE.EEE.....",
"...EfEEEEEEc....",
"...ccccccccc....",
"...777777766....",
"...777777766....",
"...77777766c....",
"....776.766.....",
"....776.766.....",
"....76...66.....",
"....76...66.....",
"....6.....6.....",
"................",
"................",
"................",
]

# Apprentice's Slip: a narrow strip of parchment (Straw, Honey and Tan
# edges), lines of Oak scrawl of uneven length. Round 6: the slip stands
# straight, its left edge one unbroken line (no notch, so it never reads as
# two stacked notes), all the tearing on the top edge, and a 1 px Honey gap
# between the seal's two ribbon tails down to the bottom edge.
# Round 5: the top is torn low and unevenly (one 1 px step down, one 2 px
# step down, nothing above the paper line, so no corner tabs), and the seal
# is a 4 x 4 Arcane disc (A2 body, A3 top-left pixel, A1 bottom-right pixel,
# its corners softened into the paper with Honey) with two 1 px ribbon tails
# a 1 px gap apart; a 3 x 3 disc and one tail at 16 px.
ART["apprentices_slip", 24] = [
"........................",
"........................",
"........................",
"........ffe.............",
"........fffff...........",
"........ffffe...........",
"........fffffffe........",
"........fffffffe........",
"........fccfccce........",
"........fffffffe........",
"........fcccfcfe........",
"........fffffffe........",
"........fccfccfe........",
"........fffffffe........",
"........fcccfffe........",
"........fffffffe........",
"........fferqefe........",
"........ffqqqqfe........",
"........ffqqqqfe........",
"........ffeqpefe........",
"........ffqeqffe........",
"........ddqeqddd........",
".........q...q..........",
"........................",
]
ART["apprentices_slip", 16] = [
"................",
".....ffe........",
".....ffff.......",
".....fffe.......",
".....fffffe.....",
".....fcccfe.....",
".....fffffe.....",
".....fcccfe.....",
".....fffffe.....",
".....frqqfe.....",
".....fqqqfe.....",
".....fqqpfe.....",
".....ffqffe.....",
".....dqdddd.....",
"......q.........",
"................",
]

# Iron Kettle Helm: a tall iron dome with a raised ridge and a dent knocked
# into its upper right outline (a 2 px notch with a lit Bone lip under it), a
# Honey leather band with rivets, and a brim the same width on both sides
# whose underside falls into Dusk shadow.
ART["iron_kettle_helm", 24] = [
"........................",
"........................",
"........................",
"...........88...........",
".........67876..........",
"........677874..........",
".......67778765.........",
"......67777876574.......",
"......677778766655......",
"......667778766555......",
"......667667665555......",
"......eeeeeeeeeeee......",
"......e7ed7ede7edd......",
"......dddddddddddd......",
"...6777777777777766.....",
"..677777777777777665....",
"...4444444444444444.....",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
]
ART["iron_kettle_helm", 16] = [
"................",
"................",
"......7886......",
"....677865......",
"....67786675....",
"....67786655....",
"....66786555....",
"....66766555....",
"....e7eed7ed....",
"....dddddddd....",
"..677777777766..",
"...4444444444...",
"................",
"................",
"................",
"................",
]

# Counting Board: an oak counting board (a deep Dark oak front rail, two
# 2 x 2 feet) with three rods across Soot. Every bead is the same Gold with
# a Spark top-left pixel at both sizes; 2 x 3 beads at 24 px, and at 16 px
# 3 rods of two 2 x 2 beads each, so it never reads as a grille.
ART["counting_board", 24] = [
"........................",
"........................",
"..dddddddddddddddddddd..",
"..dccccccccccccccccccb..",
"..dc2222222222222222cb..",
"..dcFE2FE2FE22222FE2cb..",
"..dcEEbEEbEEbbbbbEEbcb..",
"..dcEE2EE2EE22222EE2cb..",
"..dc2222222222222222cb..",
"..dc2222222222222222cb..",
"..dcFE2FE22222FE2FE2cb..",
"..dcEEbEEbbbbbEEbEEbcb..",
"..dcEE2EE22222EE2EE2cb..",
"..dc2222222222222222cb..",
"..dc2222222222222222cb..",
"..dcFE22222FE2FE2FE2cb..",
"..dcEEbbbbbEEbEEbEEbcb..",
"..dcEE22222EE2EE2EE2cb..",
"..dccccccccccccccccccb..",
"..dddddddddddddddddddd..",
"..cccccccccccccccccccc..",
"..bb................bb..",
"..bb................bb..",
"........................",
]
ART["counting_board", 16] = [
"................",
"..dddddddddddd..",
"..dccccccccccb..",
"..dcFE2222FEcb..",
"..dcEEbbbbEEcb..",
"..dc22222222cb..",
"..dc222FE2FEcb..",
"..dcbbbEEbEEcb..",
"..dc22222222cb..",
"..dcFE2FE222cb..",
"..dcEEbEEbbbcb..",
"..dccccccccccb..",
"..dddddddddddd..",
"..cccccccccccc..",
"..bb........bb..",
"................",
]

# Hollow Hourglass: an hourglass on an oak stand (plates overhanging the
# turned posts at both sizes, so it is a stand and not a frame). Each bulb has
# an Ice glint at its upper left; the top bulb is hollow and the bottom one
# only a third full of Arcane sand with one warm Gold grain on top.
ART["hollow_hourglass", 24] = [
"........................",
"........................",
"....dddddddddddddddd....",
"....cccccccccccccccc....",
".....d.kkkkkkkkkk.d.....",
".....c.kl2222222k.c.....",
".....d.k22222222k.c.....",
".....c..k222222k..d.....",
".....c..k222222k..c.....",
".....d...k2222k...c.....",
".....c....k22k....d.....",
".....c.....kk.....c.....",
".....d.....kk.....c.....",
".....c....kl2k....d.....",
".....c...k2222k...c.....",
".....d..k222222k..c.....",
".....c..k222E22k..d.....",
".....c.k22qqqq22k.c.....",
".....d.kqqqqqqqqk.c.....",
".....c.kkkkkkkkkk.d.....",
"....dddddddddddddddd....",
"....cccccccccccccccc....",
"........................",
"........................",
]
ART["hollow_hourglass", 16] = [
"................",
".dddddddddddddd.",
".cccccccccccccc.",
"...d.kkkkkk.d...",
"...c.kl222k.c...",
"...d..k22k..d...",
"...c...kk...c...",
"...d..kl2k..d...",
"...c.k2Eq2k.c...",
"...d.kqqqqk.d...",
"...c.kkkkkk.c...",
".dddddddddddddd.",
".cccccccccccccc.",
"................",
"................",
"................",
]

# Moneylender's Scale: an oak post and beam (wood, Dark oak to Tan) with brass
# pans (Honey with a Straw lip), the beam rigged one pixel low on the left,
# gold coins piled on the low pan, one coin standing on its edge on the high
# pan, each pile lit with a Spark pixel.
ART["moneylenders_scale", 24] = [
"........................",
"........................",
"...........ee...........",
"...........dc...........",
"...........dc.dddddddd..",
"...dddddddddcccccccccc..",
"...ccccccccdc.b.....b...",
"...b.......dc.b.....b...",
"...b.......dc..b...b....",
"..b........dc..b...b....",
"..b...F....dc...b.b.....",
"..b..EFE...dc....F.b....",
".b..EEEEE..dc...EFE.....",
".b.EEEEEEE.dc..fffffff..",
".bffffffffffdc..eeeeeee.",
"..eeeeeeeeedc...ddddd...",
"...ddddddd.dc...........",
"...........dc...........",
"...........dc...........",
"...........dc...........",
"........dddddddd........",
".......bbbbbbbbbb.......",
"........................",
"........................",
"........................",
]
ART["moneylenders_scale", 16] = [
"................",
".......ee.......",
".......dc.......",
".......dcdddddd.",
".dddddddccccccc.",
".ccccccdc...b...",
"...b...dc...b...",
"...b...dc..EFE..",
"...b...dc.eeeee.",
"..EFEE.dc.......",
".eeeeeedc.......",
".......dc.......",
"....dddddddd....",
"...bbbbbbbbbb...",
"................",
"................",
]

# Warden's Buckler: a round shield of oak planks (Char gaps, never Ink), an
# iron rim, a horizontal iron strap through the domed boss, and the story:
# a chip hacked out of the rim at the upper right with pale Tan wood under
# it. The 16 px version is a true circle with the strap and boss kept.
ART["wardens_buckler", 24] = [
"........................",
"........................",
"........66666666........",
"......666dcbadc..66.....",
".....65cbadcbadc.d65....",
"....65dcbadcbadcbad56...",
"...65cdcbadcbadcbadc56..",
"...5dcdcbadcbadcbadcd5..",
"..5ddcdcba7776badcbadc5.",
"..5ddcdcb777766adcbadc5.",
"..566666677666566666665.",
"..555555566655555555555.",
"..5ddcdcb665555adcbadc5.",
"..5ddcdcba5555badcbadc5.",
"..5ddcdcbadcbadcbadcbc5.",
"...5dcdcbadcbadcbadcb5..",
"...5dcdcbadcbadcbadcb5..",
"....5cdcbadcbadcbadb5...",
".....5ccbadcbadcbab5....",
"......555adcbadc555.....",
"........55555555........",
"........................",
"........................",
"........................",
]
ART["wardens_buckler", 16] = [
"................",
"................",
".....666.66.....",
"...66dcb.d66....",
"..6cbdcbadcc6...",
"..6cbdc76dcb6...",
".666667766666...",
".555556655555...",
".5cbdc55adcb5...",
"..5bdcbadcb5....",
"..5bdcbadcb5....",
"...55dcbad55....",
".....5555.......",
"................",
"................",
"................",
]

# Berserker's Knot: a rope pulled into a tight overhand knot, the loop much
# taller than the rope, with Ink at the crossing where one strand passes
# over the other. Round 5: the rope is 4 px shorter on each side, the 24 px
# knot is a loop modelled on the 16 px one, and the twist is 2 px diagonal
# Flame stripes on Blood, the two strands striped in opposite directions,
# with Wine on the underside only (no Ember red). The left tail ends in a
# plain cut with a Wine cap; only the right tail is frayed, so nothing reads
# as a fuse, a chilli or a strip of bacon. Round 6: the 24 px loop is closed
# all round, with an Ink crossing where the rope passes under it, and the
# stripes are regular 2 px Flame diagonals with 1 px of Blood between (the
# two strands run opposite ways); no orphan pixel past the frayed end.
# Round 7: the 16 px is redrawn from the 24 px: one closed loop on top with
# an Ink crossing, two short rope ends, 3 Flame diagonals, nothing stray.
ART["berserkers_knot", 24] = [
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
"..........BDDB..........",
".........BDDBDD.........",
"........BDB..BBD........",
"........DB....DD........",
"........DDB..BDB........",
".........DD1.DB.........",
".....ADBD1DD1BDDBDDBB.B.",
"....AABDDB1DD1DBDDBA....",
".......AAABBDD1AAA......",
"..........AABDA.........",
"............AA..........",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................",
]
ART["berserkers_knot", 16] = [
"................",
"................",
"................",
"................",
"......BDDB......",
".....DBBBBB.....",
".....DB..BB.....",
".....BB..BA.....",
"......BD1B......",
"..ABBDBB1BBDBA..",
"..AABDBA1ADBAA..",
".......AAA......",
"................",
"................",
"................",
"................",
]


def render(rows, size):
    """RGBA image of a grid: legend colours, Ink round every '.' that touches
    a filled pixel (4 neighbours), ',' left clear."""
    g = [r.ljust(size, ".")[:size] for r in rows[:size]]
    while len(g) < size:
        g.append("." * size)
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = img.load()
    filled = lambda x, y: 0 <= x < size and 0 <= y < size and g[y][x] not in ".,"
    for y in range(size):
        for x in range(size):
            ch = g[y][x]
            if ch == ",":
                continue
            if ch == ".":
                if any(filled(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    px[x, y] = INK + (255,)
                continue
            if ch not in RGB:
                raise ValueError("unknown grid char %r at (%d, %d)" % (ch, x, y))
            px[x, y] = RGB[ch] + (255,)
    return img


def check(img):
    """Observations for one icon: colour count, off-palette pixels, partial
    alpha, and non-Ink pixels on the silhouette's outer edge."""
    w, h = img.size
    px = img.load()
    allowed = set(RGB.values())
    colours, off, partial, edge = set(), 0, 0, 0
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a not in (0, 255):
                partial += 1
            if a == 0:
                continue
            colours.add((r, g, b))
            if (r, g, b) not in allowed:
                off += 1
            out = any(not (0 <= x + dx < w and 0 <= y + dy < h) or px[x + dx, y + dy][3] == 0
                      for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if out and (r, g, b) != INK:
                edge += 1
    return {"colours": len(colours), "off_palette": off, "partial_alpha": partial, "non_ink_edge": edge}


def file_name(rid, size):
    return "icon_relic-%s_%dx%d.png" % (rid.replace("_", "-"), size, size)


def main(argv):
    if argv and argv[0] == "--check":
        import os
        d = argv[1] if len(argv) > 1 else "assets/art/icons/relics"
        bad = 0
        for (rid, size) in sorted(ART):
            res = check(Image.open(os.path.join(d, file_name(rid, size))).convert("RGBA"))
            flag = res["colours"] > MAX_COLOURS or res["off_palette"] or res["partial_alpha"] or res["non_ink_edge"]
            bad += 1 if flag else 0
            print("%-22s %2d  %s%s" % (rid, size, res, "  <<" if flag else ""))
        return 1 if bad else 0
    if argv and argv[0] == "--sheet":
        ids = sorted({rid for rid, _ in ART})
        cols = 6
        rows_n = (len(ids) + cols - 1) // cols
        sheet = Image.new("RGBA", (cols * 176 + 8, rows_n * 108 + 8), RGB["2"] + (255,))
        for i, rid in enumerate(ids):
            x, y = 8 + (i % cols) * 176, 8 + (i // cols) * 108
            if (rid, 24) in ART:
                big = render(ART[rid, 24], 24)
                sheet.alpha_composite(big.resize((96, 96), Image.NEAREST), (x, y))
                sheet.alpha_composite(big, (x + 102, y + 70))
            if (rid, 16) in ART:
                small = render(ART[rid, 16], 16)
                sheet.alpha_composite(small.resize((64, 64), Image.NEAREST), (x + 102, y))
                sheet.alpha_composite(small, (x + 132, y + 74))
        sheet.save(argv[1] if len(argv) > 1 else "/tmp/relic_sheet.png")
        return 0
    out_dir = argv[0] if argv else "assets/art/icons/relics"
    for (rid, size), rows in sorted(ART.items()):
        render(rows, size).save("%s/%s" % (out_dir, file_name(rid, size)))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
