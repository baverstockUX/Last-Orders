class_name ResultsLedger
extends RefCounted
## The words and rows of the run results page, built from a run result
## ([member RunData.last_result]) and the words in
## [code]balance.ui.results.words[/code]. Pure: no nodes, no autoloads.
##
## A row is [code]{"key", "label", "value", "count"}[/code]: [code]value[/code]
## is the final text and [code]count[/code] the number the page counts up to
## (-1 when the value is words and simply appears). Rows whose stat the run
## did not record (natural 20s and 1s, time) are left out.
## [codeblock]
## var page: Dictionary = ResultsLedger.build(result, words, "The Cellars", "", "II")
## for row: Dictionary in page["rows"]:
##     print(row["label"], " ", row["value"])
## [/codeblock]

## Outcomes as the run flow records them.
const OUTCOMES: Array[String] = ["death", "victory", "abandon"]


## The heading, sub heading and rows for [param result]. [param act_name],
## [param tale_name] and [param act_numeral] (the act as the map writes it,
## "II") come from the data.
static func build(result: Dictionary, words: Dictionary, act_name: String, tale_name: String, act_numeral: String) -> Dictionary:
	var outcome: String = outcome_of(result)
	var row_words: Dictionary = _dict(words.get("rows"))
	var row_n: int = int(result.get("row", 0))
	var depth: String = str(words.get("depth" if row_n > 0 else "depth_stairs", "")).format({"act": act_numeral, "row": row_n})
	var rows: Array[Dictionary] = [
		_row("depth", row_words, depth, -1),
		_number("rooms", row_words, result, "nodes"),
		_number("level", row_words, result, "level"),
		_number("kills", row_words, result, "kills"),
		_number("bosses", row_words, result, "bosses"),
		_number("gold", row_words, result, "gold"),
		_row("relics", row_words, "", _list(result.get("relic_ids")).size()),
	]
	for key: String in ["nat20s", "nat1s"]:
		if result.has(key):
			rows.append(_number(key, row_words, result, key))
	var feats: Array = _list(result.get("feats_completed"))
	if not feats.is_empty():
		rows.append(_row("feats", row_words, "", feats.size()))
	if result.has("time_s"):
		rows.append(_row("time", row_words, clock(int(result.get("time_s", 0))), -1))
	if tale_name != "":
		var told: bool = result.get("tale_completed", false) == true
		rows.append(_row("tale", row_words, str(words.get("tale_told", "{tale}")).format({"tale": tale_name}) if told else tale_name, -1))
	return {
		"heading": str(_dict(words.get("heading")).get(outcome, "")),
		"sub": str(_dict(words.get("sub")).get(outcome, "")).format({"act": act_name}),
		"rows": rows,
	}


## The outcome of [param result]: one of [constant OUTCOMES] (death when
## missing or unknown).
static func outcome_of(result: Dictionary) -> String:
	var outcome: String = str(result.get("outcome", "death"))
	return outcome if OUTCOMES.has(outcome) else "death"


## The Embers breakdown line for [param result]: rooms, gold, Mara's tip,
## any bonus (the rest of the total) and the House Stakes bonus
## ([code]result.stakes.bonus_embers[/code], design/gdd/scorecard/house-stakes.md).
## Embers the night pays in all: the run's [code]embers[/code] plus any House
## Stakes prize Embers (credited to the profile on their own, so the page's
## total must add them or it disagrees with its own prize line; screens
## round 2).
static func embers_total(result: Dictionary) -> int:
	return int(result.get("embers", 0)) + prize_embers(result)


## The House Stakes prize Embers in [param result] (0 without a stakes block).
static func prize_embers(result: Dictionary) -> int:
	var block: Variant = result.get("stakes")
	if not (block is Dictionary):
		return 0
	var total: int = 0
	for p: Variant in (block as Dictionary).get("prizes", []):
		if p is Dictionary:
			total += maxi(0, int((p as Dictionary).get("embers", 0)))
	return total


static func embers_parts(result: Dictionary, words: Dictionary) -> String:
	var rooms_e: int = int(result.get("embers_rooms", 0))
	var gold_e: int = int(result.get("embers_gold", 0))
	var tip_e: int = int(result.get("embers_tip", 0))
	var stakes_block: Variant = result.get("stakes")
	var stakes_e: int = maxi(0, int((stakes_block as Dictionary).get("bonus_embers", 0))) if stakes_block is Dictionary else 0
	var bonus_e: int = maxi(0, int(result.get("embers", 0)) - rooms_e - gold_e - tip_e - stakes_e)
	var parts: String = str(words.get("embers_parts", "")).format({"rooms": rooms_e, "gold": gold_e, "tip": tip_e})
	if bonus_e > 0:
		parts += str(words.get("embers_bonus", "")).format({"bonus": bonus_e})
	if stakes_e > 0:
		parts += str(words.get("embers_stakes", "   House Stakes {stakes}")).format({"stakes": stakes_e})
	var prize_e: int = prize_embers(result)
	if prize_e > 0:
		parts += str(words.get("embers_prize", "  Prize +{prize}")).format({"prize": prize_e})
	return parts


## [param parts] (the Embers breakdown, its items joined by [param sep])
## broken into lines no wider than [param width], as [param measure]
## (func(String) -> float) measures them: lines break only between items,
## so no separator is left dangling at a line's end or start (screens
## round 3). One item wider than [param width] keeps a line of its own.
static func wrap_parts(parts: String, sep: String, width: float, measure: Callable) -> String:
	var items: PackedStringArray = parts.split(sep, false)
	var lines: PackedStringArray = []
	var cur: String = ""
	for it: String in items:
		var trial: String = it if cur == "" else cur + sep + it
		if cur != "" and float(measure.call(trial)) > width:
			lines.append(cur)
			cur = it
		else:
			cur = trial
	if cur != "":
		lines.append(cur)
	return "\n".join(lines)


## [param seconds] as minutes and seconds ("7:05"), or hours too past an
## hour ("1:02:09").
static func clock(seconds: int) -> String:
	var s: int = maxi(0, seconds)
	if s >= 3600:
		return "%d:%02d:%02d" % [s / 3600, (s % 3600) / 60, s % 60]
	return "%d:%02d" % [s / 60, s % 60]


## The text a counting row shows at [param share] (0 to 1) of its count-up.
static func counted(row: Dictionary, share: float) -> String:
	var count: int = int(row.get("count", -1))
	if count < 0:
		return str(row.get("value", ""))
	return str(roundi(float(count) * clampf(share, 0.0, 1.0)))


static func _number(key: String, row_words: Dictionary, result: Dictionary, field: String) -> Dictionary:
	return _row(key, row_words, "", maxi(0, int(result.get(field, 0))))


static func _row(key: String, row_words: Dictionary, value: String, count: int) -> Dictionary:
	return {"key": key, "label": str(row_words.get(key, key.capitalize())), "value": str(count) if count >= 0 else value, "count": count}


static func _dict(v: Variant) -> Dictionary:
	return v if v is Dictionary else {}


static func _list(v: Variant) -> Array:
	return v if v is Array else []
