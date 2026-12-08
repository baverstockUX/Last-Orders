class_name AssistHelpLines
extends RefCounted
## What the Assist tab's two help lines say (screens round 6): the focused
## row's help (Straw) and the standing promise under it (Pewter). With room
## to spare under the rows (100% Text) both read in full. When the rows fill
## the well (150% Text) the two lines share the two rows the help keeps: the
## row's short help on one, the short promise on the other, so "Every win
## still counts in full" is never the line that is dropped (asked in
## screens rounds 3, 4 and 5). Pure over the balance.assist [code]text[/code]
## block, so it is unit tested without the settings screen.
##
## [codeblock]
## var l: Dictionary = AssistHelpLines.lines(cfg["text"], "assist_damage_pct", false, 2, 20)
## help_label.text = l["help"]   # "How hard enemy hits land on you."
## note_label.text = l["note"]   # "Every win still counts in full."
## help_label.custom_minimum_size.y = line_h * int(l["help_rows"])
## [/codeblock]


## The lines for the row [param key] ("" when no row has focus) from the
## [param text] block: "help" (never empty while a promise exists), "note"
## ("" to hide it) and "help_rows" (rows the help keeps: 2, or 1 when the
## note takes the second). [param roomy] is true when the well has spare
## height under the rows. {per} and {cap} in a help line become
## [param per] and [param cap].
static func lines(text: Dictionary, key: String, roomy: bool, per: int, cap: int) -> Dictionary:
	var note_full: String = str(text.get("tab_note", ""))
	var note_short: String = str(text.get("tab_note_short", note_full))
	var full: String = _line(text.get("help", {}), key, per, cap)
	if full.is_empty():
		# No row has focus: the promise is the help line itself.
		return {"help": note_full, "note": "", "help_rows": 2}
	if roomy:
		return {"help": full, "note": "" if full == note_full else note_full, "help_rows": 2}
	var short: String = _line(text.get("help_short", {}), key, per, cap)
	if short.is_empty():
		short = full
	if note_short.is_empty() or short.contains(_core(note_short)):
		# The row's own help already makes the promise (Gentle Nights).
		return {"help": short, "note": "", "help_rows": 2}
	return {"help": short, "note": note_short, "help_rows": 1}


## A copy of [param text] with its promise lines and every help and
## short help line passed through [param translate] (the screen's tr), so
## [method lines] compares the words the player reads.
static func translated(text: Dictionary, translate: Callable) -> Dictionary:
	var out: Dictionary = text.duplicate(true)
	for k: String in ["tab_note", "tab_note_short"]:
		if out.has(k):
			out[k] = str(translate.call(str(out[k])))
	for block: String in ["help", "help_short"]:
		if out.get(block) is Dictionary:
			var d: Dictionary = out[block]
			for k: Variant in d.keys():
				if d[k] is String:
					d[k] = str(translate.call(str(d[k])))
	return out


static func _line(block: Variant, key: String, per: int, cap: int) -> String:
	if key.is_empty() or not (block is Dictionary):
		return ""
	return str((block as Dictionary).get(key, "")).replace("{per}", str(per)).replace("{cap}", str(cap))


# The promise without its full stop, so "counts in full." matches inside a
# longer help line.
static func _core(s: String) -> String:
	return s.strip_edges().trim_suffix(".")
