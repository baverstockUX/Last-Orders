class_name EventCaption
extends RefCounted
## The caption under the event plate for the focused choice: the check in
## one short line ("+2 Charm · DC 12 Medium · 55%, 80% with Luck") with the
## stat's icon ahead of it, or the plain word when there is no roll. Built
## from an [method EventRunner.option_view] dictionary; pure, so it is unit
## tested without a scene. The page shows [method text] on one line when it
## fits the caption width and [method lines] (check, then odds) when it does
## not, so a lone "Luck)" never wraps onto a line of its own.
## [codeblock]
## caption.text = EventCaption.text(view)
## icon.texture = StatIcons.texture(EventCaption.stat(view))
## [/codeblock]

## Separator between the caption's parts.
const SEP: String = " · "
## Caption of an option that needs no roll.
const CERTAIN: String = "No roll: the outcome is certain."
## Second line when a fight could follow at low HP.
const LOW_HP: String = "You are badly hurt, and this could end in a fight."


## The stat the option checks (&"might", &"finesse", &"wits", &"charm"), or
## &"" when it has no check or is not available.
static func stat(v: Dictionary) -> StringName:
	if not bool(v.get("available", false)) or not bool(v.get("has_check", false)):
		return &""
	return StringName(str(v.get("stat", "")))


## The check part ("+2 Charm, +1 Blessing · DC 12 Medium") and the odds part
## ("55%, 80% with Luck", with Advantage or Disadvantage after it). For an
## option with no check the first part is [constant CERTAIN] (or the reason
## it is not available) and the second is empty.
static func lines(v: Dictionary) -> PackedStringArray:
	if not bool(v.get("available", false)):
		return PackedStringArray([str(v.get("reason", "")), ""])
	if not bool(v.get("has_check", false)):
		return PackedStringArray([CERTAIN, ""])
	var parts: PackedStringArray = []
	for p: Variant in v.get("parts", []):
		if p is Dictionary and (int(p.get("value", 0)) != 0 or parts.is_empty()):
			parts.append("%+d %s" % [int(p.get("value", 0)), str(p.get("label", ""))])
	var check: String = "DC %d %s" % [int(v.get("dc", 0)), str(v.get("dc_name", ""))]
	if not parts.is_empty():
		check = ", ".join(parts) + SEP + check
	var p0: int = roundi(float(v.get("chance", 0.0)) * 100.0)
	var p1: int = roundi(float(v.get("chance_luck", 0.0)) * 100.0)
	var odds: String = "%d%%" % p0
	if p1 > p0:
		odds += ", %d%% with Luck" % p1
	var adv: int = int(v.get("advantage", 0))
	if adv > 0:
		odds += SEP + "Advantage"
	elif adv < 0:
		odds += SEP + "Disadvantage"
	return PackedStringArray([check, odds])


## The caption on one line (the two parts of [method lines] joined).
static func text(v: Dictionary) -> String:
	var l: PackedStringArray = lines(v)
	return l[0] if l[1].is_empty() else l[0] + SEP + l[1]


## True when the option's caption carries the low-HP warning line.
static func warns(v: Dictionary) -> bool:
	return bool(v.get("warn_low_hp", false))
