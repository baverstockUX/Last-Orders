class_name ResultsVerdict
extends RefCounted
## Mara's one line on the night, for the run results page: a table of lines
## in [code]balance.ui.results.verdict[/code] chosen by what happened (the
## situation tags) and picked by the run's seed, so the same night always
## gets the same line. Pure: no nodes, no randomness.
##
## The night ([code]night[/code] below) is [code]{"outcome", "nodes", "kills",
## "act", "killer_id", "killer_kind" ("normal", "elite", "boss", "hazard" or
## "unknown"), "new_best" (bool), "tale_completed" (bool)}[/code].
## [codeblock]
## var line: Dictionary = ResultsVerdict.pick(cfg, night, "4F2A9C1E")
## label.text = ResultsVerdict.fill(str(line["text"]), {"killer": "The Rat King"})
## [/codeblock]

## The order entry that stands for the killer's own lines ("killer:<id>").
const KILLER: String = "killer"


## Every situation tag that fits [param night]; [param first_room_nodes] is
## the most rooms walked that still counts as dying in the first room.
static func tags(night: Dictionary, first_room_nodes: int = 1) -> Array[String]:
	var out: Array[String] = []
	var outcome: String = str(night.get("outcome", "death"))
	var best: bool = night.get("new_best", false) == true
	if outcome == "victory":
		if best:
			out.append("victory_best")
		if night.get("tale_completed", false) == true:
			out.append("victory_tale")
		out.append("victory")
		return out
	if outcome == "abandon":
		out.append("abandon")
		return out
	if int(night.get("nodes", 0)) <= first_room_nodes:
		out.append("death_first_room")
	elif int(night.get("kills", 0)) <= 0:
		out.append("death_no_kills")
	var killer: String = str(night.get("killer_id", ""))
	var kind: String = str(night.get("killer_kind", "unknown"))
	if killer != "" and kind != "hazard" and kind != "unknown":
		out.append("%s:%s" % [KILLER, killer])
	# How the killing blow came (the death recap's attack group): a shot or
	# a blast gets its own line, so a ranged death does not echo a melee one
	# (screens round 3).
	var group: String = str(night.get("killer_group", ""))
	if kind != "hazard" and kind != "unknown" and group in ["ranged", "area"]:
		out.append("death_%s" % group)
	match kind:
		"boss":
			out.append("death_boss")
		"elite":
			out.append("death_elite")
		"hazard":
			out.append("death_hazard")
		"unknown":
			out.append("death_unknown")
	if best:
		out.append("death_best")
	var act: int = int(night.get("act", 1))
	if act >= 3:
		out.append("death_act3")
	elif act == 2:
		out.append("death_act2")
	out.append("death")
	return out


## The line for [param night]: [code]{"tag", "index", "text"}[/code] (empty
## text when the table has nothing that fits). The first tag of
## [code]cfg.order[/code] that fits and has lines wins; [param seed_text]
## (the run's seed code) picks among its lines, and decides whether a
## killer's own lines are used ([code]cfg.killer_lines_pct[/code]).
static func pick(cfg: Dictionary, night: Dictionary, seed_text: String) -> Dictionary:
	var lines: Dictionary = cfg.get("lines", {}) if cfg.get("lines") is Dictionary else {}
	var order: Array = cfg.get("order", []) if cfg.get("order") is Array else []
	var fits: Array[String] = tags(night, int(cfg.get("first_room_nodes", 1)))
	var killer_tag: String = "%s:%s" % [KILLER, str(night.get("killer_id", ""))]
	var killer_ok: bool = int(stable_hash(seed_text + "|killer") % 100) < int(cfg.get("killer_lines_pct", 100))
	for o: Variant in order:
		var tag: String = str(o)
		if tag == KILLER:
			if not killer_ok:
				continue
			tag = killer_tag
		if not fits.has(tag):
			continue
		var pool: Array = lines.get(tag, []) if lines.get(tag) is Array else []
		if pool.is_empty():
			continue
		var index: int = int(stable_hash(seed_text + "|" + tag) % pool.size())
		return {"tag": tag, "index": index, "text": str(pool[index])}
	return {"tag": "", "index": -1, "text": ""}


## [param text] with its {placeholders} filled from [param vars].
static func fill(text: String, vars: Dictionary) -> String:
	return text.format(vars)


## A hash of [param text] that is the same on every platform and build
## (FNV-1a, 32 bit): the seeded pick must not move between versions.
static func stable_hash(text: String) -> int:
	var h: int = 2166136261
	for b: int in text.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	return h
