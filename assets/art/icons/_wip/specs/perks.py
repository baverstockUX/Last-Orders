import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}
FACETS = dict(face="F", ul="A", ur="B", l="B", r="D", bl="C", b="D", br="E")


def heart(m, ch, cx=11.5, top=3, w=20, h=18):
    r = w / 4.0 + 0.3
    m.ellipse(cx - w / 4, top + r, r, r, ch)
    m.ellipse(cx + w / 4, top + r, r, r, ch)
    m.poly([(cx - w / 2, top + r + 0.5), (cx + w / 2 + 1, top + r + 0.5), (cx + 0.5, top + h)], ch)


# 33. Iron Constitution: a heart bound by a riveted iron band.
m = Map()
heart(m, "R", top=3, h=19)
m.rect(1, 10, 22, 12, "i")
SPECS["perk/iron_constitution"] = dict(
    map=m.rows(),
    mats={"i": ["N2", "N3", "N4", "N6", "N7"]},
    modes={"R": "round", "i": "bevel"},
    px={"N7": [(4, 11), (11, 11), (18, 11)], "N2": [(5, 12), (12, 12), (19, 12)], "N8": [(5, 5), (6, 5), (5, 6)], "F4": [(4, 7), (7, 4)]},
)

# 34. Keen Edge: a broad blade, its fresh-honed edge catching the light.
m = Map()
m.poly([(1, 17), (6, 22), (22, 3), (22, 1), (20, 1)], "s")
m.poly([(1, 17), (3, 19), (21, 2), (20, 1)], "b")
m.line(5, 19, 18, 6, "q")
SPECS["perk/keen_edge"] = dict(
    map=m.rows(),
    mats={"s": ["N3", "N4", "N5", "N6", "N7"], "b": ["N5", "N7", "N8", "N8", "N8"], "q": ["N3", "N4", "N4", "N4", "N5"]},
    modes={"s": "bevel", "b": "flat", "q": "flat"},
    px={"N6": [(19, 4), (18, 5)]},
    post={"N8": [(9, 8), (9, 7), (9, 9), (8, 8), (10, 8), (9, 6), (9, 10), (7, 8), (11, 8)], "C6": [(8, 7), (10, 9), (10, 7), (8, 9)]},
)

# 35. Light Feet: a big white wing sweeping back from the heel of a low
# shoe; the wing is the shape that reads (the Soft-soled Boots are the boot).
SPECS["perk/light_feet"] = dict(
    modes={"l": "bevel", "b": "bevel", "n": "flat", "w": "bevel"},
    map=[
"........................",
".bb.....................",
".bbbb...................",
"..bbbbb.................",
"..wwwwbbb...............",
"...wwwwbbbb.............",
"...bbbwwwbbb............",
"....bbbbwwbbb...........",
".....wwwbbwbbb..........",
"......wwwwbbbbb.........",
".......bbbbbbbbb........",
"........bbbbbbbbl.......",
"..........bbbblllll.....",
"...........llllllllll...",
"..........llllllllllll..",
"..........lllllllllllll.",
"..........lllllllllllll.",
"..........nnnnnnnnnnnnn.",
"...........nnnnnnnnnnn..",
"........................",
"........................",
"........................",
"........................",
"........................"],
    mats={"w": ["N4", "N5", "N6", "N6", "N7"]},
    px={"W5": [(13, 13), (14, 13)], "W2": [(15, 14), (17, 14), (19, 14)], "N6": [(11, 17), (12, 17)]},
)

# 36. Deep Reserves: a tall mana crystal.
m = Map()
m.poly([(11.5, 1), (17, 6), (17, 17), (11.5, 22), (6, 17), (6, 6)], "B")
m.poly([(11.5, 1), (11.5, 22), (6, 17), (6, 6)], "L")
m.poly([(11.5, 1), (14, 7), (14, 16), (11.5, 22), (9, 16), (9, 7)], "M")
SPECS["perk/deep_reserves"] = dict(
    map=m.rows(),
    mats={"B": ["C1", "C2", "C3", "C4", "C5"], "L": ["C2", "C4", "C5", "C6", "C6"], "M": ["C1", "C3", "C4", "C5", "C6"]},
    modes={"B": "flat", "L": "flat", "M": "bevel"},
    post={"N8": [(8, 7), (8, 8), (7, 9)]},
)

# 37. Hearty Meal: a roast leg on a round loaf.
m = Map()
m.ellipse(11.5, 17, 9.5, 4.6, "h")
m.ellipse(9.5, 10.5, 6.6, 5.2, "c")
m.line(14, 8, 19, 3, "b", 2)
m.ellipse(20, 2.5, 1.6, 1.6, "b"); m.ellipse(18.6, 1.6, 1.2, 1.2, "b")
SPECS["perk/hearty_meal"] = dict(
    map=m.rows(),
    mats={"c": ["W1", "W2", "W3", "F4", "W5"], "h": ["W2", "W3", "W4", "W5", "W6"]},
    modes={"c": "round", "h": "round", "b": "bevel"},
    px={"W3": [(7, 17), (8, 18), (12, 17), (13, 18), (17, 17), (18, 18)], "W6": [(5, 8), (6, 7), (7, 7)], "F2": [(9, 12), (12, 11)]},
)

# 38. Quick Study: an open book with a quill standing in it.
m = Map()
m.poly([(1, 10), (11, 12), (11, 21), (1, 18)], "y")
m.poly([(12, 12), (22, 10), (22, 18), (12, 21)], "Y")
m.poly([(1, 18), (11, 21), (12, 21), (22, 18), (22, 20), (12, 22), (11, 22), (1, 20)], "o")
m.line(14, 13, 20, 2, "b", 2)
m.poly([(17, 7), (21, 1), (22, 2), (19, 9)], "b")
SPECS["perk/quick_study"] = dict(
    map=m.rows(),
    mats={"Y": ["W3", "W4", "W5", "W5", "W6"], "b": ["N4", "N6", "N7", "N8", "N8"]},
    modes={"y": "flat", "Y": "flat", "o": "flat", "b": "bevel"},
    px={"W4": [(3, 13), (4, 13), (5, 14), (6, 14), (7, 14), (3, 15), (4, 16), (5, 16), (6, 16), (8, 17), (9, 17)],
        "W3": [(15, 16), (16, 15), (17, 15), (19, 14), (20, 14), (16, 18), (17, 17), (18, 17)], "N1": [(14, 13), (14, 14)]},
)

# 39. Light Fingers: a quick hand in a dark sleeve, a coin flicked up off the thumb.
SPECS["perk/light_fingers"] = dict(
    modes={"h": "bevel", "g": "round", "n": "bevel"},
    map=[
"........................",
"....ggg.................",
"...ggggg................",
"...ggggg................",
"...ggggg................",
"....ggg.................",
"........................",
"..........hh..hh........",
"...hh....hhh.hhh.hh.....",
"...hhh...hhh.hhh.hhh....",
"....hhh..hhh.hhh.hhh.hh.",
".....hhh.hhh.hhh.hhh.hh.",
"......hhhhhhhhhhhhhhhhh.",
"......hhhhhhhhhhhhhhhh..",
".......hhhhhhhhhhhhhhh..",
".......hhhhhhhhhhhhhh...",
"........hhhhhhhhhhhh....",
".........hhhhhhhhhh.....",
"........nnnnnnnnnnnn....",
"........nnnnnnnnnnnn....",
"........nnnnnnnnnnnn....",
"........nnnnnnnnnnnn....",
"........................",
"........................"],
    mats={"h": ["W2", "W3", "W4", "W5", "W6"], "n": ["N1", "N2", "N3", "N4", "N4"]},
    px={"W3": [(12, 12), (16, 12), (20, 12)], "F6": [(4, 2)]},
    post={"N6": [(3, 7), (2, 8)], "N5": [(8, 4), (9, 5)]},
)

# 40. Old Hand: a weathered hand side-on, thumb pressing a bone die against
# curled fingers, a slate sleeve at the wrist.
SPECS["perk/old_hand"] = dict(
    map=[
"........................",
"........................",
"........................",
"...............TTTTT....",
"..............TTTTTTS...",
"..........ttt.FFFFFSS...",
"........ttttttFFFFFSS...",
"...ss..ttttt..FFFFFSS...",
"..sssshhhhhh..FFFFFS....",
"..sssshhhhhhhhhhhhhhh...",
"..sssshhhhhhhhhhhhhhhh..",
"..sssshhhhhhhhh#hhhhh...",
"..sssshhhhhhhhhhhhhhhh..",
"..sssshhhhhhhh#hhhhhh...",
"..sssshhhhhhhhhhhhhhh...",
"..sssshhhhhhh#hhhhhh....",
"...ssshhhhhhhhhhhhh.....",
"......hhhhhhh#hhhh......",
".......hhhhhhhhhh.......",
"........................",
"........................",
"........................",
"........................",
"........................"],
    mats={"h": ["W2", "W3", "W4", "W5", "W5"], "t": ["W2", "W3", "W4", "W5", "W5"], "T": ["N5", "N8", "N8", "N8", "N8"],
          "F": ["N4", "N7", "N7", "N7", "N8"], "S": ["N3", "N5", "N5", "N5", "N6"], "s": ["N1", "C2", "C3", "C3", "C4"]},
    modes={"h": "bevel", "t": "bevel", "T": "flat", "F": "flat", "S": "flat", "s": "bevel"},
    px={"N2": [(16, 6), (18, 8), (17, 7)], "W2": [(16, 11), (17, 11), (18, 11), (15, 13), (16, 13), (17, 13), (14, 15), (15, 15), (16, 15),
               (10, 10), (9, 12), (11, 14), (8, 9)], "W1": [(13, 8), (12, 8)]},
)

# 41. Lucky Charm: an iron horseshoe, gold nails, open end up.
m = Map()
m.ring(11.5, 11.5, 9.6, 10.0, 4.0, "p")
m.rect(4, 0, 19, 8, ".")
m.rect(2, 4, 5, 11, "p"); m.rect(18, 4, 21, 11, "p")
m.rect(1, 3, 6, 4, "p"); m.rect(17, 3, 22, 4, "p")
SPECS["perk/lucky_charm"] = dict(
    map=m.rows(),
    mats={"p": ["N2", "N4", "N5", "N6", "N7"]},
    modes={"p": "bevel"},
    px={"F5": [(3, 7), (3, 10), (5, 14), (8, 18), (20, 7), (20, 10), (18, 14), (15, 18), (11, 19)],
        "F6": [(3, 7), (20, 7)]},
)

# 42. Graceful Recovery: the fumble die (art bible 4.3: Pewter and Ash, a
# crack across the face), bound up with a Honey bandage.
m = Map()
d20(m, 11.5, 11.5, 19, 21, FACETS)
crack = [(8, 3), (8, 4), (9, 5), (9, 6), (10, 7), (11, 8), (11, 9), (12, 10), (12, 11), (13, 12), (14, 13), (14, 14), (15, 15), (15, 16), (16, 17)]
band = []
for x in range(3, 21):
    yc = 14.2 - (x - 3) * 0.5
    for y in range(24):
        if abs(y - yc) <= 1.4 and m.get(x, y) != ".":
            band.append((x, y, y - yc))
inband = {(x, y) for (x, y, d) in band}
SPECS["perk/graceful_recovery"] = dict(
    map=m.rows(),
    mats={"F": ["N4", "N6", "N6", "N6", "N7"], "A": ["N4", "N6", "N6", "N7", "N7"], "B": ["N4", "N5", "N5", "N6", "N7"],
          "C": ["N3", "N5", "N5", "N5", "N6"], "D": ["N3", "N4", "N4", "N5", "N6"], "E": ["N2", "N3", "N3", "N4", "N5"]},
    modes={k: "flat" for k in "FABCDE"},
    px={"N1": [p for p in crack if p not in inband],
        "W6": [(x, y) for (x, y, d) in band if d < -0.6],
        "W5": [(x, y) for (x, y, d) in band if -0.6 <= d <= 0.6],
        "W4": [(x, y) for (x, y, d) in band if d > 0.6]},
)

# 43. Deflection: a blade turning an arrow back the way it came.
m = Map()
m.rect(3, 3, 5, 18, "s")
m.poly([(3, 3), (4, 1), (5, 3)], "s")
m.rect(1, 18, 7, 19, "g")
m.rect(3, 20, 5, 22, "l")
m.line(8, 11, 19, 11, "o", 2)
m.poly([(18, 8), (22, 11), (22, 12), (18, 15)], "p")
m.poly([(8, 9), (11, 9), (12, 11), (9, 11)], "R")
m.poly([(8, 14), (11, 14), (12, 12), (9, 12)], "R")
SPECS["perk/deflection"] = dict(
    map=m.rows(),
    mats={"s": ["N4", "N5", "N6", "N7", "N8"], "R": ["W3", "W4", "W5", "W6", "W6"]},
    modes={"s": "bevel", "o": "flat", "p": "bevel", "R": "bevel"},
    post={"F6": [(6, 10), (6, 12), (7, 11), (5, 11)], "W6": [(6, 11)], "F5": [(7, 9), (7, 13)]},
)

# 44. Shrug It Off: an oak buckler with an iron rim, dented, a blow glancing off.
m = Map()
m.ellipse(11.5, 12, 10, 10, "i")
m.ellipse(11.5, 12, 8, 8, "o")
m.ellipse(11.5, 12, 3.0, 3.0, "s")
m.ellipse(16, 7.5, 1.6, 1.4, "q")
SPECS["perk/shrug_it_off"] = dict(
    map=m.rows(),
    mats={"i": ["N2", "N3", "N4", "N5", "N6"], "q": ["W1", "W1", "W1", "W2", "W2"], "s": ["N3", "N4", "N5", "N7", "N8"]},
    modes={"i": "round", "o": "round", "s": "round", "q": "flat"},
    px={"W1": [(7, 8), (7, 9), (7, 10), (7, 14), (7, 15), (16, 13), (16, 14), (16, 15), (16, 16)],
        "W5": [(15, 7)], "N6": [(5, 4), (4, 6), (11, 2), (2, 11)], "N5": [(3, 12), (19, 17), (11, 21), (20, 12)]},
)

# 45. Arcane Echo: an arcane orb, lit from the top, its echo rippling out in
# three fading arcs (Blink is the portal; this is the repeat).
import math
m = Map()
for r, ch in [(15.0, "c"), (11.8, "b"), (8.6, "A")]:
    for y in range(24):
        for x in range(24):
            d = math.hypot(x - 6.5, y - 12.0)
            ang = math.degrees(math.atan2(y - 12.0, x - 6.5))
            if r - 1.6 <= d <= r and -46 <= ang <= 46:
                m.put(x, y, ch)
m.ellipse(6.5, 12.0, 5.2, 5.2, "a")
SPECS["perk/arcane_echo"] = dict(
    map=m.rows(),
    mats={"a": ["A1", "A1", "A2", "A3", "N8"], "A": ["A1", "A3", "A3", "A3", "A3"], "b": ["A1", "A2", "A2", "A2", "A2"],
          "c": ["A1", "A1", "A1", "A1", "A2"]},
    modes={"a": "round", "A": "flat", "b": "flat", "c": "flat"},
    px={"N8": [(4, 9), (5, 8)]},
)

# 46. Silver Tongue: a grin with red lips and a silver tongue out, glinting.
m = Map()
_rows = {
    4: [("r", 4, 8), ("r", 15, 19)],
    5: [("r", 2, 21)],
    6: [("r", 1, 22)],
    7: [("r", 1, 2), ("b", 3, 20), ("r", 21, 22)],
    8: [("r", 2, 2), ("b", 3, 20), ("r", 21, 21)],
    9: [("r", 2, 3), ("d", 4, 19), ("r", 20, 21)],
    10: [("r", 3, 4), ("d", 5, 18), ("r", 19, 20)],
    11: [("r", 4, 5), ("d", 6, 17), ("r", 18, 19)],
    12: [("r", 5, 7), ("d", 8, 15), ("r", 16, 18)],
    13: [("r", 6, 17)],
    14: [("r", 8, 15)],
}
for _y, _spans in _rows.items():
    for _ch, _a, _b in _spans:
        m.rect(_a, _y, _b, _y, _ch)
for _y, (_a, _b) in {10: (9, 14), 11: (8, 15), 12: (8, 15), 13: (8, 15), 14: (8, 15), 15: (8, 15), 16: (8, 15), 17: (9, 14), 18: (10, 13)}.items():
    m.rect(_a, _y, _b, _y, "s")
SPECS["perk/silver_tongue"] = dict(
    map=m.rows(),
    mats={"r": ["F1", "F1", "F2", "F3", "F4"], "d": ["N1", "N1", "N1", "N2", "N2"], "b": ["N6", "N7", "N8", "N8", "N8"]},
    modes={"r": "round", "d": "flat", "b": "flat", "s": "round"},
    px={"N6": [(6, 8), (10, 8), (14, 8), (18, 8)], "N5": [(12, 12), (12, 13), (12, 14), (12, 15)], "N8": [(9, 12), (9, 13), (10, 11)]},
)

# 47. Eagle Eye: an eagle's head in profile, its eye bright gold.
SPECS["perk/eagle_eye"] = dict(
    modes={"o": "bevel", "y": "bevel", "b": "bevel"},
    map=[
"........................",
"........................",
"........oooooo..........",
"......oooooooooo........",
".....oooooooooooo.......",
"....oooooooooooooo......",
"....oooooooooooooobb....",
"...oooooooooooooobbbbb..",
"...oooooooooooooobbbbbb.",
"...ooooooooooooo....bbb.",
"...oooooooooooooo....bb.",
"...oooooooooooooo....b..",
"..ooooooooooooooo.......",
"..oooooooooooooo........",
"..ooooooooooooo.........",
"..oooooooooooo..........",
".ooooooooooooo..........",
".oooooooooooooo.........",
".ooooooooooooooo........",
".oooooooooooooooo.......",
".ooooooooooooooooo......",
"........................",
"........................",
"........................"],
    mats={"b": ["W2", "W4", "F5", "F6", "N8"]},
    px={"F5": [(12, 7), (13, 7), (12, 8), (13, 8), (11, 7), (11, 8), (12, 6), (12, 9)], "N1": [(12, 7), (12, 8)], "W6": [(13, 7)],
        "W2": [(10, 6), (11, 5), (12, 5), (13, 5), (14, 6)],
        "W5": [(5, 12), (6, 12), (4, 15), (5, 15), (8, 14), (9, 14), (3, 18), (4, 18), (7, 17), (8, 17)],
        "W1": [(9, 11), (10, 12), (11, 15), (12, 15), (10, 18), (11, 18), (13, 19), (14, 19)]},
)

# 48. Fate's Favour: a shield (the save) behind two d20s rolled together, the
# lower die dropped and greyed (advantage, as the roll panel shows it).
N4_ = ((1, 0), (-1, 0), (0, 1), (0, -1))
def overlay(m, part):
    pts = {(x, y) for y in range(part.n) for x in range(part.n) if part.get(x, y) != "."}
    for (x, y) in pts:
        for dx, dy in N4_:
            q = (x + dx, y + dy)
            if q not in pts and m.get(*q) != ".":
                m.put(q[0], q[1], "k")
    for (x, y) in pts:
        m.put(x, y, part.get(x, y))
FACETS = dict(face="F", ul="A", ur="B", l="B", r="D", bl="C", b="D", br="E")
BONE20 = {"F": ["N5", "N8", "N8", "N8", "N8"], "A": ["N5", "N7", "N7", "N8", "N8"], "B": ["N5", "N6", "N6", "N7", "N8"],
          "C": ["N4", "N6", "N6", "N6", "N7"], "D": ["N4", "N5", "N5", "N6", "N7"], "E": ["N3", "N4", "N4", "N5", "N6"]}
GREY20 = {"f": ["N3", "N6", "N6", "N6", "N6"], "a": ["N3", "N5", "N5", "N5", "N6"], "b": ["N3", "N4", "N4", "N5", "N6"],
          "c": ["N2", "N4", "N4", "N4", "N5"], "d": ["N2", "N3", "N3", "N4", "N5"], "e": ["N2", "N3", "N3", "N3", "N4"]}
m = Map()
m.poly([(1.5, 1.5), (14.5, 1.5), (14.5, 10), (8, 18.5), (1.5, 10)], "i")
m.poly([(3.5, 3.5), (12.5, 3.5), (12.5, 9.5), (8, 15.5), (3.5, 9.5)], "o")
p = Map(); d20(p, 15.5, 9.0, 10, 11, {k: v.lower() for k, v in FACETS.items()}); overlay(m, p)
p = Map(); d20(p, 13.5, 16.0, 11, 12, FACETS); overlay(m, p)
SPECS["perk/fates_favour"] = dict(
    map=m.rows(),
    mats=dict(BONE20, **GREY20, i=["N2", "N3", "N4", "N5", "N6"], o=["W1", "W2", "W3", "W4", "W4"]),
    modes=dict({k: "flat" for k in "FABCDEfabcde"}, i="bevel", o="bevel"),
    px={"W4": [(4, 4), (5, 4), (4, 5)]},
)
