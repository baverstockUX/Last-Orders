"""Veteran Nights weapon icons (veterans-and-classes.md: Chain Flail, Rapier,
Butcher's Cleaver), 24 x 24, in the round 3 hand-drawn grid style of
assets/art/icons/_wip/specs/round3/items_r3.py (legend in
assets/art/icons/_wip/scripts/grid.py): diagonal, grip at the bottom left,
business end at the top right, master palette only, 1 px Ink outline added
by the renderer, light from the top left.

Built by build_icons.py in this folder."""
SPECS = {}

# Rapier: a long needle blade (Bone lit edge, Ash shade, Candle point), a
# brass cross guard with a small cup and a knuckle bow sweeping down to a
# round steel pommel, a dark leather grip with a wire wrap.
SPECS["weapon/rapier"] = dict(art=[
"........................",
".....................8..",
"....................875.",
"...................875..",
"..................765...",
".................765....",
"................765.....",
"...............765......",
"..............765.......",
".............765........",
"............765.........",
"........e..765..........",
".........ed65...........",
"..........ddd...........",
"..........cdde..........",
".........bcb.cd.........",
"........cbc....d........",
".......bcb.....c........",
"......cbc.....c.........",
".....bcb.....c..........",
"....76d.....c...........",
"...7765dddcc............",
"...665..................",
"....5...................",
])

# Chain Flail: an oak haft with an iron collar, three chain links, and a
# spiked iron ball (Pewter lit, Ash and Dusk shade, Candle glint) with five
# short spikes, the head hanging out to the top right.
SPECS["weapon/chain_flail"] = dict(art=[
"........................",
"................7.......",
"...............,76......",
"............6.6667.6....",
"............776666566...",
"...........766655555....",
"............665555544...",
"..........77655554445...",
"............655544444...",
"...........76554444.5...",
"...........65..44,44....",
"..........6.....4.......",
".........,..............",
"........76..............",
"........65..............",
".......6................",
"......65................",
".....ede................",
"....dcb6................",
"...dcb5.................",
"..dcb...................",
".dcb....................",
".cb.....................",
"........................",
])

# Butcher's Cleaver: a broad steel blade, square-ended, its spine at the
# top left and a Candle edge along the lower right, a hanging hole near the
# far corner, a short oak handle with two brass rivets.
SPECS["weapon/cleaver"] = dict(art=[
"........................",
"...............7........",
"..............7767......",
".............776,67.....",
"............77666678....",
"...........776666658....",
"..........7766666658....",
".........77666666558....",
"........776666665558....",
".......7766666655568....",
"........56666655558.....",
".........566655558......",
"........dc5555558.......",
".......dc.555558........",
"......dec...88..........",
".....dcb................",
"....decb................",
"...dcb..................",
"..dcb...................",
"..cb....................",
"..b.....................",
"........................",
"........................",
"........................",
])
