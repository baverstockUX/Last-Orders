"""Round 3 perk redraws, hand-drawn on the 24 px grid (legend in
scripts/grid.py). These replace the round 2 entries of the same key."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "scripts"))
from grid import edit
SPECS = {}

# Silver Tongue: a closed smirk, lips only (no teeth, no tongue), with a
# silver four-point twinkle (Bone and Pewter, Candle centre) above the raised
# corner, a Candle and Bone glint on that corner and a Honey (Charm, 4.3)
# twinkle. Blood lips with Wine shadow and a Flame highlight; no Ember red.
SPECS["perk/silver_tongue"] = dict(art=[
"........................",
"..................7.....",
"..................7.....",
"..................6.....",
"....e............777....",
"....e........77678887...",
"..eefee..........777....",
"....e............6......",
"....e............7......",
"..................7.....",
"........................",
".....DDDD....DDDD.......",
"...DDBDDBDDDDBDDBD87....",
"..DBBBBBBBBBBBBBBA76D...",
".AAABBBBBBBBBBBAAABBB...",
"..BBAAAAAAAAAAABBBBB....",
"...BBBDDDDDDDDBBBBB.....",
"....ABBBDDDDBBBBBA......",
"......AABBBBBBAA........",
"........AAAAAA..........",
"........................",
"........................",
"........................",
"........................",
])

# Fate's Favour: one heater shield (Steel and Damp, Pewter rim lit Bone on
# the top and left) carrying a small gold d20 emblem: "saves" and "luck" in
# one shape. Gold and Spark only, no Candle (not a crit item).
SPECS["perk/fates_favour"] = dict(art=[
"........................",
"........................",
"....7777777777777777....",
"...7jjjjjjjjiiiiiiii6...",
"...7jjjjjjjbbiiiiiii6...",
"...7jjjjjbbEEbbiiiii6...",
"...7jjjbbEEccEEbbiii6...",
"...7jjjbEEcFFcEEbiii6...",
"...7jjjbEEcFFcEDbiii6...",
"...7jjjbEcFFFFcDbiii6...",
"...7jjjbEcFFFFcDbiii6...",
"...7jjjbcFFFFFFcbiii6...",
"...7jjjbccccccccbiii6...",
"...7jjjjbbDDDDbbiiii6...",
"....6jjjjjjbbiiiiii6....",
"....6jjjjjjjiiiiiii6....",
".....6jjjjjjiiiiii6.....",
"......6jjjjjiiiii6......",
".......6jjjjiiii6.......",
"........6jjjiii6........",
".........66jii66........",
"...........66...........",
"........................",
"........................",
])
# Graceful Recovery: the fumble d20 of 7 (Pewter and Ash facets, Bone face
# with a Soot "1"), an Umbra crack across the face and a short plaster strapped
# across the crack (Bone and Candle with Honey wrap marks). Lit Pewter rim on
# the top and left edges so it holds on the Soot slot.
SPECS["perk/graceful_recovery"] = dict(art=[
"........................",
"...........6............",
".........66566..........",
".......666655566........",
".....6666665555566......",
"...66666666555555536....",
".666666666675788535566..",
".666666666777578855554..",
".66666666677755eee5554..",
".666666667777735788544..",
".666666677277735578844..",
".66666667227737555eee4..",
".666666777277377555788..",
".6666677772773777554788.",
".666667772223777755444..",
".666577777773777774444..",
".555554444443443433334..",
"...55554444344443333....",
".....5554443434433......",
".......554444433........",
".........54443..........",
"...........4............",
"........................",
"........................",
])

# Old Hand: a weathered open palm, cupped, holding a Bone d20; thumb raised on
# the left, fingers curled up on the right with Oak knuckle creases, and a grey
# wool cuff for age. No single-pixel flecks.
SPECS["perk/old_hand"] = dict(art=[
"........................",
"........................",
"........................",
"..........eee...........",
"..........edd.eee.......",
"......eee.edd.edd.......",
"......edd.ecc.edd.......",
"......ecc.edd.ecc.ee....",
"......edd.edd.edd.ed....",
"..ee..eddcdddcdddcdd....",
"..edd.eddcdd77dddcdc....",
"...edddddb778866bddc....",
"...cddddb77788666bdc....",
"....cdddb77888866bdc....",
".....cddb78888866bdc....",
"......ddb88888866bdc....",
"......dddb555555bdcc....",
"......cddddb55bddccc....",
"........cccccccccc......",
".......777777777777.....",
".......656565656565.....",
".......656565656565.....",
".......555555555555.....",
"........................",
])

# Light Feet: the Finesse feather (4.3) as the subject, a long diagonal plume
# with a Candle and Bone lit vane, a Pewter shaft and a Frost shadow vane, and
# three Candle motion dashes trailing behind it. No shoe (the Soft-soled Boots
# are the boot).
SPECS["perk/light_feet"] = dict(art=[
"........................",
"........................",
"........................",
"....................85..",
"...............888775j..",
".............8887775k...",
"............8877775kj...",
"...........8877775kkj...",
"..8888.......877775kj...",
".........8877775kkkj....",
".........877775kkkj.....",
".888....877775k.kj......",
"........87775kkkj.......",
"........8775kkkj........",
".8888..8775kkkj.........",
".......875kkjj..........",
"........5kjj............",
".......7................",
"......7.................",
".....6..................",
"....6...................",
"........................",
"........................",
"........................",
])

# Keen Edge: a broad steel blade (Bone, Pewter and Ash) whose 1 px Candle
# cutting edge is the only white, a Pewter crossguard, an Oak grip with Dark
# oak wraps, and one Ice and Candle glint on the edge.
SPECS["perk/keen_edge"] = dict(art=[
"........................",
".....................8..",
"....................87..",
"...................876..",
".................87665..",
"................877665..",
"..............l877665...",
".............l8l7665....",
".....7.......8l7665.....",
".....67.....877665......",
"......67...877665.......",
".......67.877665........",
"........6777665.........",
".........67665..........",
"........dd675...........",
".......ccc.67...........",
"......ddd...67..........",
".....ccc.....67.........",
"...7ddd.......6.........",
"..776...................",
"..766...................",
"........................",
"........................",
"........................",
])

# Arcane Echo: a top-lit Arcane orb (one 2 x 2 Candle highlight) and three
# echo arcs, each Arcane light inside and Arcane outside, one Ink line between
# neighbours (no doubled outlines), no Arcane deep at the outer edge.
SPECS["perk/arcane_echo"] = dict(art=[
"........................",
".............rq.........",
"..............rq........",
"............rq.rq.......",
".............rq.rq......",
"...........rq.rq.rq.....",
"............rq.rq.rq....",
"...rrrrrr....rq.rq.rq...",
"..r88rrrqq...rq.rq.rq...",
".rr88rrqqqq...rq.rq.rq..",
".rrrrrqqqqp...rq.rq.rq..",
".rrrrqqqqpp...rq.rq.rq..",
".rrrqqqqppp...rq.rq.rq..",
".rrqqqqpppp...rq.rq.rq..",
".rqqqqppppp...rq.rq.rq..",
"..qqqppppp...rq.rq.rq...",
"...qppppp....rq.rq.rq...",
"............rq.rq.rq....",
"...........rq.rq.rq.....",
".............rq.rq......",
"............rq.rq.......",
"..............rq........",
".............rq.........",
"........................",
])

# Quick Study (round 2 drawing, outline included): the book gutter and the
# quill's shadow become Dark oak instead of Ink (8.2: interior lines use the
# local dark tone).
_QS = [
".....................1..",
"....................181.",
"...................1861.",
"..................1861..",
"..................1861..",
".................18761..",
"................18761...",
"................18761...",
"................1861....",
".111...........1861111..",
"1eee11111.....11861eee1.",
"1eeeeeeee11.11e86eeeee1.",
"1eeeeeeeeee1eee86eeeee1.",
"1eeddeeeeee1ee16eeeeee1.",
"1eeeedddeee1ee1eeeecce1.",
"1eedeeeeeee1eeeecceeee1.",
"1eeedddeeee1eeeceeeeee1.",
"1eeeeeeedde1eeeeecceee1.",
"1cceeeeeeee1eeeeceeecc1.",
"1ccccceeeee1eeeeeccccc1.",
".11ccccccee1eecccccc11..",
"...11111ccccccc11111....",
"........1111111.........",
"........................",
]
SPECS["perk/quick_study"] = dict(outline=False, art=edit(_QS, {
    "b": [(11, y) for y in range(12, 21)] + [(14, 13), (14, 14)],
}))

# Shrug It Off: a round buckler. Two-ring iron rim (Pewter outer ring lit Bone
# on the top-left quarter, Ash inner ring), three oak planks with Dark oak seams
# (Tan left, Oak right, a Honey run under the rim), an iron boss with a 2 x 2
# Bone highlight. No single-pixel flecks.
SPECS["perk/shrug_it_off"] = dict(art=[
"........................",
"........................",
"........77777777........",
"......775555555576......",
".....755beeeeedb556.....",
"....75eebddddddbcc56....",
"...75eddbddddddbccc56...",
"...75dddbddddddbccc56...",
"..75edddbddddddbcccc56..",
"..75ddddbd6666dbcccc56..",
"..75ddddb677655bcccc56..",
"..75ddddb677555bcccc56..",
"..75ddddb665555bcccc56..",
"..75ddddb655555bcccc56..",
"..75ddddbc5555cbcccc56..",
"..75ddddbcbbbbcbcccc56..",
"...75dddbccccccbccc56...",
"...65dddbccccccbccc56...",
"....65ddbccccccbcc56....",
".....655bccccccb556.....",
"......665555555566......",
"........66666666........",
"........................",
"........................",
])

# Eagle Eye (round 2 drawing, outline included) with a Honey highlight run
# along the crown so the head holds on the Soot slot.
_EE = [
"........................",
"........111111..........",
"......11dddddd11........",
".....1ddccccccdd1.......",
"....1dccccccccccd1......",
"...1dccccccbbbcccd11....",
"...1dcccccbcEcbccbFF11..",
"..1dcccccccE1fccbFEEFF1.",
"..1dcccccccE1EccbFddEEF1",
"..1dccccccccEccb1111FEd1",
"..1dccccccccccccd1..1Fd1",
"..1dcccccaccccccb1..1E1.",
".1dcceecccacccccb1...1..",
".1dccccccccccccb1.......",
".1dccccceeccccb1........",
".1dceecccccaab1.........",
"1dcccccccccccb1.........",
"1dccccceecccccd1........",
"1dceecccccaacccd1.......",
"1dcccccccccccaacd1......",
"1dbbbbbbbbbbbbbbbc1.....",
".11111111111111111......",
"........................",
"........................",
]
SPECS["perk/eagle_eye"] = dict(outline=False, art=edit(_EE, {
    "e": [(x, 2) for x in range(8, 14)] + [(6, 3), (7, 3), (5, 4)],
}))

# Brutal Critical (round 2 drawing, outline included): Spark on the ray tips
# and a 2 x 2 Candle core where the hammer strikes, so the burst carries the
# full crit trio (Gold, Spark, Candle; a crit item).
_BC = [
"...........11...........",
"..........1FF1..........",
"..........1EE1..........",
"....1....11EE1111111....",
"...1F1..1777777777771...",
"...1EE1..176666666651...",
"....1EE11E88666666451...",
".....1EEEE76666666451...",
"......1EEEE7666666651...",
".....1EEEEE7666666651...",
".11111EEEEEE76666665111.",
"1FEEEEEEEEEE76666665EEE1",
"1FEEEEEEEEEE76666665EEE1",
".11111EEEEEEE7555555111.",
".....1EEEEEEddcEEE11....",
"......1EEEEdcbEEE1......",
"......1EEEdcbEEEE1......",
".....1EE1dbbEEE1EE1.....",
"....1EEddb1EE11.1EE1....",
"...1EEdcb11EE1...1EF1...",
"....1dcb1.1EE1....11....",
"...1dbb1..1EE1..........",
"....111...1EE1..........",
"...........11...........",
]
SPECS["perk/brutal_critical"] = dict(outline=False, art=edit(_BC, {
    "F": [(4, 5), (11, 2), (12, 2), (19, 18), (11, 21), (12, 21), (1, 12), (22, 11), (22, 12)],
    "8": [(8, 11), (9, 11), (8, 12), (9, 12)],
}))
