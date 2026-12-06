import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}

GOLD_D20 = {"F": ["W3", "F6", "F6", "F6", "N8"], "A": ["W3", "F5", "F5", "F6", "N8"], "B": ["W3", "F5", "F5", "F6", "N8"],
            "C": ["W2", "F4", "F4", "F5", "F6"], "D": ["W2", "W3", "F4", "F5", "F6"], "E": ["W1", "W2", "W3", "F4", "F5"]}
FACETS = dict(face="F", ul="A", ur="B", l="B", r="D", bl="C", b="D", br="E")

# 17. Bottomless Flask: a pewter hip flask, arcane mist pouring from its neck.
m = Map()
m.rect(4, 10, 19, 21, "p")
for x, y in [(4, 10), (19, 10), (4, 21), (19, 21), (5, 10), (18, 10), (4, 11), (19, 11)]:
    m.put(x, y, ".")
m.poly([(7, 10), (16, 10), (14, 7), (9, 7)], "p")
m.rect(9, 5, 14, 7, "s")
m.poly([(11, 13), (14, 16), (11, 19), (8, 16)], "q")
m.blit([
"...aa.....",
"..aaaa.aa.",
".aa..aaaa.",
"aa....aa..",
".aaa......",
], 7, 0)
m.rect(18, 7, 19, 8, "i")
SPECS["relic/bottomless_flask"] = dict(
    map=m.rows(),
    mats={"q": ["N3", "N4", "N4", "N5", "N6"], "a": ["A1", "A2", "A3", "A3", "N8"]},
    modes={"p": "cylv", "s": "bevel", "q": "bevel", "a": "flat"},
    px={"N8": [(10, 1), (15, 2)], "A2": [(8, 3), (9, 4)]},
)

# 18. Croupier's Marked Card: a card with a dog-eared corner and a red
# thumb mark where the dealer knows to look.
m = Map()
m.rect(5, 2, 18, 21, "b")
m.rect(6, 3, 17, 20, "B")
m.rect(7, 4, 16, 19, "b")
m.poly([(15, 2), (19, 2), (19, 6)], ".")
m.poly([(15, 2), (19, 6), (15, 6)], "q")
m.ellipse(11.5, 11.5, 3.2, 4.2, "r")
SPECS["relic/croupiers_marked_card"] = dict(
    map=m.rows(),
    mats={"B": ["N5", "N6", "N6", "N6", "N7"], "q": ["N4", "N5", "N6", "N6", "N7"], "r": ["F1", "F2", "F3", "F3", "F4"]},
    modes={"b": "flat", "B": "flat", "q": "bevel", "r": "flat"},
    px={"F2": [(10, 9), (11, 9), (12, 9), (9, 11), (10, 11), (13, 11), (14, 11), (10, 13), (11, 13), (12, 13), (11, 15)],
        "F3": [(8, 17), (7, 18), (8, 18), (9, 18), (8, 19), (15, 5)], "N8": [(6, 3), (7, 3), (6, 4)]},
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
        "F6": [(4, 7), (5, 6), (6, 5)], "N8": [(5, 5)]},
)

# 20. Heart of the Hearth: a heart of banked coals, glowing through its cracks.
m = Map()
m.ellipse(7, 8, 5.2, 5, "e"); m.ellipse(16, 8, 5.2, 5, "e")
m.poly([(2, 9), (21, 9), (11.5, 21)], "e")
SPECS["relic/heart_of_the_hearth"] = dict(
    map=m.rows(),
    mats={"e": ["H1", "H2", "H3", "H4", "H5"]},
    modes={"e": "round"},
    px={"H6": [(5, 6), (6, 6), (7, 7), (8, 8), (9, 9), (10, 9), (11, 10), (12, 11), (13, 12), (14, 11), (15, 10), (16, 9), (17, 8),
               (11, 14), (10, 15), (11, 16), (7, 11), (6, 12), (16, 13), (17, 12)],
        "N8": [(9, 9), (12, 11)],
        "H2": [(4, 10), (15, 16), (18, 10), (9, 17), (5, 11), (16, 15), (17, 10)]},
    post={"H5": [(20, 3)], "H6": [(3, 2)]},
)

# 21. Rattling Cup: a leather dice cup tipped on its side, dice tumbling out.
m = Map()
m.rect(3, 4, 14, 14, "l")
m.ellipse(3, 9, 2.0, 5.0, "l")
m.ellipse(14.5, 9, 2.6, 5.6, "h")
m.ellipse(14.8, 9, 1.6, 4.4, "d")
m.rect(3, 4, 13, 4, "q"); m.rect(3, 14, 13, 14, "q")
cube(m, 15, 14, 5, 2, "T", "F", "S")
cube(m, 7, 16, 5, 2, "T", "F", "S")
SPECS["relic/rattling_cup"] = dict(
    map=m.rows(),
    mats={"d": ["N1", "N1", "W1", "W1", "W2"], "T": ["N5", "N8", "N8", "N8", "N8"], "F": ["N4", "N7", "N7", "N7", "N8"],
          "S": ["N3", "N5", "N5", "N5", "N6"], "q": ["W1", "W1", "W1", "W2", "W2"]},
    modes={"l": "cylh", "d": "flat", "T": "flat", "F": "flat", "S": "flat", "h": "bevel", "q": "flat"},
    px={"N1": [(17, 18), (19, 19), (9, 20), (10, 19)], "W1": [(7, 6), (7, 7), (7, 8), (7, 9), (7, 10), (7, 11), (7, 12), (11, 6), (11, 7), (11, 8), (11, 9), (11, 10), (11, 11), (11, 12)]},
)

# 22. The Loaded Die: a gold d20, its face cracked over a molten lead core.
m = Map()
d20(m, 11.5, 11.5, 20, 22, FACETS)
SPECS["relic/the_loaded_die"] = dict(
    map=m.rows(),
    mats=GOLD_D20,
    modes={k: "flat" for k in "FABCDE"},
    px={"N2": [(11, 8), (12, 9), (11, 10), (12, 11), (11, 12), (13, 12), (10, 13), (12, 13), (14, 13), (11, 14)],
        "H5": [(12, 10), (11, 11), (12, 12)], "H6": [(11, 13)], "H4": [(13, 13), (10, 14)]},
    post={"N8": [(7, 5), (8, 5)]},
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
    modes={"g": "bevel", "R": "round"},
    px={"W3": [(4, 13), (16, 13), (3, 15)], "W2": [(17, 7), (18, 8), (18, 9), (19, 9), (15, 11), (14, 12), (15, 13), (17, 15), (18, 15)],
        "F6": [(3, 4), (11, 4), (19, 5)], "N8": [(10, 11)]},
)

# 26. Drowned Hymnal: a teal hymn book, a gold note on the cover, dripping.
m = Map()
m.poly([(3, 5), (15, 2), (20, 6), (8, 10)], "y")
m.poly([(3, 5), (8, 10), (8, 20), (3, 15)], "t")
m.poly([(8, 10), (20, 6), (20, 16), (8, 20)], "T")
m.poly([(8, 9), (20, 5), (20, 6), (8, 10)], "T")
m.rect(4, 17, 4, 18, "z"); m.rect(12, 19, 12, 21, "z"); m.rect(18, 17, 18, 18, "z")
SPECS["relic/drowned_hymnal"] = dict(
    map=m.rows(),
    mats={"t": ["T1", "T2", "T3", "T3", "T4"], "T": ["T1", "T2", "T4", "T5", "T6"], "y": ["W3", "W4", "W5", "W6", "N8"],
          "z": ["C4", "C5", "C6", "C6", "N8"]},
    modes={"t": "flat", "T": "bevel", "y": "flat", "z": "flat"},
    px={"F5": [(15, 8), (15, 9), (15, 10), (15, 11), (16, 8), (17, 9), (13, 12), (14, 12), (13, 13), (14, 11)],
        "F6": [(14, 11)], "W4": [(6, 5), (9, 4), (12, 3), (11, 6), (14, 5)], "T6": [(9, 11), (10, 11)], "N8": [(12, 20)]},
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
    mats={"h": ["W2", "W4", "W5", "W6", "N8"], "R": ["F1", "F1", "F2", "F3", "F4"]},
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
    mats={"Y": ["W3", "W4", "W5", "W5", "W6"], "n": ["N2", "W1", "W2", "W3", "W3"], "G": ["W2", "W3", "F5", "F6", "F6"]},
    modes={"Y": "flat", "n": "bevel", "g": "round", "G": "flat", "h": "bevel"},
    px={"W4": [(20, 6), (20, 8), (21, 13), (21, 15), (11, 21), (15, 20)], "W2": [(12, 11), (11, 12)], "W1": [(5, 8), (6, 13), (7, 18)]},
)

# 29. Ember Vow: a vow scroll bound in red ribbon, burning at one end.
m = Map()
m.poly([(2, 18), (6, 22), (18, 10), (14, 6)], "y")
m.ellipse(4, 20, 2.3, 2.3, "h")
m.poly([(8, 13), (11, 16), (12, 15), (9, 12)], "R")
m.line(10, 16, 9, 20, "R"); m.line(11, 16, 12, 19, "R")
m.poly([(14, 6), (18, 10), (19, 9), (15, 5)], "d")
m.blit([
"..f....",
".fff.f.",
".ffffff",
"ffffff.",
".fff...",
], 15, 0)
SPECS["relic/ember_vow"] = dict(
    map=m.rows(),
    mats={"y": ["W3", "W4", "W5", "W6", "N8"], "d": ["N1", "N2", "W1", "W2", "W2"], "R": ["F1", "F1", "F2", "F3", "F4"]},
    modes={"y": "bevel", "h": "flat", "R": "bevel", "f": "round", "d": "flat"},
    px={"F6": [(17, 2), (18, 3), (17, 3)], "N8": [(17, 2)], "W3": [(4, 20), (5, 19)], "F4": [(19, 8)]},
)

# 30. Hal's Lantern: a round brass hearth lantern, burning bright.
m = Map()
m.ring(11.5, 2.5, 2.4, 2.0, 1.0, "g")
m.poly([(8, 4), (15, 4), (18, 7), (5, 7)], "g")
m.ellipse(11.5, 13, 6.8, 6.2, "E")
m.poly([(6, 18), (17, 18), (18, 21), (5, 21)], "g")
m.rect(11, 7, 12, 18, "G")
m.rect(5, 12, 18, 13, "G")
SPECS["relic/hals_lantern"] = dict(
    map=m.rows(),
    mats={"E": ["H2", "H4", "H5", "H6", "N8"], "G": ["W2", "W3", "F4", "F5", "F5"]},
    modes={"g": "bevel", "E": "round", "G": "bevel"},
    px={"N8": [(8, 9), (9, 9), (8, 10)]},
)

# 31. Ysolde's Shaved Die: a velvet d20 with gilt edges, one corner shaved flat.
m = Map()
d20(m, 11.5, 11.5, 20, 22, FACETS)
m.poly([(13, 0), (24, 0), (24, 10)], ".")
m.poly([(13, 1), (21, 6), (19, 8), (12, 3)], "S")
SPECS["relic/ysoldes_shaved_die"] = dict(
    map=m.rows(),
    mats={"F": ["V2", "V5", "V5", "V5", "V6"], "A": ["V1", "V4", "V4", "V5", "V6"], "B": ["V1", "V3", "V3", "V4", "V5"],
          "C": ["V1", "V3", "V3", "V3", "V4"], "D": ["V1", "V2", "V2", "V3", "V4"], "E": ["V1", "V2", "V2", "V2", "V3"],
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
    px={"W3": [(10, 5), (12, 5), (10, 6), (11, 6), (12, 6), (10, 7), (11, 7), (12, 7), (10, 8), (12, 8), (9, 9), (10, 9), (11, 9), (12, 9), (13, 9)],
        "N8": [(8, 4)]},
)
