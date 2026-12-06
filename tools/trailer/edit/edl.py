"""Edit decision list for the Last Orders trailer (v5: contact-timed close-ups).

Cut points sit on each track's bar and beat grid (beats.py): title 94.81 BPM,
tavern_lute 178.25 BPM, cellar 126.85 BPM, elites 128.40 BPM. Elites cuts are
counted back from its measured drop so the end card lands exactly on it.
"""
FPS = 30
BAR_TITLE = 4 * 60 / 94.807
BAR_LUTE = 4 * 60 / 178.247
BAR_CELLAR = 4 * 60 / 126.852
BAR_ELITES = 4 * 60 / 128.402
C, E = BAR_CELLAR, BAR_ELITES
B = E / 4

CELLAR_DROP = 2.956
LUTE_DROP = 11.3214
ELITES_DROP = 187.666
END_LEN = 6.4

COLD = (CELLAR_DROP, CELLAR_DROP + 2 * C)                 # cold open: 2 bars after the drop
TITLE = (0.0, 0.14 + 1 * BAR_TITLE)                       # 2.67 s
LUTE = (0.2133 + 6 * BAR_LUTE, 0.2133 + 10 * BAR_LUTE)    # drop sits 3.03 s in
CELLAR = (0.0, 0.1177 + 13 * C)
ELITES = (ELITES_DROP - 14 * E, ELITES_DROP + END_LEN)
MUSIC_BED = [("cellar", *COLD, 0.0), ("title", *TITLE, 0.0), ("tavern_lute", *LUTE, -1.0),
             ("cellar", *CELLAR, 0.0), ("elites", *ELITES, 0.0)]

T_TITLE = COLD[1] - COLD[0]
T_TAVERN = T_TITLE + TITLE[1] - TITLE[0]
T_FORTUNE = T_TAVERN + LUTE_DROP - LUTE[0]
T_CELLAR = T_TAVERN + LUTE[1] - LUTE[0]
T_CDROP = T_CELLAR + CELLAR_DROP
T_ELITES = T_CELLAR + CELLAR[1] - CELLAR[0]
T_DROP = T_ELITES + 14 * E
TOTAL = T_DROP + END_LEN

FLOOR_Y = 990      # floor line in the 1080p combat captures


def floor(z, x, boss=False):
    """Focus centre that puts the floor about 10% above the bottom edge, or
    for boss rooms keeps the boss bar whole along the bottom."""
    y = 1080 - 540 / z if boss else FLOOR_Y + 108 / z - 540 / z
    return [x, round(y)]


S = []


def shot(src, at, dur, **o):
    S.append((src, at, dur, o))


def hero(src, at, dur, z=2.0, push=1.0, feet=0.8, lean=0.3, shake=4, **o):
    """A shot that follows the player (track CSV from the capture)."""
    shot(src, at, dur, track=True, z0=z, z1=z * push, feet=feet, lean=lean, shake=shake,
         sfx=0, grade="cellar", **o)


def boss(src, at, dur, **o):
    o.setdefault("z", 1.5); o.setdefault("feet", 0.86); o.setdefault("lean", 0.5)
    hero(src, at, dur, **o)


def ui(src, at, dur, z0=1.0, z1=1.04, c=(960, 540), **o):
    shot(src, at, dur, z0=z0, c0=list(c), z1=z1, c1=list(c), sfx=0, **o)


# In-points sit just before a contact (player within reach of an enemy),
# found from the capture's track CSV by contacts.py.

# Cold open: a heavy hit, then a crit on the Warden.
hero("e7", 3.4, C, push=1.05)
boss("full2", 143.8, C, push=1.06, shake=6)

# Title: rain on the inn.
shot("title2", 2.0, T_TAVERN - T_TITLE, z0=1.9, c0=[660, 760], z1=1.5, c1=[800, 710], sfx=0)

# Tavern: Old Tobin by the fire, then the Fortune Roll lands on the lute drop.
shot("tavern3", 6.2, T_FORTUNE - T_TAVERN, z0=2.0, c0=[800, 720], z1=2.25, c1=[790, 730], sfx=0)
ui("full2", 10.9, T_CELLAR - T_FORTUNE, z0=1.5, z1=1.6, c=(700, 520))

# Cellar: a fight on the intro, then one bar a shot from the drop.
hero("full2", 46.0, CELLAR_DROP, z=1.8, push=1.1, shake=0)
hero("e1", 11.9, C)
hero("full2", 80.2, C)
hero("e2", 14.8, C)
ui("full2", 35.1, C, z0=1.22, z1=1.26, c=(955, 440))         # level up: choose a perk
ui("full2", 64.0, C, z0=1.06, z1=1.1, c=(960, 545))          # treasure chest opens
hero("e7", 13.1, C)
ui("full1", 36.0, C, z0=1.22, z1=1.3, c=(960, 520))         # Might check
shot("full1", 129.6, C, z0=1.6, c0=[1020, 620], z1=1.7, c1=[1020, 620], sfx=0, grade="cellar", shake=4)  # FUMBLE
hero("full2", 82.5, C)
hero("full2", 100.4, C)
hero("e1", 20.85, T_ELITES - T_CDROP - 10 * C, push=1.1)

# Elites: three acts, two bars each, then a montage that climbs from act I to act III.
boss("b1", 35.8, E)
hero("e2", 28.1, E)
boss("b2", 9.1, E)
hero("full2", 168.1, E)
boss("b3", 14.6, E)
hero("e6", 13.1, E)
hero("e5", 3.6, E, shake=5)
hero("e4", 29.5, E, shake=5)
hero("e3", 9.5, E, shake=5)
for src, at in [("e1", 19.5), ("e7", 21.2), ("e3", 2.4), ("b2", 28.7), ("e6", 20.3), ("b3", 7.0)]:
    (boss if src[0] == "b" or src == "full2" else hero)(src, at, 2 * B, push=1.08, shake=6)
for src, at in [("e2", 5.4), ("e5", 6.6), ("e4", 16.1), ("b1", 44.0),
                ("e3", 29.2), ("e6", 31.1), ("b3", 34.3), ("full2", 143.9)]:
    (boss if src[0] == "b" or src == "full2" else hero)(src, at, B, push=1.1, shake=8)

# End card on the drop: the title screen slams in, then settles.
shot("title2", 3.0, 0.5, z0=1.48, c0=[880, 410], z1=1.40, c1=[880, 410], sfx=0, ease=False)
shot("title2", 3.5, END_LEN - 0.5, z0=1.40, c0=[880, 410], z1=1.34, c1=[880, 400], sfx=0)

SHOTS = []
t = 0.0
for src, at, dur, o in S:
    a, b = round(t * FPS), round((t + dur) * FPS)
    SHOTS.append(dict(src=src, at=at, dur=(b - a) / FPS, **o))
    t += dur
