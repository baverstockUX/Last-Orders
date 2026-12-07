extends Node
## Debug bench for the boss splash cards (polish plan item 6.4): plays the
## real boss entrance ([RoomMoments], [MomentCards]) for any card on a plain
## wall, so every card can be captured without reaching its boss (a Tale
## boss, the Final Hand) and at any Text size. Debug builds only.
##
## Run: [code]godot --path . res://src/gameplay/rooms/dev/splash_bench.tscn --
## --card=<boss or form id> --shot=<png>[/code]
## Options: --at=<seconds into the entrance, default 1.2>, --side=right,
## --text=125|150, --on=<setting>[,<setting>] (e.g. reduce_motion),
## --caption=<text> (default: the boss line of the Tale that boss speaks in,
## see [constant BOSS_TALES]), --strip=<n> (with --shot:
## n frames from --at, --step seconds apart, saved as <png>_<i>.png).

## Wall colours behind the card, by the boss's act (the act ambience over
## the back wall, sampled from room captures).
const WALLS: Dictionary = {1: Color("#1E1824"), 2: Color("#101E26"), 3: Color("#1E1020")}
## The Tale whose boss_line each boss speaks (data/tales.json keys lines by
## Tale, not by boss): the Tale that fields that boss, so every card on the
## bench carries its own boss's words. A Veteran form speaks as its boss.
const BOSS_TALES: Dictionary = {
	"cellar_warden": "missing_brewer",
	"rat_king": "rat_court",
	"drowned_choirmaster": "drowned_choir",
	"lantern_keeper": "coalhand_lantern",
	"croupiers_champion": "dealers_shadow",
	"croupier": "founders_stake",
}


class StageDef extends RefCounted:
	var id: String = ""
	var form_id: String = ""


class StageBoss extends Node2D:
	var def: StageDef = StageDef.new()


var _args: Dictionary = {}
var _moments: RoomMoments


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	for a: String in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	# Tales carry effects: without the registry the loader drops those Tales
	# (and their boss lines) as invalid.
	Composition.register_effects(GameData.effects)
	GameData.load_all()
	var db: GameDb = GameData.db
	var defaults: Variant = db.balance_value("settings", "defaults", {})
	Profile.data.setting_defaults = defaults if defaults is Dictionary else {}
	if _args.has("text"):
		Profile.data.set_setting("text_scale_pct", int(_args["text"]))
	if _args.has("on"):
		for key: String in str(_args["on"]).split(",", false):
			Profile.data.set_setting(key, true)
	AccessibilityApplier.new(preload("res://assets/ui/theme.tres")).apply(Profile.data.effective_settings())
	get_tree().create_timer(30.0, true, false, true).timeout.connect(get_tree().quit)
	_stage.call_deferred(db)


## The entrance line [param boss_id] speaks on the bench: the boss_line of
## its Tale in [constant BOSS_TALES], or "" when it has none.
static func boss_line(db: GameDb, boss_id: String) -> String:
	var tale_id: String = str(BOSS_TALES.get(boss_id, ""))
	if tale_id == "" or not db.has_entry(&"tales", tale_id):
		return ""
	return str(db.tale(tale_id).get("boss_line", ""))


func _stage(db: GameDb) -> void:
	var card: String = str(_args.get("card", "cellar_warden"))
	var boss_id: String = card
	var form_id: String = ""
	var forms: Variant = db.balance_value("veteran", "boss_forms", {})
	if forms is Dictionary:
		for b: Variant in (forms as Dictionary).keys():
			var list: Variant = forms[b]
			if list is Array:
				for f: Variant in list:
					if f is Dictionary and str(f.get("id", "")) == card:
						boss_id = str(b)
						form_id = card
	var entry: Dictionary = db.enemy(boss_id) if db.has_entry(&"enemies", boss_id) else {}
	if form_id != "":
		entry = VeteranMods.apply(db, entry, {"boss_form": form_id})
	var title: String = str(entry.get("display_name", entry.get("name", card)))
	var caption: String = str(_args.get("caption", boss_line(db, boss_id)))
	var wall := ColorRect.new()
	wall.color = WALLS.get(int(entry.get("act", 1)), WALLS[1])
	wall.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(wall)
	var world := Node2D.new()
	add_child(world)
	var boss := StageBoss.new()
	boss.def.id = boss_id
	boss.def.form_id = form_id
	boss.position = Vector2(-200 if str(_args.get("side", "left")) == "right" else 200, 0)
	world.add_child(boss)
	_moments = RoomMoments.new()
	add_child(_moments)
	_moments.setup(db.balance_value("rooms", "moments", {}), MomentPlan.access(Profile.data.effective_settings(), 1.0),
		null, world, null, Callable(), Callable())
	_moments.play_boss_entrance(boss, title, caption)
	if not _args.has("shot"):
		return
	var path: String = str(_args["shot"])
	var n: int = int(_args.get("strip", "1"))
	await get_tree().create_timer(float(_args.get("at", "1.2"))).timeout
	for i: int in n:
		await RenderingServer.frame_post_draw
		var img: Image = get_viewport().get_texture().get_image()
		img.save_png(path if n == 1 else "%s_%d.png" % [path.trim_suffix(".png"), i])
		if i < n - 1:
			await get_tree().create_timer(float(_args.get("step", "0.05"))).timeout
	print("SplashBench: %s (%s) -> %s" % [card, title, path])
	get_tree().quit()
