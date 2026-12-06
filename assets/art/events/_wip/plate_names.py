"""File names of the event plates (art bible 8.4: category_name_size, all
lowercase, hyphens inside a field). Mirrors EventArt.file_name in
src/run/events/event_art.gd, which the game loads from.

    ui_event-<event id with hyphens>_256x192.png

The two Smith's Mark plates carry what they show, so they are not swapped
(critic A, round 2): the Tale's drowned pillar and Act 3's chain."""
import os

SIZE = (256, 192)
NAMES = {"smiths_mark": "tale-smiths-mark-pillar", "a3_smiths_mark": "a3-smiths-mark-chain"}


def file_name(eid):
    return "ui_event-%s_%dx%d.png" % (NAMES.get(eid, eid.replace("_", "-")), SIZE[0], SIZE[1])


def find(folder, eid):
    """The plate of eid in folder: the bible name, else <eid>.png (the round
    2 copies in r3/before and the pass inputs in r3/base keep event ids)."""
    for n in (file_name(eid), eid + ".png"):
        p = os.path.join(folder, n)
        if os.path.exists(p):
            return p
    return None
