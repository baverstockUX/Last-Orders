"""Round 3 redraws of the 16 px HUD relic icons, hand-drawn on the grid
(legend in scripts/grid.py, at most 8 colours each). They replace the
round 2 entries in specs/hud16.py."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "scripts"))
from grid import edit
SPECS = {}

SPECS["relic/bent_copper_penny"] = dict(size=16, art=[
"................",
"................",
"......EDDD......",
"....DEbbbbad....",
"...DEbDDDDad....",
"...DbDDDDDad....",
"..DbDDDDDDadd...",
"..DbDDDDDDacc...",
"..DbDDDDDcacc...",
"..DbDDDDccacc...",
"...DbDDcccac....",
"...Dbbccccab....",
"....ccbbbbab....",
"......cccc......",
"................",
"................",
])

SPECS["relic/wine_stained_kerchief"] = dict(size=16, art=[
"................",
"................",
"................",
".88888888888866.",
"..8767676767666.",
"..877777777766..",
"...877BB777666..",
"...87BBA77766...",
"....87BA77666...",
"....877A7766....",
".....8777666....",
".....877766.....",
"......8766......",
".......76.......",
"........6.......",
"................",
])

SPECS["relic/steady_grip"] = dict(size=16, art=[
"................",
"................",
"......67........",
".......67.87....",
"........6776....",
"........b67.....",
".......ddb67....",
"......dbc..67...",
".....bdc....6...",
"...7ddb.........",
"...76c..........",
"...665..........",
"................",
"................",
"................",
"................",
])

SPECS["relic/collectors_ledger"] = dict(size=16, art=[
"................",
".dddddddddd.....",
".bdcccccccdee...",
".bdcccccccdddd..",
".bbcccccccdeee..",
".bdccEEDcccddd..",
".bdcEFEDcDEEEE..",
".bdcEEEDcDEFEE..",
".bdccDDccDDDDD..",
".bbccccccceee...",
".bdccccccdddd...",
".bdcccccceeee...",
".bbbbbbbbbddd...",
"..eeeeeeeeeed...",
"...ddddddddd....",
"................",
])

# Rattling Cup at 16 px: a cube die (Candle top, Bone front, Pewter side, Soot
# pips) over a cup whose mouth flares wider than its base, one Dark oak lip
# line, and two Bone rattle strokes.
SPECS["relic/rattling_cup"] = dict(size=16, art=[
"................",
"........8888....",
"..7....77776.7..",
"..7....72776.7..",
".......77276....",
"..ddddddddddd...",
"..bbbbbbbbbbb...",
"...dddccccbb....",
"...ddcccccbb....",
"...ddcccccbb....",
"...ddcccccbb....",
"...ddcccccbb....",
"...bbbbbbbbb....",
"................",
"................",
"................",
])

SPECS["relic/cellar_lantern"] = dict(size=16, outline=False, art=[
".......11.......",
"......1661......",
".....161161.....",
".....116611.....",
"....17666661....",
"...1655555551...",
"...16KJ54KJ51...",
"...16JJ4KJJ51...",
"...16JJKLJJ51...",
"...16JJ57JJ51...",
"...16JJ47JJ51...",
"...1666565551...",
"....16444441....",
".....111111.....",
"................",
"................",
])

SPECS["relic/the_loaded_die"] = dict(size=16, outline=False, art=[
".......11.......",
".....117611.....",
"...1177766611...",
"..177777F66661..",
".177777FFF66661.",
".16777EEEEE6651.",
".16677EEEEE6551.",
".1667EEEEEEE551.",
".166EEEEEEEEE51.",
".16EEEEEEEEEE51.",
".15555555555541.",
".15555555565441.",
"..155555554441..",
"...1155555441...",
".....1155411....",
".......111......",
])

SPECS["relic/weighted_die"] = dict(size=16, outline=False, art=[
"......11........",
"....117611......",
"..117776661.....",
".17777866661....",
".16778886651....",
".16678888551....",
".16688888851....",
".16888888851....",
".15555555541....",
".1555555544111..",
"..1555554411761.",
"...1155541165561",
".....1551.165541",
"......11...1641.",
"............11..",
"................",
])

SPECS["relic/ysoldes_shaved_die"] = dict(size=16, outline=False, art=[
".......11.......",
".....11QQ1......",
"...11QQPOQ1.....",
"..1QQPPPPOQ1....",
".1QPPPPPPPOQQ1..",
".1QPPPPEEPPOPN1.",
".1QOPPEPPEPONN1.",
".1QOPEPPPPEPNN1.",
".1QOEEEEEEEEPN1.",
".1QPPPPPPPPPPN1.",
".1ONNNNNNNNNNN1.",
".1OONNNNNNNNNN1.",
"..1OOONNNNNNN1..",
"...11OONNNNN1...",
".....11NNN11....",
".......111......",
])

# Dicer's Glove at 16 px lifted one step on the leather ramp for the Soot slot.
SPECS["relic/dicers_glove"] = dict(size=16, outline=False, art=[
"......1.1.......",
".....1e1e11.....",
"....1ecbdbe11...",
"....1ecbdbdbe1..",
"....1ecbdbdbd1..",
"....1ecdcddec1..",
"....1d2777eddd1.",
"....1d7777edc1..",
"....1d7777ec1...",
"....1d7772d1....",
"....1eddddc1....",
"....1bbbbbb1....",
"....1bbbbbb1....",
".....111111.....",
"................",
"................",
])

# Twin-Faced Coin at 16 px: the seam in Char, not Ink.
SPECS["relic/twin_faced_coin"] = dict(size=16, outline=False, art=[
"................",
".....111111.....",
"...11FFFDDD11...",
"..1FFEEEaDcDD1..",
"..1FEEEEDcccc1..",
".1FEcEEEaDcacD1.",
".1FEcEEEDccacc1.",
".1FEEEEEaDcccc1.",
".1FEEEEEDccccc1.",
".1FcEEcEaDcaac1.",
".1FEccEEDcacca1.",
"..1FEEEEaDccc1..",
"..1FEEEEDcccc1..",
"...11FEEaDc11...",
".....111111.....",
"................",
])

# Choir Tuning Fork at 16 px: the gaps between the tines and arcs are open.
SPECS["relic/choir_tuning_fork"] = dict(size=16, outline=False, art=[
"................",
".....11..11.....",
"..1.17711771.1..",
".1l,,75,,75,,l1.",
".1l,,75,,75,,l1.",
".1l,,75,,75,,l1.",
".1l,,75,,75,,l1.",
".1l,,75,,75,,l1.",
"..1.17677651.1..",
"....17566551....",
".....117511.....",
"......1751......",
"......1751......",
"......1751......",
".......11.......",
"................",
])

# Debtor's Golden Chain at 16 px: open link holes, shackle and keyhole.
SPECS["relic/debtors_golden_chain"] = dict(size=16, outline=False, art=[
"..1111..........",
".1FEEF1.........",
"1Fc11FF1........",
"1E1..1E1........",
"1E1..1E,11......",
"1FF11FEEEF11....",
".1FEEEc,,E161...",
"..111Fc,,E6161..",
".....1E,,61.161.",
".....1FEE6,1,61.",
"......1EEEEEEEE1",
"......1EDD,,DDc1",
"......1EDD,DDDc1",
"......1EDDDDDDc1",
"......1Eccccccc1",
".......11111111.",
])

# Iron Knuckles at 16 px: open finger holes.
SPECS["relic/iron_knuckles"] = dict(size=16, outline=False, art=[
"................",
"................",
"..111111111111..",
".17667766776671.",
"175,,75,,75,,771",
"175,,75,,75,,751",
".17776677667751.",
".17555555555551.",
"..144444444441..",
"...1DDDDDDDD1...",
"...1cccccccc1...",
"....11111111....",
"................",
"................",
"................",
"................",
])

# Drowned Hymnal at 16 px in the master cool blue ramp.
SPECS["relic/drowned_hymnal"] = dict(size=16, outline=False, art=[
"....11111111....",
"..11eeeeeeee1...",
".1hhjjjjjjjje1..",
".1hhjiiiiiiie1..",
".1hhjiiiEiiie1..",
".1kkjiiiEEiie1..",
".1hhjiiiEiEie1..",
".1hhjiiiEiiie1..",
".1hhjiEEiiiie1..",
".1kkjiEEiiiie1..",
".1hhjiiiiiiie1..",
".1hhjiiiiiiie1..",
".1hhjiiiiiiii1..",
"..11111111111...",
"....1l1..1l1....",
".....1....1.....",
])

# Bottomless Flask at 16 px: shadow side lifted, Bone shoulder highlight.
SPECS["relic/bottomless_flask"] = dict(size=16, outline=False, art=[
".....11..11.....",
"....1rq11rq1....",
"...1rq11rq1.....",
"....1rq11q1.....",
".....16611......",
"....116611......",
"...17666451.....",
"..1765555551....",
"..1665555551....",
"..1665545551....",
"..1665444551....",
"..1665646551....",
"..1665565551....",
"...16655451.....",
"....111111......",
"................",
])
