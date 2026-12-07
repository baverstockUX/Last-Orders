#!/usr/bin/env python3
"""Writes lane B's finished sprite sets into assets/art/sprites/<id>/
(strips plus sprite.json) from brenna.py, ysolde.py and ghost.py."""
import importlib
import os
import sys

sys.dont_write_bytecode = True  # no __pycache__ in the _wip folders (lute/ is not ours)

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from cast_common import write_set  # noqa: E402

ROOT = os.path.abspath(os.path.join(HERE, "../../../../.."))

if __name__ == "__main__":
    for mod_name, art_id in (("brenna", "brenna"), ("ysolde", "ysolde"), ("ghost", "ghost")):
        m = importlib.import_module(mod_name)
        out = os.path.join(ROOT, "assets/art/sprites", art_id)
        write_set(out, "patron_" + art_id, m.ANIMS, m.ORDER, m.build)
        print("wrote", out, ", ".join(m.ORDER))
