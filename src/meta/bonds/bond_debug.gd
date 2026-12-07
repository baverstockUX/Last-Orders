class_name BondDebug
extends RefCounted
## Debug arguments of bonds and keepsakes (debug builds only):
## [codeblock]
## -- --bond=ysolde:2             # sets Ysolde's bond to step 2 (repeatable, or ysolde:2,pip:4)
## -- --bond=all:4                # every patron at step 4
## -- --keepsake=ysoldes_bone_die # owns, chooses and carries that keepsake
## [/codeblock]
## The tavern calls [method apply] once when it opens; [Keepsakes] reads
## [method keepsake_arg] at the cellar door.
##
## Tavern screenshot demos ([code]--tavern-shot=<png>[/code]):
## [codeblock]
## --tavern-demo=keepsakes      the Keepsake Shelf at the cellar door
## --tavern-demo=bonds          the Bonds page
## --tavern-demo=bond_scene     a bond scene ([code]--tavern-patron=ysolde --tavern-step=2[/code])
## --tavern-demo=bond_icons     the keepsake and tankard icon sheet
## --tavern-bondset=1           a spread of bonds and keepsakes on the demo profile
## [/codeblock]

static var _applied: bool = false


## The [code]--keepsake[/code] id, or "" (always "" in release builds).
static func keepsake_arg(args: PackedStringArray = OS.get_cmdline_user_args()) -> String:
	if not OS.is_debug_build():
		return ""
	for a: String in args:
		if a.begins_with("--keepsake="):
			return a.substr("--keepsake=".length()).strip_edges()
	return ""


## Parses every [code]--bond[/code] argument into patron to step.
static func bond_args(args: PackedStringArray) -> Dictionary:
	var out: Dictionary = {}
	for a: String in args:
		if not a.begins_with("--bond="):
			continue
		for pair: String in a.substr("--bond=".length()).split(",", false):
			var bits: PackedStringArray = pair.split(":")
			if bits.size() == 2 and bits[1].is_valid_int():
				out[bits[0].strip_edges()] = clampi(bits[1].to_int(), 0, BondRules.MAX_STEP)
	return out


## Applies the arguments to [param profile] (once per session unless
## [param again]): bond steps, then the safety-net keepsakes, then the
## forced keepsake. Returns true when anything was applied.
static func apply(db: GameDb, profile: ProfileData, args: PackedStringArray = OS.get_cmdline_user_args(), again: bool = false) -> bool:
	if (_applied and not again) or not OS.is_debug_build() or db == null or profile == null:
		return false
	_applied = true
	var book := BondBook.new(db, profile)
	var bonds: Dictionary = bond_args(args)
	var changed: bool = false
	for p: String in bonds:
		var targets: Array[String] = book.patrons() if p == "all" else ([p] as Array[String])
		for t: String in targets:
			book.set_step(t, int(bonds[p]))
			book.mark_present(t)
			changed = true
	if changed:
		book.give_missing(func(_id: String) -> bool: return false)
	var k: String = keepsake_arg(args)
	if not k.is_empty():
		book.give(k)
		if book.owns(k):
			book.choose(k)
			changed = true
	return changed


# ---------------------------------------------------------------- screenshot demos

## Demo kinds [method stage] handles.
const DEMOS: PackedStringArray = ["keepsakes", "bonds", "bond_scene", "bond_icons"]

## Steps of the [code]--tavern-bondset[/code] spread.
const DEMO_SPREAD: Dictionary = {"mara": 2, "brenna": 1, "ysolde": 3, "pip": 4, "tobin": 2, "hal": 0}
## Share of the way to the next step each demo patron has come.  # [lane:screens]
const DEMO_PART: Dictionary = {"mara": 0.6, "brenna": 0.35, "ysolde": 0.2, "tobin": 0.8, "hal": 0.3}


## Seeds the tavern's in-memory demo profile [param p] from [param demo]
## (the parsed [code]--tavern-*[/code] arguments) and the [code]--bond[/code]
## and [code]--keepsake[/code] arguments.
static func seed_demo(p: ProfileData, db: GameDb, demo: Dictionary) -> void:
	if p == null or db == null:
		return
	var book := BondBook.new(db, p)
	if demo.has("bondset"):
		for patron: String in DEMO_SPREAD:
			book.set_step(patron, int(DEMO_SPREAD[patron]))
			# [lane:screens] part of the way to the next step, as in play
			var s0: int = int(DEMO_SPREAD[patron])
			if s0 < BondRules.MAX_STEP:
				var gap: int = BondRules.points_for_step(s0 + 1, book.thresholds()) - BondRules.points_for_step(s0, book.thresholds())
				book.add_points(patron, floori(float(gap) * DEMO_PART.get(patron, 0.5)))
		book.give_missing(func(_id: String) -> bool: return false)
		book.choose("ysoldes_bone_die")
	if str(demo.get("demo", "")) == "bond_scene":
		var patron: String = str(demo.get("patron", "ysolde"))
		var step: int = int(demo.get("step", "1"))
		book.set_step(patron, step)
		# Earlier steps' scenes count as seen, so the asked-for step's scene plays
		# (the writers' bond_heard.<patron> counter too, when registered).
		if not db.flag_def("bond_heard.*").is_empty():
			p.set_flag("bond_heard." + patron, step - 1)
		var hist: Dictionary = p.dialogue_history
		for key: String in ["played", "count"]:
			if not (hist.get(key) is Dictionary):
				hist[key] = {}
		for line: Variant in db.speaker(patron).get("lines", []):
			var id: String = str((line as Dictionary).get("id", "")) if line is Dictionary else ""
			for s_seen: int in range(1, step):
				if id.begins_with("%s_bond_%d" % [patron, s_seen]):
					hist["played"][patron + "/" + id] = 0
					hist["count"][patron + "/" + id] = 1
	apply(db, p, OS.get_cmdline_user_args(), true)


## Opens the demo [param what] on the tavern [param view].
static func stage(view: Node, what: String) -> void:
	var at: float = float((view.get("_demo") as Dictionary).get("shot-at", "2.5"))
	var player: Node2D = view.get("_player") as Node2D
	match what:
		"keepsakes":
			if player != null:
				player.position.x = float(view.call("_station_x", "cellar")) - 30.0
			view.call("_open_panel", "keepsakes")
		"bonds":
			if player != null:
				player.position.x = float(view.call("_station_x", "mara")) - 34.0
			view.call("_open_panel", "bonds")
		"bond_scene":
			var patron: String = str((view.get("_demo") as Dictionary).get("patron", "ysolde"))
			if player != null:
				player.position.x = float(view.call("_station_x", patron)) - 34.0
			view.call("_talk", patron)
			var dv: Node = view.get("_view") as Node
			if dv != null:
				view.get_tree().create_timer(maxf(0.1, at - 0.4)).timeout.connect(func() -> void:
					if dv.has_method("is_typing") and bool(dv.call("is_typing")):
						dv.call("complete_line"))
		"bond_icons":
			var layer := CanvasLayer.new()
			layer.layer = 50
			view.add_child(layer)
			layer.add_child(BondIconSheet.new())
