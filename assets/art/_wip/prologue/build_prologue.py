#!/usr/bin/env python3
"""Builds the opening story art (design/gdd/opening-story.md, Visual
Requirements, as amended for rounds 2 and 3) into
assets/art/scenes/prologue/.

Round 3 answers the round 2 critic notes in
production/qa/evidence/prologue/critics/round2/ (critic-a.md, critic-b.md);
what changed per item is in production/qa/evidence/prologue/critics/round3/
changes.md (round 2's own log is in critics/round2/changes.md).

Sources. Generations are gpt-image-2.5-sunburst on ElevenLabs flow
GLlFiOblSGlqEbvrZYdG, full resolution 1280 x 720 PNGs in raw/ named
<asset>_<generation id>.png; prompts in prompts/. 1280 x 720 to 640 x 360 is
an exact 2:1. Picks used by this build:
- inn2_zG7RDOeHgUVW9E8hIrPd      image edit of inn_CmknTSH6CLXtT3hDqS7g
                                 (grey daylight, purse, clean hands, steam)
- coina_9lEL0wemsx7GljVIYApi     new generation: one coin, cold light
- coinb_NISrOXFT6uhYaKmNaDwt     image edit of coina: the hand removed
- door2_xrasCVXy6AsTTZC9ADyT     image edit of door_BcIjCyfJeUrkya0auMss
                                 (rain removed, plaster cleaned)
- dooropen2_dJS0xRxaC16QxtgYAtY4 image edit of door2: the door open on
                                 the Hollow Flagon
- roadfar_97ueaalaeFddskFsVBzP   round 1 sky, recoloured
Other files in raw/ are the unpicked variations and round 1 picks, kept
for the record.

Steps (each module's docstring has the detail):
- inn.py         material-banded quantise (tools/bandq.py), then hand
                 passes: crowd masses and faces, Newcomer colours, outline
                 and coat folds, tinker outline and face, window step, the
                 purse, the hearth fire, steam
- coin.py        coin-a and coin-b: banded quantise, the coin drawn by hand
- door.py        door and door-open: scenepix plus a Hearthlight remap, the
                 light round the leaf, a hand-drawn lantern, the step spill;
                 door-open as the closed frame plus a masked patch: the
                 swung-in leaf, the room drawn by hand, the flood, the clock
- road_sky.py    dusk and wet skies, same layout: sky, clouds and the most
                 distant ridge only
- road_far.py    the scrolling far layers (dry and wet, 640 x 120,
                 tileable): field band, hedgerows, the nearer ridges and
                 trees, drawn in code
- road_ground.py the road strips (dry and wet, 640 x 64, tileable) and the
                 foreground grass (640 x 48, tileable), drawn in code
- props.py       cart, shrine, signpost, tree, four waymarkers, far light,
                 and wet variants of a waymarker, the signpost and the
                 tree, drawn in code
- traveller.py   the small cloaked traveller: 4-frame walk and an idle
Helpers in tools/: pal.py (palette names, drawing and orphan sweep),
bandq.py (banded quantiser), check.py (palette and pixel report),
composite.py and evidence.py (the critics' composites), sheet.py.
tools/grade.py is the round 1 inn pre-grade, no longer used.

Everything is deterministic (fixed seeds, no time or randomness from the
environment), so a rebuild from raw/ is byte-identical.

Usage: python3 build_prologue.py [step ...]   (no names: build all)
       steps: inn coin door sky far ground props traveller evidence
              check
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
STEPS = {
    "inn": ["inn.py"],
    "coin": ["coin.py"],
    "door": ["door.py"],
    "sky": ["road_sky.py"],
    "far": ["road_far.py"],
    "ground": ["road_ground.py"],
    "props": ["props.py"],
    "traveller": ["traveller.py"],
    "evidence": [os.path.join("tools", "evidence.py")],
    "check": [os.path.join("tools", "check.py")],
}
ORDER = ["inn", "coin", "door", "sky", "far", "ground", "props", "traveller", "evidence", "check"]


def main(names):
    for step in ORDER:
        if names and step not in names:
            continue
        for script in STEPS[step]:
            print("== %s" % script, flush=True)
            subprocess.check_call([sys.executable, os.path.join(HERE, script)], cwd=HERE)


if __name__ == "__main__":
    main(sys.argv[1:])
