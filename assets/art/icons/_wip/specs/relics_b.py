import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}

FACETS = dict(face="F", ul="A", ur="B", l="B", r="D", bl="C", b="D", br="E")
BONE20 = {"F": ["N5", "N8", "N8", "N8", "N8"], "A": ["N5", "N7", "N7", "N8", "N8"], "B": ["N5", "N6", "N6", "N7", "N8"],
          "C": ["N4", "N6", "N6", "N6", "N7"], "D": ["N4", "N5", "N5", "N6", "N7"], "E": ["N3", "N4", "N4", "N5", "N6"]}

# 17. Bottomless Flask: a pewter hip flask, arcane mist pouring from its neck.
m = Map()
m.rect(4, 11, 19, 22, "p")
for x, y in [(4, 11), (19, 11), (4, 22), (19, 22), (5, 11), (18, 11), (4, 12), (19, 12)]:
    m.put(x, y, ".")
m.poly([(7, 11), (16, 11), (14, 8), (9, 8)], "p")
m.rect(9, 6, 14, 8, "s")
m.poly([(11, 14), (14, 17), (11, 20), (8, 17)], "q")
m.blit([
"...aa.....",
"..aaaa.aa.",
".aa..aaaa.",
"aa....aa..",
".aaa......",
], 7, 1)
m.rect(18, 8, 19, 9, "i")
SPECS["relic/bottomless_flask"] = dict(
    map=m.rows(),
    mats={"q": ["N3", "N4", "N4", "N5", "N6"], "a": ["A1", "A2", "A3", "A3", "N8"]},
    modes={"p": "cylv", "s": "bevel", "q": "bevel", "a": "flat"},
    px={"N8": [(10, 2), (15, 3)], "A2": [(8, 4), (9, 5)]},
)

# 18. Croupier's Marked Card: a playing card with a clean diamond pip, a
# dog-eared corner, and a gold nick in its edge where the dealer knows to look.
m = Map()
m.rect(5, 2, 18, 21, "b")
m.poly([(15, 2), (19, 2), (19, 6)], ".")
m.poly([(15, 2), (18.5, 5.5), (15, 5.5)], "q")
m.poly([(11.5, 6.5), (15.5, 11.5), (11.5, 16.5), (7.5, 11.5)], "r")
SPECS["relic/croupiers_marked_card"] = dict(
    map=m.rows(),
    mats={"q": ["N4", "N5", "N6", "N6", "N7"], "r": ["F1", "F1", "F2", "F2", "F2"], "b": ["N5", "N6", "N7", "N8", "N8"]},
    modes={"b": "bevel", "q": "bevel", "r": "flat"},
    px={"F2": [(7, 4), (6, 5), (7, 5), (8, 5), (7, 6)], "F4": [(10, 9), (11, 8)], "F1": [(16, 18), (15, 19), (16, 19), (17, 19), (16, 20)],
        "N6": [(x, 20) for x in range(6, 18)] + [(17, y) for y in range(7, 20)]},
    post={"F5": [(18, 13), (18, 14)], "W3": [(17, 13)]},
)

# 19. Twin-Faced Coin: a gold coin split down the middle, one half smiling,
# one half frowning.
m = Map()
m.ellipse(11.5, 11.5, 9.6, 9.6, "g")
for y in range(24):
    for x in range(12, 24):
        if m.get(x, y) == "g":
            m.put(x, y, "G")
SPECS["relic/twin_faced_coin"] = dict(
    map=m.rows(),
    mats={"G": ["W1", "W2", "W3", "F4", "F5"]},
    modes={"g": "bevel", "G": "bevel"},
    px={"W2": [(7, 8), (7, 9), (5, 13), (6, 14), (7, 15), (8, 15), (9, 14)],
        "W1": [(16, 8), (16, 9), (14, 15), (15, 14), (16, 14), (17, 14), (18, 15)],
        "N1": [(12, 2), (11, 4), (12, 6), (11, 8), (12, 10), (11, 12), (12, 14), (11, 16), (12, 18), (11, 20)],
        "F6": [(4, 7), (5, 6), (6, 5)], "W6": [(5, 5)]},
)

# 20. Heart of the Hearth: a heart of banked coals, glowing through its cracks.
m = Map()
m.ellipse(7, 8, 5.2, 5, "e"); m.ellipse(16, 8, 5.2, 5, "e")
m.poly([(2, 9), (21, 9), (11.5, 21)], "e")
SPECS["relic/heart_of_the_hearth"] = HEART = dict(
    map=m.rows(),
    mats={"e": ["H1", "H2", "H3", "H4", "H5"]},
    modes={"e": "round"},
    px={"H6": [(5, 6), (6, 6), (7, 7), (8, 8), (9, 9), (10, 9), (11, 10), (12, 11), (13, 12), (14, 11), (15, 10), (16, 9), (17, 8),
               (11, 14), (10, 15), (11, 16), (7, 11), (6, 12), (16, 13), (17, 12)],
        "N8": [(9, 9), (12, 11)],
        "H2": [(4, 10), (15, 16), (18, 10), (9, 17), (5, 11), (16, 15), (17, 10)],
        "H5": [(10, 12), (11, 12), (12, 12), (10, 13), (12, 13), (10, 14), (11, 14), (12, 14)], "H6_": [(11, 13)]},
)

HEART["px"]["H6"] = HEART["px"]["H6"] + HEART["px"].pop("H6_")

# 21. Rattling Cup: an upright leather dice cup, tilted, two dice leaping
# out of its mouth, rattle marks beside it.
SPECS["relic/rattling_cup"] = dict(
    map=[
"........................",
"..............TTT.......",
".............TTTTT......",
"............FFFFFS......",
"............FFFFFS......",
"....TTT.....FFFFFS......",
"...TTTTT....FFFFF.......",
"...FFFFFS...............",
"...FFFFFS...............",
"...FFFFFhhhhhh.....b....",
"....hhhhhhhhhhhhh..b....",
"...hhhdddddddddhh.......",
"...hhhhddddddhhhh..b....",
"....lllhhhhhhhlll..b....",
"....lllllllllllll.......",
"....lllllllllllll.......",
"....qqqqqqqqqqqqq.......",
".....llllllllllll.......",
".....llllllllllll.......",
".....qqqqqqqqqqqq.......",
"......lllllllllll.......",
"......llllllllll........",
"........................",
"........................"],
    mats={"T": ["N5", "N8", "N8", "N8", "N8"], "F": ["N4", "N7", "N7", "N7", "N8"], "S": ["N3", "N5", "N5", "N5", "N6"],
          "d": ["N1", "N1", "W1", "W1", "W2"], "q": ["W1", "W1", "W2", "W2", "W2"], "b": ["N5", "N6", "N6", "N6", "N7"],
          "h": ["W2", "W3", "W4", "W5", "W5"]},
    modes={"l": "cylv", "h": "bevel", "d": "flat", "T": "flat", "F": "flat", "S": "flat", "q": "flat", "b": "flat"},
    px={"N2": [(13, 4), (15, 5), (14, 3), (6, 7), (4, 8)], "W1": [(6, 11), (7, 11)]},
)

# 22. The Loaded Die: a bone d20 showing 20, a lead plug drilled into its
# lower facet (a cheat's die, not the gold of a natural 20).
m = Map()
d20(m, 11.5, 11.5, 20, 21, FACETS)
SPECS["relic/the_loaded_die"] = dict(
    map=m.rows(),
    mats=BONE20,
    modes={k: "flat" for k in "FABCDE"},
    px={"N2": [(8, 10), (9, 10), (10, 10), (10, 11), (8, 12), (9, 12), (10, 12), (8, 13), (8, 14), (9, 14), (10, 14),
               (12, 10), (13, 10), (14, 10), (12, 11), (14, 11), (12, 12), (14, 12), (12, 13), (14, 13), (12, 14), (13, 14), (14, 14)],
        "N5": [(14, 17), (15, 17), (14, 18)], "N1": [(15, 18)], "N4": [(13, 18), (15, 16)]},
)

# 23. Choir Tuning Fork: a steel fork ringing, sound arcs either side.
m = Map()
m.rect(7, 3, 8, 12, "s"); m.rect(15, 3, 16, 12, "s")
m.rect(7, 12, 16, 14, "s")
m.rect(11, 14, 12, 19, "s")
m.ellipse(11.5, 20.5, 2.1, 1.8, "s")
for (x0, y0, x1, y1) in [(4, 4, 3, 7), (3, 8, 3, 9), (3, 10, 4, 12)]:
    m.line(x0, y0, x1, y1, "z")
for (x0, y0, x1, y1) in [(19, 4, 20, 7), (20, 8, 20, 9), (20, 10, 19, 12)]:
    m.line(x0, y0, x1, y1, "z")
SPECS["relic/choir_tuning_fork"] = dict(
    map=m.rows(),
    mats={"z": ["C4", "C5", "C6", "C6", "N8"]},
    modes={"s": "bevel", "z": "flat"},
    px={"N8": [(7, 3), (15, 3)], "N5": [(12, 14), (16, 12)]},
)

# 24. Debtor's Golden Chain: heavy gold links ending in a padlock.
m = Map()
m.ring(5, 5, 3.6, 3.6, 1.6, "g")
m.line(7, 8, 9, 10, "G", 2)
m.ring(11, 11, 3.4, 3.4, 1.6, "g")
m.ring(16.5, 13.5, 3.4, 3.2, 1.3, "p")
m.rect(12, 14, 21, 21, "g")
m.rect(12, 14, 21, 14, "q")
m.put(16, 17, "d"); m.put(17, 17, "d"); m.put(16, 18, "d"); m.put(16, 19, "d"); m.put(17, 19, "d")
SPECS["relic/debtors_golden_chain"] = dict(
    map=m.rows(),
    mats={"G": ["W2", "W3", "F4", "F5", "F6"], "q": ["W2", "W3", "F4", "F4", "F5"], "d": ["N1", "N1", "N1", "N2", "N2"]},
    modes={"g": "bevel", "G": "bevel", "p": "bevel", "q": "flat", "d": "flat"},
)

# 25. The Gnawed Crown: a small gold crown with bites taken out of its rim.
m = Map([
"........................",
"........................",
"........................",
"..g........g............",
"..gg......ggg......g....",
"..ggg....ggggg....gg....",
"..gggg..ggggggg..ggg....",
"..ggggggggggggggggg.....",
"..gggggggggggggggg......",
"..ggggggggggggggggg.....",
"..ggggggggggggggggggg...",
"..gggggggggggggg..ggg...",
"..ggggggggggggg....gg...",
"..gggggggggggggg..ggg...",
"..gggggggggggggggggg....",
"..gggggggggggggggg......",
"..ggggggggggggggggggg...",
"........................"])
m.ellipse(10.5, 12, 1.6, 1.6, "R")
SPECS["relic/gnawed_crown"] = dict(
    map=m.rows(),
    mats={"R": ["F1", "F1", "F2", "F2", "F4"]},
    modes={"g": "bevel", "R": "round"},
    px={"W3": [(4, 13), (16, 13), (3, 15)], "W2": [(17, 7), (18, 8), (18, 9), (19, 9), (15, 11), (14, 12), (15, 13), (17, 15), (18, 15)],
        "F6": [(3, 4), (11, 4), (19, 5)], "W6": [(10, 11)]},
)

# 26. Drowned Hymnal: an upright hymn book in three-quarter view, spine on
# the left with two raised bands, a gold note on the teal cover, dripping.
m = Map()
m.poly([(4, 4), (7, 2), (7, 20), (4, 21)], "s")        # spine
m.rect(7, 2, 18, 3, "y")                                 # page block, top
m.rect(7, 4, 18, 19, "t")                                # cover
m.rect(18, 3, 19, 18, "y")                               # page block, fore-edge
m.rect(7, 19, 18, 19, "t")
m.rect(4, 8, 6, 8, "S"); m.rect(4, 15, 6, 15, "S")      # raised bands
m.rect(9, 21, 9, 22, "z"); m.rect(15, 21, 15, 21, "z")  # drips
SPECS["relic/drowned_hymnal"] = dict(
    map=m.rows(),
    mats={"s": ["T1", "T2", "T2", "T3", "T4"], "S": ["T1", "T3", "T4", "T4", "T5"], "t": ["T1", "T2", "T3", "T4", "T5"],
          "y": ["W3", "W4", "W5", "W6", "W6"], "z": ["C4", "C5", "C6", "C6", "C6"]},
    modes={"s": "flat", "S": "flat", "t": "bevel", "y": "flat", "z": "flat"},
    px={"F5": [(13, 7), (13, 8), (13, 9), (13, 10), (13, 11), (14, 8), (15, 9), (15, 10), (11, 12), (12, 12), (11, 13), (12, 13)],
        "W3": [(11, 14), (12, 14)], "T5": [(8, 5), (9, 5), (10, 5), (8, 6)],
        "W4": [(18, 6), (18, 9), (18, 12), (18, 15)]},
)

# 27. Receipt in Full: a long receipt slip, a red wax seal pressed with a tick.
m = Map([
"........................",
"......hhhhhhhhhhh.......",
".....hhhhhhhhhhhhh......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......yyyyyyyyyyy.......",
"......y.yy.yy.yy.y......",
"........................"])
m.ellipse(14, 15.5, 4.2, 4.2, "R")
SPECS["relic/receipt_in_full"] = dict(
    map=m.rows(),
    mats={"h": ["W2", "W4", "W5", "W6", "N8"], "R": ["F1", "F1", "F2", "F2", "F4"]},
    modes={"y": "flat", "h": "cylh", "R": "round"},
    px={"W4": [(x, y) for y in (5, 7, 9) for x in range(8, 16)] + [(x, 11) for x in range(8, 12)] + [(x, 13) for x in range(8, 10)],
        "L3": [(12, 15), (13, 16), (14, 17), (15, 16), (16, 15), (17, 14)], "L2": [(13, 17), (14, 18)]},
)

# 28. Collector's Ledger: a thick account book, brass corners, a coin badge.
m = Map()
m.poly([(3, 4), (16, 2), (20, 18), (6, 21)], "n")
m.poly([(16, 2), (19, 4), (22, 19), (20, 18)], "Y")
m.poly([(6, 21), (20, 18), (22, 19), (8, 22)], "Y")
m.ellipse(12, 11.5, 3.2, 3.2, "g")
for x, y in [(3, 4), (4, 4), (3, 5), (15, 2), (16, 2), (16, 3), (19, 17), (20, 18), (19, 18), (6, 20), (6, 21), (7, 21)]:
    m.put(x, y, "G")
m.rect(18, 9, 21, 11, "h")
SPECS["relic/collectors_ledger"] = dict(
    map=m.rows(),
    mats={"Y": ["W3", "W4", "W5", "W5", "W6"], "n": ["W1", "W2", "W3", "W4", "W4"], "G": ["W2", "W3", "F5", "F6", "F6"]},
    modes={"Y": "flat", "n": "bevel", "g": "round", "G": "flat", "h": "bevel"},
    px={"W4": [(20, 6), (20, 8), (21, 13), (21, 15), (11, 21), (15, 20)], "W2": [(12, 11), (11, 12)], "W1": [(5, 8), (6, 13), (7, 18)]},
)

# 29. Ember Vow: a vow scroll, half unrolled, a wax seal on the oath, its
# right edge charred and burning.
m = Map()
m.rect(5, 7, 16, 17, "y")
m.ellipse(3.5, 12, 2.4, 6.0, "h")
m.ellipse(3.5, 12, 0.9, 2.0, "k")
edge = [(16, 7), (17, 8), (16, 9), (17, 10), (18, 11), (17, 12), (18, 13), (17, 14), (16, 15), (17, 16), (16, 17)]
m.blit([
"....f...",
"...ff...",
"..fff.f.",
"..ffffff",
".fffffff",
"ffffffff",
".ffffff.",
"..ffff..",
"...ff...",
], 15, 5)
for x, y in edge:
    if m.get(x, y) != "f":
        m.put(x, y, "c")
m.ellipse(10, 15.2, 1.8, 1.6, "R")
SPECS["relic/ember_vow"] = dict(
    map=m.rows(),
    mats={"y": ["W3", "W4", "W5", "W6", "W6"], "h": ["W2", "W3", "W4", "W5", "W6"], "c": ["W1"] * 5, "k": ["W1", "W2", "W2", "W2", "W2"],
          "R": ["F1", "F1", "F2", "F2", "F2"], "f": ["W3", "F4", "F4", "F5", "F6"]},
    modes={"y": "flat", "h": "cylh", "c": "flat", "R": "round", "f": "round", "k": "flat"},
    px={"W3": [(7, 9), (8, 9), (9, 9), (11, 9), (12, 9), (13, 9), (7, 11), (8, 11), (9, 11), (10, 11), (12, 11), (13, 11),
               (7, 13), (8, 13), (9, 13)],
        "F6": [(18, 11), (17, 12), (18, 12)], "F4": [(10, 15)]},
)

# 30. Hal's Lantern: a round-bellied brass hearth lantern (tavern rounds,
# against the Cellar Lantern's iron box), a candle stub burning in the glass.
m = Map()
m.ring(11.5, 2.5, 2.3, 1.9, 1.0, "B")
m.rect(11, 4, 12, 4, "B")
m.poly([(9, 5), (14, 5), (17, 8), (6, 8)], "B")
m.ellipse(11.5, 13.2, 6.3, 5.6, "G")
m.ring(11.5, 13.2, 3.6, 6.0, 1.0, "R")
for y in range(24):
    for x in range(24):
        if m.get(x, y) == "R" and not (8 <= y <= 18):
            m.put(x, y, "G")
m.rect(7, 19, 16, 19, "B")
m.rect(8, 20, 15, 21, "D")
m.rect(11, 16, 12, 18, "c")
SPECS["relic/hals_lantern"] = dict(
    map=m.rows(),
    mats={"B": ["W2", "W3", "W4", "W5", "F5"], "R": ["W2", "W3", "W3", "W5", "F5"], "D": ["W1", "W2", "W3", "W4", "W5"],
          "G": ["H2", "H3", "H4", "H5", "H6"], "c": ["N5", "N6", "N7", "N7", "N7"]},
    modes={"B": "bevel", "R": "flat", "D": "bevel", "G": "round", "c": "flat"},
    px={"F6": [(11, 13), (12, 13), (11, 14), (12, 14), (11, 15), (12, 15)], "H6": [(12, 12), (11, 11)], "F5": [(9, 6), (10, 5)],
        "N6": [(12, 16), (12, 17), (12, 18)], "W5": [(8, 7), (9, 7)]},
)

# 31. Ysolde's Shaved Die: a velvet d20 with gilt edges, one corner shaved flat.
m = Map()
d20(m, 11.5, 12.0, 20, 21, FACETS)
m.poly([(13, 0), (24, 0), (24, 10)], ".")
m.poly([(13, 1), (21, 6), (19, 8), (12, 3)], "S")
for x in range(24):
    m.put(x, 0, "."); m.put(x, 1, "." if m.get(x, 1) == "S" else m.get(x, 1))
SPECS["relic/ysoldes_shaved_die"] = dict(
    map=m.rows(),
    mats={"F": ["V2", "V5", "V5", "V5", "V6"], "A": ["V2", "V5", "V5", "V5", "V6"], "B": ["V2", "V4", "V4", "V5", "V5"],
          "C": ["V1", "V4", "V4", "V4", "V5"], "D": ["V1", "V3", "V3", "V4", "V5"], "E": ["V1", "V3", "V3", "V3", "V4"],
          "S": ["V3", "V6", "V6", "V6", "N8"]},
    modes={k: "flat" for k in "FABCDES"},
    px={"F5": [(11, 6), (10, 7), (9, 9), (8, 10), (7, 12), (6, 13), (12, 7), (13, 9), (14, 10), (15, 12), (16, 13),
               (7, 14), (8, 14), (10, 14), (12, 14), (14, 14), (16, 14)],
        "F6": [(11, 5)]},
)

# 32. Edric's Signet: a heavy gold signet ring, a tower cut in its face.
m = Map()
m.ring(11.5, 15.5, 8.4, 5.6, 2.6, "g")
m.ellipse(11.5, 7.5, 6.2, 5.0, "G")
m.ellipse(11.5, 7.0, 4.6, 3.6, "q")
SPECS["relic/edrics_signet"] = dict(
    map=m.rows(),
    mats={"G": ["W2", "W3", "F4", "F5", "F6"], "q": ["W2", "W3", "F5", "F5", "F6"]},
    modes={"g": "round", "G": "bevel", "q": "flat"},
    px={"W3": [(9, 4), (11, 4), (13, 4), (9, 5), (10, 5), (11, 5), (12, 5), (13, 5), (10, 6), (12, 6), (10, 7), (12, 7),
               (10, 8), (11, 8), (12, 8)],
        "W6": [(8, 4)]},
)
