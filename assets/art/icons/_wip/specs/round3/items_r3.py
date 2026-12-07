"""Round 3 consumable, spell and weapon redraws, hand-drawn on the 24 px grid
(legend in scripts/grid.py). These replace the round 2 entries of the same key."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "scripts"))
from grid import edit
SPECS = {}

# Blink: no key. A 10 x 10 four-point star (Arcane A3 body, 2 x 2 Candle core)
# at the top right, and a trail of three shrinking afterimage blobs in A2,
# each lit A3 on the top left with A1 only inside, running in from the bottom
# left with gaps between them (section 7: afterimage in A2).
SPECS["spell/blink"] = dict(art=[
"........................",
".................rr.....",
".................rr.....",
"................rrrr....",
"...............rrrrrr...",
".............rrrr88rrrr.",
".............rrrr88rrrq.",
"...............rrrrrq...",
"................rrrq....",
".................rq.....",
".................rq.....",
"........rrr.............",
".......rrqqq............",
".......rqqqq............",
".......rqqpq............",
"........qqq.............",
"........................",
"....rr..................",
"...rqqq.................",
"...rqpq.................",
"....qq..................",
".rq.....................",
".qq.....................",
"........................",
])

# Firebolt: not a carrot. A round head with a Spark hot point centred on
# (15, 5) to (16, 6) in a Gold body; the rear half splits into three Flame
# tongues (Gold cores at the root) fanning to the bottom left, with
# transparent notches between them and two loose embers. No Oak, no Ember
# red, and no Candle: Gold, Spark and Candle together belong to the d20
# (Principle 2).
SPECS["spell/firebolt"] = dict(art=[
"........................",
"........................",
"..............EEEE......",
"............EEEEEEEE....",
".........DDEEEEFFEEEE...",
".......DEEDEEEFFFFEEE...",
".....DDEEEDEEEFFFFEEE...",
"....DEEEDD.DEEEFFEEEE...",
"...DEED....DDEEEEEEEE...",
"..DDD....DDDDDEEEEEE....",
"..D.....DDEEEDDEEEE.....",
".......DDEEED.DEEED.....",
"......DDEEED..DEED......",
".....DDEEDD..DEED.......",
".....DEED....DED........",
"....DDDD....DEDD........",
"...DDD......DDD.........",
"...DD...E..DDD..........",
"..DD.......DD...........",
"..D........D............",
"........................",
".....D..................",
"........................",
"........................",
])

# Flagon Ale: a tall pewter flagon lifted to N6 and N7 with N8 highlights on
# the lit left, N5 and N4 only on the shadow side. The lid is flipped open
# behind the mouth, the mouth shows a Gold and Honey ale surface, and a Candle
# and Bone foam cap spills over the front lip with one drip down the body.
SPECS["consumable/flagon_ale"] = dict(art=[
"........................",
"................776.....",
"...............77665....",
".......8888....76655....",
"......888887766.655.....",
".....88887EEEEe655......",
".....8887EEEEee555......",
".....887777666555.......",
"......87776665547765....",
"......877766655477765...",
"......7877666554...65...",
"......7877666554...65...",
"......7877666554...65...",
"......7777666554...65...",
"......7777666554...65...",
"......777766655466655...",
"......78887776655554....",
"......6666555544........",
".....778776665554.......",
".....787766665554.......",
"....77777766665555......",
"....66666655554444......",
"........................",
"........................",
])

# Firepot: a clay pot with a real neck and lip, a Bone rag stuffed in the
# neck with a flap hanging over the lip, and a lit flame about 7 x 7 on the
# rag (Spark core, Gold body, Flame tips; no Candle, no Ember red).
SPECS["consumable/firepot"] = dict(art=[
"........................",
"............D...........",
"...........DE.D.........",
"..........DEEDE.........",
"..........DEFEED........",
".........DEFFFED........",
".........DEFFFED........",
"..........DEEED.........",
"..........77776.........",
"......7767777766........",
"......76eeeeddcc........",
"......76.eddccb.........",
"......6eeedddddcc.......",
".....eeeedddddddccc.....",
"....eeeeddddddddcccb....",
"...deeeedddddddddcccb...",
"...deeedddddddddccccb...",
"...ddeedddddddddccccb...",
"...dddddddddddcccccbb...",
"....cddddddddcccccbb....",
".....ccdddddcccccbb.....",
".......cccccccbbb.......",
".........bbbbbb.........",
"........................",
])

# Warhammer: no Umbra streak. A square-edged block head set across the haft
# (N7 top edge, N6 body, N5 underside), a Candle and Bone striking face on
# the upper left end, a short back spike, an Oak haft with a leather wrap and
# a Pewter pommel lifted to N5 and N6.
SPECS["weapon/warhammer"] = dict(art=[
"........................",
"........................",
"........................",
"............87..........",
"...........867..........",
"..........76657.........",
".........7665677........",
".........55566677.......",
"...........5566677......",
"............5566677.....",
"...........dc5566667....",
"..........dc..556666....",
".........dc.....5566....",
"........dc........56....",
".......db..........5....",
"......db................",
".....db.................",
"....6c..................",
"...65...................",
"..65....................",
"........................",
"........................",
"........................",
"........................",
])

# Cask of Healing Ale: the round 2 cask with its Dusk hoops lifted to N6
# (upper) and N5 (lower), and the plus redrawn as a crisp 5 x 5 Lichen L3
# cross centred on (8, 12) with L2 on its lower and right edges.
SPECS["consumable/cask_of_healing_ale"] = dict(outline=False, art=[
"........................",
"........................",
"........................",
"........................",
"......111111111111111...",
".....166666d6ddd6dddd1..",
"....166ddd666ddd6ddddd1.",
"...166ddddd66dad6ddddd1.",
"..166ddddddd66dd6daddd1.",
"..16dddddddd66dc6dcccd1.",
"..16ddddondd66ac6dcccc1.",
"..16ddddondd66dc6daccc1.",
".155ddooooon555d5dccccd1",
"..15ddnnonnc55ac5dcccc1.",
"..15ddddondc55dc5dcccc1.",
"..15ddddnddc55dc5daccb1.",
"..155ccccccc55ab5bbbbb1.",
".16666ddddd55bbb5bbbbb1.",
".165555ddd555bbb5bbbbb1.",
".1651155555d5bbb5bbbb1..",
".1651.111111111111111...",
"..11....................",
"........................",
"........................",
])

# Ward: a symmetric heater shell with the crackle replaced by a regular
# honeycomb (section 7, hexagonal shimmer): one whole hexagon in the middle
# and the cells round it, 1 px Tan walls on Straw, a Honey rim and one
# Candle glint.
SPECS["spell/ward"] = dict(art=[
"........................",
"........................",
"...eeeeeeeeeeeeeeeeee...",
"...efffddffffffddfffe...",
"...effffdffffffdffffe...",
"...efffffdffffdfffffe...",
"...efffffddddddfffffe...",
"...effffd88ffffdffffe...",
"...efffdd8fffffddfffe...",
"...eddddffffffffdddde...",
"...efffddffffffddfffe...",
"....efffdffffffdfffe....",
".....efffddddddfffe.....",
".....efffdffffdfffe.....",
"......efdffffffdfe......",
".......edffffffde.......",
".......effffffffe.......",
"........effffffe........",
".........effffe.........",
".........effffe.........",
"..........effe..........",
"...........ee...........",
"........................",
"........................",
])

# Twin Daggers: shorter blades than the Shortsword (they read as crossed
# swords in round 2), wider brass crossguards, leather grips and brass
# pommels; Candle cutting edges on the lit side.
SPECS["weapon/twin_daggers"] = dict(art=[
"........................",
"........................",
"........................",
"........................",
"........................",
".....7............7.....",
"......78........57......",
"......568......568......",
".......568....568.......",
"........568..568........",
".........568568.........",
"..........5568..........",
"........de5688ed........",
".........de..ed.........",
"........cbdeedbc........",
".......dc..dd..cd.......",
"......cb........bc......",
".....eed........dee.....",
"....ddd..........ddd....",
"........................",
"........................",
"........................",
"........................",
"........................",
])

# Spear: the round 2 haft with the head widened to a leaf about 3 px across
# (Candle cutting edge on the lit upper left, N7 and N6 body, N5 lower edge)
# so it survives at 1x.
SPECS["weapon/spear"] = dict(art=[
"........................",
".....................8..",
"...................876..",
"..................8765..",
".................8765...",
"................8765....",
"................865.....",
"...............765......",
"..............75........",
".............ffd........",
"............fed.........",
"............fd..........",
"...........fd...........",
"..........dfd...........",
".........dbe............",
"........db..............",
".......db...............",
"......db................",
".....db.................",
"....db..................",
"...db...................",
"..db....................",
"..c.....................",
"........................",
])
