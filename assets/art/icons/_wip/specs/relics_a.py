import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}

# 1. Chipped Whetstone: a cool blue-grey stone bar in three-quarter view, a
# chip broken out of its top corner and flying off.
m = Map()
m.poly([(2, 13), (15, 6), (21, 9), (8, 16)], "q")        # top face
m.poly([(2, 13), (8, 16), (8, 20), (2, 17)], "p")        # end face
m.poly([(8, 16), (21, 9), (21, 13), (8, 20)], "i")       # long face
for x, y in [(17, 7), (18, 7), (19, 7), (18, 8), (19, 8), (20, 8), (19, 9), (20, 9), (21, 9), (20, 10), (21, 10)]:
    m.put(x, y, ".")                                      # the chip's notch
for x, y in [(17, 8), (18, 9), (19, 10), (20, 11)]:
    m.put(x, y, "n")                                      # broken face inside the notch
m.rect(20, 3, 21, 4, "c")                                 # the chip, flying off
SPECS["relic/chipped_whetstone"] = dict(
    map=m.rows(),
    mats={"q": ["C2", "C4", "C4", "N6", "N6"], "p": ["C1", "C3", "C3", "C3", "C4"], "i": ["C1", "C2", "C2", "C2", "C3"],
          "n": ["C2", "C3", "C3", "C3", "C3"], "c": ["C2", "C3", "C4", "N6", "N6"]},
    modes={"q": "bevel", "p": "flat", "i": "flat", "n": "flat", "c": "bevel"},
    px={"C3": [(6, 12), (11, 10), (13, 12), (9, 13)], "C1": [(12, 15), (16, 14), (11, 17)], "C2": [(4, 16)], "N6": [(20, 3)]},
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

# 3. Bent Copper Penny: the top-right of a copper penny bent over onto its
# face like a dog-ear, so the circle loses a corner and shows its dark reverse.
import math
cx, cy, R, C = 11.5, 12.0, 9.6, 8
S = {(x, y) for y in range(24) for x in range(24) if (x - cx) ** 2 + (y - cy) ** 2 <= R * R}
cut = {(x, y) for (x, y) in S if x - y > C}
flap = {(y + C, x - C): (x, y) for (x, y) in cut}
m = Map()
for (x, y) in S - cut:
    m.put(x, y, "r" if math.hypot(x - cx, y - cy) > R - 1.5 else "a")
for (x, y), (ox, oy) in flap.items():
    m.put(x, y, "q" if math.hypot(ox - cx, oy - cy) > R - 1.5 else "b")
for (x, y) in S - cut:
    if x - y == C and (x, y) not in flap:
        m.put(x, y, "w")                                  # the bend catches the light
for (x, y) in S - cut:
    d = math.hypot(x - cx, y - cy)
    if R - 2.6 < d <= R - 1.5 and m.get(x, y) == "a" and x - y < C - 6:
        m.put(x, y, "i")                                  # inner edge of the raised rim
m.blit(["e.e.e", "eeeee", "eeeee"], 7, 11)                # a small crown struck in the face
SPECS["relic/bent_copper_penny"] = dict(
    map=m.rows(),
    mats={"a": ["W1", "W3", "W4", "W4", "W5"], "r": ["W1", "W3", "W4", "W5", "W5"], "b": ["W1", "W2", "W2", "W3", "W3"],
          "q": ["W1", "W3", "W3", "W4", "W4"], "w": ["W5"] * 5, "i": ["W3"] * 5, "e": ["W2", "W3", "W3", "W5", "W5"]},
    modes={"a": "flat", "r": "bevel", "b": "flat", "q": "flat", "w": "flat", "i": "flat", "e": "flat"},
    px={"F4": [(5, 6), (6, 5)], "W5": [(7, 10), (9, 10), (11, 10)]},
)

# 4. Steady Grip: an upright sword hilt, the grip bound tight in crossed
# leather straps with the ends hanging loose.
m = Map()
m.rect(10, 1, 13, 4, "b")                                 # blade stub
m.rect(4, 5, 19, 7, "s")                                  # cross-guard
m.rect(9, 8, 14, 17, "l")                                 # grip
m.ellipse(11.5, 19.5, 3.0, 2.4, "g")                      # pommel
m.line(15, 11, 18, 15, "n", 2)                            # strap ends
m.line(15, 13, 16, 17, "n")
SPECS["relic/steady_grip"] = dict(
    map=m.rows(),
    mats={"b": ["N4", "N5", "N6", "N7", "N7"], "s": ["N3", "N4", "N5", "N6", "N7"], "l": ["W1", "W2", "W3", "W4", "W4"],
          "n": ["W1", "W2", "W2", "W3", "W3"], "g": ["W2", "W3", "W4", "W5", "W6"]},
    modes={"b": "cylv", "s": "bevel", "l": "flat", "n": "flat", "g": "round"},
    px={"W4": [(9, 8), (10, 9), (11, 10), (12, 11), (13, 12), (14, 13), (9, 12), (10, 13), (11, 14), (12, 15), (13, 16)],
        "W1": [(14, 8), (13, 9), (12, 10), (10, 12), (9, 13), (14, 12), (13, 13), (11, 15), (10, 16), (9, 17), (14, 16)],
        "N7": [(10, 1), (10, 2)]},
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

# 6. Silver Tongue Lozenge: a silver-white pastille in a twist of honey wax
# paper, as a sweet is wrapped (Honey is Charm's colour).
m = Map()
m.poly([(11.5, 5), (17.5, 11.5), (11.5, 18), (5.5, 11.5)], "s")
m.poly([(11.5, 5), (11.5, 11.5), (5.5, 11.5)], "q")
m.poly([(5.5, 11.5), (11.5, 11.5), (11.5, 18)], "t")
m.poly([(11.5, 11.5), (17.5, 11.5), (11.5, 18)], "u")
m.poly([(1, 7.5), (6, 11.5), (1, 15.5), (2.5, 11.5)], "w")
m.poly([(22, 7.5), (17, 11.5), (22, 15.5), (20.5, 11.5)], "w")
SPECS["relic/silver_tongue_lozenge"] = dict(
    map=m.rows(),
    mats={"q": ["N5", "N7", "N8", "N8", "N8"], "s": ["N4", "N6", "N7", "N7", "N8"], "t": ["N3", "N5", "N6", "N6", "N7"],
          "u": ["N3", "N4", "N5", "N5", "N6"], "w": ["W3", "W4", "W5", "W6", "W6"]},
    modes={"q": "flat", "s": "flat", "t": "flat", "u": "flat", "w": "bevel"},
    px={"W4": [(3, 10), (3, 13), (20, 10), (20, 13)], "N8": [(10, 8), (9, 9)]},
)

# 7. Iron Knuckles: four finger rings over a heavy palm bar, the grip bound in
# Flame-red cloth (Might's colour).
m = Map()
for i in range(4):
    m.ellipse(4.0 + i * 5.2, 9.0, 3.0, 3.6, "p")
m.poly([(1, 11), (22, 11), (22, 14), (1, 14)], "p")
m.poly([(4, 14), (19, 14), (16, 19), (7, 19)], "i")
for i in range(4):
    m.ellipse(4.0 + i * 5.2, 9.0, 1.45, 2.0, ".")
SPECS["relic/iron_knuckles"] = dict(
    map=m.rows(),
    mats={"p": ["N3", "N5", "N6", "N7", "N7"], "i": ["N2", "N4", "N5", "N6", "N6"]},
    modes={"p": "bevel", "i": "bevel"},
    px={"N7": [(2, 7), (7, 6), (12, 6), (18, 6)], "N4": [(6, 12), (11, 12), (16, 12)],
        "F4": [(x, y) for y in (16, 17) for x in range(8, 16)], "W3": [(x, 18) for x in range(8, 16)], "F5": [(8, 16), (9, 16)]},
)

# 8. Scholar's Spectacles: two round lenses on a brass wire, the bridge wrapped
# in Arcane thread (Wits' colour).
m = Map()
m.ring(6.5, 13, 4.6, 4.6, 1.2, "g")
m.ring(17, 13, 4.6, 4.6, 1.2, "g")
m.ellipse(6.5, 13, 3.4, 3.4, "z")
m.ellipse(17, 13, 3.4, 3.4, "z")
m.rect(11, 11, 12, 11, "g")
m.line(2, 10, 4, 4, "g"); m.line(19, 9, 21, 3, "g")
SPECS["relic/scholars_spectacles"] = dict(
    map=m.rows(),
    mats={"z": ["C2", "C3", "C4", "C5", "C6"], "g": ["W2", "W3", "W4", "W5", "W6"]},
    modes={"z": "round"},
    px={"A2": [(11, 11), (12, 11)]},
    post={"C6": [(5, 11), (4, 12), (16, 11), (15, 12)]},
)

# 9. Soft-soled Boots: a soft leather boot, cuff folded, felt sole, Frost laces
# (Finesse's colour).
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
    px={"W4": [(6, 6), (6, 7), (6, 8)], "W5": [(5, 2), (6, 2)], "N6": [(6, 18), (7, 18)],
        "C5": [(10, 6), (11, 6), (10, 8), (11, 8), (10, 10), (11, 10)], "C4": [(12, 7), (12, 9)]},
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
    mats={"g": ["W2", "W3", "F5", "F6", "W6"]},
    px={"g.line": [(8, 7), (15, 7)]},
    post={"C6": [(10, 6), (10, 5)]},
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
    px={"N2": [(9, 9), (10, 9), (10, 10), (10, 11), (9, 12), (10, 12), (11, 12)]},
)

# 13. Dicer's Glove: the back of a leather glove, a die face stitched on.
SPECS["relic/dicers_glove"] = dict(
    modes={"l": "bevel", "b": "flat", "n": "bevel"},
    map=[
"........................",
"..........ll............",
"........l.ll.ll.........",
".......ll.ll.ll.........",
".......ll#ll#ll#ll......",
".......ll#ll#ll#ll......",
".......ll#ll#ll#ll......",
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
    mats={"b": ["N5", "N7", "N7", "N7", "N8"]},
    px={"N2": [(10, 9), (14, 13), (12, 11)], "W1": [(8, 15), (10, 15), (12, 15), (14, 15)], "N8": [(10, 10), (11, 9)]},
)

# 14. Wine-Stained Kerchief: a linen kerchief pegged up by two corners and
# sagging soft between them, a wine stain run off its edge.
m = Map()
m.poly([(2.5, 2.5), (6, 4), (11.5, 5.5), (17, 4), (21, 2.5), (20.5, 19), (18, 20.5), (15, 19.5), (12, 21), (8, 19.5), (5, 20.5), (3, 19)], "b")
m.rect(3, 2, 4, 3, "o"); m.rect(19, 2, 20, 3, "o")
SPECS["relic/wine_stained_kerchief"] = dict(
    map=m.rows(),
    mats={"b": ["N4", "N6", "N7", "N8", "N8"], "o": ["W1", "W2", "W3", "W4", "W4"]},
    modes={"b": "bevel", "o": "bevel"},
    px={"N6": [(8, 7), (8, 8), (8, 9), (8, 10), (9, 11), (9, 12), (9, 13), (9, 14), (9, 15), (9, 16), (8, 17), (8, 18),
               (15, 7), (15, 8), (15, 9), (14, 10), (14, 11), (14, 12), (14, 13), (15, 14), (15, 15), (15, 16), (15, 17), (15, 18)],
        "F2": [(16, 11), (17, 11), (18, 11), (16, 12), (17, 12), (18, 12), (19, 12), (17, 13), (18, 13), (19, 13), (18, 14), (19, 14),
               (19, 15), (20, 15), (19, 16), (20, 16), (20, 17), (17, 10), (18, 10)],
        "F1": [(17, 14), (18, 15), (20, 18), (19, 17)]},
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
    px={"F2": [(4, 14), (5, 14), (6, 14), (4, 15), (4, 16), (14, 15), (15, 15), (16, 15), (14, 16), (14, 17)], "F1": [(5, 15), (6, 15), (5, 16), (6, 16), (15, 16), (16, 16), (15, 17), (16, 17)], "F4": [(4, 14), (14, 15)]},
)

# 16. Merchant's Ledger Page: a torn page ruled in columns of figures, a
# short stack of coins on its corner.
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
for i, y in enumerate((13, 15, 17)):
    m.rect(13 - i % 2, y, 19 - i % 2, y + 1, "g")
    m.rect(13 - i % 2, y + 1, 19 - i % 2, y + 1, "e")
SPECS["relic/merchants_ledger_page"] = dict(
    map=m.rows(),
    mats={"g": ["W3", "F5", "F5", "F6", "F6"], "e": ["W2", "W3", "W3", "W3", "W3"]},
    modes={"y": "flat", "g": "flat", "e": "flat"},
    px={"W3": [(x, y) for y in (5, 7, 9, 11) for x in list(range(6, 10)) + list(range(12, 17)) if (x + y) % 4 != 0] +
         [(x, 13) for x in range(6, 10)],
        "W4": [(10, y) for y in range(4, 19)] + [(x, 3) for x in range(6, 18)]},
)
