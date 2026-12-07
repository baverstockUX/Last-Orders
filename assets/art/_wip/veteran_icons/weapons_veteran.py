"""Veteran Nights weapon icons (veterans-and-classes.md: Chain Flail, Rapier,
Butcher's Cleaver), 24 x 24, in the round 3 hand-drawn grid style of
assets/art/icons/_wip/specs/round3/items_r3.py (legend in
assets/art/icons/_wip/scripts/grid.py): diagonal, grip at the bottom left,
business end at the top right, master palette only, 1 px Ink outline added
by the renderer, light from the top left.

Round 2 (critics A and B, critic-witch-icons-r1-*.md): every opaque pixel
sits inside x 1..22 and y 1..22, so the renderer's Ink outline closes inside
the canvas and the edge never cuts it (8.2; icon_art_rules_test.gd
test_canvas_edge_never_cuts_an_outline). At most 10 colours with Ink, no
Gold + Spark + Candle together, no Ember red.

Built by build_icons.py in this folder."""
SPECS = {}

# Rapier: a needle blade that tapers to 2 px in its outer third (Pewter lit
# edge, Ash shade, Candle point), a brass hilt (W5 body, W6 lit quillon tip,
# W4 on the shadowed descent of the bow): quillon, cup, and a knuckle bow
# that sweeps out and back to a round steel pommel. Grip in two solid
# leather bands (W3 upper left, W2 lower right) with two W4 wire wraps.
SPECS["weapon/rapier"] = dict(art=[
"........................",
".....................8..",
"....................76..",
"...................76...",
"..................76....",
".................76.....",
"................76......",
"...............765......",
"..............765.......",
".............765........",
".........f..765.........",
"..........e765..........",
"..........eed...........",
".........cb..e..........",
"........db....e.........",
".......cb......e........",
"......cb.......e........",
".....db.......d.........",
"....cb.......d..........",
"...77.......d...........",
"...655eeeeee............",
"...55...................",
"........................",
"........................",
])

# Chain Flail: an oak haft with an iron collar and ring cap, then a chain of
# three Ink-outlined links that sags below the line from haft to head (a
# side-on link, a face-on ring with an Ink eye, a side-on link), then a
# spiked iron ball, 9 px across, lit top left (Pewter crest, Ash body, Dusk
# core only at the lower right), with seven spikes all round.
SPECS["weapon/chain_flail"] = dict(art=[
"........................",
"............7....7....7.",
".............7..666..6..",
"..............6677666...",
"..............6776665...",
".............677666555..",
"...........766766655556.",
".............666655554..",
"..............6655554...",
"..............6555544...",
"..............5.554..5..",
".................5....6.",
"..............7..6......",
"..............6.........",
"............7...........",
"...........616..........",
".......6.76.5...........",
"......75................",
".....db.................",
"....db..................",
"...db...................",
"..db....................",
"..c.....................",
"........................",
])

# Butcher's Cleaver: a broad rectangular steel blade at 45 degrees whose
# spine continues the top edge of the oak handle, so the blade hangs off one
# side; square far end; a 2 x 2 hanging hole near the spine with an Ink
# inner shadow on its lower right; one light: Ash body, a Dusk line and a
# Candle bevel on the cutting edge only; a W5 brass bolster at the heel.
SPECS["weapon/cleaver"] = dict(art=[
"........................",
"........................",
"........................",
"........................",
".................6......",
"................666.....",
"...............6,,66....",
"..............66,,166...",
".............666611655..",
"............66666665548.",
"...........66666665548..",
"..........66666665548...",
".........66666665548....",
"........ee666665548.....",
".......dbe.6665548......",
"......db....65548.......",
".....db......548........",
"....db........8.........",
"...db...................",
"..db....................",
"........................",
"........................",
"........................",
"........................",
])
