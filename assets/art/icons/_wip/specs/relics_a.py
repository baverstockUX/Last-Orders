import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}

# 1. Chipped Whetstone: a stone bar in three-quarter view, a chip out of the
# top corner, a spark where the edge was ground.
m = Map()
m.poly([(2, 13), (15, 6), (21, 9), (8, 16)], "q")        # top face
m.poly([(2, 13), (8, 16), (8, 20), (2, 17)], "p")        # end face
m.poly([(8, 16), (21, 9), (21, 13), (8, 20)], "i")       # long face
for x, y in [(18, 7), (19, 7), (19, 8), (20, 8), (20, 9), (21, 9), (21, 10), (20, 7)]:
    m.put(x, y, ".")
for x, y in [(18, 8), (19, 9), (20, 10), (17, 8), (18, 9)]:
    m.put(x, y, "s")
m.put(21, 10, "s"); m.put(21, 11, "i")
SPECS["relic/chipped_whetstone"] = dict(
    map=m.rows(),
    mats={"q": ["N4", "N5", "N6", "N7", "N8"], "p": ["N3", "N4", "N5", "N6", "N7"], "i": ["N2", "N3", "N4", "N4", "N5"],
          "s": ["N5", "N6", "N7", "N8", "N8"]},
    modes={"q": "bevel", "p": "flat", "i": "flat", "s": "flat"},
    px={"N5": [(6, 12), (11, 10), (13, 12), (9, 13)], "N3": [(12, 15), (16, 14), (11, 17)], "N4": [(4, 16)]},
    post={"F6": [(19, 3), (19, 4), (18, 5), (20, 5)], "N8": [(19, 5)], "F5": [(17, 4), (21, 4)]},
)

# 2. Tavern Tankard: oak staves, iron hoops, foam over the rim.
SPECS["relic/tavern_tankard"] = dict(
    modes={"o": "cylv", "b": "bevel", "i": "bevel"},
    map=[
"........................",
"........................",
".......bbbb.............",
"....bbbbbbbbbb..........",
"...bbbbbbbbbbbbb........",
"..bbbbbbbbbbbbbbb.......",
"..bbbbbbbbbbbbbbb.......",
"...ob#bbbo#bbbbo........",
"...oo#oboo#ooboo........",
"...iiiiiiiiiiiiillll....",
"...iiiiiiiiiiiiillll....",
"...oo#ooo#ooo#oo...ll...",
"...oo#ooo#ooo#oo...ll...",
"...oo#ooo#ooo#oo...ll...",
"...oo#ooo#ooo#oo...ll...",
"...oo#ooo#ooo#oo...ll...",
"...oo#ooo#ooo#oolllll...",
"...iiiiiiiiiiiiilllll...",
"...iiiiiiiiiiiii........",
"...oo#ooo#ooo#oo........",
"...oo#ooo#ooo#oo........",
"...iiiiiiiiiiiii........",
"........................",
"........................"],
    px={"N8": [(6, 3), (7, 3), (5, 4)], "N5": [(4, 9), (4, 17)]},
)

# 3. Bent Copper Penny: a copper penny folded along a crease, the bent
# half turned away from the light and foreshortened.
m = Map()
m.ellipse(11.0, 11.5, 9.4, 9.6, "c")
for y in range(24):
    for x in range(13, 24):
        m.put(x, y, ".")
m.ellipse(13.0, 11.5, 7.6, 8.4, "k", only=".")
for y in range(24):
    for x in range(0, 13):
        if m.get(x, y) == "k":
            m.put(x, y, ".")
m.ring(11.0, 11.5, 7.6, 7.8, 1.0, "C")
for y in range(24):
    for x in range(12, 24):
        if m.get(x, y) == "C":
            m.put(x, y, "c")
m.rect(12, 4, 12, 19, "w")
m.ellipse(7.5, 11.5, 2.2, 2.6, "C")
SPECS["relic/bent_copper_penny"] = dict(
    map=m.rows(),
    mats={"c": ["W1", "W3", "W4", "F4", "W5"], "C": ["W1", "W2", "W3", "W3", "W4"],
          "k": ["W1", "W1", "W3", "W3", "W4"], "w": ["W3", "W5", "W6", "W6", "N8"]},
    modes={"c": "bevel", "C": "flat", "k": "bevel", "w": "flat"},
    px={"W6": [(4, 5), (5, 4), (3, 6)], "W2": [(15, 6), (16, 9), (15, 14), (17, 16)], "F4": [(8, 10), (6, 12)]},
)

# 4. Steady Grip: a sword hilt, the grip bound tight in leather strips.
m = Map()
m.poly([(3, 17), (6, 20), (15, 11), (12, 8)], "l")         # grip, 4 px thick
for i in range(4):
    x, y = 6 + i * 2, 16 - i * 2
    m.line(x, y, x + 2, y + 2, "n")                         # binding wraps
m.poly([(9, 6), (11, 4), (21, 14), (19, 16)], "s")         # cross-guard
m.poly([(14, 8), (17, 11), (22, 4), (21, 1), (19, 1)], "b")  # blade stub
m.ellipse(3.5, 19.5, 2.6, 2.6, "g")                        # pommel
SPECS["relic/steady_grip"] = dict(
    map=m.rows(),
    mats={"b": ["N4", "N5", "N6", "N7", "N8"], "n": ["N2", "W1", "W1", "W2", "W2"]},
    modes={"g": "round", "s": "bevel", "b": "bevel", "n": "flat"},
    px={"N8": [(19, 2), (18, 3)], "W4": [(5, 16), (7, 14), (9, 12), (11, 10)]},
)

# 5. Cellar Lantern: a square iron lantern, a candle flame behind glass.
m = Map([
"........................",
"..........iii...........",
".........i...i..........",
"..........iii...........",
"........iiiiiii.........",
".......iiiiiiiii........",
"......iiiiiiiiiii.......",
"......iEEEiiiEEEi.......",
"......iEEEiiiEEEi.......",
"......iEEEieiEEEi.......",
"......iEEEeEeEEEi.......",
"......iEEEeSeEEEi.......",
"......iEEEeSeEEEi.......",
"......iEEEiwiEEEi.......",
"......iEEEiwiEEEi.......",
"......iEEEiwiEEEi.......",
"......iEEEiwiEEEi.......",
"......iiiiiiiiiii.......",
".......iiiiiiiii........",
"........iiiiiii.........",
"........................",
"........................",
"........................",
"........................"])
SPECS["relic/cellar_lantern"] = dict(
    map=m.rows(),
    mats={"E": ["H2", "H3", "H4", "H5", "H6"], "e": ["H3", "H4", "H5", "H6", "H6"], "S": ["H5", "H6", "H6", "H6", "N8"],
          "w": ["N5", "N6", "N7", "N8", "N8"]},
    modes={"E": "flat", "e": "flat", "S": "flat", "w": "cylv"},
    px={"H5": [(7, 7), (14, 7)], "H3": [(9, 16), (16, 16)]},
)

# 6. Silver Tongue Lozenge: a faceted silver pastille with a sparkle.
m = Map()
m.poly([(11, 3), (20, 12), (11, 21), (2, 12)], "s")
m.poly([(11, 3), (11, 12), (2, 12)], "q")
m.poly([(11, 3), (20, 12), (11, 12)], "s")
m.poly([(2, 12), (11, 12), (11, 21)], "t")
m.poly([(11, 12), (20, 12), (11, 21)], "u")
m.ellipse(11, 12, 3.2, 3.2, "w")
SPECS["relic/silver_tongue_lozenge"] = dict(
    map=m.rows(),
    mats={"q": ["N5", "N6", "N8", "N8", "N8"], "s": ["N4", "N5", "N7", "N8", "N8"], "t": ["N3", "N5", "N6", "N7", "N8"],
          "u": ["N3", "N4", "N5", "N6", "N7"], "w": ["N5", "N6", "N7", "N8", "N8"]},
    modes={"q": "flat", "s": "flat", "t": "flat", "u": "flat", "w": "round"},
    post={"N8": [(19, 3), (19, 4), (19, 5), (18, 4), (20, 4)], "C6": [(19, 2), (17, 4), (21, 4), (19, 6)]},
)

# 7. Iron Knuckles: four finger rings over a heavy palm bar.
m = Map()
for i in range(4):
    m.ellipse(4.0 + i * 5.2, 9.0, 3.0, 3.6, "p")
m.poly([(1, 11), (22, 11), (22, 14), (1, 14)], "p")
m.poly([(4, 14), (19, 14), (16, 19), (7, 19)], "i")
for i in range(4):
    m.ellipse(4.0 + i * 5.2, 9.0, 1.45, 2.0, ".")
SPECS["relic/iron_knuckles"] = dict(
    map=m.rows(),
    mats={"p": ["N2", "N4", "N5", "N6", "N7"], "i": ["N1", "N3", "N4", "N5", "N6"]},
    modes={"p": "bevel", "i": "bevel"},
    px={"N7": [(2, 7), (7, 6), (12, 6), (18, 6)], "N3": [(6, 12), (11, 12), (16, 12)]},
)

# 8. Scholar's Spectacles: two round lenses on a brass wire.
m = Map()
m.ring(6.5, 13, 4.6, 4.6, 1.2, "g")
m.ring(17, 13, 4.6, 4.6, 1.2, "g")
m.ellipse(6.5, 13, 3.4, 3.4, "z")
m.ellipse(17, 13, 3.4, 3.4, "z")
m.rect(11, 11, 12, 11, "g")
m.line(2, 10, 4, 4, "g"); m.line(19, 9, 21, 3, "g")
SPECS["relic/scholars_spectacles"] = dict(
    map=m.rows(),
    mats={"z": ["C2", "C3", "C4", "C5", "C6"]},
    modes={"z": "round"},
    post={"N8": [(5, 11), (4, 12), (16, 11), (15, 12)]},
)

# 9. Soft-soled Boots: a soft leather boot, cuff folded, felt sole.
SPECS["relic/soft_soled_boots"] = dict(
    modes={"l": "bevel", "h": "bevel", "p": "flat"},
    map=[
"........................",
"........................",
"....hhhhhhhh............",
"....hhhhhhhhh...........",
"....hhhhhhhhh...........",
".....lllllll#...........",
".....llllllll...........",
".....llll#lll...........",
".....llllllll...........",
".....llll#lll...........",
".....llllllll...........",
".....lllllllll..........",
".....llllllllll.........",
".....lllllllllllll......",
".....lllllllllllllll....",
".....llllllllllllllll...",
".....lllllllllllllllll..",
".....lllllllllllllllll..",
".....ppppppppppppppppp..",
"......ppppppppppppppp...",
"........................",
"........................",
"........................",
"........................"],
    px={"W4": [(6, 6), (6, 7), (6, 8)], "W5": [(5, 2), (6, 2)], "N6": [(6, 18), (7, 18)]},
)

# 10. Leaky Coin Purse: a drawstring pouch, coins slipping from a split seam.
SPECS["relic/leaky_coin_purse"] = dict(
    modes={"l": "round", "g": "bevel", "h": "bevel"},
    map=[
"........................",
"........................",
"........l.l..l.l........",
"........llllllll........",
".........llllll.........",
"........hhhhhhhh........",
".........llllll.........",
".......llllllllll.......",
".....llllllllllllll.....",
"....llllllllllllllll....",
"...llllllllllllllllll...",
"...llllllllllll.gglll...",
"...lllllllllll.ggg.ll...",
"...lllllllllll.ggg.ll...",
"...llllllllllll...lll...",
"....llllllllllllllll....",
".....llllllllllllll.....",
".......llllllllll.......",
"...............gggg.....",
"..............gggggg....",
"...........gg..gggg.....",
"..........gggg..........",
"...........gg.....gg....",
"........................"],
    px={"W1": [(9, 6), (14, 6)], "W5": [(9, 5), (10, 5)]},
)

# 11. Gambler's Thumb Ring: a heavy gold band with a blue stone.
m = Map()
m.ring(11.5, 13.5, 9.5, 6.5, 3.2, "g")
m.ellipse(11.5, 13.5, 6.3, 3.3, ".")
m.ellipse(11.5, 7.5, 3.4, 3.1, "U")
SPECS["relic/gamblers_thumb_ring"] = dict(
    map=m.rows(),
    modes={"g": "round", "U": "round"},
    px={"g.line": [(8, 7), (15, 7)]},
    post={"N8": [(10, 6), (10, 5)]},
)

# 12. Weighted Die: a bone d20, a lead plumb strapped to its side.
m = Map()
d20(m, 10, 11, 18, 20, dict(face="F", ul="A", ur="B", l="B", r="D", bl="C", b="D", br="E"))
m.line(15, 16, 19, 12, "l", 2)
m.ellipse(19.5, 17.5, 2.8, 3.2, "i")
m.rect(19, 13, 20, 14, "i")
SPECS["relic/weighted_die"] = dict(
    map=m.rows(),
    mats={"F": ["N5", "N8", "N8", "N8", "N8"], "A": ["N5", "N7", "N7", "N8", "N8"], "B": ["N5", "N6", "N6", "N7", "N8"],
          "C": ["N4", "N6", "N6", "N6", "N7"], "D": ["N4", "N5", "N5", "N6", "N7"], "E": ["N3", "N4", "N4", "N5", "N6"],
          "i": ["N1", "N2", "N3", "N4", "N5"]},
    modes={k: "flat" for k in "FABCDE"} | {"i": "round"},
    px={"N4": [(9, 9), (10, 9), (10, 10), (10, 11), (9, 12), (10, 12), (11, 12)]},
)

# 13. Dicer's Glove: the back of a leather glove, a die face stitched on.
SPECS["relic/dicers_glove"] = dict(
    modes={"l": "bevel", "b": "bevel", "n": "bevel"},
    map=[
"........................",
"..........ll............",
"........l.ll.ll.........",
".......ll.ll.ll.........",
".......ll.ll.ll.ll......",
".......ll.ll.ll.ll......",
".......ll.ll.ll.ll......",
".......llllllllllll.....",
".......llllllllllll.....",
".......lllbbbbblll..ll..",
".......lllbbbbbll..lll..",
".......lllbbbbbllllll...",
".......lllbbbbblllll....",
".......lllbbbbbllll.....",
".......lllllllllll......",
"........lllllllll.......",
"........lllllllll.......",
"........nnnnnnnnn.......",
"........nnnnnnnnn.......",
"........nnnnnnnnn.......",
"........................",
"........................",
"........................",
"........................"],
    px={"F3": [(10, 9), (14, 13), (12, 11)], "W1": [(8, 15), (10, 15), (12, 15), (14, 15)]},
)

# 14. Wine-Stained Kerchief: a folded square of linen with a wine blot.
m = Map()
m.poly([(2, 9), (14, 4), (21, 12), (9, 19)], "b")
m.poly([(2, 9), (9, 19), (9, 21), (2, 12)], "q")
m.poly([(9, 19), (21, 12), (21, 14), (9, 21)], "q")
m.ellipse(12, 11, 3.6, 2.4, "r")
m.ellipse(14.5, 13, 1.6, 1.4, "r")
for x, y in [(8, 10), (9, 9), (16, 9), (17, 9), (11, 14), (12, 14)]:
    m.put(x, y, "r")
SPECS["relic/wine_stained_kerchief"] = dict(
    map=m.rows(),
    mats={"q": ["N4", "N5", "N6", "N6", "N7"], "r": ["F1", "F1", "F1", "F2", "F2"]},
    modes={"b": "bevel", "q": "flat", "r": "bevel"},
    px={"N6": [(8, 9), (9, 10), (10, 11), (14, 15), (15, 15)]},
)

# 15. Snake Eyes Charm: two bone dice on a cord, a single red pip each.
m = Map()
m.line(11, 1, 6, 9, "h"); m.line(12, 1, 17, 9, "h")
m.rect(10, 1, 13, 1, "h")
cube(m, 2, 9, 7, 3, "T", "F", "S")
cube(m, 12, 10, 7, 3, "T", "F", "S")
SPECS["relic/snake_eyes_charm"] = dict(
    map=m.rows(),
    mats={"T": ["N5", "N8", "N8", "N8", "N8"], "F": ["N4", "N7", "N7", "N7", "N8"], "S": ["N3", "N5", "N5", "N5", "N6"]},
    modes={"T": "flat", "F": "flat", "S": "flat"},
    px={"F3": [(4, 14), (5, 14), (6, 14), (4, 15), (4, 16), (14, 15), (15, 15), (16, 15), (14, 16), (14, 17)], "F2": [(5, 15), (6, 15), (5, 16), (6, 16), (15, 16), (16, 16), (15, 17), (16, 17)], "F4": [(4, 14), (14, 15)]},
)

# 16. Merchant's Ledger Page: a torn page of ruled accounts, a gold seal.
m = Map([
"........................",
"........................",
"....yyyyyyyyyyyyyyy.....",
"....yyyyyyyyyyyyyyyy....",
".....yyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyy.....",
"....yyyyyyyyyyyyyyyy....",
".....yyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyy.....",
"....yyyyyyyyyyyyyyyy....",
".....yyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyy.....",
"....yyyyyyyyyyyyyyyy....",
".....yyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyyy....",
"....yyyyyyyyyyyyyyy.....",
"....yyyyyyyyyyyyyyyy....",
".....yyy.yyyyy.yyyy.....",
"........................"])
m.ellipse(15, 16.5, 3.3, 3.3, "g")
SPECS["relic/merchants_ledger_page"] = dict(
    map=m.rows(),
    modes={"y": "flat", "g": "round"},
    px={"W3": [(x, y) for y in (5, 8, 11) for x in range(6, 18) if (x + y) % 5 != 0] + [(x, 14) for x in range(6, 11)] +
         [(x, y) for y in (5, 8, 11, 14) for x in (13,)],
        "W5": [(x, 17) for x in range(6, 11)] + [(x, 19) for x in range(5, 19)],
        "F6": [(14, 15)], "W3_": []},
)
del SPECS["relic/merchants_ledger_page"]["px"]["W3_"]
