extends Control
## Composition root of the run map scene (run-map.md; architecture 6.1 id
## [code]run_map[/code]). Reads RunState, GameData, Profile and SceneRouter,
## builds the [MapView], the top strip (HP, gold, Luck, Embers, level, act
## and row), the info card with its touch "Go" button and legend, the act
## title card, and the [LevelUpPanel] for pending choices. Every move goes
## through [code]RunState.flow[/code].
##
## A resumed run in phase node_entered is sent straight back into its node.
## Debug builds started with [code]-- --route=run_map[/code] and no run get a
## seeded demo run ([code]--demo=levelup[/code] also queues a perk choice);
## [code]--shot=<png> --seconds=<s>[/code] saves a screenshot and quits;
## [code]--demo_act=<1..3>[/code], [code]--demo_walk=<n>[/code] and
## [code]--demo_go=<s>[/code] pick the act, the depth and an automatic Go;
## [code]--demo_final=1[/code] opens the Final Hand, [code]--demo_lair=1[/code]
## steps into the boss lair and [code]--demo=bottom[/code] looks at the
## bottom of the cutaway; [code]--demo_toast=<text>[/code] raises a toast
## ([code]--demo_toast_at=<s>[/code] after a wait) and
## [code]--map_text=<pct>[/code] sets the Text size (map-routes evidence).

const LEVEL_UP_PANEL: PackedScene = preload("res://src/run/progression/level_up_panel.tscn")
## The shared UI kit (theme type variations PanelParchment, LabelInk, LabelMicro, Button).
const UI_THEME: Theme = preload("res://assets/ui/theme.tres")
const VIEW_RECT := Rect2(0, 22, 466, 338)
const CARD_RECT := Rect2(466, 22, 174, 338)

var _flow: RunFlow
var _view: MapView
var _strip: _Strip
var _card: _InfoCard
var _panel: LevelUpPanel
var _intro: _ActIntro
var _routing: bool = false


func _ready() -> void:
	_flow = RunState.flow
	if OS.is_debug_build() and RunShot.arg("map_text") != "" and Profile.data != null:
		# --map_text=<pct>: the Text size setting for evidence captures.
		Profile.data.set_setting("text_scale_pct", RunShot.arg("map_text").to_int())
		AccessibilityApplier.new(load(UiKit.THEME_PATH) as Theme).apply(Profile.data.effective_settings())
	if not RunState.has_run():
		if OS.is_debug_build():
			_start_demo()
		else:
			while SceneRouter.is_transitioning():
				await get_tree().process_frame
			SceneRouter.go(&"title")
			return
	if RunState.data.phase == RunData.PHASE_NODE_ENTERED:
		# Resume mid-node: re-enter the node once the router has finished fading in.
		while SceneRouter.is_transitioning():
			await get_tree().process_frame
		_flow.resume_node()
		return
	_build()
	var pause: PauseMenu = PauseMenu.attach(self)
	if OS.is_debug_build() and RunShot.arg("shot") != "":
		# Screenshots run in a window that never has focus: no auto-pause.
		pause.auto_open = false
	_flow.run_changed.connect(_on_run_changed)
	RunShot.arm(self)
	if _flow.act_intro() > 0:
		_intro.play(_flow.act_intro(), _act_name(RunState.data.act))
		_intro.finished.connect(_after_intro)
	else:
		_after_intro()


func _exit_tree() -> void:
	ToastLayer.use_top_lane(get_tree(), false)
	if _flow != null and _flow.run_changed.is_connected(_on_run_changed):
		_flow.run_changed.disconnect(_on_run_changed)


func _start_demo() -> void:
	# --demo_tale=<tale id>: a Tale whose pinned chambers carry Tobin's quill.
	_flow.start_run({"seed": 20261205, "background_id": "cutpurse", "tale_id": RunShot.arg("demo_tale"), "gold": 64, "luck": 1, "route": false})
	# --demo_act=2 or 3 shows a deeper act (screenshots of every cutaway palette).
	var act: int = clampi(int(RunShot.arg("demo_act")) if RunShot.arg("demo_act") != "" else 1, 1, 3)
	if act > 1:
		RunState.data.act = act
		RunState.data.node_id = ""
		RunState.data.row = 0
		RunState.data.visited.clear()
		RunState.data.run_flags[RunFlow.FLAG_ACT_INTRO] = act
	if RunShot.arg("demo_final") != "":
		# --demo_final=1: three hands won, so Act 3 ends in the Final Hand vault.
		RunState.data.run_flags["hands_won_at_start"] = GameData.db.balance_int("progression", "hands_won_max", 3)
	var steps: int = int(RunShot.arg("demo_walk")) if RunShot.arg("demo_walk") != "" else 3
	_flow.debug_walk(steps)
	if RunShot.arg("demo_lair") != "":
		# --demo_lair=1: step on into the boss lair once it is next (the vault
		# beyond it then lit and reachable).
		var next: Array[MapNode] = _flow.current_graph().reachable(RunState.data.node_id)
		if not next.is_empty() and next[0].type == MapNode.BOSS:
			RunState.data.node_id = next[0].id()
			RunState.data.row = next[0].row
			RunState.data.visited.append(next[0].id())
	for id: String in ["weighted_die", "wine_stained_kerchief"]:
		_flow.add_relic(id)
	RunState.data.hp = roundi(RunState.data.max_hp * 0.72)
	if RunShot.arg("demo") == "levelup":
		_flow.grant_xp(20)
	if RunShot.arg("demo_no_intro") != "":
		# --demo_no_intro=1: skip the act title card (evidence of the map itself).
		_flow.acknowledge_act_intro()


func _build() -> void:
	var db: GameDb = GameData.db
	var run: RunData = RunState.data
	var bg := ColorRect.new()
	bg.color = RunPalette.N2
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_view = MapView.new()
	_view.position = VIEW_RECT.position
	_view.size = VIEW_RECT.size
	add_child(_view)
	_card = _InfoCard.new()
	_card.position = CARD_RECT.position
	_card.size = CARD_RECT.size
	_card.theme = UI_THEME
	add_child(_card)
	_card.act = run.act
	_card.db = db
	_card.build()
	_card.show_seed = db.balance_bool("ui", "map.show_seed", false)
	_card.go_pressed.connect(func() -> void: _view.confirm_selected())
	if OS.is_debug_build() and RunShot.arg("demo_card") != "":
		# --demo_card=<type>: show the card of that chamber type (evidence).
		_card.debug_type = StringName(RunShot.arg("demo_card"))
	_strip = _Strip.new()
	_strip.theme = UI_THEME
	_strip.position = Vector2.ZERO
	_strip.size = Vector2(640, 22)
	add_child(_strip)
	_panel = LEVEL_UP_PANEL.instantiate() as LevelUpPanel
	add_child(_panel)
	_panel.chosen.connect(_on_choice)
	_intro = _ActIntro.new()
	_intro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_intro.theme = UI_THEME
	add_child(_intro)
	var graph: MapGraph = _flow.current_graph()
	_card.graph = graph
	var boss: MapNode = graph.boss()
	# The boss goes by its name only once the profile records a fight with it.
	var teaser_cfg: Variant = db.balance_value("ui", "map.boss_teaser", {})
	var teaser: Dictionary = teaser_cfg if teaser_cfg is Dictionary else {}
	var boss_name: String = VeteranMods.node_boss_name(db, boss.content) if boss != null else ""
	var boss_met: bool = boss != null and BossTeaser.met(Profile.data.flags if Profile.data != null else {}, str(boss.content.get("boss_id", "")))
	if OS.is_debug_build() and RunShot.arg("demo_boss_met") != "":
		# --demo_boss_met=1: as if an earlier night had met the boss (evidence).
		boss_met = true
	var boss_label: String = BossTeaser.label(boss_name, boss_met, teaser) if boss != null else ""
	_card.boss_label = boss_label
	var info: Dictionary = {
		"act": run.act, "act_name": _act_name(run.act),
		"boss_name": boss_name, "boss_label": boss_label, "boss_teaser": teaser,
		"max_dark": db.balance_float("ui", "map.max_dark", 0.86),
		"lantern_pool_px": db.balance_float("ui", "map.lantern_pool_px", 118.0),
		"final_name": "The Croupier",
		"move_time": db.balance_float("progression", "map.move_time_s", 0.4),
		"look_seed": run.map_seed ^ run.act,
		"start_label": "Cellar door" if run.act == 1 else "Stairs down",
		"flame_fps": db.balance_float("ui", "map.flame_fps", 10.0),
		"pulse_hz": db.balance_float("ui", "map.cursor_pulse_hz", 1.0),
		"arrow_bob_px": db.balance_float("ui", "map.cursor_bob_px", 2.0),
		"lantern_lift": db.balance_float("ui", "map.lantern_lift", 0.5),
		"lantern_glow_px": db.balance_float("ui", "map.lantern_glow_px", 44.0),
		"hint_clear_px": db.balance_float("ui", "map.hint_clear_px", 20.0),
		"toast_s": db.balance_float("ui", "toast_s", 2.5),
		"hero_entity": PlayerClasses.sprite_entity(db, run.class_id),
	}
	_view.theme = UI_THEME
	_view.touch_mode = SceneRouter.input_service != null and SceneRouter.input_service.scheme == InputService.SCHEME_TOUCH
	_view.selection_changed.connect(func(n: MapNode, reach: bool, known: bool) -> void:
		_card.show_node(n, reach, known, _view.route_kind(n) if reach else &""))
	_view.boss_teased.connect(func() -> void: _card.show_teaser(boss_label, BossTeaser.blurb(boss_met, teaser), boss_met))
	_view.node_chosen.connect(_on_node_chosen)
	_view.look_changed.connect(func(in_view: bool) -> void:
		if in_view:
			var n: MapNode = _view.selected_node()
			_card.show_node(n, n != null, n == null or _view.is_known(n), _view.route_kind(n) if n != null else &"")
		else:
			var chosen: MapNode = _view.selected_node()
			_card.show_looking(chosen.type if chosen != null and _view.is_known(chosen) else &""))
	_view.setup(graph, run.visited, run.node_id, _flow.reachable_nodes(), info)
	_card.queue_redraw()
	_view.input_locked = true
	_card.seed_code = RunFlow.seed_code(run.run_seed)
	_refresh_legend()
	_strip.rows_total = _rows_total(graph)
	_strip.refresh(run, db)
	if Bus.has_signal(&"input_scheme_changed"):
		Bus.input_scheme_changed.connect(_on_scheme)
	# Toasts drop from under the strip, centred on the cutaway: never over the
	# boss teaser at the bottom nor the side card (screens round 2).
	# 8 px down: on the rock under the top row's arches, not on the strip's lip.
	ToastLayer.use_top_lane(get_tree(), true, roundf(VIEW_RECT.get_center().x), VIEW_RECT.position.y + 8.0)
	_lane_toasts(run, db)


## The greedy lane's purse, paid as the last room was cleared, is announced
## once on the way back to the map (map-routes.md). Debug evidence:
## [code]--demo_toast=<text>[/code] raises a toast as well, to check it
## against the boss teaser at any text size ([code]--map_text=<pct>[/code]).
func _lane_toasts(run: RunData, db: GameDb) -> void:
	var tpl: String = str(db.balance_value("progression", "map.lanes.copy.paid_toast", ""))
	var text: String = RouteLanes.take_paid_toast(run, tpl)
	if text != "":
		Bus.toast_requested.emit(text)
	if OS.is_debug_build() and RunShot.arg("demo_toast") != "":
		# --demo_toast_at=<s>: raise it that long after the map opens.
		var wait: float = RunShot.arg("demo_toast_at").to_float()
		if wait > 0.0:
			await get_tree().create_timer(wait).timeout
		Bus.toast_requested.emit(RunShot.arg("demo_toast"))


## Fills the legend (playtest 2026-12-06: the map showed "a lot"). By
## default ("ahead") it names only the chamber kinds the lantern shows below
## the hero that are still to come, so it speaks to the choice at hand;
## "all" lists every kind of the act, "off" hides it. Config:
## balance.ui.map.legend.
func _refresh_legend() -> void:
	var mode: String = GameData.db.balance_string("ui", "map.legend", "ahead")
	var run: RunData = RunState.data
	if mode == "off":
		_card.set_legend_kinds([])
		return
	if mode == "all":
		_card.set_legend(run.act)
		return
	if mode == "act":
		_card.set_legend_kinds(act_legend_kinds(_flow.current_graph()))
		return
	var kinds: Array[StringName] = []
	# The rows of the choice at hand and the one after it (screens round 2: a
	# whole act's kinds outgrew the card and clipped at the screen edge).
	var reach: int = GameData.db.balance_int("ui", "map.legend_rows", 2)
	for n: MapNode in _flow.current_graph().all_nodes():
		if n.row > run.row + reach:
			continue
		if n.row > run.row and not run.visited.has(n.id()) and _view.is_known(n) and not kinds.has(n.type):
			kinds.append(n.type)
		# The lane pennants, while a lane chamber is still below the hero.
		var lane: StringName = RouteLanes.lane_of(n)
		if lane != &"" and n.row > run.row and not kinds.has(StringName("lane_" + String(lane))):
			kinds.append(StringName("lane_" + String(lane)))
	_card.set_legend_kinds(kinds)


## The legend of an act ("act" mode, screens round 3): every chamber kind
## on [param graph] except the boss and the Final Hand (the boss teaser
## names those), then the lane pennants the act marks. Fixed for the act,
## so the legend never changes height as the player scrolls.
static func act_legend_kinds(graph: MapGraph) -> Array[StringName]:
	var kinds: Array[StringName] = []
	if graph == null:
		return kinds
	for n: MapNode in graph.all_nodes():
		if n.type != MapNode.BOSS and n.type != MapNode.FINAL and not kinds.has(n.type):
			kinds.append(n.type)
		var lane: StringName = RouteLanes.lane_of(n)
		if lane != &"" and not kinds.has(StringName("lane_" + String(lane))):
			kinds.append(StringName("lane_" + String(lane)))
	return kinds


func _on_scheme(scheme: StringName) -> void:
	if _view != null:
		_view.touch_mode = scheme == InputService.SCHEME_TOUCH


## The act's rows the player chooses among (the boss and Final Hand rows not
## counted), for the strip's "row N of M".
static func _rows_total(graph: MapGraph) -> int:
	var n: int = 0
	for r: int in graph.row_count():
		var row: Array = graph.row_nodes(r)
		if row.is_empty():
			continue
		var t: StringName = (row[0] as MapNode).type
		if t != MapNode.BOSS and t != MapNode.FINAL and r > 0:
			n += 1
	return n


func _act_name(act: int) -> String:
	return str(MapGenerator.new(GameData.db).act_entry(act).get("name", "Act %d" % act))


func _after_intro() -> void:
	_flow.acknowledge_act_intro()
	_open_choice_or_unlock()


func _open_choice_or_unlock() -> void:
	var choice: Dictionary = _flow.pending_choice()
	if not choice.is_empty():
		_view.input_locked = true
		if SceneRouter.input_service != null:
			SceneRouter.input_service.release_all()
		_panel.open(choice, GameData.db, RunState.data)
		return
	_view.set_reachable(_flow.reachable_nodes())
	_view.input_locked = false
	_view.grab_focus()
	if OS.is_debug_build() and RunShot.arg("demo") == "top":
		_view.scroll_to_top()
	if OS.is_debug_build() and RunShot.arg("demo") == "bottom":
		_view.scroll_to_bottom()
	if OS.is_debug_build() and RunShot.arg("demo_tease") != "":
		# --demo_tease=1: as if the pointer were on the boss teaser (evidence).
		_view.boss_teased.emit()
	if OS.is_debug_build() and RunShot.arg("demo_go") != "":
		# --demo_go=<s>: confirm the selected chamber after s seconds (walk evidence).
		get_tree().create_timer(float(RunShot.arg("demo_go"))).timeout.connect(_view.confirm_selected)


func _on_choice(kind: String, id: String) -> void:
	match kind:
		"training":
			_flow.choose_training(id)
		"perk":
			_flow.choose_perk(id)
		"boss_relic":
			_flow.choose_boss_relic(id)
	_strip.refresh(RunState.data, GameData.db)
	_open_choice_or_unlock()


func _on_run_changed() -> void:
	if _strip != null and RunState.data.is_active():
		_strip.refresh(RunState.data, GameData.db)


func _on_node_chosen(node_id: String) -> void:
	if _routing:
		return
	_routing = true
	AudioDirector.play_sfx(&"map_move")
	_flow.choose_node(node_id)


## The top strip: HP, gold, Luck, Embers, level and XP, act and row.
class _Strip:
	extends Control

	var _run: RunData
	## The carried keepsake, placed just left of the act and row words.
	var _keepsake: KeepsakeBadge
	var _xp_frac: float = 0.0
	var _xp_max: bool = false
	var _luck_max: int = 3
	## Rows of the act to choose among (0: say only the row).
	var rows_total: int = 0
	## Baseline of the strip's words, set per draw from the font's metrics.
	var _base: float = 15.0
	## Theme type of the strip's words and numbers.
	const TEXT: StringName = &"LabelMicro"
	## Pixels between one item and the next.
	const GAP: float = 12.0

	## Reads [param run]'s HP, gold, Luck, Embers, level, XP and place (with
	## [param db] for the caps) and redraws the strip.
	func refresh(run: RunData, db: GameDb) -> void:
		_run = run
		if _keepsake == null:
			_keepsake = KeepsakeBadge.attach_free(self, Vector2(size.x - 120.0, 3.0))
		var prog := Progression.new(db)
		_xp_max = run.level >= prog.level_cap()
		_xp_frac = 1.0 if _xp_max else clampf(float(run.xp) / float(maxi(prog.xp_to_next(run.level), 1)), 0.0, 1.0)
		_luck_max = db.balance_int("progression", "luck_max", 3)
		queue_redraw()

	func _draw() -> void:
		if _run == null:
			return
		var P2 := RunPalette
		draw_rect(Rect2(Vector2.ZERO, size), P2.N1)
		draw_rect(Rect2(0, size.y - 2, size.x, 2), P2.W2)
		# The words take the theme's LabelMicro font and size (decision 1), so
		# the items flow left to right by their measured widths.
		var font: Font = get_theme_font(&"font", TEXT)
		var fs: int = get_theme_font_size(&"font_size", TEXT)
		_base = roundf((size.y - 2.0 - font.get_height(fs)) * 0.5 + font.get_ascent(fs))
		var x: float = 4.0
		# HP.
		MapIcons.draw_heart(self, Vector2(x + 8.0, 11), 1.3)
		var hp_r := Rect2(x + 18.0, 6, 60, 10)
		draw_rect(hp_r, P2.N3)
		draw_rect(Rect2(hp_r.position, Vector2(roundf(hp_r.size.x * clampf(float(_run.hp) / maxf(_run.max_hp, 1), 0, 1)), hp_r.size.y)), P2.F2)
		draw_rect(Rect2(hp_r.position, Vector2(hp_r.size.x, 2)), Color(P2.F3, 0.6))
		draw_rect(hp_r, P2.N1, false, 1.0)
		x = _t("%d/%d" % [_run.hp, _run.max_hp], hp_r.end.x + 4.0, P2.N8) + GAP
		# Gold.
		MapIcons.draw_coin(self, Vector2(x + 5.0, 11), 5.0)
		x = _t(str(_run.gold), x + 13.0, P2.F6) + GAP
		# Luck.
		for i: int in _luck_max:
			MapIcons.draw_d20(self, Vector2(x + 6.0 + i * 13, 11), 5.5, P2.F5 if i < _run.luck else P2.N3, P2.N7 if i >= _run.luck else P2.N1)
		x += _luck_max * 13 + GAP
		# Embers, once tonight has earned some (a 0 says nothing yet).
		if _run.embers_pending > 0:
			MapIcons.draw_ember(self, Vector2(x + 4.0, 11), 1.1)
			x = _t(str(_run.embers_pending), x + 12.0, UiPalette.EMBERS_TEXT) + GAP  # [lane:screens]
		# Level and XP.
		x = _t("LV %d" % _run.level, x, P2.N8) + 4.0
		var xr := Rect2(x, 8, 56, 6)
		draw_rect(xr, P2.N3)
		draw_rect(Rect2(xr.position, Vector2(roundf(xr.size.x * _xp_frac), xr.size.y)), P2.F5)
		draw_rect(xr, P2.N1, false, 1.0)
		x = xr.end.x + 4.0
		if _xp_max:
			x = _t("MAX", x, P2.F5)
		x += GAP
		# Act and row on the right, then the relic count (once there are any) if it still fits.
		# Where the hero stands, out of how many rows (screens round 2: "row 2"
		# alone read as the row being chosen).
		var where: String = "Act %s, row %d" % [MapView._roman(_run.act), _run.row]
		if rows_total > 0:
			where = "Act %s, row %d of %d" % [MapView._roman(_run.act), _run.row, rows_total]
		if _run.row <= 0:
			where = "Act %s, %s" % [MapView._roman(_run.act), "the cellar door" if _run.act == 1 else "the stairs"]
		var wx: float = size.x - 8.0 - font.get_string_size(where, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_t(where, wx, P2.W6)
		# The carried keepsake (Honey frame) stands just left of the act and row.
		var right: float = wx
		if not Keepsakes.held(_run).is_empty() and _keepsake != null:
			right = wx - GAP * 0.5 - KeepsakeBadge.SLOT
			_keepsake.position = Vector2(roundf(right), roundf((size.y - 2.0 - KeepsakeBadge.SLOT) * 0.5))
		# Relics: the card's relic pip and the count, like every other stat.
		var relics: String = str(_run.relics.size())
		var icon: Texture2D = MapArt.reward_texture(&"relic")
		var iw: float = float(MapArt.REWARD_SIZE.x) + 2.0
		if not _run.relics.is_empty() and x + iw + font.get_string_size(relics, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x < right - GAP:
			draw_texture(icon, Vector2(roundf(x), roundf((size.y - 2.0 - float(MapArt.REWARD_SIZE.y)) * 0.5)))
			_t(relics, x + iw, P2.N8)

	## Draws [param text] from [param x] on the strip's baseline in the theme
	## type [constant TEXT] (decision 1: no font or size is set here) and
	## returns the x where it ends.
	func _t(text: String, x: float, col: Color) -> float:
		var font: Font = get_theme_font(&"font", TEXT)
		var fs: int = get_theme_font_size(&"font_size", TEXT)
		draw_string(font, Vector2(roundf(x), _base), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		return roundf(x + font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)


## The details panel beside the cutaway, pinned to a timber board: a
## parchment notice (the UI kit's PanelParchment) with an illustrated header
## of the chamber ([MapArt] vignette for the act), its name, a flavour line, a
## rewards line of pips and words ([ChamberCopy]), the way down and the Go
## button (touch and mouse; keyboard and pad confirm on the map itself), then
## a legend of the chamber icons ahead (and the seed, when switched on). Text uses the theme's type
## variations so the shared UI kit applies.

class _InfoCard:
	extends Control

	signal go_pressed

	## The Go button names the way down, by passage kind.
	const ROUTES: Dictionary = {
		&"ladder": "Down the ladder", &"rope": "Down the rope",
		&"stairs": "Down the stairs", &"tunnel": "Through the tunnel",
	}
	const LEGEND: Array[StringName] = [&"fight", &"elite", &"event", &"merchant", &"hearth", &"treasure", &"boss", &"final", &"lane_greedy", &"lane_safe"]
	## Legend entries for the lane pennants (map-routes.md): kind -> lane id.
	const LANE_LEGEND: Dictionary = {&"lane_greedy": "greedy", &"lane_safe": "safe"}
	## The chosen chamber's picture while the player looks away from it:
	## dimmed toward the board, a memory rather than the view.
	const LOOK_DIM := Color(0.55, 0.5, 0.5, 1.0)
	## Pixels between legend rows (16 px icons, so an 18 px pitch).
	const LEGEND_GAP: int = 2

	var seed_code: String = "":
		set(v):
			seed_code = v
			if _seed != null:
				_seed.text = "Seed %s" % v if v != "" else ""
	## Show the run's seed under the notice (off by default: a player has no
	## use for it while choosing a chamber; balance.ui.map.show_seed).
	var show_seed: bool = false:
		set(v):
			show_seed = v
			if _seed != null:
				_seed.visible = v
	var act: int = 1
	var db: GameDb
	## The act's map (lane summaries for lane chambers).
	var graph: MapGraph
	## Debug evidence only: show this chamber type instead of the selection.
	var debug_type: StringName = &""
	## What the act boss is called for now ([method BossTeaser.label]).
	var boss_label: String = ""
	var _slip: PanelContainer
	var _vignette: TextureRect
	var _title: Label
	var _blurb: Label
	var _rewards: HFlowContainer
	## "This room:" above a lane chamber's own rewards (the line above is the lane's).
	var _room_head: Label
	var _status: Label
	var _go: Button
	var _legend: GridContainer
	var _head_row: HBoxContainer
	var _legend_head: Label
	var _seed: Label

	## Builds the card's niche, text, Go button and legend once.
	func build() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS
		clip_contents = true
		var col := VBoxContainer.new()
		col.position = Vector2(4, 5)
		col.size = Vector2(size.x - 8, size.y - 8)
		col.add_theme_constant_override(&"separation", 4)
		add_child(col)
		_slip = PanelContainer.new()
		_slip.theme_type_variation = &"PanelParchment"
		_slip.mouse_filter = Control.MOUSE_FILTER_PASS
		col.add_child(_slip)
		var body := VBoxContainer.new()
		body.add_theme_constant_override(&"separation", 2)
		_slip.add_child(body)
		_vignette = TextureRect.new()
		_vignette.custom_minimum_size = Vector2(MapArt.VIGNETTE_SIZE)
		_vignette.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		_vignette.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(_vignette)
		_title = _label(body, &"LabelInkHeading")
		# Long boss names wrap inside the slip instead of widening the card.
		_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_blurb = _label(body, &"LabelInkMicro")
		_blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_room_head = _label(body, &"LabelInkMicro")
		_room_head.modulate = Color(RunPalette.N5, 1.0)
		_room_head.visible = false
		_rewards = HFlowContainer.new()
		_rewards.alignment = FlowContainer.ALIGNMENT_CENTER
		_rewards.add_theme_constant_override(&"h_separation", 5)
		_rewards.add_theme_constant_override(&"v_separation", 1)
		_rewards.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(_rewards)
		_status = _label(body, &"LabelInkMicro")
		_status.modulate = Color(RunPalette.N5, 1.0)
		_go = Button.new()
		_go.text = "Go"
		_go.custom_minimum_size = Vector2(110, 0)
		_go.size_flags_horizontal = Control.SIZE_FILL
		# At large Text sizes "Down the ladder" wraps inside the slip instead of
		# pushing the card past the screen edge (map-routes, 150% check); the
		# button spans the slip so it wraps as little as it can.
		_go.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_go.focus_mode = Control.FOCUS_NONE
		_go.pressed.connect(func() -> void: go_pressed.emit())
		_go.visible = false
		body.add_child(_go)
		# Legend heading and the seed share one row, to leave the notice room.
		var head_row := HBoxContainer.new()
		head_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(head_row)
		_head_row = head_row
		var head := Label.new()
		_legend_head = head
		# Chambers and the two lanes share it: a key, not a list of chambers.
		head.text = "KEY"
		head.theme_type_variation = &"LabelMicro"
		head.modulate = Color(RunPalette.W5, 1.0)
		head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head_row.add_child(head)
		_legend = GridContainer.new()
		_legend.columns = 2
		_legend.add_theme_constant_override(&"h_separation", 8)
		# An 18 px row pitch keeps a gap between icons stacked in a column.
		_legend.add_theme_constant_override(&"v_separation", LEGEND_GAP)
		_legend.item_rect_changed.connect(queue_redraw)
		col.add_child(_legend)
		_seed = Label.new()
		_seed.theme_type_variation = &"LabelMicro"
		_seed.modulate = Color(RunPalette.W4, 1.0)
		_seed.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_seed.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head_row.add_child(_seed)
		_seed.visible = show_seed
		show_node(null, false, true)

	## A centred label in the shared theme's [param variation] (its font size
	## follows the player's Text size through the theme).
	func _label(parent: Control, variation: StringName) -> Label:
		var l := Label.new()
		l.theme_type_variation = variation
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(MapArt.VIGNETTE_SIZE.x, 0)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(l)
		return l

	## Fills the legend with the chamber kinds of [param p_act] (the Final Hand in Act III only).
	func set_legend(p_act: int) -> void:
		var kinds: Array[StringName] = []
		for kind: StringName in LEGEND:
			if kind != &"final" or p_act >= 3:
				kinds.append(kind)
		set_legend_kinds(kinds)

	## Fills the legend with [param kinds] only, in the usual legend order.
	## With none, the legend and its heading hide.
	func set_legend_kinds(kinds: Array) -> void:
		for ch: Node in _legend.get_children():
			_legend.remove_child(ch)
			ch.queue_free()
		_legend.columns = 2
		_legend.visible = not kinds.is_empty()
		_legend_head.visible = not kinds.is_empty()
		for kind: StringName in LEGEND:
			if not kinds.has(kind):
				continue
			var row := HBoxContainer.new()
			row.custom_minimum_size = Vector2(0, 16)
			row.add_theme_constant_override(&"separation", 3)
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if LANE_LEGEND.has(kind):
				row.add_child(_LanePennant.new(StringName(LANE_LEGEND[kind])))
			else:
				var icon := TextureRect.new()
				icon.texture = MapArt.icon_texture(kind)
				icon.custom_minimum_size = Vector2(MapArt.ICON_SIZE)
				icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(icon)
			var l := Label.new()
			l.text = ChamberCopy.title(kind) if kind != &"final" else "Final Hand"
			if LANE_LEGEND.has(kind):
				l.text = str(_lane_copy().get("legend_" + str(LANE_LEGEND[kind]), str(LANE_LEGEND[kind]).capitalize()))
			l.theme_type_variation = &"LabelMicro"
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(l)
			_legend.add_child(row)
		# At large Text sizes two columns are wider than the card and would push
		# the slip past the screen edge (map-routes, 150% check): stack them.
		var room: float = (_legend.get_parent() as Control).size.x
		if room > 0.0 and _legend.get_combined_minimum_size().x > room - 4.0:
			_legend.columns = 1
		_fit_legend.call_deferred()

	## Shows [param node] on the card: its vignette, name, line and rewards when
	## [param known], and the way down by [param route] when [param reachable].
	func show_node(node: MapNode, reachable: bool, known: bool, route: StringName = &"") -> void:
		var type: StringName = node.type if node != null else &""
		if debug_type != &"" and OS.is_debug_build():
			type = debug_type
			known = true
			reachable = true
			if route == &"":
				route = &"stairs"
		for ch: Node in _rewards.get_children():
			_rewards.remove_child(ch)
			ch.queue_free()
		_fit.call_deferred()
		_room_head.visible = false
		_vignette.modulate = Color.WHITE
		if type == &"":
			_vignette.texture = MapArt.vignette_texture(&"unknown", act)
			_title.text = "The way down"
			_blurb.text = "Choose a chamber below."
			_status.visible = false
			_go.visible = false
			return
		if not known:
			_vignette.texture = MapArt.vignette_texture(&"unknown", act)
			_title.text = "Unlit chamber"
			_blurb.text = "Beyond your lantern. Draw nearer to see what waits."
			_status.text = "Beyond the lantern"
			_status.visible = not reachable
			_go.text = "Go"
			_go.visible = reachable
			return
		_vignette.texture = MapArt.vignette_texture(type, act)
		_title.text = ChamberCopy.title(type)
		var blurb: String = ChamberCopy.flavour(type)
		if node != null and (type == MapNode.BOSS or type == MapNode.FINAL) and db != null:
			var boss_name: String = VeteranMods.node_boss_name(db, node.content)
			if type == MapNode.BOSS and boss_label != "":
				boss_name = boss_label
			if boss_name != "":
				_title.text = boss_name
		elif node != null and node.content.get("tale_pin", false):
			blurb = "A beat of tonight's Tale. " + blurb
		# A lane chamber says what its whole lane pays (map-routes.md).
		var lane_copy: Dictionary = _lane_copy()
		var tokens: Array[Dictionary] = ChamberCopy.rewards(type, act, db)
		if node != null and graph != null and RouteLanes.lane_of(node) != &"":
			var line: String = ChamberCopy.lane_line(RouteLanes.lane_of(node), RouteLanes.summary(graph, RouteLanes.lane_of(node)), lane_copy)
			if line != "":
				blurb = line
				_room_head.text = str(lane_copy.get("room_head", "This room:"))
				_room_head.visible = true
			tokens = ChamberCopy.with_purse(tokens, int(node.content.get(RouteLanes.KEY_PURSE, 0)), lane_copy)
		_blurb.text = blurb
		for tok: Dictionary in tokens:
			var pip := TextureRect.new()
			pip.texture = MapArt.reward_texture(tok["icon"])
			pip.custom_minimum_size = Vector2(MapArt.REWARD_SIZE)
			pip.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var l := Label.new()
			l.text = str(tok["text"])
			l.theme_type_variation = &"LabelInkMicro"
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var pair := HBoxContainer.new()
			pair.add_theme_constant_override(&"separation", 2)
			pair.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pair.add_child(pip)
			pair.add_child(l)
			_rewards.add_child(pair)
		# Reachable: the Go button names the way down; otherwise a quiet note.
		_status.text = "Out of reach"
		_status.visible = not reachable
		# One label at every size and in every view, matching the strip's
		# "ENTER Go" (screens round 3); the way down stays in its spoken name.
		_go.text = "Go"
		_go.accessibility_name = "Go, %s" % str(ROUTES.get(route, "Go")).to_lower() if ROUTES.has(route) else "Go"
		_go.visible = reachable

	## Drops the vignette while the slip is taller than the card (a long line at
	## large Text sizes), so the words and the Go button stay on the card.
	func _fit() -> void:
		_stack_rewards()
		_vignette.visible = true
		var room: float = size.y - 8.0
		if room > 0.0 and _slip.get_combined_minimum_size().y > room:
			_vignette.visible = false
		_fit_legend()

	## Rewards that do not fit on one line go one per line, icon then label,
	## as a block centred on the slip with every row starting on one edge
	## (screens round 4: at 150% Text they wrapped raggedly, "+22 gold" alone
	## and "+20 XP Relic" sharing a line).  # [lane:screens]
	func _stack_rewards() -> void:
		var pairs: Array[Control] = []
		for ch: Node in _rewards.get_children():
			if ch is Control and not (ch as Control).is_queued_for_deletion():
				(ch as Control).custom_minimum_size.x = 0.0
				pairs.append(ch as Control)
		var room: float = _rewards.size.x
		if pairs.is_empty() or room <= 0.0:
			return
		var widths: Array[float] = []
		for c: Control in pairs:
			widths.append(c.get_combined_minimum_size().x)
		var w: float = reward_block_width(widths, float(_rewards.get_theme_constant(&"h_separation")), room)
		if w > 0.0:
			for c: Control in pairs:
				c.custom_minimum_size.x = w

	## The width each reward row takes when the rewards of [param widths]
	## (with [param sep] between them) do not fit on one line of
	## [param room] px: the widest one, so they stack one per line; 0 when
	## they fit on one line.
	static func reward_block_width(widths: Array[float], sep: float, room: float) -> float:
		var total: float = 0.0
		var widest: float = 0.0
		for i: int in widths.size():
			total += widths[i] + (sep if i > 0 else 0.0)
			widest = maxf(widest, widths[i])
		return 0.0 if total <= room else minf(widest, room)

	## Shows the legend only when every row of it fits on the board with 4 px
	## to spare below (screens round 2: never a clipped fragment, as at 150%
	## Text); otherwise the heading and rows hide together.
	func _fit_legend() -> void:
		if _legend == null or _legend.get_child_count() == 0:
			return
		var col: Control = _legend.get_parent() as Control
		var sep: float = float(col.get_theme_constant(&"separation", &"VBoxContainer"))
		var slip_h: float = _slip.get_combined_minimum_size().y
		var head_h: float = _legend_head.get_minimum_size().y
		var need: float = col.position.y + slip_h + sep + head_h + sep + _legend.get_combined_minimum_size().y
		var show: bool = need <= size.y - 4.0
		_legend.visible = show
		_legend_head.visible = show
		_head_row.visible = show or _seed.visible
		queue_redraw()

	func _lane_copy() -> Dictionary:
		var v: Variant = db.balance_value("progression", "map.lanes.copy", {}) if db != null else {}
		return v if v is Dictionary else {}

	## While the player looks away from the chosen chamber: say so, rather
	## than describe a chamber out of sight (screens round 2).
	## [param chosen_type] is the chosen chamber's kind when the lantern shows
	## it: its picture stays in the niche, dimmed, rather than a black box
	## (screens round 3).
	func show_looking(chosen_type: StringName = &"") -> void:
		if debug_type != &"":
			return
		_room_head.visible = false
		for ch: Node in _rewards.get_children():
			_rewards.remove_child(ch)
			ch.queue_free()
		_fit.call_deferred()
		_vignette.texture = MapArt.vignette_texture(chosen_type if chosen_type != &"" else &"unknown", act)
		_vignette.modulate = LOOK_DIM if chosen_type != &"" else Color.WHITE
		_title.text = "Looking ahead"
		_blurb.text = "Your chosen chamber is above. Scroll back up to it, or press Go."
		_status.visible = false
		_go.visible = true
		_go.text = "Go"

	## Shows the boss teaser on the card: [param title] (the boss's name, or
	## what stands in for it), [param line] under it, and the boss vignette
	## once [param is_met] (the unlit one before).
	func show_teaser(title: String, line: String, is_met: bool) -> void:
		_room_head.visible = false
		_vignette.modulate = Color.WHITE
		for ch: Node in _rewards.get_children():
			_rewards.remove_child(ch)
			ch.queue_free()
		_fit.call_deferred()
		_vignette.texture = MapArt.vignette_texture(&"boss" if is_met else &"unknown", act)
		_title.text = title
		_blurb.text = line
		_status.text = "Far below"
		_status.visible = true
		_go.visible = false

	func _draw() -> void:
		# Timber board behind the notice: vertical planks on whole pixels.
		var P2 := RunPalette
		draw_rect(Rect2(Vector2.ZERO, size), P2.W1)
		var x: float = 0.0
		var k: int = 0
		while x < size.x:
			draw_rect(Rect2(x, 0, 1, size.y), P2.N1)
			draw_rect(Rect2(x + 1, 0, 1, size.y), P2.W2)
			# Knots and grain streaks, fixed per plank.
			var gy: float = 30.0 + float((k * 53) % 240)
			draw_rect(Rect2(x + 6, gy, 2, 1), P2.N1)
			draw_rect(Rect2(x + 12, gy + 70.0, 1, 9), P2.W2)
			x += 29.0
			k += 1
		draw_rect(Rect2(0, 0, 2, size.y), P2.N1)
		# The legend sits in a routed recess, so no seam, knot or grain
		# streak runs through its words: flat Char with an Ink lip above and
		# to the left and a Dark oak lip below and to the right.
		var rr: Rect2 = legend_recess()
		if rr.size.x > 0.0:
			draw_rect(rr, P2.W1)
			draw_rect(Rect2(rr.position, Vector2(rr.size.x, 1)), P2.N1)
			draw_rect(Rect2(rr.position, Vector2(1, rr.size.y)), P2.N1)
			draw_rect(Rect2(rr.position.x, rr.end.y - 1, rr.size.x, 1), P2.W2)
			draw_rect(Rect2(rr.end.x - 1, rr.position.y, 1, rr.size.y), P2.W2)

	## The board's flat recess behind the legend heading and rows, in this
	## card's space (empty before [method build]).
	func legend_recess() -> Rect2:
		if _legend == null or _head_row == null or not _legend.visible:
			return Rect2()
		var col: Control = _legend.get_parent() as Control
		var top: float = col.position.y + _head_row.position.y
		# Down to the board's foot (screens round 3): no bare planks with a
		# lone grain streak under the key.
		var bottom: float = maxf(col.position.y + _legend.position.y + _legend.size.y, size.y - 4.0)
		var r := Rect2(2.0, top - 2.0, size.x - 4.0, bottom - top + 4.0)
		return Rect2(r.position.round(), r.size.round())


## The act title card (run-map.md Act Transitions): the act's carved sign
## swings down on its chains like the tavern's hanging sign (art bible 7 UI
## motion: whole-pixel steps, a small overshoot), holds, then fades.
class _ActIntro:
	extends Control

	signal finished

	var _act: int = 0
	var _name: String = ""
	## Backdrop dim, 0 to 1.
	var _k: float = 0.0
	## Card travel: -1 above the view, 0 hanging in place.
	var _off: float = -1.0
	## The 1 px overshoot at the end of the swing.
	var _bump: float = 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	## Swings the card for [param p_act] down over the cutaway, holds it,
	## and swings it back up (art bible 7: no alpha fade on the card).
	func play(p_act: int, act_name: String) -> void:
		_act = p_act
		_name = act_name
		visible = true
		_k = 0.0
		_off = -1.0
		_bump = 0.0
		var t := create_tween()
		t.tween_property(self, "_off", 0.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(self, "_k", 1.0, 0.14)
		t.tween_property(self, "_bump", 1.0, 0.02)
		t.tween_property(self, "_bump", 0.0, 0.03)
		t.tween_interval(1.5)
		t.tween_property(self, "_off", -1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.parallel().tween_property(self, "_k", 0.0, 0.16)
		t.tween_callback(func() -> void:
			visible = false
			finished.emit())

	func _process(_delta: float) -> void:
		if visible:
			queue_redraw()

	func _draw() -> void:
		var P2 := RunPalette
		draw_rect(Rect2(Vector2.ZERO, size), Color(P2.N1, 0.55 * clampf(_k, 0.0, 1.0)))
		var tex: Texture2D = MapArt.sign_texture(_act, true)
		var cs := Vector2(MapArt.CARD_SIZE)
		# Centred on the cutaway, clear of the side card.
		var home := Vector2(roundf(VIEW_RECT.get_center().x - cs.x * 0.5), roundf(VIEW_RECT.position.y + VIEW_RECT.size.y * 0.42 - cs.y * 0.5))
		var origin := home + Vector2(0.0, roundf(_off * (home.y + cs.y + 4.0)) + roundf(_bump))
		draw_texture(tex, origin)
		var area := Rect2(origin + Vector2(MapArt.CARD_TEXT.position), Vector2(MapArt.CARD_TEXT.size))
		# The act's name in the heading variation, or LabelHud if a long name
		# would overrun the board (decision 1: theme fonts and sizes only).
		var name_var: StringName = &"LabelHeading"
		if get_theme_font(&"font", name_var).get_string_size(_name, HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size(&"font_size", name_var)).x > area.size.x:
			name_var = &"LabelHud"
		_c(&"LabelMicro", "ACT %s" % MapView._roman(_act), area.position.y + 12.0, P2.F5, area)
		_c(name_var, _name, area.position.y + 34.0, P2.W6, area)

	func _c(variation: StringName, text: String, y: float, col: Color, area: Rect2) -> void:
		var font: Font = get_theme_font(&"font", variation)
		var fs: int = get_theme_font_size(&"font_size", variation)
		var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var p := Vector2(roundf(area.get_center().x - w * 0.5), roundf(y))
		draw_string(font, p + Vector2(0, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, RunPalette.W1)
		draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## A lane pennant at 1x for the legend ([LaneMarks.draw_pennant]).
class _LanePennant:
	extends Control

	var _lane: StringName

	func _init(lane: StringName) -> void:
		_lane = lane
		custom_minimum_size = Vector2(MapArt.ICON_SIZE)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var at := Vector2(roundf((size.x - float(LaneMarks.PENNANT.x)) * 0.5), roundf((size.y - float(LaneMarks.PENNANT.y)) * 0.5) + 1.0)
		LaneMarks.draw_pennant(self, _lane, at)
