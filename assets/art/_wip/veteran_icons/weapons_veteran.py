"""Veteran Nights weapon icons (veterans-and-classes.md: Chain Flail, Rapier,
Butcher's Cleaver), 24 x 24, in the round 3 hand-drawn grid style of
assets/art/icons/_wip/specs/round3/items_r3.py (legend in
assets/art/icons/_wip/scripts/grid.py): grip at the bottom left, master
palette only, 1 px Ink outline added by the renderer, light from the top
left.

Round 2: every opaque pixel sits inside the canvas so the renderer's Ink
outline closes inside it (8.2; icon_art_rules_test.gd
test_canvas_edge_never_cuts_an_outline); no Gold + Spark + Candle together,
no Ember red.
Round 3 (critic-witch-icons-r2-A.md and -B.md): every icon keeps a 1 px clear
margin (art inside x 2..21 and y 2..21, so the outline stays inside 1..22),
and each uses 8 colours with Ink.

Built by build_icons.py in this folder."""
SPECS = {}

# Rapier (round 3: A R1 to R6, B): a 2 px needle blade, N7 lit upper-left
# edge and N6 shade, a 3 px N8 glint run at the ricasso and an N7 point (no
# lone N8 tip). A round brass guard: a 2 x 2 cup at the blade root (W6 lit,
# W5, W4 shade) and quillons 2 px each side of it (W6 up, W5/W4 down). The
# knuckle bow runs 2 to 3 px from the grip (clear air and Ink between them)
# and shades W5 on its upper curve to W4 on the lower run. A W2 leather grip
# with W4 wire pips, and a 3 x 3 steel pommel set off from the bow by Ink.
# Colours: N1, N6, N7, N8, W2, W4, W5, W6 (8).
SPECS["weapon/rapier"] = dict(art=[
"........................",
"........................",
"........................",
"....................7...",
"..................76....",
".................76.....",
"................76......",
"...............76.......",
"..............76........",
".............86.........",
"........f...86..........",
".........f.86...........",
"..........fe............",
"..........ede...........",
"........db...d..........",
".......bb....e..........",
"......db....e...........",
".....bb....e............",
"...776....d.............",
"...766...d..............",
"...666.dd...............",
"........................",
"........................",
"........................",
])

# Chain Flail (round 3: A F1 to F4, B): the chain arcs over from the haft to
# the head in four links, alternating face-on 2 x 3 links (N6 upper left, an
# N4 eye, N5 under) and edge-on 1 x 3 bars (N7, N6, N5/N6), with Ink only on
# the outside of the run and no holes. A 2 x 2 N7/N6/N5 ferrule, a 2 px oak
# grip (W4 lit, W2 shade) with a W5 wrap band, and a 2 x 2 steel pommel. The
# head is a 7 px ball lit top left (N7 crest, N6, N5, N4 lower right) with
# seven spikes, the lower ones in shade. Colours: N1, N4, N5, N6, N7, W2,
# W4, W5 (8).
SPECS["weapon/chain_flail"] = dict(art=[
"........................",
"........................",
"........................",
".............66.........",
".............64.........",
"............7557........",
"............6...6.......",
"............5...6.......",
"..........66..7.5...6...",
"..........64...77766....",
"..........55...77666....",
".........76...7766655...",
"........65..6676665556..",
".......db.....6665554...",
"......db.......65554....",
".....ee........55545....",
"....db........5..5..5...",
"...db............5......",
"..76....................",
"..65....................",
"........................",
"........................",
"........................",
"........................",
])

# Butcher's Cleaver (round 3: A C1 to C4, B): the blade lit from the top
# left like the shipped set: an N7 spine on the upper-left edge, an N6 face,
# a 1 px N5 bevel and one continuous 2-px-per-row N7 cutting edge inside the
# Ink outline (no N8, no N4 against the edge, no alternation with Ink). A
# 2 x 2 hanging hole with an even 1 px Ink ring on all four sides (',' keeps
# it open). A W5 bolster, a 3 px slab handle (W4 top, W3 body, W2 under) with
# two N6 rivets. Colours: N1, N5, N6, N7, W2, W3, W4, W5 (8).
SPECS["weapon/cleaver"] = dict(art=[
"........................",
"........................",
"........................",
"........................",
"........................",
"................7.......",
"...............766......",
"..............76666.....",
".............7611666....",
"............761,,1665...",
"...........7661,,16577..",
"..........76666116577...",
".........76666666577....",
"........76666666577.....",
".......eee66666577......",
"......dcb.6666577.......",
".....d6b...66577........",
"....dcb.....577.........",
"...d6b.......7..........",
"..dcb...................",
"........................",
"........................",
"........................",
"........................",
])
