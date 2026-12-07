class_name UpgradesDebug
extends RefCounted
## Debug-build staging for "Fix up the place", for evidence captures. Does
## nothing in release builds. User arguments (after [code]--[/code]; each
## also works with a [code]--tavern-[/code] prefix):
## [codeblock]
## --tavern-demo=upgrades           open the list at Mara's elbow
## --tavern-demo=upgrades_room      the room only; --upgrades-at=<x> puts the hero (and camera) there
## --tavern-demo=upgrades_buy       pay for --upgrades-buy=<id> and play its moment
## --tavern-demo=trophies           the trophy ceremony for the faked kills
## --upgrades-fake=<ids|all|half>   those jobs done (comma separated ids; half: the first half)
## --trophies-fake=<boss ids|all>   those bosses felled; <id>+veteran: a Veteran form of it too
## --upgrades-focus=<id>            focus that job when the list opens
## --upgrades-stretch=<s>           the cat mid-stretch, that many seconds in
## [/codeblock]


## The value of [code]--<name>=<value>[/code] or [code]--tavern-<name>=<value>[/code], or "".
static func arg(name: String) -> String:
	if not OS.is_debug_build():
		return ""
	for a: String in OS.get_cmdline_user_args():
		for prefix: String in ["--%s=" % name, "--tavern-%s=" % name]:
			if a.begins_with(prefix):
				return a.trim_prefix(prefix)
	return ""


## Fills [param profile]'s tavern_upgrades block and Ledger kills from the
## arguments. [param seen] marks the faked trophies as already shown (the
## room demos); false leaves them waiting for their ceremony.
static func seed(profile: ProfileData, db: GameDb, seen: bool) -> void:
	var list := TavernUpgrades.from_db(db, profile)
	apply_fake(list, arg("upgrades-fake"))
	var kills: String = arg("trophies-fake")
	if kills.is_empty():
		return
	var log := LedgerLog.of(profile)
	var trophies := TavernTrophies.from_db(db, profile)
	fake_kills(log, trophies, TavernTrophies.forms_from(db), kills)
	if seen:
		trophies.mark_all_seen()


## Grants the jobs [param spec] names: "all", "half" (the first half in list
## order) or comma separated ids.
static func apply_fake(list: TavernUpgrades, spec: String) -> void:
	if spec.is_empty():
		return
	var ids: Array[String] = list.ordered()
	var pick: Array[String] = []
	match spec:
		"all":
			pick = ids
		"half":
			pick = ids.slice(0, int(ceil(ids.size() / 2.0)))
		_:
			for id: String in spec.split(","):
				pick.append(id.strip_edges())
	for id: String in pick:
		list.grant(id)


## Records the kills [param spec] names ("all", or comma separated boss ids,
## "<id>+veteran" for its first Veteran form too) into [param log].
static func fake_kills(log: LedgerLog, trophies: TavernTrophies, forms: Dictionary, spec: String) -> void:
	var marks: Array[String] = []
	if spec == "all":
		for boss: String in trophies.bosses():
			marks.append(boss)
	else:
		for m: String in spec.split(","):
			marks.append(m.strip_edges())
	for mark: String in marks:
		var boss: String = trophies.boss_of(mark)
		log.record_felled(boss, true)
		var vet_forms: Array = forms.get(boss, [])
		if trophies.is_veteran_mark(mark) and not vet_forms.is_empty():
			log.record_felled(str(vet_forms[0]), true)
