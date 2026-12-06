import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from pix import Map, d20, cube
SPECS = {}
GLASS = ["N3", "N4", "N5", "N6", "C6"]

# 49. Last Stand: a notched sword driven point-first into a cairn.
m = Map()
m.ellipse(11.5, 20, 9.5, 3.6, "p")
m.ellipse(8, 17.5, 3.6, 2.6, "p")
m.ellipse(15.5, 17.8, 3.4, 2.4, "P")
m.rect(10, 8, 13, 17, "s")
m.rect(5, 6, 18, 7, "g")
m.rect(10, 2, 13, 5, "l")
m.rect(10, 0, 13, 1, "g")
for x, y in [(10, 11), (13, 14), (10, 15)]:
    m.put(x, y, ".")
SPECS["perk/last_stand"] = dict(
    map=m.rows(),
    mats={"P": ["N2", "N3", "N4", "N5", "N6"], "s": ["N4", "N5", "N6", "N7", "N8"]},
    modes={"p": "round", "P": "round", "s": "cylv", "g": "bevel", "l": "bevel"},
    px={"W1": [(11, 3), (12, 4), (11, 5)], "N5": [(5, 20), (12, 21), (17, 20)]},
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

# 51. Healing Draught: a round flask of red cordial, corked.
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
SPECS["consumable/healing_draught"] = dict(
    map=m.rows(),
    mats={"G": GLASS, "R": ["F1", "F1", "F2", "F3", "F4"]},
    modes={"G": "flat", "R": "round", "h": "bevel"},
    px={"N8": [(7, 11), (6, 12), (6, 13)], "C6": [(10, 5), (10, 6)], "F4": [(8, 14), (9, 13)]},
)

# 52. Mana Tonic: a slim bottle of bitter blue tonic.
m = Map()
m.rect(7, 10, 16, 21, "G")
m.poly([(7, 10), (16, 10), (14, 7), (9, 7)], "G")
m.rect(10, 4, 13, 7, "G")
m.rect(10, 1, 13, 3, "h")
m.rect(8, 12, 15, 20, "U")
m.rect(8, 15, 15, 17, "y")
SPECS["consumable/mana_tonic"] = dict(
    map=m.rows(),
    mats={"G": GLASS, "U": ["C2", "C3", "C4", "C5", "C6"], "y": ["W3", "W4", "W5", "W6", "W6"]},
    modes={"G": "flat", "U": "cylv", "h": "bevel", "y": "flat"},
    px={"N8": [(8, 11), (11, 5)], "W3": [(10, 16), (11, 16), (12, 16)]},
)

# 53. Flagon Ale: a tall pewter flagon, lid up, ale foaming over.
m = Map()
m.poly([(5, 8), (15, 8), (16, 21), (4, 21)], "p")
m.rect(3, 20, 17, 21, "P")
m.ellipse(10, 7.5, 6, 2.6, "b")
m.ellipse(14.5, 9.5, 1.5, 2.4, "b")
m.poly([(3, 5), (9, 1), (11, 3), (5, 7)], "P")
m.rect(15, 10, 20, 11, "P"); m.rect(19, 10, 20, 17, "P"); m.rect(16, 16, 20, 17, "P")
SPECS["consumable/flagon_ale"] = dict(
    map=m.rows(),
    mats={"P": ["N2", "N3", "N4", "N5", "N6"]},
    modes={"p": "cylv", "P": "bevel", "b": "bevel"},
    px={"N8": [(7, 6), (8, 6), (6, 7)], "N4": [(5, 13), (15, 13)], "N5": [(5, 14), (15, 14)], "W5": [(14, 11)]},
)

# 54. Firepot: a clay pot of lamp oil, a burning rag stuffed in its neck.
m = Map()
m.ellipse(11, 15.5, 8.6, 6.6, "c")
m.rect(8, 7, 14, 10, "c")
m.rect(7, 6, 15, 7, "C")
m.rect(3, 15, 19, 16, "q")
m.rect(1, 12, 2, 14, "c"); m.rect(20, 12, 21, 14, "c")
m.poly([(9, 6), (13, 6), (16, 2), (13, 1)], "y")
m.blit([
"....f..",
"..ff.f.",
".fffff.",
"ffffff.",
".ffff..",
], 13, 0)
SPECS["consumable/firepot"] = dict(
    map=m.rows(),
    mats={"c": ["W1", "W2", "W3", "W4", "W5"], "C": ["W1", "W3", "W4", "W5", "W5"], "q": ["W1", "W1", "W2", "W2", "W2"],
          "y": ["W3", "W4", "W5", "W6", "N8"]},
    modes={"c": "round", "C": "bevel", "q": "flat", "y": "bevel", "f": "round"},
    px={"W5": [(5, 12), (6, 11), (7, 11)], "F6": [(15, 2), (16, 1)], "N8": [(15, 2)]},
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

# 56. Firebolt: a bolt of fire, bright core, flames trailing behind.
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
".....f..................",
"........................",
"........................",
"........................",
"........................",
"........................"], 0, 1)
m.ellipse(15, 7.5, 3.6, 3.6, "S")
m.ellipse(14.5, 7, 1.8, 1.8, "W")
SPECS["spell/firebolt"] = dict(
    map=m.rows(),
    mats={"f": ["F2", "F3", "F4", "F5", "F6"], "S": ["F4", "F5", "F6", "F6", "N8"], "W": ["F6", "N8", "N8", "N8", "N8"]},
    modes={"f": "bevel", "S": "round", "W": "flat"},
    px={"F3": [(2, 15), (3, 16), (5, 14), (2, 17), (6, 18), (8, 17)], "F5": [(10, 9), (11, 8), (8, 11)]},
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
m.ellipse(11.5, 11.5, 2.4, 2.4, "W")
SPECS["spell/frost_nova"] = dict(
    map=m.rows(),
    mats={"z": ["C3", "C4", "C5", "C6", "N8"], "W": ["C5", "C6", "N8", "N8", "N8"]},
    modes={"z": "bevel", "W": "flat"},
)

# 58. Ward: a hexagonal shell of honey light.
m = Map()
def hexa(r, ch):
    pts = [(11.5 + r * math.cos(math.pi / 6 + k * math.pi / 3), 11.5 + r * math.sin(math.pi / 6 + k * math.pi / 3)) for k in range(6)]
    m.poly(pts, ch)
hexa(11.6, "y"); hexa(9.4, "h"); hexa(7.4, "y"); hexa(5.6, "h"); hexa(2.6, "Y")
SPECS["spell/ward"] = dict(
    map=m.rows(),
    mats={"y": ["W4", "W5", "W6", "N8", "N8"], "h": ["W3", "W4", "W5", "W5", "W6"], "Y": ["W5", "W6", "N8", "N8", "N8"]},
    modes={"y": "bevel", "h": "flat", "Y": "flat"},
)

# 59. Blink: an arcane spiral folding space shut.
m = Map()
pts = []
for i in range(200):
    t = i / 199 * 3.1 * math.pi
    r = 1.2 + t * 1.05
    pts.append((11.5 + math.cos(t) * r, 11.5 + math.sin(t) * r))
for (x, y) in pts:
    m.put(round(x), round(y), "a")
    m.put(round(x) + 1, round(y), "a")
m.ellipse(11.5, 11.5, 1.6, 1.6, "W")
SPECS["spell/blink"] = dict(
    map=m.rows(),
    mats={"a": ["A1", "A1", "A2", "A3", "N8"], "W": ["A3", "N8", "N8", "N8", "N8"]},
    modes={"a": "bevel", "W": "flat"},
    post={"A3": [(2, 3), (21, 20), (20, 4)], "A2": [(3, 19)]},
)

# Weapons: diagonal, grip at bottom left, point at top right.
def blade(m, x0, y0, x1, y1, ch="s", w=2):
    m.line(x0, y0, x1, y1, ch, w)

# 60. Shortsword: a plain short sword with a cloth-wrapped grip.
m = Map()
m.poly([(7, 14), (9, 16), (20, 5), (21, 1), (18, 3)], "s")
m.line(8, 15, 19, 4, "q")
m.poly([(3, 12), (5, 11), (12, 18), (11, 20)], "g")
m.poly([(4, 17), (6, 19), (9, 16), (7, 14)], "l")
m.ellipse(3.5, 19.5, 1.8, 1.8, "g")
SPECS["weapon/shortsword"] = dict(
    map=m.rows(),
    mats={"s": ["N4", "N5", "N6", "N7", "N8"], "q": ["N4", "N5", "N5", "N5", "N6"]},
    modes={"s": "bevel", "q": "flat", "g": "bevel", "l": "flat"},
    px={"W1": [(5, 18), (7, 16)], "N8": [(19, 3), (18, 4)]},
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
    mats={"i": ["N2", "N3", "N4", "N5", "N6"], "I": ["N3", "N5", "N6", "N7", "N8"], "r": ["N1", "N2", "N3", "N4", "N5"]},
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
m.line(1, 22, 15, 8, "o", 2)
m.poly([(14, 9), (15, 5), (22, 1), (18, 8)], "s")
m.rect(13, 9, 14, 10, "R")
m.rect(12, 10, 13, 11, "R")
SPECS["weapon/spear"] = dict(
    map=m.rows(),
    mats={"s": ["N4", "N5", "N6", "N7", "N8"], "o": ["W1", "W2", "W3", "W4", "W5"]},
    modes={"o": "bevel", "s": "bevel", "R": "flat"},
    px={"N8": [(17, 5), (18, 4)]},
)

# 64. Oak Staff: a gnarled oak staff, its forked head cradling an amber stone.
m = Map()
m.line(1, 21, 13, 9, "o", 3)
m.poly([(12, 11), (13, 4), (15, 3), (15, 9)], "o")
m.poly([(15, 12), (21, 10), (22, 7), (19, 9)], "o")
m.ellipse(17.5, 6.5, 3.2, 3.2, "E")
for x, y in [(5, 16), (6, 16), (9, 12), (10, 12)]:
    m.put(x, y, "o")
SPECS["weapon/oak_staff"] = dict(
    map=m.rows(),
    mats={"E": ["W3", "F4", "F5", "F6", "N8"]},
    modes={"o": "bevel", "E": "round"},
    px={"W1": [(4, 19), (7, 16), (10, 13)], "W4": [(5, 16), (9, 12)]},
    post={"N8": [(16, 5)]},
)
