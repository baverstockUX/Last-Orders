import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}
GLASS = ["N3", "N4", "N5", "N6", "C6"]

# 49. Last Stand: a notched sword driven point-first into a cairn.
m = Map()
m.ellipse(11.5, 19.0, 9.5, 3.4, "p")
m.ellipse(8, 16.8, 3.6, 2.4, "p")
m.ellipse(15.5, 17.0, 3.4, 2.2, "P")
m.rect(10, 8, 13, 16, "s")
m.rect(5, 6, 18, 7, "g")
m.rect(10, 3, 13, 5, "l")
m.rect(10, 1, 13, 2, "g")
for x, y in [(10, 11), (13, 14), (10, 15)]:
    m.put(x, y, ".")
SPECS["perk/last_stand"] = dict(
    map=m.rows(),
    mats={"P": ["N2", "N3", "N4", "N5", "N6"], "s": ["N4", "N5", "N6", "N7", "N8"]},
    modes={"p": "round", "P": "round", "s": "cylv", "g": "bevel", "l": "bevel"},
    px={"W1": [(11, 3), (12, 4), (11, 5)], "N5": [(5, 19), (12, 20), (17, 19)]},
)

# 50. Brutal Critical: a heavy cleaver over a gold eight-ray starburst.
m = Map()
for (x0, y0, x1, y1) in [(11, 0, 11, 23), (12, 0, 12, 23), (0, 11, 23, 11), (0, 12, 23, 12)]:
    m.line(x0, y0, x1, y1, "S")
m.line(3, 3, 20, 20, "S", 2); m.line(20, 3, 3, 20, "S", 2)
m.ellipse(11.5, 11.5, 6.5, 6.5, "S")
for y in range(24):
    for x in range(24):
        if ((x - 11.5) ** 2 + (y - 11.5) ** 2) ** 0.5 > 11.2:
            m.put(x, y, ".")
m.poly([(9, 4), (20, 4), (20, 14), (13, 14)], "s")
m.poly([(13, 14), (16, 14), (6, 22), (3, 22)], "o")
SPECS["perk/brutal_critical"] = dict(
    map=m.rows(),
    mats={"S": ["W3", "F4", "F5", "F6", "N8"], "s": ["N4", "N5", "N6", "N7", "N8"]},
    modes={"S": "flat", "s": "bevel", "o": "bevel"},
    px={"F6": [(11, 1), (12, 1), (1, 11), (1, 12), (4, 4), (19, 19)], "N8": [(10, 6), (11, 6)], "N4": [(18, 6), (18, 7)]},
)

# 51. Healing Draught: a round flask of red cordial, corked, a cork tag
# marked with the Lichen heal cross (art bible 4.3).
m = Map()
m.ellipse(11.5, 15, 8, 7.5, "G")
m.ellipse(11.5, 15.6, 6.6, 6.0, "R")
m.rect(4, 9, 19, 11, "G")
m.ellipse(11.5, 15, 8, 7.5, "G", only="G")
m.rect(9, 4, 14, 8, "G")
m.rect(9, 1, 14, 3, "h")
for y in range(0, 12):
    for x in range(24):
        if m.get(x, y) == "R":
            m.put(x, y, "G")
m.rect(15, 4, 20, 8, "y")
SPECS["consumable/healing_draught"] = dict(
    map=m.rows(),
    mats={"G": GLASS, "R": ["F1", "F1", "F2", "F2", "F4"], "y": ["W3", "W4", "W5", "W6", "W6"]},
    modes={"G": "flat", "R": "round", "h": "bevel", "y": "flat"},
    px={"N8": [(7, 11), (6, 12), (6, 13)], "C6": [(10, 5), (10, 6)], "F4": [(8, 14), (9, 13)],
        "L3": [(17, 5), (16, 6), (17, 6), (18, 6), (17, 7)], "W3": [(15, 4)]},
)

# 52. Mana Tonic: a slim bottle, the bitter blue tonic showing through the
# glass, a small parchment label.
m = Map()
m.rect(7, 10, 16, 21, "G")
m.poly([(7, 10), (16, 10), (14, 7), (9, 7)], "G")
m.rect(10, 4, 13, 7, "G")
m.rect(10, 1, 13, 3, "h")
m.rect(8, 11, 15, 20, "U")
m.rect(9, 16, 14, 18, "y")
SPECS["consumable/mana_tonic"] = dict(
    map=m.rows(),
    mats={"G": GLASS, "U": ["C2", "C3", "C4", "C5", "C6"], "y": ["W3", "W4", "W5", "W6", "W6"]},
    modes={"G": "flat", "U": "cylv", "h": "bevel", "y": "flat"},
    px={"N8": [(8, 12), (11, 5)], "W3": [(10, 17), (11, 17), (12, 17)], "C6": [(8, 13), (8, 14)], "C5": [(9, 11), (10, 11), (11, 11), (12, 11), (13, 11), (14, 11)]},
)

# 53. Flagon Ale: a lidded pewter jug, bellied, with a pouring spout and a
# hinged lid tipped open, ale foaming in the neck (the Tavern Tankard is oak).
m = Map()
m.ellipse(11.0, 16.0, 7.0, 5.6, "p")                   # belly
m.rect(7, 7, 14, 13, "p")                              # neck
m.poly([(7, 7), (3, 6), (4, 8), (7, 9)], "p")          # spout
m.rect(4, 20, 18, 21, "P")                             # foot
m.ellipse(10.5, 6.8, 3.6, 1.4, "b")                    # foam
m.poly([(14, 6), (19, 2), (20, 4), (15, 7)], "P")      # open lid
m.rect(17, 9, 19, 10, "P"); m.rect(19, 9, 20, 17, "P"); m.rect(17, 16, 20, 17, "P")   # handle
SPECS["consumable/flagon_ale"] = dict(
    map=m.rows(),
    mats={"P": ["N2", "N3", "N4", "N5", "N6"]},
    modes={"p": "round", "P": "bevel", "b": "bevel"},
    px={"N8": [(9, 6), (10, 6)], "N4": [(7, 13), (14, 13)], "W5": [(12, 7)], "N7": [(7, 12), (8, 11)]},
)

# 54. Firepot: a clay pot of lamp oil, a burning rag stuffed in its neck.
m = Map()
m.ellipse(11, 15.5, 8.6, 6.6, "c")
m.rect(8, 7, 14, 10, "c")
m.rect(7, 6, 15, 7, "C")
m.rect(3, 15, 19, 16, "q")
m.rect(1, 12, 2, 14, "c"); m.rect(20, 12, 21, 14, "c")
m.poly([(9, 6), (13, 6), (16, 3), (13, 2)], "y")
m.blit([
"..ff.f.",
".fffff.",
"ffffff.",
".ffff..",
], 13, 1)
SPECS["consumable/firepot"] = dict(
    map=m.rows(),
    mats={"c": ["W1", "W2", "W3", "W4", "W5"], "C": ["W1", "W3", "W4", "W5", "W5"], "q": ["W1", "W1", "W2", "W2", "W2"],
          "y": ["W3", "W4", "W5", "W6", "W6"], "f": ["W2", "W3", "F4", "F5", "F6"]},
    modes={"c": "round", "C": "bevel", "q": "flat", "y": "bevel", "f": "round"},
    px={"W5": [(5, 12), (6, 11), (7, 11)], "F6": [(15, 2), (16, 2), (15, 3)]},
)

# 55. Cask of Healing Ale: a small oak cask, a tap, the green mark of healing.
m = Map()
m.rect(9, 5, 20, 19, "o")
m.ellipse(20, 12, 2, 7, "o")
m.ellipse(8, 12, 6, 7.6, "h")
for x in (12, 16):
    m.rect(x, 5, x, 19, "i")
m.ring(8, 12, 6, 7.6, 1.2, "i")
m.rect(7, 9, 9, 15, "m"); m.rect(5, 11, 11, 13, "m")
m.rect(2, 17, 5, 18, "p"); m.rect(2, 19, 3, 20, "p")
SPECS["consumable/cask_of_healing_ale"] = dict(
    map=m.rows(),
    mats={"m": ["L1", "L2", "L3", "L3", "N8"]},
    modes={"o": "cylh", "h": "flat", "i": "flat", "m": "bevel", "p": "bevel"},
    px={"W1": [(14, 7), (14, 10), (14, 13), (14, 16), (18, 8), (18, 11), (18, 15)]},
)

# 56. Firebolt: a bolt of fire (art bible 7: Spark core, Flame body, round
# head, no red rim: it is the player's).
m = Map()
m.blit([
"........................",
"........................",
"...............ffff.....",
".............ffffffff...",
"............fffffffff...",
"...........ffffffffff...",
"..........ffffffffff....",
".........fffffffffff....",
"........ffffffffffff....",
".......ffffffffffff.....",
"......fffffffffff.......",
".....fffffffffff........",
"....ffffffffff..........",
"...fffffffff............",
"..ffffff.ff.............",
".fffff..................",
".ff....ff...............",
"......ff................",
"........................",
"........................",
"........................",
"........................",
"........................",
"........................"], 0, 1)
m.ellipse(15, 7.5, 3.6, 3.6, "S")
m.ellipse(14.5, 7, 1.8, 1.8, "W")
SPECS["spell/firebolt"] = dict(
    map=m.rows(),
    mats={"f": ["W3", "F4", "F4", "F5", "F5"], "S": ["F4", "F5", "F5", "F6", "F6"], "W": ["F6"] * 5},
    modes={"f": "bevel", "S": "round", "W": "flat"},
    px={"W3": [(2, 16), (3, 17), (2, 18), (6, 18), (8, 17)], "F5": [(10, 9), (11, 8), (8, 11)]},
)

# 57. Frost Nova: ice shards bursting out in a ring from a bright core.
m = Map()
import math
for k in range(8):
    a = k * math.pi / 4 + math.pi / 8
    x0, y0 = 11.5 + math.cos(a) * 4, 11.5 + math.sin(a) * 4
    x1, y1 = 11.5 + math.cos(a) * 11, 11.5 + math.sin(a) * 11
    px_, py_ = -math.sin(a) * 1.6, math.cos(a) * 1.6
    m.poly([(x0, y0), (x0 + (x1 - x0) * 0.45 + px_, y0 + (y1 - y0) * 0.45 + py_), (x1, y1),
            (x0 + (x1 - x0) * 0.45 - px_, y0 + (y1 - y0) * 0.45 - py_)], "z")
m.poly([(11.5, 8.5), (14.5, 11.5), (11.5, 14.5), (8.5, 11.5)], "W")
SPECS["spell/frost_nova"] = dict(
    map=m.rows(),
    mats={"z": ["C3", "C4", "C5", "C6", "N8"], "W": ["C5", "C6", "C6", "C6", "N8"]},
    modes={"z": "bevel", "W": "flat"},
    px={"N8": [(11, 11)], "C5": [(12, 12)]},
)

# 58. Ward: a heater shield of honey light tiled with the hexagon shimmer of
# the spell's shell (art bible 7, Ward: Honey and Straw hexagonal shimmer).
# The silhouette is a shield, not a point-up hexagon: dice own that shape.
m = Map()
m.poly([(3.5, 2.5), (20.5, 2.5), (20.5, 11), (12, 22), (11, 22), (3.5, 11)], "y")
m.poly([(5.5, 4.5), (18.5, 4.5), (18.5, 10.5), (12, 19.3), (11, 19.3), (5.5, 10.5)], "i")
CELL = 6.4
cent = [(i * CELL + (j % 2) * CELL / 2 + 2.5, j * CELL * 0.866 + 4.0) for j in range(-2, 8) for i in range(-2, 8)]
def near(x, y):
    return min(range(len(cent)), key=lambda k: ((x - cent[k][0]) ** 2 + (y - cent[k][1]) ** 2, k))
lines = []
for y in range(24):
    for x in range(24):
        if m.get(x, y) == "i":
            a = near(x + 0.5, y + 0.5)
            if near(x + 1.5, y + 0.5) != a or near(x + 0.5, y + 1.5) != a:
                lines.append((x, y))
SPECS["spell/ward"] = dict(
    map=m.rows(),
    mats={"y": ["W3", "W4", "W5", "W6", "N8"], "i": ["W3", "W4", "W5", "W5", "W5"]},
    modes={"y": "bevel", "i": "flat"},
    px={"W6": lines + [(4, 3), (5, 3), (6, 3), (4, 4), (4, 5)], "N8": [(8, 7), (9, 7), (8, 8)]},
)

# 59. Blink: a ghost ring where you stood (Arcane), two streaks, and a bright
# arrival burst where you land (art bible 7: Arcane implosion, A2 afterimage).
m = Map()
m.ring(6.5, 15.5, 4.6, 4.6, 1.6, "g")
m.line(10, 12, 13, 10, "s", 2)
m.line(6, 9, 9, 7, "s")
m.line(13, 17, 15, 15, "s")
m.ellipse(16.5, 7.5, 3.6, 3.6, "a")
for (x, y) in [(16, 1), (17, 1), (16, 2), (17, 2), (16, 13), (17, 13), (16, 12), (17, 12), (10, 7), (11, 7), (10, 8), (11, 8),
               (22, 7), (22, 8), (21, 7), (21, 8)]:
    m.put(x, y, "a")
SPECS["spell/blink"] = dict(
    map=m.rows(),
    mats={"g": ["A1", "A1", "A2", "A2", "A3"], "s": ["A1", "A2", "A2", "A2", "A3"], "a": ["A1", "A2", "A3", "A3", "N8"]},
    modes={"g": "bevel", "s": "flat", "a": "round"},
    px={"N8": [(16, 7), (17, 7), (16, 8), (15, 7)], "A3": [(4, 12), (5, 11), (6, 11)]},
)

# Weapons: diagonal, grip at bottom left, point at top right.
def blade(m, x0, y0, x1, y1, ch="s", w=2):
    m.line(x0, y0, x1, y1, ch, w)

# 60. Shortsword: the Newcomer's borrowed sword (art bible 5.2): plain steel,
# a steel guard and pommel, the grip wrapped in cloth.
m = Map()
m.poly([(7, 14), (9, 16), (20, 5), (21, 1), (18, 3)], "s")
m.line(8, 15, 19, 4, "q")
m.poly([(3, 12), (5, 11), (12, 18), (11, 20)], "G")
m.poly([(4, 17), (6, 19), (9, 16), (7, 14)], "l")
m.ellipse(3.5, 19.5, 1.8, 1.8, "G")
SPECS["weapon/shortsword"] = dict(
    map=m.rows(),
    mats={"s": ["N4", "N5", "N6", "N7", "N8"], "q": ["N4", "N5", "N5", "N5", "N6"], "G": ["N3", "N4", "N5", "N6", "N7"],
          "l": ["W1", "W2", "W3", "W3", "W3"]},
    modes={"s": "bevel", "q": "flat", "G": "bevel", "l": "flat"},
    px={"W5": [(5, 17), (6, 18), (7, 15), (8, 16)], "N8": [(19, 3), (18, 4)]},
)

# 61. Warhammer: a long iron head set square across an oak haft.
m = Map()
m.line(2, 21, 14, 9, "o", 2)
m.rect(17, 5, 18, 6, "o")
c = (14.5, 8.5); u = (0.7071, 0.7071); v = (0.7071, -0.7071)
def P(a, b):
    return (c[0] + u[0] * a + v[0] * b, c[1] + u[1] * a + v[1] * b)
m.poly([P(-6.2, -3), P(-6.2, 3), P(6.2, 3), P(6.2, -3)], "i")
m.poly([P(-6.2, -3), P(-6.2, 3), P(-4.2, 3), P(-4.2, -3)], "I")
m.poly([P(6.2, -3), P(6.2, 3), P(4.2, 3), P(4.2, -3)], "I")
m.poly([P(-1, -3), P(-1, 3), P(1, 3), P(1, -3)], "r")
m.rect(2, 20, 4, 22, "r")
SPECS["weapon/warhammer"] = dict(
    map=m.rows(),
    mats={"i": ["N3", "N4", "N5", "N6", "N7"], "I": ["N3", "N5", "N6", "N7", "N8"], "r": ["N1", "N2", "N3", "N4", "N5"]},
    modes={"o": "bevel", "i": "bevel", "I": "bevel", "r": "flat"},
    px={"W4": [(4, 18), (6, 16), (8, 14)]},
)

# 62. Twin Daggers: two daggers crossed.
m = Map()
for flip in (False, True):
    d = Map()
    d.poly([(8, 13), (11, 16), (21, 4), (22, 1), (19, 2)], "s")
    d.poly([(6, 12), (7, 11), (12, 16), (11, 17)], "p")
    d.poly([(3, 18), (5, 20), (9, 16), (7, 14)], "l")
    d.ellipse(2.8, 20.2, 1.5, 1.5, "g")
    if flip:
        d.flipx()
    for y in range(24):
        for x in range(24):
            if d.get(x, y) != "." and (flip or m.get(x, y) == "."):
                m.put(x, y, d.get(x, y))
SPECS["weapon/twin_daggers"] = dict(
    map=m.rows(),
    mats={"s": ["N4", "N5", "N6", "N7", "N8"], "p": ["N2", "N3", "N4", "N5", "N6"]},
    modes={"s": "bevel", "p": "bevel", "l": "bevel", "g": "bevel"},
)

# 63. Spear: a leaf-bladed spear on an ash shaft.
m = Map()
m.line(2, 21, 15, 8, "o", 2)
m.poly([(14, 9), (15, 5), (22, 1), (18, 8)], "s")
m.rect(13, 9, 14, 10, "R")
m.rect(12, 10, 13, 11, "R")
m.rect(11, 12, 11, 14, "R"); m.rect(12, 12, 12, 13, "R")
SPECS["weapon/spear"] = dict(
    map=m.rows(),
    mats={"s": ["N4", "N5", "N6", "N7", "N8"], "o": ["W1", "W2", "W3", "W4", "W5"], "R": ["W3", "W4", "W5", "W6", "W6"]},
    modes={"o": "bevel", "s": "bevel", "R": "bevel"},
    px={"N8": [(17, 5), (18, 4)]},
)

# 64. Oak Staff: the Hedge Witch's lantern crook (veterans-and-classes.md rule 8; her sprite sheet), an oak
# staff bent over at the head into a hook, a small iron lantern hanging from
# its tip.
m = Map()
m.line(2, 20, 13, 9, "o", 2)
for y, xs in ((2, (16, 17, 18)), (3, (15, 16, 17, 18, 19)), (4, (14, 15, 19, 20)), (5, (14, 15, 20)), (6, (13, 14, 20)), (7, (13, 14)), (8, (13, 14))):
    for x in xs:
        m.put(x, y, "o")
m.rect(19, 9, 21, 9, "i")
m.rect(18, 10, 22, 10, "i")
m.rect(18, 11, 22, 13, "E")
m.rect(18, 14, 22, 14, "i")
SPECS["weapon/oak_staff"] = dict(
    map=m.rows(),
    mats={"E": ["W3", "F4", "F5", "F6", "F6"], "i": ["N2", "N3", "N4", "N5", "N6"]},
    modes={"o": "bevel", "E": "flat", "i": "flat"},
    # Polish A loose ends: a Candle hot core in the glass (the icon's one
    # brightest pixel), a Pewter glint on the cap and an Ash base so the iron
    # reads on the Soot card backing, and Tan on the top of the hook's
    # descent, carrying on the highlight of its crown. The glass has no Gold:
    # with the Candle core it would make the gilded trio, which only crit
    # items may use (art bible Principle 2), so the flame falls from Spark
    # straight to Flame.
    px={"N4": [(20, 7), (20, 8), (22, 10)], "N5": [(20, 9), (18, 10), (19, 10), (19, 14), (20, 14), (21, 14)],
        "N6": [(19, 9)], "N8": [(19, 11)],
        "F6": [(18, 11), (20, 11), (18, 12), (19, 12), (20, 12)],
        "F4": [(21, 11), (22, 11), (21, 12), (22, 12), (18, 13), (19, 13), (20, 13), (21, 13), (22, 13)],
        "W3": [(19, 4), (20, 4), (20, 5), (20, 6)],
        "W4": [(4, 18), (7, 15), (10, 12), (19, 3)]},
)
