extends Node
## Debug bench for the builds lane's evidence (production/qa/evidence/scorecard/builds/):
## the level-up perk offer and the elite spoils with their family tags and
## cost lines, the icon sheet of the build relics and family emblems, and
## the HUD build badge in a real combat room with its set-bonus flourish.
## Not routed and not shipped: run it directly, debug builds only.
## [codeblock]
## godot --path . res://src/run/build/dev/builds_bench.tscn -- --mode=levelup --shots=/tmp/b
## [/codeblock]
## Modes: levelup (a perk shortlist for a Bruiser-leaning run), spoils (an
## elite's three relics), icons (the build relics at card and HUD size and
## the six emblems), hud (a combat room: a Gambler badge, then a relic that
## switches on Gambler 3), signature (build-progression.md A1: a combat room
## with 4 items of --family=<id>, then the fifth switches on its Signature:
## badge, gem pip, card and sting; then the Gambler arc and OVERKILL drawn
## between the room's enemies). Options: --perks=<id,id,id>, --relics=<id,id,id>
## (the cards offered), --text=125|150, --shots=<dir>, --name=<prefix>.

const BUILD_RELICS: Array[String] = ["brawlers_tankard", "loose_cobble", "quake_gauntlet", "blood_ink_quill",
	"gilded_tooth", "apprentices_slip", "iron_kettle_helm", "counting_board", "hollow_hourglass",
	"moneylenders_scale", "wardens_buckler", "berserkers_knot"]

var _args: Dictionary = {}


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	for a: String in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
		_args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Composition.register_effects(GameData.effects)
	GameData.load_all()
	var defaults: Variant = GameData.db.balance_value("settings", "defaults", {})
	Profile.data.setting_defaults = defaults if defaults is Dictionary else {}
	SceneRouter.fade_s = 0.0
	if _args.has("text"):
		Profile.data.set_setting("text_scale_pct", int(_args["text"]))
	AccessibilityApplier.new(preload("res://assets/ui/theme.tres")).apply(Profile.data.effective_settings())
	get_tree().create_timer(30.0, true, false, true).timeout.connect(get_tree().quit)
	match str(_args.get("mode", "levelup")):
		"levelup", "spoils":
			_cards.call_deferred(str(_args.get("mode", "levelup")))
		"icons":
			_icons.call_deferred()
		"hud":
			_hud.call_deferred()
		"signature":
			_signature.call_deferred()


func _run(relics: Array, perks: Array) -> RunData:
	var run := RunData.new()
	run.run_id = 9
	run.run_seed = 20261207
	run.status = RunData.STATUS_ACTIVE
	run.act = 1
	run.row = 4
	run.level = 4
	run.hp = 110
	run.max_hp = 110
	run.gold = 64
	run.weapon_id = "shortsword"
	for id: Variant in relics:
		run.relics.append({"id": str(id), "state": {"picked": true}})
	for id: Variant in perks:
		run.perk_ids.append(str(id))
	if _args.has("keepsake"):  # [lane:icons] carry a keepsake for the HUD locket shot
		run.run_flags["keepsake"] = {"id": str(_args["keepsake"]), "rank": 1}
	return run


func _backdrop() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	var bg := ColorRect.new()
	bg.color = UiPalette.UMBRA
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(bg)


func _cards(mode: String) -> void:
	_backdrop()
	# The shell's key hint strip, as on the map (screens round 3: the cards
	# show "Choose" and "Take").  # [lane:screens]
	UiShell.install(SceneRouter)
	var db: GameDb = GameData.db
	var run: RunData = _run(["chipped_whetstone", "iron_knuckles"], ["keen_edge"])
	var choice: Dictionary
	if mode == "levelup":
		var ids: Array = str(_args.get("perks", "iron_constitution,deep_reserves,eagle_eye")).split(",")
		choice = {"kind": "perk", "level": 4, "options": ids}
	else:
		var ids: Array = str(_args.get("relics", "quake_gauntlet,blood_ink_quill,counting_board")).split(",")
		choice = {"kind": "boss_relic", "options": ids, "skip_gold": 25}
	var panel: LevelUpPanel = (load("res://src/run/progression/level_up_panel.tscn") as PackedScene).instantiate()
	add_child(panel)
	panel.open(choice, db, run)
	await get_tree().create_timer(1.4).timeout
	_shot(mode)
	get_tree().quit()


func _icons() -> void:
	_backdrop()
	var db: GameDb = GameData.db
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.theme = preload("res://assets/ui/theme.tres")
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	for i: int in BUILD_RELICS.size():
		var id: String = BUILD_RELICS[i]
		var at := Vector2(14 + (i % 4) * 156, 8 + (i / 4) * 74)
		var big := TextureRect.new()
		big.texture = IconLibrary.texture(&"relic", id)
		big.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		big.size = Vector2(48, 48)
		big.position = at
		root.add_child(big)
		var small := TextureRect.new()
		small.texture = IconLibrary.texture(&"relic", id, IconLibrary.SIZE_HUD)
		small.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		small.position = at + Vector2(56, 16)
		root.add_child(small)
		var l := Label.new()
		l.theme_type_variation = &"LabelHud"
		l.text = str(db.relic(id).get("name", id))
		l.position = at + Vector2(0, 52)
		l.add_theme_color_override(&"font_color", BuildIdentity.colour(db, BuildIdentity.family_of(db.relic(id))))
		root.add_child(l)
	var fams: Array[String] = BuildIdentity.family_ids(db)
	for i: int in fams.size():
		var f: String = fams[i]
		var at := Vector2(14 + i * 104, 240)
		var em := TextureRect.new()
		em.texture = BuildBadge.emblem_texture(str(BuildIdentity.family(db, f)["emblem"]), BuildIdentity.colour(db, f))
		em.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		em.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		em.size = Vector2(48, 48)  # [lane:icons] 16 px emblem at 3x
		em.position = at + Vector2(0, -10)
		root.add_child(em)
		var em1 := TextureRect.new()
		em1.texture = em.texture
		em1.position = at + Vector2(54, -6)
		root.add_child(em1)
		var em2 := TextureRect.new()  # [lane:icons] the hand-drawn 12 px emblem
		em2.texture = BuildBadge.emblem_texture(str(BuildIdentity.family(db, f)["emblem"]), BuildIdentity.colour(db, f), 12)
		em2.position = at + Vector2(56, 14)
		root.add_child(em2)
		var l := Label.new()
		l.theme_type_variation = &"LabelHud"
		l.text = str(BuildIdentity.family(db, f)["name"])
		l.position = at + Vector2(0, 40)
		l.add_theme_color_override(&"font_color", BuildIdentity.colour(db, f))
		root.add_child(l)
	await get_tree().create_timer(0.5).timeout
	_shot("icons")
	get_tree().quit()


func _hud() -> void:
	var run: RunData = _run(["gamblers_thumb_ring", "tavern_tankard"], ["lucky_charm"])
	if _args.has("hud-relics"):  # [lane:icons] e.g. a Fumbler badge for the emblem shot
		run = _run(Array(str(_args["hud-relics"]).split(",")), [])
	run.node_state = {"kind": "fight", "act": 1, "row": run.row}
	var onboarding: Variant = Profile.data.onboarding.get("cast")
	if not (onboarding is Dictionary):
		Profile.data.onboarding["cast"] = {}
	RunState.begin(run)
	var tree: SceneTree = get_tree()
	tree.root.remove_child(self)
	SceneRouter.add_overlay(self)
	tree.current_scene = null
	SceneRouter.go(&"combat_room")
	await tree.create_timer(2.0).timeout
	_shot("hud_badge")
	RunState.flow.add_relic("rattling_cup")
	await tree.create_timer(0.45).timeout
	_shot("hud_flourish")
	await tree.create_timer(1.2).timeout
	_shot("hud_set_rule")
	tree.quit()


func _signature() -> void:
	var fam: String = str(_args.get("family", "gambler"))
	var ids: Array = []
	for e: Dictionary in GameData.db.pool(&"relics"):
		if ids.size() < 5 and BuildIdentity.family_of(e) == fam and str(e.get("rarity", "")) != "boss":
			ids.append(str(e["id"]))
	var run: RunData = _run(ids.slice(0, 4), [])
	run.act = int(_args.get("act", 1))
	run.node_state = {"kind": "fight", "act": run.act, "row": run.row}
	if not (Profile.data.onboarding.get("cast") is Dictionary):
		Profile.data.onboarding["cast"] = {}
	RunState.begin(run)
	var tree: SceneTree = get_tree()
	tree.root.remove_child(self)
	SceneRouter.add_overlay(self)
	tree.current_scene = null
	SceneRouter.go(&"combat_room")
	await tree.create_timer(2.0).timeout
	_shot(fam + "_sig_before")
	RunState.flow.add_relic(str(ids[4]))
	await tree.create_timer(0.45).timeout
	_shot(fam + "_sig_flourish")
	await tree.create_timer(1.0).timeout
	_shot(fam + "_sig_card")
	var room: Node = tree.current_scene
	var player: Node = room.get("_player") if room != null else null
	var foes: Array[Node] = tree.get_nodes_in_group(&"enemies")
	if player != null and not foes.is_empty():
		var fx: CombatFx = player.get(&"fx")
		# Hold the foes still so the shot shows the effect, not a lunge.
		for f: Node in foes:
			f.process_mode = Node.PROCESS_MODE_DISABLED
		await tree.create_timer(0.8).timeout
		if foes.size() < 2:
			# One foe: a twin stands in as the foe the crit struck.
			var twin: Node = foes[0].duplicate()
			twin.process_mode = Node.PROCESS_MODE_DISABLED
			foes[0].get_parent().add_child(twin)
			foes.append(twin)
			await tree.process_frame
		var pp: Vector2 = (player as Node2D).global_position
		# The arc jumps from the struck foe (beside the player) to the next.
		var struck: Vector2 = pp + Vector2(34, 0)
		(foes[0] as Node2D).global_position = pp + Vector2(110, 0)
		if foes.size() >= 2:
			(foes[1] as Node2D).global_position = struck
		var a: Vector2 = BuildRuntime.arc_origin(foes[1] as Node2D) if foes.size() >= 2 else struck + Vector2(0, -22)
		var b: Vector2 = (foes[0] as Node2D).global_position + Vector2(0, -BuildRuntime.ARC_LAND_LIFT)
		fx.number(struck + Vector2(0, -30), 28, true)
		fx.shout(struck + Vector2(0, -30), PowerReadout.OVERKILL_WORD, CombatPalette.CANDLE, 8.0, 0.7)
		fx.arc(a, BuildRuntime.arc_landing(a, b, BuildRuntime.ARC_EDGE_PX), 14)
		for i: int in 16:
			await tree.process_frame
			_shot(fam + "_sig_arc_%d" % i)
	tree.quit()


func _shot(name: String) -> void:
	var dir: String = str(_args.get("shots", "/tmp/builds_bench"))
	DirAccess.make_dir_recursive_absolute(dir)
	var prefix: String = str(_args.get("name", ""))
	var path: String = dir.path_join(prefix + name + ".png")
	get_viewport().get_texture().get_image().save_png(path)
	print("BuildsBench: saved ", path)
