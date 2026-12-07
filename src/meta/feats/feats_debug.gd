class_name FeatsDebug
extends RefCounted
## Debug-build staging for Mara's tab, for evidence captures. Does nothing
## in release builds. User arguments (after [code]--[/code]):
## [codeblock]
## --tavern-demo=feats            open Mara's tab on the tavern's in-memory demo profile
## --feats-fake=<done>,<claimed>  that many feats done and, of those, claimed ("all" for every one)
## --tavern-demo=feats_menu       Mara's talk menu with the tab's line in it
## --feats-claim-at=<s>           claim the first claimable line that many seconds in
## --feats-hold=<0..1>            hold that claim's motion part way (mid-claim capture)
## --feats-focus=<n>              focus the n-th line (from 0) on open
## --feats-toast=<feat id>        in a combat room: show that feat's in-run notice a second in
## --feats-gentle=<n>             the first n feats in slate order count as earned on a Gentle Night
## --text=<pct>                   text size for this session (100, 125, 150)
## --reduce-motion                Reduce motion on the demo profile
## [/codeblock]


## The value of [code]--<name>=<value>[/code], or "" (always "" in release builds).
static func arg(name: String) -> String:
	if not OS.is_debug_build():
		return ""
	var prefix: String = "--%s=" % name
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with(prefix):
			return a.trim_prefix(prefix)
	return ""


## Fills [param profile]'s feats record from [code]--feats-fake[/code] and
## applies [code]--text[/code]. Call on the demo profile only.
static func seed(profile: ProfileData, db: GameDb) -> void:
	var text_pct: String = arg("text")
	if text_pct.is_valid_int():
		Profile.data.set_setting("text_scale_pct", text_pct.to_int())
		AccessibilityApplier.new(load("res://assets/ui/theme.tres") as Theme).apply(Profile.data.effective_settings())
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--reduce-motion"):
		profile.set_setting("reduce_motion", true)
	var spec: String = arg("feats-fake")
	if spec.is_empty():
		return
	apply_fake(FeatBook.from_db(db, profile), spec)
	var gentle: String = arg("feats-gentle")
	if gentle.is_valid_int():
		var ids: Array[String] = FeatBook.from_db(db, profile).ordered()
		profile.feats[GentleNights.FEATS_KEY] = ids.slice(0, clampi(gentle.to_int(), 0, ids.size()))


## Marks feats done and claimed per [param spec] ("6,2": the first six in
## slate order done, the first two of them claimed; "all": every one done
## and claimed) and gives counted feats some progress.
static func apply_fake(book: FeatBook, spec: String) -> void:
	var ids: Array[String] = book.ordered()
	var done: int = ids.size()
	var claimed: int = ids.size()
	if spec != "all":
		var parts: PackedStringArray = spec.split(",")
		done = clampi(parts[0].to_int(), 0, ids.size())
		claimed = clampi(parts[1].to_int() if parts.size() > 1 else 0, 0, done)
	for i: int in ids.size():
		if i < done:
			book.mark_done(ids[i])
			if i < claimed:
				book.mark_claimed(ids[i])
		elif book.target(ids[i]) > 1 and str(book.def(ids[i]).get("type", "")) == FeatBook.TYPE_COUNT:
			book.set_progress(ids[i], int(book.target(ids[i]) * 0.6))


## [code]--feats-toast=<id>[/code]: shows that feat's in-run notice one
## second after [param host] (the room's player) is ready.
static func stage_toast(host: Node) -> void:
	var id: String = arg("feats-toast")
	if id.is_empty() or host == null:
		return
	var book := FeatBook.from_db(GameData.db, Profile.data)
	var line: String = book.text("toast", "{title}", {"title": str(book.def(id).get("title", id))})
	if host.is_inside_tree():
		host.get_tree().create_timer(1.0).timeout.connect(func() -> void: Bus.toast_requested.emit(line))


## The tavern's [code]--tavern-demo=feats[/code] and [code]feats_menu[/code]:
## opens Mara's tab (or her talk menu) on [param view], then applies
## [code]--feats-focus[/code], [code]--feats-claim-at[/code] and
## [code]--feats-hold[/code].
static func stage_tab(view: Node, what: String) -> void:
	if what == "feats_menu":
		view.call(&"_talk", "mara")
		view.call(&"_after_talk")
		return
	var panel: FeatsPanel = view.call(&"_open_panel", "feats") as FeatsPanel
	if panel == null:
		return
	var tree: SceneTree = view.get_tree()
	var focus: String = arg("feats-focus")
	if focus.is_valid_int():
		tree.create_timer(0.3).timeout.connect(func() -> void:
			var ids: Array[String] = panel.row_ids()
			var line: FeatsRow = panel.row(ids[clampi(focus.to_int(), 0, ids.size() - 1)])
			if line != null:
				line.grab_focus())
	var first: Array[String] = panel.book.claimable()
	if first.is_empty():
		return
	if arg("feats-claim-at").is_valid_float():
		tree.create_timer(arg("feats-claim-at").to_float()).timeout.connect(func() -> void: panel.claim(first[0]))
	if arg("feats-hold").is_valid_float():
		tree.create_timer(0.6).timeout.connect(func() -> void: panel.feats_hold_claim(first[0], arg("feats-hold").to_float()))
