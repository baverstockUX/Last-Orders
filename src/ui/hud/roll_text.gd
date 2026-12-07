class_name RollText
extends RefCounted
## Turns a [RollResult] into the words the player reads (d20-resolution.md
## R10, hud-and-menus.md rule 4). Static and pure; unit-tested.
##
## Every non-zero modifier is listed by its source name and the listed values
## always add up to the shown total (d20 AC 11): any part of
## [member RollResult.modifier] not named in [member RollResult.modifier_parts]
## is listed as one extra line.
## [codeblock]
## RollText.equation(result)  # "14 + Charm 2 + Old Hand 1 = 17"
## [/codeblock]

const STAT_NAMES: Dictionary[StringName, String] = {
	&"might": "Might", &"finesse": "Finesse", &"wits": "Wits", &"charm": "Charm",
}


## Display name of a stat id ("Charm"), or "" for none.
static func stat_name(stat: StringName) -> String:
	return STAT_NAMES.get(stat, String(stat).capitalize())


## The modifier lines in display order: [{"label": "Charm", "value": 2}].
## Zero values are dropped; an unexplained remainder is added as "Other"
## (or "Row limit" on a Fortune Roll, where the row is clamped).
static func lines(r: RollResult) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var listed: int = 0
	for part: Dictionary in r.modifier_parts:
		var v: int = int(part.get("value", 0))
		if v == 0:
			continue
		out.append({"label": str(part.get("label", "")), "value": v})
		listed += v
	var rest: int = r.modifier - listed
	if rest != 0:
		out.append({"label": "Row limit" if r.kind == &"fortune" else "Other", "value": rest})
	return out


## One modifier line as a tag: "+2 Charm".
static func tag(line: Dictionary) -> String:
	return "%s %s" % [UiFormat.signed(int(line.get("value", 0))), str(line.get("label", ""))]


## The full sum: "14 + Charm 2 + Old Hand 1 = 17", or "14 - Wits 1 = 13".
## With no modifiers: "14".
static func equation(r: RollResult) -> String:
	var ls: Array[Dictionary] = lines(r)
	if ls.is_empty():
		return str(r.natural)
	var text: String = str(r.natural)
	for line: Dictionary in ls:
		var v: int = int(line["value"])
		text += " %s %s %d" % ["+" if v >= 0 else "-", line["label"], absi(v)]
	return text + " = %d" % r.total()


## The target line: "DC 16 (Hard)" for checks and saves, "Row 14" for the
## Fortune Roll, "" for attacks.
static func target(r: RollResult, tiers: Array) -> String:
	match r.kind:
		&"fortune":
			return "Row %d" % r.total()
		&"attack":
			return ""
	return UiFormat.dc_label(r.dc, tiers)


## "SUCCESS" or "FAILURE" (a Fortune Roll reads "FATE").
static func verdict(r: RollResult) -> String:
	if r.kind == &"fortune":
		return "FATE"
	return "SUCCESS" if r.success else "FAILURE"


## "NATURAL 20", "NATURAL 1" or "" (shown whatever the modifiers).
static func natural_tag(r: RollResult) -> String:
	if r.natural == 20:
		return "NATURAL 20"
	if r.natural == 1:
		return "NATURAL 1"
	return ""


## Floating attack text: "NAT 20! CRIT", "CRIT (18)", "GLANCE" (a fumble
## that lands as a glancing blow under [param d20_cfg], the d20 balance
## section), "FUMBLE", or "" for a plain hit. With [param show_all] a plain
## hit shows its natural ("12").
static func attack_popup(r: RollResult, show_all: bool = false, d20_cfg: Dictionary = {}) -> String:
	if r.is_crit:
		return "NAT 20! CRIT" if r.natural == 20 else "CRIT (%d)" % r.natural
	if FumbleRules.is_glance(r, d20_cfg):
		return "GLANCE"
	if r.is_fumble:
		return "FUMBLE"
	return str(r.natural) if show_all else ""


## The real-time save card: "SAVE 13 + Wits 2 = 15 vs 12: SAVED" or "FAILED".
static func save_card(r: RollResult) -> String:
	var sum: String = equation(r)
	if lines(r).is_empty():
		sum = str(r.total())
	return "SAVE %s vs %d: %s" % [sum, r.dc, "SAVED" if r.success else "FAILED"]


## What a save was rolled against, if the caller said so: the emitter
## sets [code]result.set_meta(&"against", "Spike Pit")[/code] before it
## presents the roll (RollResult has no field for it). "" when unknown.
static func save_against(r: RollResult) -> String:
	return str(r.get_meta(&"against", "")) if r.has_meta(&"against") else ""


## The save card's parts, for the HUD to lay out (hud-and-menus.md rule 4;
## art bible 7: every modifier as a tag with its stat icon and a signed
## value):
## {"header": "Save vs Spike Pit" (or "Wits save" when the source is not
## known), "natural": "6", "tags": [{"text": "+2", "stat": &"wits"}, ...]
## (stat &"" for a non-stat source, whose text then carries its name,
## "+1 Old Hand"), "sum": "= 8 vs DC 12" ("vs DC 12" with no modifiers),
## "verdict": "SAVED" or "FAILED"}.
## The tags add up to the total like [method equation].
static func save_parts(r: RollResult) -> Dictionary:
	var against: String = save_against(r)
	var header: String = "Save vs %s" % against if against != "" else "%s save" % stat_name(r.stat)
	var tags: Array[Dictionary] = []
	for line: Dictionary in lines(r):
		var label: String = str(line["label"])
		var stat: StringName = stat_id(label)
		var signed: String = UiFormat.signed(int(line["value"]))
		tags.append({"text": signed if stat != &"" else "%s %s" % [signed, label], "stat": stat})
	# With no modifiers the natural is the total: no "6 = 6".
	var sum: String = ("= %d vs DC %d" % [r.total(), r.dc]) if not tags.is_empty() else ("vs DC %d" % r.dc)
	return {"header": header, "natural": str(r.natural), "tags": tags,
		"sum": sum, "verdict": "SAVED" if r.success else "FAILED"}


## The stat id whose display name is [param label] ("Wits" gives &"wits"),
## or &"" when the label is not a stat.
static func stat_id(label: String) -> StringName:
	for id: StringName in STAT_NAMES:
		if STAT_NAMES[id] == label:
			return id
	return &""


## The Luck reroll offer: "Spend Luck (2 left)".
static func luck_offer(luck: int) -> String:
	return "Spend Luck (%d left)" % luck
