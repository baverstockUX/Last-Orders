class_name ResultsBests
extends RefCounted
## The player's best nights, for the "New best" marks on the run results
## page. Pure: works on plain dictionaries, the caller stores the block in
## [member ProfileData.bests].
##
## The block: [code]{"best": {key: int}, "nights": int, "last_run_id": int,
## "last_marks": [key]}[/code]. Keys: depth (act and row as one score),
## rooms, level, kills, gold, embers. An abandoned night is not recorded and
## earns no mark. A night is settled once: asking again for the same run id
## returns the same marks and leaves the block alone.
## [codeblock]
## var out: Dictionary = ResultsBests.settle(Profile.data.bests, result, keys, 1)
## Profile.data.bests = out["bests"]
## var marks: Array[String] = out["marks"]      # ["depth", "kills"]
## [/codeblock]

## Every stat that can hold a best, in ledger order.
const KEYS: Array[String] = ["depth", "rooms", "level", "kills", "gold", "embers"]
## Rows per act in [method depth_score]: an act always outranks any row.
const ACT_WEIGHT: int = 100


## Act and row as one comparable depth.
static func depth_score(act: int, row: int) -> int:
	return maxi(0, act) * ACT_WEIGHT + clampi(row, 0, ACT_WEIGHT - 1)


## The comparable numbers of [param result], by key of [constant KEYS].
static func values(result: Dictionary) -> Dictionary:
	return {
		"depth": depth_score(int(result.get("act", 1)), int(result.get("row", 0))),
		"rooms": int(result.get("nodes", 0)),
		"level": int(result.get("level", 0)),
		"kills": int(result.get("kills", 0)),
		"gold": int(result.get("gold", 0)),
		"embers": int(result.get("embers", 0)),
	}


## True when [param result] is a night that counts (not abandoned).
static func counts(result: Dictionary) -> bool:
	return str(result.get("outcome", "death")) != "abandon"


## The keys (of [param keys], in that order) where [param result] beats
## [param bests]. Nothing is marked until [param min_nights] nights are on
## record (the first night beats nothing), for an abandoned night, or for a
## value of 0.
static func marks(bests: Dictionary, result: Dictionary, keys: Array = KEYS, min_nights: int = 1) -> Array[String]:
	var out: Array[String] = []
	if not counts(result) or int(bests.get("nights", 0)) < maxi(1, min_nights):
		return out
	var best: Dictionary = _dict(bests.get("best"))
	var now: Dictionary = values(result)
	for k: Variant in keys:
		var key: String = str(k)
		if now.has(key) and int(now[key]) > 0 and int(now[key]) > int(best.get(key, 0)):
			out.append(key)
	return out


## [param bests] with [param result] folded in (a new dictionary): each best
## raised, one more night counted. An abandoned night changes nothing.
static func record(bests: Dictionary, result: Dictionary) -> Dictionary:
	var out: Dictionary = bests.duplicate(true)
	if not counts(result):
		return out
	var best: Dictionary = _dict(out.get("best")).duplicate()
	var now: Dictionary = values(result)
	for key: String in KEYS:
		best[key] = maxi(int(best.get(key, 0)), int(now[key]))
	out["best"] = best
	out["nights"] = int(out.get("nights", 0)) + 1
	return out


## Marks for [param result] and the block to store afterwards:
## [code]{"bests": Dictionary, "marks": Array[String], "changed": bool}[/code].
## A run id already settled returns its remembered marks unchanged.
static func settle(bests: Dictionary, result: Dictionary, keys: Array = KEYS, min_nights: int = 1) -> Dictionary:
	var run_id: int = int(result.get("run_id", 0))
	if run_id > 0 and int(bests.get("last_run_id", 0)) == run_id:
		var kept: Array[String] = []
		for k: Variant in (bests.get("last_marks", []) as Array if bests.get("last_marks") is Array else []):
			kept.append(str(k))
		return {"bests": bests, "marks": kept, "changed": false}
	if not counts(result):
		var none: Array[String] = []
		return {"bests": bests, "marks": none, "changed": false}
	var found: Array[String] = marks(bests, result, keys, min_nights)
	var out: Dictionary = record(bests, result)
	out["last_run_id"] = run_id
	out["last_marks"] = Array(found)
	return {"bests": out, "marks": found, "changed": true}


static func _dict(v: Variant) -> Dictionary:
	return v if v is Dictionary else {}
