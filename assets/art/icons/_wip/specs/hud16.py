"""The 32 HUD relic icons, drawn at 16 x 16 (art bible 7: 16 x 16 icons on
20 x 20 slots, 3/4 view, 1 px Ink outline, at most 8 colours each). Each
is its own drawing at this size, not a reduction of the 24 px icon: fewer
materials, two or three tones each, and one clear idea per icon."""
import sys, os, math
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}
N = 16
FACETS = dict(face="F", ul="A", ur="B", l="B", r="D", bl="C", b="D", br="E")


def M():
    return Map(size=N)


# A face-on d20 drawn by hand at this size (art bible 7: hexagon point up, a
# central triangular face, facets in three tones). A upper left, B upper
# right, L and R the sides, F the face, C, D and E the lower facets.
D20_12 = [
"................",
".......AB.......",
".....AAABBB.....",
"...AAAAAFBBBB...",
"..AAAAAFFFBBBB..",
"..LAAAFFFFFBBR..",
"..LLAAFFFFFBRR..",
"..LLAFFFFFFFRR..",
"..LLFFFFFFFFFR..",
"..LFFFFFFFFFFR..",
"..CDDDDDDDDDDE..",
"..CCDDDDDDDDEE..",
"...CCCDDDDDEE...",
".....CCDDDEE....",
".......DDE......",
"................"]
D20_10 = [
"................",
"......AB........",
"....AAABBB......",
"..AAAAFBBBB.....",
"..LAAFFFBBR.....",
"..LLAFFFFRR.....",
"..LLFFFFFFR.....",
"..LFFFFFFFR.....",
"..CDDDDDDDE.....",
"..CCDDDDDEE.....",
"...CCDDDEE......",
".....CDDE.......",
"......DD........",
"................",
"................",
"................"]


# 1. Chipped Whetstone: the cool blue-grey bar, a notch broken from its top corner, the chip flying.
m = M()
m.poly([(1.3, 8.7), (10, 4), (14, 6), (5.3, 10.7)], "q")
m.poly([(1.3, 8.7), (5.3, 10.7), (5.3, 13.3), (1.3, 11.3)], "p")
m.poly([(5.3, 10.7), (14, 6), (14, 8.7), (5.3, 13.3)], "i")
for x, y in [(12, 5), (13, 5), (13, 6), (12, 4), (11, 4)]:
    m.put(x, y, ".")
m.rect(13, 1, 14, 2, "c")
SPECS["relic/chipped_whetstone"] = dict(
    map=m.rows(),
    mats={"q": ["C2", "C4", "C4", "N6", "N6"], "p": ["C1", "C3", "C3", "C3", "C3"], "i": ["C1", "C2", "C2", "C2", "C2"],
          "c": ["C2", "C3", "C4", "N6", "N6"]},
    modes={"q": "bevel", "p": "flat", "i": "flat", "c": "bevel"},
)

# 2. Tavern Tankard: oak staves and iron hoops, foam over the rim, a handle.
SPECS["relic/tavern_tankard"] = dict(
    map=[
"................",
"................",
"...bbbbbb.......",
"..bbbbbbbbb.....",
"..bbbbbbbbb.....",
"..ooboooboo.....",
"..iiiiiiiiilll..",
"..oo#oo#ooo..l..",
"..oo#oo#ooo..l..",
"..oo#oo#ooo..l..",
"..oo#oo#oooolll.",
"..iiiiiiiii.....",
"..oo#oo#ooo.....",
"..iiiiiiiii.....",
"................",
"................"],
    mats={"b": ["N7", "N7", "N7", "N8", "N8"], "o": ["W1", "W2", "W3", "W4", "W4"], "i": ["W1", "N4", "N4", "N4", "N4"],
          "l": ["W1", "W2", "W3", "W3", "W3"]},
    modes={"b": "bevel", "o": "cylv", "i": "flat", "l": "flat"},
)

# 3. Bent Copper Penny: the dog-eared penny, its top-right corner bent over onto its face.
cx, cy, R, C = 7.5, 7.5, 6.5, 5
S_ = {(x, y) for y in range(N) for x in range(N) if (x - cx) ** 2 + (y - cy) ** 2 <= R * R}
cut = {(x, y) for (x, y) in S_ if x - y > C}
m = M()
for (x, y) in S_ - cut:
    m.put(x, y, "r" if math.hypot(x - cx, y - cy) > R - 1.2 else "a")
for (x, y) in cut:
    m.put(y + C, x - C, "b")
for (x, y) in S_ - cut:
    if x - y == C and m.get(x, y) != "b":
        m.put(x, y, "w")
m.blit(["e.e", "eee"], 5, 7)
SPECS["relic/bent_copper_penny"] = dict(
    map=m.rows(),
    mats={"a": ["W1", "W3", "W4", "W4", "W4"], "r": ["W1", "W3", "W4", "W5", "W5"], "b": ["W1", "W2", "W2", "W2", "W2"],
          "w": ["W5"] * 5, "e": ["W3"] * 5},
    modes={"a": "flat", "r": "bevel", "b": "flat", "w": "flat", "e": "flat"},
    px={},
)

# 4. Steady Grip: an upright hilt, the grip bound in crossed straps, a strap end hanging.
SPECS["relic/steady_grip"] = dict(
    map=[
"................",
".......bb.......",
".......bb.......",
"..ssssssssssss..",
"..ssssssssssss..",
"......llll......",
"......llllnn....",
"......llll.n....",
"......llll.nn...",
"......llll..n...",
"......llll......",
"......llll......",
".....gggggg.....",
".....gggggg.....",
"................",
"................"],
    mats={"b": ["N4", "N5", "N6", "N6", "N6"], "s": ["N3", "N4", "N5", "N6", "N6"], "l": ["W1", "W2", "W2", "W2", "W2"],
          "n": ["W1", "W2", "W2", "W2", "W2"], "g": ["W2", "W3", "W4", "W4", "W4"]},
    modes={"b": "cylv", "s": "bevel", "l": "flat", "n": "flat", "g": "bevel"},
    px={"W3": [(6, 5), (7, 6), (8, 7), (9, 8), (6, 8), (7, 9), (8, 10), (9, 11)], "W1": [(9, 5), (8, 6), (7, 7), (6, 10), (9, 9)]},
)

# 5. Cellar Lantern: the square iron lantern, a candle flame behind two panes.
SPECS["relic/cellar_lantern"] = dict(
    map=[
"................",
".......ii.......",
"......i..i......",
".......ii.......",
".....iiiiii.....",
"....iiiiiiii....",
"....iEEiiEEi....",
"....iEEieEEi....",
"....iEEeSEEi....",
"....iEEiwEEi....",
"....iEEiwEEi....",
"....iiiiiiii....",
".....iiiiii.....",
"................",
"................",
"................"],
    mats={"i": ["N2", "N3", "N4", "N5", "N5"], "E": ["H3", "H4", "H4", "H4", "H4"], "e": ["H5"] * 5, "S": ["H6"] * 5,
          "w": ["N7"] * 5},
    modes={"i": "bevel", "E": "flat", "e": "flat", "S": "flat", "w": "flat"},
    px={"H5": [(5, 6), (9, 6)]},
)

# 6. Silver Tongue Lozenge: the silver pastille in its twist of honey paper.
m = M()
m.poly([(7.5, 3), (11.5, 7.5), (7.5, 12), (3.5, 7.5)], "s")
m.poly([(7.5, 3), (7.5, 7.5), (3.5, 7.5)], "q")
m.poly([(7.5, 7.5), (11.5, 7.5), (7.5, 12)], "u")
m.poly([(1, 4.5), (4, 7.5), (1, 10.5), (2, 7.5)], "w")
m.poly([(15, 4.5), (11, 7.5), (15, 10.5), (14, 7.5)], "w")
SPECS["relic/silver_tongue_lozenge"] = dict(
    map=m.rows(),
    mats={"q": ["N7"] * 5, "s": ["N6"] * 5, "u": ["N5"] * 5, "w": ["W3", "W4", "W5", "W6", "W6"]},
    modes={"q": "flat", "s": "flat", "u": "flat", "w": "flat"},
    px={"N8": [(7, 5), (6, 6)], "W4": [(1, 7), (14, 7)]},
)

# 7. Iron Knuckles: four open finger rings over a slim palm bar bound in Flame cloth.
SPECS["relic/iron_knuckles"] = dict(
    map=[
"................",
"................",
"................",
"..pppppppppppp..",
".pp..pp..pp..pp.",
".pp..pp..pp..pp.",
"..pppppppppppp..",
"..pppppppppppp..",
"...iiiiiiiiii...",
"....ffffffff....",
"....ffffffff....",
"................",
"................",
"................",
"................",
"................"],
    mats={"p": ["N3", "N5", "N6", "N7", "N7"], "i": ["N3", "N4", "N4", "N4", "N4"], "f": ["W3", "F4", "F4", "F4", "F4"]},
    modes={"p": "bevel", "i": "flat", "f": "flat"},
    px={"W3": [(4, 10), (5, 10), (6, 10), (7, 10), (8, 10), (9, 10), (10, 10), (11, 10)]},
)

# 8. Scholar's Spectacles: two round lenses on a brass wire, arms up.
m = M()
m.ring(4.5, 9.5, 3.5, 3.5, 1.0, "g"); m.ring(10.5, 9.5, 3.5, 3.5, 1.0, "g")
m.ellipse(4.5, 9.5, 2.5, 2.5, "z"); m.ellipse(10.5, 9.5, 2.5, 2.5, "z")
m.rect(7, 8, 8, 8, "g")
m.line(1, 7, 2, 3, "g"); m.line(13, 7, 12, 3, "g")
SPECS["relic/scholars_spectacles"] = dict(
    map=m.rows(),
    mats={"g": ["W2", "W3", "W4", "W5", "W5"], "z": ["C2", "C3", "C3", "C4", "C4"]},
    modes={"g": "bevel", "z": "flat"},
    px={"C6": [(3, 8), (9, 8)], "C4": [(4, 8), (3, 9), (10, 8), (9, 9)], "A2": [(7, 8)]},
)

# 9. Soft-soled Boots: a soft leather boot, cuff folded, Frost laces, a felt sole.
SPECS["relic/soft_soled_boots"] = dict(
    map=[
"................",
"...hhhhhh.......",
"...hhhhhh.......",
"...llllll.......",
"...llllll.......",
"...llllll.......",
"...llllll.......",
"...lllllll......",
"...lllllllll....",
"...llllllllll...",
"...lllllllllll..",
"...lllllllllll..",
"...ppppppppppp..",
"................",
"................",
"................"],
    mats={"h": ["W3", "W4", "W5", "W5", "W5"], "l": ["W1", "W2", "W3", "W4", "W4"], "p": ["N4", "N5", "N5", "N5", "N5"]},
    modes={"h": "flat", "l": "bevel", "p": "flat"},
    px={"C5": [(6, 4), (7, 4), (6, 6), (7, 6)], "W4": [(4, 3), (4, 4), (4, 5)]},
)

# 10. Leaky Coin Purse: a tied pouch, a hole at its base, two coins dropping out.
SPECS["relic/leaky_coin_purse"] = dict(
    map=[
"................",
".....l.ll.l.....",
"......llll......",
".....hhhhhh.....",
"......llll......",
"....llllllll....",
"...llllllllll...",
"..llllllllllll..",
"..llllllllllll..",
"..llllllllllll..",
"...lllll.llll...",
"....llll.lll....",
".........gg.....",
".........gg.....",
"...........gg...",
"...........gg..."] if False else [
"................",
".....l.ll.l.....",
"......llll......",
".....hhhhhh.....",
"......llll......",
"....llllllll....",
"...llllllllll...",
"..llllllllllll..",
"..llllllllllll..",
"...llllllllll...",
"....llll.lll....",
".........gg.....",
".........gg.....",
"...........gg...",
"...........gg...",
"................"],
    mats={"l": ["W1", "W2", "W3", "W4", "W4"], "h": ["W3", "W5", "W5", "W5", "W5"], "g": ["W3", "F5", "F5", "F6", "F6"]},
    modes={"l": "round", "h": "flat", "g": "flat"},
    px={"F6": [(9, 11), (11, 13)], "W3": [(10, 12), (12, 14)]},
)

# 11. Gambler's Thumb Ring: a heavy gold band set with a blue stone.
m = M()
m.ring(7.5, 9.5, 6.4, 4.4, 2.2, "g")
m.ellipse(7.5, 4.5, 2.6, 2.4, "U")
SPECS["relic/gamblers_thumb_ring"] = dict(
    map=m.rows(),
    mats={"g": ["W2", "W3", "F5", "F6", "F6"], "U": ["C2", "C3", "C3", "C4", "C4"]},
    modes={"g": "bevel", "U": "flat"},
    px={"C6": [(6, 3)], "C4": [(7, 3), (6, 4)]},
)

# 12. Weighted Die: a bone d20, a lead lump fixed to its lower right.
m = Map(D20_10, size=N)
m.blit([".ii.", "iiii", "iiii", ".ii."], 11, 10)
m.put(10, 9, "i")
BONE16 = {"F": ["N8"] * 5, "A": ["N7"] * 5, "B": ["N6"] * 5, "L": ["N6"] * 5, "R": ["N5"] * 5, "C": ["N5"] * 5,
          "D": ["N5"] * 5, "E": ["N4"] * 5}
SPECS["relic/weighted_die"] = dict(
    map=m.rows(),
    mats=dict(BONE16, i=["N1", "N2", "N3", "N4", "N4"]),
    modes={k: "flat" for k in "FABLRCDE"} | {"i": "bevel"},
)

# 13. Dicer's Glove: the back of a leather glove, a bone die face stitched on.
SPECS["relic/dicers_glove"] = dict(
    map=[
"................",
"......l.l.......",
".....ll#l#l.....",
".....ll#l#l#l...",
".....ll#l#l#l...",
".....llllllll...",
".....lbbbbllll..",
".....lbbbblll...",
".....lbbbbll....",
".....lbbbbl.....",
".....llllll.....",
".....nnnnnn.....",
".....nnnnnn.....",
"................",
"................",
"................"],
    mats={"l": ["W1", "W2", "W3", "W4", "W4"], "b": ["N7"] * 5, "n": ["W1", "W1", "W1", "W1", "W1"]},
    modes={"l": "bevel", "b": "flat", "n": "flat"},
    px={"N2": [(6, 6), (9, 9)]},
)

# 14. Wine-Stained Kerchief: linen pegged up by two corners, sagging, wine run off its edge.
m = M()
m.poly([(1.5, 1.5), (4, 2.5), (7.5, 3.5), (11, 2.5), (14.5, 1.5), (14, 13), (12, 14), (10, 13), (8, 14), (5, 13), (3, 14), (1.5, 13)], "b")
m.rect(2, 1, 3, 2, "o"); m.rect(12, 1, 13, 2, "o")
SPECS["relic/wine_stained_kerchief"] = dict(
    map=m.rows(),
    mats={"b": ["N5", "N6", "N7", "N8", "N8"], "o": ["W2", "W3", "W3", "W3", "W3"]},
    modes={"b": "bevel", "o": "flat"},
    px={"N6": [(5, 5), (5, 6), (6, 7), (6, 8), (6, 9), (5, 10), (5, 11), (10, 5), (10, 6), (9, 7), (9, 8), (10, 9), (10, 10), (10, 11)],
        "F2": [(11, 7), (12, 7), (11, 8), (12, 8), (13, 8), (12, 9), (13, 9), (13, 10), (12, 6)], "F1": [(13, 11), (13, 12), (12, 10)]},
)

# 15. Snake Eyes Charm: two bone dice on a cord, one blood pip each.
m = M()
m.line(7, 1, 4, 5, "h"); m.line(8, 1, 11, 5, "h")
cube(m, 1, 6, 5, 2, "T", "F", "S")
cube(m, 8, 7, 5, 2, "T", "F", "S")
SPECS["relic/snake_eyes_charm"] = dict(
    map=m.rows(),
    mats={"T": ["N8"] * 5, "F": ["N7"] * 5, "S": ["N5"] * 5, "h": ["W4"] * 5},
    modes={"T": "flat", "F": "flat", "S": "flat", "h": "flat"},
    px={"F2": [(3, 10), (4, 10), (3, 11), (4, 11), (10, 11), (11, 11), (10, 12), (11, 12)]},
)

# 16. Merchant's Ledger Page: a torn page ruled in columns, a short stack of coins on its corner.
SPECS["relic/merchants_ledger_page"] = dict(
    map=[
"................",
"..yyyyyyyyyyy...",
"..yyyyyyyyyyyy..",
"...yyyyyyyyyyy..",
"..yyyyyyyyyyyy..",
"..yyyyyyyyyyy...",
"..yyyyyyyyyyyy..",
"...yyyyyyyyyyy..",
"..yyyyyyyyyyyy..",
"..yyyyyyyyyyy...",
"..yyyyyyyyyyyy..",
"..yyyy.yyy.yy...",
"................",
"................",
"................",
"................"],
    mats={"y": ["W3", "W5", "W5", "W5", "W5"]},
    modes={"y": "flat"},
    px={"W3": [(4, 3), (5, 3), (8, 3), (9, 3), (10, 3), (4, 5), (5, 5), (8, 5), (9, 5), (4, 7), (5, 7), (8, 7), (9, 7), (10, 7), (4, 9), (5, 9)],
        "W4": [(6, y) for y in range(2, 11)],
        "F5": [(9, 8), (10, 8), (11, 8), (12, 8), (8, 10), (9, 10), (10, 10), (11, 10)],
        "F6": [(9, 8), (8, 10)], "W2": [(9, 9), (10, 9), (11, 9), (12, 9), (8, 11), (9, 11), (10, 11), (11, 11)]},
)

# 17. Bottomless Flask: a pewter hip flask, arcane mist curling from its neck.
SPECS["relic/bottomless_flask"] = dict(
    map=[
"................",
".....aa..aa.....",
"....aa..aa......",
".....aa..a......",
"......ss........",
"......ss........",
"....pppppp......",
"...pppppppp.....",
"...pppppppp.....",
"...ppppqppp.....",
"...pppqqqpp.....",
"...ppppqppp.....",
"...pppppppp.....",
"....pppppp......",
"................",
"................"],
    mats={"a": ["A1", "A2", "A2", "A3", "A3"], "s": ["N6"] * 5, "p": ["N3", "N4", "N5", "N6", "N6"], "q": ["N4"] * 5},
    modes={"a": "bevel", "s": "flat", "p": "cylv", "q": "flat"},
)

# 18. Croupier's Marked Card: a card, a clean diamond pip, a dog-ear and a gold nick in its edge.
m = M()
m.rect(3, 1, 12, 14, "b")
m.poly([(10, 1), (13, 1), (13, 4)], ".")
m.poly([(10, 1), (12.5, 3.5), (10, 3.5)], "q")
m.poly([(7.5, 4.5), (10.5, 8), (7.5, 11.5), (4.5, 8)], "r")
SPECS["relic/croupiers_marked_card"] = dict(
    map=m.rows(),
    mats={"b": ["N6", "N7", "N7", "N8", "N8"], "q": ["N6"] * 5, "r": ["F1", "F2", "F2", "F2", "F2"]},
    modes={"b": "bevel", "q": "flat", "r": "flat"},
    px={"F1": [(8, 9), (8, 10), (9, 8)]},
    post={"F5": [(13, 9), (13, 10)]},
)

# 19. Twin-Faced Coin: a gold coin, one half smiling and bright, the other frowning in shadow.
m = M()
m.ellipse(7.5, 7.5, 6.5, 6.5, "g")
for y in range(N):
    for x in range(8, N):
        if m.get(x, y) == "g":
            m.put(x, y, "G")
for y in range(1, 15):
    if m.get(8, y) != ".":
        m.put(8, y, "k" if y % 2 else "G")
SPECS["relic/twin_faced_coin"] = dict(
    map=m.rows(),
    mats={"g": ["W3", "F5", "F5", "F6", "F6"], "G": ["W1", "W3", "W3", "F4", "F4"]},
    modes={"g": "bevel", "G": "bevel"},
    px={"W3": [(4, 5), (4, 6), (3, 9), (4, 10), (5, 10), (6, 9)], "W1": [(11, 5), (11, 6), (10, 10), (11, 9), (12, 9), (13, 10)]},
)

# 20. Heart of the Hearth: a heart of banked coals, glowing through its cracks and at its core.
m = M()
m.ellipse(4.8, 5.5, 3.6, 3.4, "e"); m.ellipse(10.8, 5.5, 3.6, 3.4, "e")
m.poly([(1, 6), (15, 6), (8, 14.5)], "e")
SPECS["relic/heart_of_the_hearth"] = dict(
    map=m.rows(),
    mats={"e": ["H1", "H2", "H3", "H4", "H5"]},
    modes={"e": "round"},
    px={"H6": [(3, 4), (4, 4), (5, 5), (6, 6), (7, 7), (8, 7), (9, 6), (10, 5), (11, 4), (7, 10), (8, 10)],
        "H5": [(7, 8), (8, 8), (7, 9), (8, 9)], "H2": [(3, 8), (11, 9), (6, 12)]},
)

# 21. Rattling Cup: an upright leather cup, a die leaping clear of its mouth.
SPECS["relic/rattling_cup"] = dict(
    map=[
"................",
"........TTT.....",
".......FFFFS....",
".......FFFFS....",
".......FFFF.....",
"................",
"..hhhhhhhhhh....",
"..hddddddddh..b.",
"..hhhhhhhhhh..b.",
"...llllllll.....",
"...qqqqqqqq..b..",
"...llllllll..b..",
"....llllll......",
"....llllll......",
"................",
"................"],
    mats={"T": ["N8"] * 5, "F": ["N7"] * 5, "S": ["N5"] * 5, "h": ["W2", "W3", "W4", "W4", "W4"], "d": ["W1"] * 5,
          "l": ["W1", "W2", "W3", "W3", "W3"], "q": ["W1"] * 5, "b": ["N5"] * 5},
    modes={"T": "flat", "F": "flat", "S": "flat", "h": "bevel", "d": "flat", "l": "cylv", "q": "flat", "b": "flat"},
    px={"N1": [(8, 2), (10, 4)]},
)

# 22. The Loaded Die: a bone d20, a lead plug drilled into its lower facet.
m = Map(D20_12, size=N)
SPECS["relic/the_loaded_die"] = dict(
    map=m.rows(),
    mats=BONE16,
    modes={k: "flat" for k in "FABLRCDE"},
    px={"N2": [(10, 11), (11, 11), (10, 12), (11, 12)], "N6": [(10, 11)]},
)

# 23. Choir Tuning Fork: a steel fork ringing, sound arcs either side.
m = M()
m.rect(5, 2, 6, 8, "s"); m.rect(9, 2, 10, 8, "s")
m.rect(5, 8, 10, 9, "s")
m.rect(7, 10, 8, 13, "s")
m.line(2, 3, 2, 7, "z"); m.line(13, 3, 13, 7, "z")
SPECS["relic/choir_tuning_fork"] = dict(
    map=m.rows(),
    mats={"s": ["N4", "N5", "N6", "N7", "N7"], "z": ["C5", "C6", "C6", "C6", "C6"]},
    modes={"s": "bevel", "z": "flat"},
)

# 24. Debtor's Golden Chain: two heavy gold links ending in a padlock.
m = M()
m.ring(3.5, 3.5, 3.0, 3.0, 1.2, "g")
m.ring(7.5, 7.0, 2.6, 2.6, 1.2, "g")
m.ring(11.0, 8.5, 2.4, 2.6, 1.0, "p")
m.rect(7, 10, 14, 14, "G")
SPECS["relic/debtors_golden_chain"] = dict(
    map=m.rows(),
    mats={"g": ["W2", "W3", "F5", "F6", "F6"], "G": ["W2", "W3", "F4", "F5", "F5"], "p": ["N4", "N5", "N6", "N6", "N6"]},
    modes={"g": "bevel", "G": "bevel", "p": "flat"},
    px={"N1": [(10, 11), (11, 11), (10, 12)]},
)

# 25. The Gnawed Crown: a small gold crown with a bite out of its rim, a blood-red stone.
SPECS["relic/gnawed_crown"] = dict(
    map=[
"................",
"................",
"................",
"..g....g....g...",
"..gg..ggg..gg...",
"..ggggggggggg...",
"..gggggggggg....",
"..ggggggggg.....",
"..gggggggggg....",
"..ggggggggggg...",
"..gggggggggggg..",
"................",
"................",
"................",
"................",
"................"],
    mats={"g": ["W2", "W3", "F5", "F6", "F6"]},
    modes={"g": "bevel"},
    px={"F2": [(6, 7), (7, 7)], "F1": [(7, 8)], "W2": [(10, 6), (9, 7), (10, 8), (11, 9)], "W3": [(3, 9), (4, 9)]},
)

# 26. Drowned Hymnal: an upright book, spine left, a gold note on the teal cover, two drips.
SPECS["relic/drowned_hymnal"] = dict(
    map=[
"................",
"....yyyyyyyy....",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..sstttttttty...",
"..ssttttttttt...",
"................",
".....z....z.....",
"................"],
    mats={"y": ["W5"] * 5, "s": ["T2"] * 5, "t": ["T2", "T3", "T3", "T4", "T4"], "z": ["C6"] * 5},
    modes={"y": "flat", "s": "flat", "t": "bevel", "z": "flat"},
    px={"F5": [(8, 4), (8, 5), (8, 6), (8, 7), (9, 5), (10, 6), (6, 8), (7, 8), (6, 9), (7, 9)], "T5": [(2, 5), (3, 5), (2, 9), (3, 9)]},
)

# 27. Receipt in Full: a long receipt slip, a wax seal pressed with a Lichen tick.
SPECS["relic/receipt_in_full"] = dict(
    map=[
"................",
"...hhhhhhhhh....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....yyyyyyy.....",
"....y.y.y.y.....",
"................",
"................",
"................"],
    mats={"h": ["W4", "W5", "W5", "W6", "W6"], "y": ["W4", "W6", "W6", "W6", "W6"]},
    modes={"h": "bevel", "y": "flat"},
    px={"W4": [(5, 3), (6, 3), (7, 3), (8, 3), (9, 3), (5, 5), (6, 5), (7, 5), (8, 5), (5, 7), (6, 7), (7, 7)]},
    post={"F2": [(8, 8), (9, 8), (10, 8), (7, 9), (8, 9), (9, 9), (10, 9), (11, 9), (7, 10), (8, 10), (9, 10), (10, 10), (11, 10),
                 (7, 11), (8, 11), (9, 11), (10, 11), (11, 11), (8, 12), (9, 12), (10, 12)],
          "F1": [(11, 11), (10, 12), (9, 12)], "L3": [(8, 10), (9, 11), (10, 10), (11, 9)],
          "N1": [(7, 8), (11, 8), (6, 9), (12, 9), (6, 10), (12, 10), (6, 11), (12, 11), (7, 12), (11, 12), (8, 13), (9, 13), (10, 13),
                 (12, 8), (8, 7) if False else (7, 8)]},
)

# 28. Collector's Ledger: a thick account book, a page-edge strip, a gold clasp across its edge.
SPECS["relic/collectors_ledger"] = dict(
    map=[
"................",
"................",
"..nnnnnnnnnn....",
"..nnnnnnnnnnyy..",
"..nnnnnnnnnnyy..",
"..nnnnnnnnnnyy..",
"..nnnnnnnnggg...",
"..nnnnnnnnggg...",
"..nnnnnnnnnnyy..",
"..nnnnnnnnnnyy..",
"..nnnnnnnnnnyy..",
"..nnnnnnnnnnyy..",
"...yyyyyyyyyyy..",
"................",
"................",
"................"],
    mats={"n": ["W1", "W2", "W3", "W3", "W3"], "y": ["W5"] * 5, "g": ["W3", "F5", "F5", "F6", "F6"]},
    modes={"n": "bevel", "y": "flat", "g": "flat"},
    px={"F5": [(2, 2), (3, 2), (2, 3), (2, 11), (2, 10), (3, 11)], "F6": [(11, 6)], "W1": [(12, 7), (3, 4), (3, 6), (3, 8)]},
)

# 29. Ember Vow: a half-unrolled vow scroll with a wax seal, its right edge burning.
SPECS["relic/ember_vow"] = dict(
    map=[
"................",
"...........f....",
"..........ff.f..",
"..........ffff..",
"..h......fffff..",
".hhyyyyyyfffff..",
".hhyyyyyyyfff...",
".hhyyyyyyyyf....",
".hhyyyyyyyyc....",
".hhyyyyyyyc.....",
".hhyyyyyyyyc....",
"..h.............",
"................",
"................",
"................",
"................"],
    mats={"h": ["W3", "W3", "W4", "W4", "W4"], "y": ["W5"] * 5, "c": ["W3"] * 5, "f": ["W3", "F4", "F4", "F5", "F6"]},
    modes={"h": "cylh", "y": "flat", "c": "flat", "f": "round"},
    px={"W3": [(4, 6), (5, 6), (6, 6), (8, 6), (4, 8), (5, 8), (6, 8), (7, 8)], "F2": [(6, 9), (7, 9), (6, 10), (7, 10)],
        "F6": [(11, 4), (12, 3)]},
)

# 30. Hal's Lantern: a round-bellied brass lantern, ribbed glass, a candle burning inside.
SPECS["relic/hals_lantern"] = dict(
    map=[
"................",
".......BB.......",
"......B..B......",
".......BB.......",
"......BBBB......",
"....BBBBBBBB....",
"....GRGGGGRG....",
"...GGRGffGRGG...",
"...GGRGffGRGG...",
"...GGRGccGRGG...",
"....GRGccGRG....",
"....BBBBBBBB....",
"...BBBBBBBBBB...",
"................",
"................",
"................"],
    mats={"B": ["W2", "W3", "W4", "W5", "W5"], "R": ["W3"] * 5, "G": ["H3", "H4", "H4", "H5", "H5"], "f": ["F6"] * 5,
          "c": ["N7"] * 5},
    modes={"B": "bevel", "R": "flat", "G": "round", "f": "flat", "c": "flat"},
)

# 31. Ysolde's Shaved Die: a velvet d20 with gold marks, its top-right corner shaved flat.
m = Map(D20_12, size=N)
for x, y in [(9, 1), (10, 2), (11, 2), (11, 3), (12, 3), (12, 4), (13, 4)]:
    m.put(x, y, ".")
for x, y in [(9, 2), (10, 3), (11, 4), (12, 5)]:
    m.put(x, y, "S")
SPECS["relic/ysoldes_shaved_die"] = dict(
    map=m.rows(),
    mats={"F": ["V5"] * 5, "A": ["V5"] * 5, "B": ["V4"] * 5, "L": ["V4"] * 5, "R": ["V3"] * 5, "C": ["V4"] * 5, "D": ["V3"] * 5,
          "E": ["V2"] * 5, "S": ["V6"] * 5},
    modes={k: "flat" for k in "FABLRCDES"},
    px={"F5": [(7, 5), (6, 7), (5, 9), (8, 5), (9, 7), (10, 9), (7, 9), (8, 9)]},
)

# 32. Edric's Signet: a heavy gold signet ring, a small tower crest cut in its face.
m = M()
m.ring(7.5, 10.0, 5.6, 3.8, 1.8, "g")
m.ellipse(7.5, 5.0, 4.4, 3.6, "G")
SPECS["relic/edrics_signet"] = dict(
    map=m.rows(),
    mats={"g": ["W2", "W3", "F5", "F6", "F6"], "G": ["W2", "F4", "F5", "F6", "F6"]},
    modes={"g": "bevel", "G": "bevel"},
    px={"W2": [(6, 3), (8, 3), (6, 4), (7, 4), (8, 4), (6, 5), (8, 5), (6, 6), (7, 6), (8, 6)]},
)
