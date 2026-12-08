class_name ChamberCopy
extends RefCounted
## The words of the run map's side card (run-map.md "Presentation"): the
## title, flavour line and rewards line of a chamber. Reward numbers come from
## the balance data on use (room XP from balance.progression scaled per act,
## the Hearth rest from balance.economy), so the card never disagrees with
## the game; everything else is a word with its pip ([MapArt] reward icons).
##
## Usage:
## [codeblock]
## var tokens: Array[Dictionary] = ChamberCopy.rewards(&"fight", 2, GameData.db)
## # [{"icon": &"xp", "text": "+18 XP"}, {"icon": &"gold", "text": "Purse"}, ...]
## [/codeblock]

## The non-breaking space that keeps a count with its noun.  # [lane:screens]
const NBSP: String = "\u00a0"


## Display name of [param type] (MapIcons.NAMES, or the capitalised id).
static func title(type: StringName) -> String:
	return str(MapIcons.NAMES.get(type, String(type).capitalize()))


## The flavour line of [param type] ("" for an unknown type).
static func flavour(type: StringName) -> String:
	return str(ChamberArt.FLAVOUR.get(type, ""))


## The rewards of [param type] in [param act] as tokens {"icon": StringName,
## "text": String}, read from [param db] (null gives word-only tokens).
static func rewards(type: StringName, act: int, db: GameDb) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	match type:
		&"fight":
			out.append(_xp(db, "room_clear_xp", act))
			out.append(_t(&"gold", "Purse"))
			out.append(_t(&"embers", "Embers"))
		&"elite":
			out.append(_xp(db, "elite_clear_xp", act))
			out.append(_t(&"relic", "Relic"))
			out.append(_t(&"embers", "Embers"))
		&"event":
			out.append(_t(&"check", "Checks"))
			out.append(_t(&"loot", "Fortune varies"))
		&"merchant":
			out.append(_t(&"wares", "Relics, scrolls"))
			out.append(_t(&"gold", "Spend gold"))
		&"hearth":
			var pct: int = roundi(100.0 * (db.balance_float("economy", "hearth.rest_pct", 0.3) if db != null else 0.3))
			out.append(_t(&"rest", "Heal %d%%" % pct))
			out.append(_t(&"wares", "or temper"))
		&"treasure":
			out.append(_t(&"gold", "Gold"))
			out.append(_t(&"loot", "Maybe more"))
		&"boss":
			out.append(_t(&"relic", "Boss relic"))
			out.append(_t(&"embers", "Embers"))
		&"final":
			out.append(_t(&"check", "The last hand"))
	return out


static func _xp(db: GameDb, key: String, act: int) -> Dictionary:
	if db == null:
		return _t(&"xp", "XP")
	return _t(&"xp", "+%d XP" % Progression.new(db).source_xp(key, act))


static func _t(icon: StringName, text: String) -> Dictionary:
	return {"icon": icon, "text": text}


## The card line for a lane chamber (design/gdd/scorecard/map-routes.md):
## what the whole lane pays, from [method RouteLanes.summary] [param sum] and
## the wording in [param copy] (balance.progression.map.lanes.copy). "" when
## [param lane] is not a lane or the summary is empty.
## A count stays on the line of its noun ("2 elites", "88 gold" are joined
## by a non-breaking space; screens round 4: "2" was left alone at a line
## end at 150% Text).  # [lane:screens]
static func lane_line(lane: StringName, sum: Dictionary, copy: Dictionary) -> String:
	if sum.is_empty():
		return ""
	if lane == RouteLanes.GREEDY:
		var n: int = int(sum.get("elites", 0))
		var elites: String = str(copy.get("elite_one", "1 elite")) if n == 1 else str(copy.get("elite_many", "{n} elites")).replace("{n}", str(n))
		var greedy: String = str(copy.get("greedy", "")).replace("{gold} ", "{gold}" + NBSP)
		return greedy.replace("{elites}", elites.replace(" ", NBSP)).replace("{gold}", str(int(sum.get("purse", 0))))
	if lane == RouteLanes.SAFE:
		var rest: String = str(copy.get("rest_both", "")) if int(sum.get("hearth", 0)) > 0 else str(copy.get("rest_merchant", ""))
		return str(copy.get("safe", "")).replace("{rest}", rest)
	return ""


## [param tokens] (from [method rewards]) with the chamber's purse: the
## "Purse" word becomes the amount, or a gold token is added in front.
static func with_purse(tokens: Array[Dictionary], purse: int, copy: Dictionary) -> Array[Dictionary]:
	if purse <= 0:
		return tokens
	var text: String = str(copy.get("purse_token", "+{gold} gold")).replace("{gold}", str(purse))
	var out: Array[Dictionary] = tokens.duplicate(true)
	for t: Dictionary in out:
		if t["icon"] == &"gold":
			t["text"] = text
			return out
	out.push_front(_t(&"gold", text))
	return out
