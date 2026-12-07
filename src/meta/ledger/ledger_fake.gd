class_name LedgerFake
extends RefCounted
## Representative fake history for the tavern Ledger (debug captures and
## tests only; design/gdd/ledger.md, Debug). Deterministic: built from list
## positions, never from a random stream. Nothing here touches the save.
##
## Usage:
## [codeblock]
## var log := LedgerLog.new({}, 20)
## LedgerFake.fill(log, catalogue)
## [/codeblock]

## Nights written by [method fill].
const NIGHTS: int = 23


## Fills [param log] with a mid-game history drawn from [param cat]'s lists:
## most foes met (later ones not), about two relics in three found, most
## Tales told, [constant NIGHTS] nights and matching tallies.
static func fill(log: LedgerLog, cat: LedgerCatalogue) -> void:
	var foes: Array[Dictionary] = cat.foes()
	for i: int in foes.size():
		# The last few stay unmet, and every seventh is a gap in the middle.
		if i >= foes.size() - 4 or i % 7 == 5:
			continue
		var id: String = str(foes[i]["id"])
		var big: bool = str(foes[i]["tier"]) in ["boss", "form"]
		var met: int = 1 + (i * 5 + 3) % (5 if big else 14)
		for k: int in met:
			log.record_met(id)
		var felled: int = maxi(met - 2, 0) if big else (met * (3 + i % 4)) / 2
		for k: int in felled:
			log.record_felled(id, big)
	var relics: Array[Dictionary] = cat.relics()
	var found: Array[String] = []
	for i: int in relics.size():
		if i % 3 != 2:
			log.record_relic(str(relics[i]["id"]))
			found.append(str(relics[i]["id"]))
	var tales: Array[Dictionary] = cat.tales()
	var weapons: Array[String] = ["shortsword", "spear", "spear", "warhammer", "spear", "twin_daggers"]
	var killers: Array[String] = ["cellar_grunt", "eel_lurker", "cellar_warden", "eel_lurker", "rat_swarm", "siren_matron", "eel_lurker"]
	for n: int in NIGHTS:
		var won: bool = n == 14 or n == 21
		var walked: bool = n == 9
		var act: int = 3 if won else 1 + (n * 2 + 1) % 3
		var relic_ids: Array = []
		for k: int in mini(1 + n % 4, found.size()):
			relic_ids.append(found[(n * 3 + k * 5) % found.size()])
		log.record_night({
			"class": "hedge_witch" if n > 15 and n % 2 == 0 else "newcomer",
			"tale": str(tales[(n * 5) % maxi(tales.size() - 2, 1)]["id"]) if not tales.is_empty() else "",
			"tale_completed": n % 4 == 2,
			"act": act, "row": 9 if won else 1 + (n * 5) % 8,
			"outcome": LedgerLog.OUTCOME_VICTORY if won else (LedgerLog.OUTCOME_ABANDON if walked else LedgerLog.OUTCOME_DEATH),
			"killer": "" if (won or walked) else killers[n % killers.size()],
			"weapon": "oak_staff" if n > 15 and n % 2 == 0 else weapons[n % weapons.size()],
			"level": 2 + act * 2 + n % 3, "kills": 9 + act * 14 + n % 11, "embers": 12 + act * 11 + n % 9,
			"gold": 60 + act * 85 + n * 3, "relics": relic_ids,
		})
	for k: int in 37:
		log.record_roll(LedgerLog.NATURAL_HIGH)
	for k: int in 29:
		log.record_roll(LedgerLog.NATURAL_LOW)
