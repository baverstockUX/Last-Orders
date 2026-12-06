#!/usr/bin/env python3
"""Prints the flame points of every plate as JSON for balance ui.json
ui.events.plate_lights: [x, y, r] per flame, in plate pixels, where x, y is
the centre of the flame's pixels and r the glow radius (1.6 x the flame's
larger side, kept between 8 and 36). The measuring is build_events.lights_of,
so the build's light passes and this table agree. Observations only."""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_events as be  # noqa: E402

out = {}
for eid in be.EVENTS:
    pts = be.lights_of(eid)
    if pts:
        out[eid] = pts
print(json.dumps(out, indent=1))
