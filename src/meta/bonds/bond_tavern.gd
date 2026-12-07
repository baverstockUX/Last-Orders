class_name BondTavern
extends RefCounted
## The tavern's hooks into bonds and keepsakes, so [TavernView] carries one
## marked line per hook (design/gdd/scorecard/bonds-keepsakes.md):
## [codeblock]
## BondTavern.on_talk(db, profile, flags, id)                 # _talk
## BondTavern.add_services(services, _talking, db, profile, flags)   # _after_talk
## panel = BondTavern.make_panel(kind, db, profile, flags, _talking)  # _open_panel fallback
## if BondTavern.open_shelf(db, profile, _open_panel, _descend): return  # _cellar
## BondTavern.attach_markers(_names, db, profile, flags)       # _build_names
## [/codeblock]

## Service action ids added to the talk menu.
const SERVICE_BONDS: String = "bonds"
const SERVICE_ROUND: String = "bond_round"
const PANEL_SHELF: String = "keepsakes"

static var _round_rng: RandomNumberGenerator = null


## The visit number (the runs_started flag, as [LineSelector] uses).
static func visit(flags: FlagStore) -> int:
	return flags.get_int("runs_started") if flags != null else 0


## The player opened a conversation with [param id]: the first one this
## visit gains talk points. Debug [code]--bond[/code] arguments apply here
## first, once a session.
static func on_talk(db: GameDb, profile: ProfileData, flags: FlagStore, id: String) -> void:
	if db == null or profile == null:
		return
	BondDebug.apply(db, profile)
	BondBook.new(db, profile).on_talk(id, visit(flags))


## Adds the bond services to [param services] (talk menu rows of
## [label, action]): "Buy <name> a round" for a patron with a bond, and the
## Bonds page on Mara's menu.
static func add_services(services: Array, talking: String, db: GameDb, profile: ProfileData, flags: FlagStore) -> void:
	if db == null or profile == null:
		return
	var book := BondBook.new(db, profile)
	if not book.patrons().has(talking):
		return
	var v: int = visit(flags)
	if book.can_buy_round(talking, v):
		services.append([book.text("round_label", {"name": book.patron_name(talking), "cost": book.round_cost()}), SERVICE_ROUND + ":" + talking])
	if talking == "mara":
		services.append([book.text("bond_page_title"), SERVICE_BONDS])


## The bond panels for [param kind] ("bonds", "bond_round:<patron>" or
## "keepsakes"), or null for any other kind (the tavern's own panels). The
## patron rides in the kind because the tavern forgets who it was talking to
## before it opens a panel.
static func make_panel(kind: String, db: GameDb, profile: ProfileData, flags: FlagStore, talking: String = "") -> TavernPanel:
	if kind.begins_with(SERVICE_ROUND + ":"):
		talking = kind.substr(SERVICE_ROUND.length() + 1)
		kind = SERVICE_ROUND
	match kind:
		SERVICE_BONDS:
			return BondPanel.new(db, profile, flags, visit(flags), "")
		SERVICE_ROUND:
			return BondPanel.new(db, profile, flags, visit(flags), talking)
		PANEL_SHELF:
			return KeepsakePanel.new(db, profile)
	return null


## True when the shelf should open at the cellar door: the player owns at
## least one keepsake (before that the door opens as it always has).
static func shelf_wanted(db: GameDb, profile: ProfileData) -> bool:
	if db == null or profile == null:
		return false
	BondDebug.apply(db, profile)
	return not BondBook.new(db, profile).owned().is_empty()


## Opens the shelf through [param open_panel] (the tavern's _open_panel)
## and calls [param descend] once a keepsake is carried. When the shelf is
## already open, carries its current choice instead. Returns false when no
## shelf is wanted (the caller descends as before).
static func open_shelf(db: GameDb, profile: ProfileData, open_panel: Callable, descend: Callable) -> bool:
	if not shelf_wanted(db, profile):
		return false
	# The door asked again while the shelf is up (a second press, or a bot):
	# go down with the keepsake chosen now.
	var host: Object = open_panel.get_object()
	if host is Node:
		for n: Node in (host as Node).find_children("*", "KeepsakePanel", true, false):
			(n as KeepsakePanel).confirm()
			return true
	var panel: Variant = open_panel.call(PANEL_SHELF)
	if not (panel is KeepsakePanel):
		return false
	(panel as KeepsakePanel).carried.connect(func(_id: String) -> void: descend.call_deferred())
	return true


## The patron's answer to a round: the best eligible [code]<patron>_round_*[/code]
## line by the selector's rules (priority, then most conditions), pacing
## ignored; bonds.json [code]round_thanks[/code] when none. Marks it played.
static func round_line(db: GameDb, flags: FlagStore, profile: ProfileData, patron: String) -> String:
	var fallback: String = db.balance_string(BondBook.SECTION, "round_thanks", "Much obliged.")
	if flags == null or profile == null:
		return fallback
	if _round_rng == null:
		_round_rng = RandomNumberGenerator.new()
	var sel := LineSelector.new(db, flags, profile.dialogue_history, _round_rng)
	var prefix: String = patron + "_round_"
	var pool: Array[Dictionary] = []
	for line: Dictionary in sel.eligible(patron):
		if str(line.get("id", "")).begins_with(prefix):
			pool.append(line)
	if pool.is_empty():
		return fallback
	var best: Array[Dictionary] = sel.best(pool)
	var line: Dictionary = best[_round_rng.randi_range(0, best.size() - 1)]
	sel.mark_played(patron, line, false)
	return DialogueRunner.fill_text(str(line.get("text", fallback)), db, flags)


## Adds the tankard pips under each patron's name tag.
static func attach_markers(names: NameTags, db: GameDb, profile: ProfileData, flags: FlagStore) -> void:
	if names == null or db == null or profile == null:
		return
	BondDebug.apply(db, profile)
	var m := BondMarkers.new(names, db, profile, flags)
	m.name = "BondMarkers"
	names.add_child(m)
