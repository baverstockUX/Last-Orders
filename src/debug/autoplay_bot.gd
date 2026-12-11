class_name AutoplayBot
extends Node
## Debug-only autoplay bot (QA evidence, coding-standards "a parse check is
## not a run"): drives whole nights from the title through the tavern, the
## map, every node type, bosses, act transitions, death or victory, the
## results and back to the tavern, with real inputs in combat and the
## scenes' own buttons and public methods elsewhere. It logs every scene
## change and outcome and saves a screenshot per scene.
##
## Started by [code]SceneRouter[/code] in debug builds when the user
## arguments contain [code]--autoplay[/code]:
## [codeblock]
## godot --path . --rendering-driver opengl3 -- --autoplay --seconds=600 --shots=production/qa/evidence/autoplay
## [/codeblock]
## Options: [code]--seconds=N[/code] (quit after N seconds, default 600),
## [code]--shots=DIR[/code] (screenshots, default user://autoplay_shots),
## [code]--runs=N[/code] (stop after N finished runs, default 2),
## [code]--guard-until-boss[/code] (the first run's player cannot drop below
## 1 HP before the Act 1 boss, so one run always reaches it).
## Saves go to [code]user://autoplay/[/code], started fresh, so the real
## profile is never touched.
##
## Batch play (proof kit, tools/batch/README.md): [code]--bot=novice|average|skilled[/code]
## plays with a [BotPolicy] (tells read as eyes would, with that skill's
## reaction time and read chance), [code]--route-policy=safe|greedy|mixed[/code]
## overrides its route, [code]--seed=N[/code] makes the tavern visit (and
## so the run seed, Tale offer and map) repeat,
## [code]--telemetry=FILE[/code] appends one JSON line per night
## ([NightTelemetry]) and [code]--watchdog=N[/code] aborts a scene stuck for
## N seconds (default 240) and records where. Headless runs skip screenshots.
##
## First-night tip cards ([TipOverlay], a paused modal) are closed the way a
## player closes them: the bot reads the card for [constant TIP_READ_S] and
## presses its "Got it" button, so a fresh profile needs no --no-tips.

const SAVE_DIR: String = "user://autoplay/"
const TICK_S: float = 0.35
## Seconds a tip card stays up before the bot presses "Got it".
const TIP_READ_S: float = 0.6

var seconds_limit: float = 600.0
var shots_dir: String = ""
var runs_target: int = 2
var guard_until_boss: bool = false

var _t: float = 0.0
var _scene: StringName = &""
var _scene_t: float = 0.0
var _gen: int = 0
var _shot_index: int = 0
var _visits: Dictionary = {}
var _runs_done: int = 0
var _act1_boss_reached: bool = false
var _bosses: Array[String] = []
var _held: Dictionary = {}
var _tap_left: Dictionary = {}
var _last_x: float = 0.0
var _stuck_t: float = 0.0
var _jump_t: float = 0.0
var _air_jump_ready: bool = false
var _roll_cd: float = 0.0
var _teach_flip: bool = false
var _attack_cd: float = 0.0
var _item_cd: float = 0.0
var _errors: int = 0
var _summary: Array[String] = []
var _quitting: bool = false
var _last_node_log: String = ""
var _tip_t: float = 0.0
var _tips_closed: int = 0

# --- Batch play (proof kit) ---
## The skill policy, or null for the classic bot.
var policy: BotPolicy = null
## Night record builder, or null when no --telemetry file was given.
var tele: NightTelemetry = null
var telemetry_path: String = ""
var fixed_seed: int = -1
var watchdog_s: float = 240.0
var _headless: bool = false
var _brng := RandomNumberGenerator.new()
var _reads: Dictionary = {}
var _hooked: Node = null
var _hp_seen: int = -1
var _gold_seen: int = -1
var _luck_seen: int = -1
var _act_seen: int = 1
var _evade_t: float = 0.0
var _evade_dir: float = 0.0
var _record_done: bool = false
var _hazards: Array = []
## Enemy instance id -> {"read": bool, "onscreen": bool, "t": seconds}: the
## last tell the bot saw from that enemy, to classify the hit that follows.
var _tells: Dictionary = {}
## Half the camera view in px: a tell farther than this was off screen.
const VIEW_HALF_W: float = 330.0
const VIEW_HALF_H: float = 190.0
## Player run speed in px/s (balance player.run_speed), to judge whether the
## bot would walk into a swing before it lands.
const RUN_SPEED_PX: float = 300.0
## Result keys the stock RunFlow writes; anything else is a lane's stamp.
const KNOWN_RESULT_KEYS: Array[String] = ["outcome", "run_id", "seed_code", "act", "row", "nodes", "level", "kills", "gold",
	"gold_earned", "embers", "embers_rooms", "embers_gold", "embers_tip", "tale_id", "tale_completed", "first_tale_completion",
	"relic_ids", "perk_ids", "bosses", "bosses_beaten", "killed_by", "class_id", "nat20s", "nat1s"]
var _hazard_room: Node = null
var _shots: Array = []
var _night_on: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--seconds="):
			seconds_limit = maxf(10.0, a.trim_prefix("--seconds=").to_float())
		elif a.begins_with("--shots="):
			shots_dir = a.trim_prefix("--shots=")
		elif a.begins_with("--runs="):
			runs_target = maxi(1, a.trim_prefix("--runs=").to_int())
		elif a == "--guard-until-boss":
			guard_until_boss = true
	_batch_args(OS.get_cmdline_user_args())
	if shots_dir == "":
		shots_dir = "user://autoplay_shots"
	if not shots_dir.begins_with("user://") and not shots_dir.begins_with("res://") and not shots_dir.is_absolute_path():
		shots_dir = "res://" + shots_dir
	shots_dir = ProjectSettings.globalize_path(shots_dir)
	DirAccess.make_dir_recursive_absolute(shots_dir)
	_isolate_saves()
	SceneRouter.scene_changed.connect(_on_scene_changed)
	if tele != null:
		Bus.run_started.connect(_on_run_started_batch)
		Bus.roll_presented.connect(_on_roll_batch)
	_log("start seconds=%d shots=%s runs=%d guard=%s" % [int(seconds_limit), shots_dir, runs_target, guard_until_boss])


## Points the save service at a private, emptied folder before boot loads.
func _isolate_saves() -> void:
	var abs_dir: String = ProjectSettings.globalize_path(SAVE_DIR)
	DirAccess.make_dir_recursive_absolute(abs_dir)
	var d: DirAccess = DirAccess.open(abs_dir)
	if d != null:
		for f: String in d.get_files():
			d.remove(f)
	SaveService.store.dir = SAVE_DIR


func _log(text: String) -> void:
	print("AUTOPLAY t=%6.1f %s" % [_t, text])


func _process(delta: float) -> void:
	_t += delta
	_scene_t += delta
	if _t >= seconds_limit and not _quitting:
		_finish("time limit")
	_watch_tips(delta)
	if tele != null and _night_on:
		_poll_economy()
	if policy != null and not _quitting and _scene_t > watchdog_s + 30.0:
		_soft_lock("watchdog: %s stuck for %d s" % [_scene, int(_scene_t)])


## Counts how long a tip card has been up and closes it after
## [constant TIP_READ_S] (real time: the card pauses the tree).
func _watch_tips(delta: float) -> void:
	var tips: TipOverlay = TipOverlay.current()
	if _quitting or tips == null or not tips.is_showing():
		_tip_t = 0.0
		return
	_tip_t += delta
	if _tip_t < TIP_READ_S:
		return
	_tip_t = 0.0
	var key: String = tips.showing_key()
	if try_dismiss_tip():
		_tips_closed += 1
		_log("tip %s: Got it" % key)


## Presses the "Got it" button of the tip card that is showing, as a player
## would. Returns false when no card is up.
func try_dismiss_tip() -> bool:
	var tips: TipOverlay = TipOverlay.current()
	if tips == null:
		return false
	var ok: Button = tips.ok_button()
	if ok == null or ok.disabled:
		return false
	ok.pressed.emit()
	return true


func _finish(reason: String) -> void:
	_quitting = true
	_release_all()
	if tele != null and _night_on and not _record_done:
		if reason == "soft lock" and str(tele.record().get("stuck", "")) == "":
			tele.mark_stuck(_summary.back() if not _summary.is_empty() else String(_scene))
		_write_record("stuck" if reason == "soft lock" else "timeout", {})
	_log("done (%s): runs_finished=%d act1_boss_reached=%s bosses=%s tips_closed=%d scenes=%s" % [
		reason, _runs_done, _act1_boss_reached, _bosses, _tips_closed, _visits])
	for s: String in _summary:
		_log("summary " + s)
	get_tree().quit()


# --- Scene changes ---------------------------------------------------------------

func _on_scene_changed(id: StringName) -> void:
	_gen += 1
	_scene = id
	_scene_t = 0.0
	_stuck_t = 0.0
	_release_all()
	_visits[String(id)] = int(_visits.get(String(id), 0)) + 1
	_batch_scene(id)
	var run: RunData = RunState.data
	_log("scene %s run=%d act=%d row=%d hp=%d/%d gold=%d lvl=%d luck=%d relics=%d status=%s" % [
		id, run.run_id, run.act, run.row, run.hp, run.max_hp, run.gold, run.level, run.luck, run.relics.size(), run.status])
	_drive(id, _gen)


func _alive(gen: int) -> bool:
	return gen == _gen and not _quitting and is_inside_tree()


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _shot(tag: String) -> void:
	if _headless:
		return
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		return
	_shot_index += 1
	var path: String = shots_dir.path_join("%03d_%s.png" % [_shot_index, tag])
	var err: Error = img.save_png(path)
	_log("shot %s (%s)" % [path.get_file(), error_string(err)])


func _drive(id: StringName, gen: int) -> void:
	await _wait(1.2)
	if not _alive(gen):
		return
	await _shot(String(id))
	if not _alive(gen):
		return
	match id:
		&"title":
			await _title(gen)
		&"tavern":
			await _tavern(gen)
		&"run_map":
			await _map(gen)
		&"combat_room", &"boss_room":
			await _combat(gen)
		&"event":
			await _event(gen)
		&"merchant":
			await _merchant(gen)
		&"hearth":
			await _press_loop(gen, ["Rest", "Continue"])
		&"treasure":
			await _press_loop(gen, ["Open the chest", "Pick the lock", "Force it", "Take", "Continue"])
		&"run_results":
			await _results(gen)
		&"ending":
			await _wait(1.0)
		&"prologue":
			await _prologue(gen)
		_:
			if policy != null:
				await _generic_scene(gen)


# --- Buttons ---------------------------------------------------------------------

## Every visible, enabled button in the current scene (pause menus excluded).
func _buttons() -> Array[Button]:
	var out: Array[Button] = []
	var root: Node = get_tree().current_scene
	if root == null:
		return out
	for n: Node in root.find_children("*", "Button", true, false):
		var b := n as Button
		if b == null or b.disabled or not b.is_visible_in_tree():
			continue
		if _under_pause(b):
			continue
		out.append(b)
	return out


func _under_pause(n: Node) -> bool:
	var p: Node = n.get_parent()
	while p != null:
		if p is PauseMenu:
			return true
		if p is CanvasLayer and not (p as CanvasLayer).visible:
			return true
		p = p.get_parent()
	return false


## Presses the first button whose text contains one of [param wanted] (in
## order of preference). Returns the text pressed or "".
func _press_any(wanted: Array) -> String:
	var all: Array[Button] = _buttons()
	for w: Variant in wanted:
		for b: Button in all:
			var label: String = (b.text + " " + String(b.accessibility_name)).strip_edges()
			if label.to_lower().contains(str(w).to_lower()):
				b.pressed.emit()
				return label
	return ""


## Roll panels block their screen: keep or continue whenever one shows.
func _settle_roll_panel() -> bool:
	var pressed: String = ""
	if policy != null and policy.wants_luck_reroll(false, RunState.data.luck):
		pressed = _press_any(["Spend Luck"])
		if pressed != "":
			_log("roll panel: %s" % pressed)
			return true
	pressed = _press_any(["Keep result", "Accept"])
	if pressed == "":
		for b: Button in _buttons():
			var n: Node = b
			var in_panel: bool = false
			while n != null:
				if n is RollPanel or n is EventRollPanel:
					in_panel = true
					break
				n = n.get_parent()
			if in_panel and b.text.to_lower().contains("continue"):
				b.pressed.emit()
				pressed = b.text
				break
	if pressed != "":
		_log("roll panel: %s" % pressed)
		return true
	return false


## Presses buttons by preference until the scene changes.
func _press_loop(gen: int, wanted: Array) -> void:
	while _alive(gen):
		await _wait(TICK_S * 2.0)
		if not _alive(gen) or SceneRouter.is_transitioning():
			continue
		if _settle_roll_panel():
			continue
		var pressed: String = _press_any(wanted)
		if pressed != "":
			_log("%s: pressed '%s'" % [_scene, pressed])
		elif _scene_t > 20.0:
			var all: Array[Button] = _buttons()
			if not all.is_empty():
				_log("%s: fallback press '%s'" % [_scene, all[0].text])
				all[0].pressed.emit()
		if _scene_t > 45.0:
			_soft_lock("no way out of %s" % _scene)
			return


func _soft_lock(text: String) -> void:
	_errors += 1
	_log("SOFTLOCK " + text)
	_summary.append("softlock: " + text)
	_finish("soft lock")


# --- Title, results ----------------------------------------------------------------

func _title(gen: int) -> void:
	if _runs_done >= runs_target:
		_finish("target runs finished")
		return
	await _wait(0.6)
	if not _alive(gen):
		return
	var title: Node = get_tree().current_scene
	var b: Button = title.get_node_or_null(^"%NewNight") as Button
	_seed_visit()
	if b != null:
		_log("title: New night")
		b.pressed.emit()
	else:
		await _press_loop(gen, ["New night"])


func _results(gen: int) -> void:
	var r: Dictionary = RunState.data.last_result
	_runs_done += 1
	_summary.append("run %d: %s act %d row %d level %d kills %d embers %d bosses %s killed_by '%s'" % [
		int(r.get("run_id", 0)), r.get("outcome", "?"), int(r.get("act", 0)), int(r.get("row", 0)), int(r.get("level", 0)),
		int(r.get("kills", 0)), int(r.get("embers", 0)), r.get("bosses_beaten", []), r.get("killed_by", "")])
	_log("results: %s" % _summary.back())
	for id: Variant in r.get("bosses_beaten", []):
		_bosses.append(str(id))
	if tele != null and _night_on and not _record_done:
		_write_record(str(r.get("outcome", "?")), r)
		if _runs_done >= runs_target:
			_finish("night recorded")
			return
	await _wait(1.5)
	if _alive(gen):
		await _press_loop(gen, ["Back to the tavern"])


# --- Tavern ------------------------------------------------------------------------

func _tavern(gen: int) -> void:
	var view: TavernView = get_tree().current_scene as TavernView
	if view == null:
		return
	await _wait(1.0)
	_log("tavern: embers=%d runs_started=%d last_run=%s killer=%s" % [Profile.data.embers,
		view.flags.get_int("runs_started"), view.flags.get_string("last_run.result"), view.flags.get_string("last_run.killer")])
	if _runs_done >= runs_target:
		# Talk once more so the log shows the patrons reacting, then stop.
		await _talk(view, gen, "tobin")
		await _talk(view, gen, "mara")
		if _alive(gen):
			_finish("target runs finished")
		return
	# Talk to one patron (the dialogue reacts to the last night).
	await _talk(view, gen, "mara" if view.flags.get_int("runs_started") == 0 else "tobin")
	if not _alive(gen):
		return
	if view.flags.get_string("background").is_empty():
		var bg: Array[Dictionary] = view.unlocks.unlocked_backgrounds()
		if not bg.is_empty():
			view.director.choose_background(str(bg[0]["id"]))
			_log("tavern: background %s" % bg[0]["id"])
	# Tonight's Tale through the board panel.
	view._open_panel("tales")
	await _wait(1.0)
	if not _alive(gen):
		return
	await _shot("tavern_tales")
	var offer: Array = view.director.offer()
	if not offer.is_empty():
		view.director.choose_tale(str(offer[0]))
		_log("tavern: tale %s (offer %s)" % [offer[0], offer])
	_dismiss_panels(view)
	await _wait(0.5)
	# The Fortune Roll with Ysolde.
	var panel: TavernPanel = view._open_panel("fortune")
	if panel is FortunePanel:
		(panel as FortunePanel).throw_now()
	var waited: float = 0.0
	while _alive(gen) and not view.fortune.has_result() and waited < 6.0:
		await _wait(0.25)
		waited += 0.25
	await _wait(2.5)
	if not _alive(gen):
		return
	await _shot("tavern_fortune")
	_log("tavern: fortune %s" % view.fortune.pending())
	for i: int in 4:
		if _press_any(["Let it stand", "Done"]) == "":
			break
		await _wait(0.5)
	_dismiss_panels(view)
	await _wait(0.5)
	_log("tavern: missing=%s" % [view.director.missing(view.fortune)])
	# Walk to the cellar door and press interact (a real input).
	var player: Node2D = view._player
	player.position.x = view._station_x("cellar") - 6.0
	await _wait(0.4)
	_tap(&"interact")
	await _wait(3.0)
	if _alive(gen) and _scene == &"tavern":
		_log("tavern: cellar did not open, calling _cellar()")
		view._cellar()


func _dismiss_panels(view: TavernView) -> void:
	for n: Node in view.find_children("*", "TavernPanel", true, false):
		(n as TavernPanel).dismiss()


func _talk(view: TavernView, gen: int, who: String) -> void:
	view._player.position.x = view._station_x(who) - 24.0
	await _wait(0.4)
	_tap(&"interact")
	await _wait(0.4)
	if view._talking == "":
		view._interact(who)
	var lines: int = 0
	var guard: float = 0.0
	var last_text: String = ""
	var shot_taken: bool = false
	while _alive(gen) and view._talking != "" and guard < 30.0:
		var cur: Dictionary = view.runner.current()
		var text: String = str(cur.get("text", ""))
		if text != "" and text != last_text:
			last_text = text
			lines += 1
			_log("dialogue %s [%s]: %s" % [who, cur.get("id", ""), text])
		if view._view.is_typing():
			await _wait(0.6)
			if not shot_taken:
				await _shot("dialogue_" + who)
				shot_taken = true
			view._view.complete_line()
		elif view._view.is_choosing():
			var count: int = (cur.get("choices", []) as Array).size()
			var pick: int = 0
			if not view._service_menu.is_empty():
				pick = view._service_menu.size() - 1
			_log("dialogue %s: choice %d of %d" % [who, pick, maxi(count, view._service_menu.size())])
			view._on_choice(pick)
		else:
			view._view._accept()
		await _wait(0.35)
		guard += 0.35
	if view._talking != "":
		_log("dialogue %s: closing after %d lines" % [who, lines])
		view._end_talk()


# --- Map ---------------------------------------------------------------------------

func _map(gen: int) -> void:
	var map: Node = get_tree().current_scene
	while _alive(gen):
		await _wait(TICK_S * 2.0)
		if not _alive(gen) or SceneRouter.is_transitioning():
			continue
		var panel: LevelUpPanel = map.get("_panel") as LevelUpPanel
		if panel != null and panel.is_open():
			var choice: Dictionary = RunState.flow.pending_choice()
			var options: Array = choice.get("available", choice.get("options", []))
			var pick: String = str(options[0]) if not options.is_empty() else ""
			_log("map: %s choice -> '%s' of %s" % [choice.get("kind", "?"), pick, options])
			await _shot("levelup_" + str(choice.get("kind", "")))
			panel.call(&"_on_pressed", pick)
			continue
		var view: MapView = map.get("_view") as MapView
		if view == null or view.input_locked or (policy != null and _scene_t > 6.0 and RunState.flow.reachable_nodes().is_empty()):
			if policy != null and _scene_t > 4.0 and _press_generic_choice("map"):
				continue
			if _scene_t > 30.0:
				_soft_lock("map input stays locked")
				return
			continue
		var nodes: Array[MapNode] = RunState.flow.reachable_nodes()
		if nodes.is_empty():
			if _scene_t > 15.0:
				_soft_lock("map has no reachable node (phase %s, choice %s)" % [RunState.data.phase, RunState.flow.pending_choice()])
				return
			continue
		var pick: MapNode = _pick_node(nodes)
		_last_node_log = "%s r%d %s %s" % [pick.id(), pick.row, pick.type, pick.content.get("event_id", pick.content.get("boss_id", pick.content.get("room_id", "")))]
		_log("map: choose %s (options %s)" % [_last_node_log, nodes.map(func(n: MapNode) -> String: return "%s:%s" % [n.id(), n.type])])
		if pick.type == MapNode.BOSS and RunState.data.act == 1:
			_act1_boss_reached = true
		view.node_chosen.emit(pick.id())
		return


## Prefers a Hearth when hurt, then events and treasure, then fights.
func _pick_node(nodes: Array[MapNode]) -> MapNode:
	if policy != null:
		return _pick_node_policy(nodes)
	var run: RunData = RunState.data
	var hurt: bool = run.hp < run.max_hp / 2
	var order: Array[StringName] = [MapNode.TREASURE, MapNode.EVENT, MapNode.MERCHANT, MapNode.FIGHT, MapNode.HEARTH, MapNode.ELITE]
	if hurt:
		order = [MapNode.HEARTH, MapNode.MERCHANT, MapNode.TREASURE, MapNode.EVENT, MapNode.FIGHT, MapNode.ELITE]
	for t: StringName in order:
		for n: MapNode in nodes:
			if n.type == t:
				return n
	return nodes[0]


# --- Event, merchant ------------------------------------------------------------------

func _event(gen: int) -> void:
	var scene: Node = get_tree().current_scene
	var chosen: bool = false
	while _alive(gen):
		await _wait(TICK_S * 2.0)
		if not _alive(gen) or SceneRouter.is_transitioning():
			continue
		if _settle_roll_panel():
			continue
		var box: Container = scene.get("_choices") as Container
		if not chosen and box != null and box.is_visible_in_tree():
			for c: Node in box.get_children():
				var b := c as Button
				if b != null and not b.disabled and b.visible:
					_log("event %s: choose '%s'" % [RunState.data.node_state.get("event_id", "?"), b.text.replace("\n", " ")])
					b.pressed.emit()
					chosen = true
					break
			if chosen:
				continue
		var pressed: String = _press_any(["Continue", "Fight!", "Next hand"])
		if pressed != "":
			_log("event: pressed '%s'" % pressed)
			if pressed == "Next hand":
				chosen = false
			continue
		# A pending pick (stat or spell scroll): first offered button.
		var result_box: Container = scene.get("_result_box") as Container
		if result_box != null:
			var picks: Array[Node] = result_box.find_children("*", "Button", true, false)
			if not picks.is_empty() and not (picks[0] as Button).disabled:
				_log("event: pick '%s'" % (picks[0] as Button).text)
				(picks[0] as Button).pressed.emit()
				continue
		if policy != null and _scene_t > 12.0 and _press_generic_choice("event"):
			continue
		if _scene_t > 45.0:
			_soft_lock("event %s never finished" % RunState.data.node_state.get("event_id", "?"))
			return


func _merchant(gen: int) -> void:
	var scene: Node = get_tree().current_scene
	await _wait(0.6)
	var shop: MerchantStock = scene.get("_shop") as MerchantStock
	if shop != null:
		for slot: int in 12:
			if shop.unavailable_reason(slot).is_empty() and shop.display_name(slot) != "":
				_log("merchant: buy %s for %d (gold %d)" % [shop.display_name(slot), shop.price_of(slot), RunState.data.gold])
				scene.call(&"_on_card", slot)
				await _wait(0.6)
				_press_any(["Buy"])
				await _wait(0.6)
				break
	await _press_loop(gen, ["Leave"])


# --- Combat ----------------------------------------------------------------------------

func _combat(gen: int) -> void:
	var room: Node = get_tree().current_scene
	var run: RunData = RunState.data
	var kind: String = str(run.node_state.get("kind", ""))
	_log("combat: %s room=%s boss=%s" % [kind, room.get("room_id"), run.node_state.get("boss_id", "")])
	var shot_mid: bool = false
	while _alive(gen):
		await _wait(0.5)
		if not _alive(gen):
			return
		if not shot_mid and _scene_t > 7.0:
			shot_mid = true
			await _shot("%s_fight" % kind)
		if int(_scene_t * 2.0) % 10 == 0:
			_combat_status(room)
		if _scene_t > watchdog_s:
			_soft_lock("combat in %s lasted over 240 s (alive %d)" % [room.get("room_id"), (room.get("_alive") as Array).size()])
			return


func _combat_status(room: Node) -> void:
	var player: Node2D = room.get("_player") as Node2D
	if player == null or not is_instance_valid(player):
		return
	var alive: Array = room.get("_alive") as Array
	var t: Node2D = _nearest_enemy(room, player)
	var h: Health = player.get(&"health") as Health
	_log("combat status hp=%d pos=%s alive=%d target=%s at %s" % [h.hp if h != null else -1, player.global_position.round(),
		alive.size(), str(t.get(&"enemy_id")) if t != null else "-", t.global_position.round() if t != null else Vector2.ZERO])


func _physics_process(delta: float) -> void:
	_update_taps()
	if _quitting or not (_scene == &"combat_room" or _scene == &"boss_room") or SceneRouter.is_transitioning():
		return
	var room: Node = get_tree().current_scene
	if room == null or get_tree().paused:
		return
	var player: Node2D = room.get("_player") as Node2D
	if player == null or not is_instance_valid(player):
		return
	_roll_cd = maxf(0.0, _roll_cd - delta)
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_item_cd = maxf(0.0, _item_cd - delta)
	_jump_t = maxf(0.0, _jump_t - delta)
	var health: Health = player.get(&"health") as Health
	if tele != null:
		_batch_hook_player(player, health)
	if health == null or health.hp <= 0:
		_release_all()
		return
	if policy != null:
		_policy_combat(room, player, health, delta)
		return
	if guard_until_boss and _runs_done == 0 and not _act1_boss_reached and health.hp < health.max_hp / 3:
		health.heal(health.max_hp)
	if health.hp < health.max_hp * 0.35 and _item_cd <= 0.0:
		_item_cd = 3.0
		_tap(&"use_item")
	var target: Node2D = _nearest_enemy(room, player)
	var goal: Vector2
	var fighting: bool = target != null
	if fighting:
		goal = target.global_position
	else:
		var built: Dictionary = room.get("_built")
		var exit: RoomDoor = built.get("exit") as RoomDoor if built != null else null
		if exit == null:
			_release_all()
			return
		goal = exit.centre() + Vector2(0, 16)
	var dx: float = goal.x - player.global_position.x
	var dy: float = goal.y - player.global_position.y
	var reach: float = 34.0 if fighting else 4.0
	# Roll away from a tell.
	if fighting and _roll_cd <= 0.0 and absf(dx) < 90.0 and _is_telling(target):
		_hold(&"move_left", dx > 0.0)
		_hold(&"move_right", dx < 0.0)
		_tap(&"dash")
		_roll_cd = 1.1
		return
	_hold(&"move_right", dx > reach)
	_hold(&"move_left", dx < -reach)
	if fighting and absf(dx) <= reach + 14.0 and absf(dy) < 48.0 and _attack_cd <= 0.0:
		_tap(&"heavy" if (Engine.get_physics_frames() % 7) == 0 else &"attack")
		_attack_cd = 0.18
	# Mara's teaching room: practise the jump and the roll too, so the door opens.
	if fighting and room.get("teaching") != null and _roll_cd <= 0.0:
		_tap(&"dash" if _teach_flip else &"jump", 6)
		_teach_flip = not _teach_flip
		_roll_cd = 1.2
	# Jump to platforms, over walls, or when stuck.
	var moved: float = absf(player.global_position.x - _last_x)
	_last_x = player.global_position.x
	_stuck_t = _stuck_t + delta if moved < 0.2 and absf(dx) > reach + 2.0 else 0.0
	var body := player as CharacterBody2D
	var wall: bool = body != null and body.is_on_wall()
	var floor_contact: bool = body == null or body.is_on_floor()
	if _jump_t <= 0.0 and floor_contact and ((dy < -40.0 and absf(dx) < 140.0) or wall or _stuck_t > 0.4):
		_tap(&"jump", 16)
		_jump_t = 0.5
		_air_jump_ready = dy < -90.0 or wall
		_stuck_t = 0.0
	elif _air_jump_ready and body != null and not floor_contact and body.velocity.y >= -20.0:
		# Double jump at the apex to reach the high shelves.
		_tap(&"jump", 14)
		_air_jump_ready = false
	if dy > 40.0 and absf(dx) < 60.0 and _jump_t <= 0.0 and floor_contact:
		_hold(&"move_down", true)
		_tap(&"jump", 4)
		_jump_t = 0.6
	elif dy <= 40.0:
		_hold(&"move_down", false)


func _nearest_enemy(room: Node, player: Node2D) -> Node2D:
	var best: Node2D = null
	var best_d: float = INF
	var alive: Variant = room.get("_alive")
	if not (alive is Array):
		return null
	for e: Variant in alive:
		var body := e as Node2D
		if body == null or not is_instance_valid(body):
			continue
		if body.has_method(&"is_dead") and bool(body.call(&"is_dead")):
			continue
		var d: float = body.global_position.distance_to(player.global_position)
		if d < best_d:
			best_d = d
			best = body
	return best


func _is_telling(body: Node2D) -> bool:
	var brain: Variant = body.get(&"brain")
	if brain == null:
		return false
	return int((brain as Object).get(&"state")) == EnemyBrain.State.WINDUP


# --- Input -----------------------------------------------------------------------------

## Real input: an InputEventAction goes through the whole input pipeline
## (_input, _unhandled_input and the polled action state alike).
func _send(action: StringName, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	ev.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(ev)


func _hold(action: StringName, on: bool) -> void:
	if on and not _held.has(action):
		_send(action, true)
		_held[action] = true
	elif not on and _held.has(action):
		_send(action, false)
		_held.erase(action)


func _tap(action: StringName, frames: int = 2) -> void:
	_send(action, true)
	_tap_left[action] = frames


func _update_taps() -> void:
	for a: StringName in _tap_left.keys():
		_tap_left[a] = int(_tap_left[a]) - 1
		if int(_tap_left[a]) <= 0:
			_tap_left.erase(a)
			if not _held.has(a):
				_send(a, false)


func _release_all() -> void:
	for a: StringName in _held.keys():
		_send(a, false)
	_held.clear()
	for a: StringName in _tap_left.keys():
		_send(a, false)
	_tap_left.clear()


# --- Batch play: policies and telemetry (proof kit) -------------------------------

## Reads the batch arguments. Policy numbers come from
## data/balance/debug.json "bot_policies".
func _batch_args(args: PackedStringArray) -> void:
	_headless = DisplayServer.get_name() == "headless"
	var bot_name: String = ""
	var route_name: String = ""
	for a: String in args:
		if a.begins_with("--bot="):
			bot_name = a.trim_prefix("--bot=")
		elif a.begins_with("--route-policy="):
			route_name = a.trim_prefix("--route-policy=")
		elif a.begins_with("--seed="):
			fixed_seed = a.trim_prefix("--seed=").to_int()
		elif a.begins_with("--telemetry="):
			telemetry_path = a.trim_prefix("--telemetry=")
		elif a.begins_with("--watchdog="):
			watchdog_s = maxf(30.0, a.trim_prefix("--watchdog=").to_float())
	if bot_name != "":
		policy = BotPolicy.from_config(bot_name, route_name, _policy_config())
	if telemetry_path != "":
		tele = NightTelemetry.new()
		if policy == null:
			policy = BotPolicy.from_config("average", route_name, _policy_config())
	_brng.seed = fixed_seed if fixed_seed >= 0 else int(Time.get_ticks_usec())
	if policy != null:
		_log("batch policy=%s route=%s seed=%d telemetry=%s headless=%s" % [policy.name, policy.route, fixed_seed, telemetry_path, _headless])


func _policy_config() -> Dictionary:
	var f: FileAccess = FileAccess.open("res://data/balance/debug.json", FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary and (parsed as Dictionary).get("bot_policies") is Dictionary:
		return (parsed as Dictionary)["bot_policies"]
	return {}


func _class_id() -> String:
	var run: RunData = RunState.data
	if run.class_id != "":
		return run.class_id
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--class="):
			return a.trim_prefix("--class=")
	return ""


func _on_run_started_batch(_run_id: int) -> void:
	if _night_on:
		return
	_night_on = true
	var run: RunData = RunState.data
	tele.begin(run.run_seed, policy.name, policy.route, _class_id(), _t)
	_gold_seen = run.gold
	_luck_seen = run.luck
	_hp_seen = run.hp
	_act_seen = run.act
	tele.set_extra("batch_seed", fixed_seed)
	tele.set_extra("tale", run.tale_id)
	tele.set_extra("fortune", run.fortune_result_id)
	tele.set_extra("background", run.background_id)
	tele.set_extra("start_hp", run.max_hp)
	tele.set_extra("start_gold", run.gold)
	tele.set_extra("start_luck", run.luck)
	for k: String in ["stakes", "house_stakes", "assist", "gentle_nights", "keepsake_id"]:
		if run.run_flags.has(k):
			tele.set_extra(k if k != "house_stakes" else "stakes", run.run_flags[k])


func _on_roll_batch(result: RefCounted) -> void:
	if not _night_on or result == null:
		return
	var r := result as RollResult
	if r == null or r.kind == &"attack":
		return
	tele.on_check(r.is_crit, r.is_fumble)


func _relic_ids() -> Array:
	var out: Array = []
	for r: Dictionary in RunState.data.relics:
		out.append(str(r.get("id", "")))
	return out


## Scene change bookkeeping for telemetry: rooms open and close, acts end.
func _batch_scene(id: StringName) -> void:
	if tele == null or not _night_on:
		return
	var run: RunData = RunState.data
	if tele.in_room():
		tele.leave_room(_t, run.hp, run.hp > 0)
	if run.act != _act_seen:
		tele.on_act_end(_act_seen, _relic_ids())
		_act_seen = run.act
	if id == &"combat_room" or id == &"boss_room":
		var kind: String = str(run.node_state.get("kind", "fight"))
		var rid: String = str(run.node_state.get("boss_id", run.node_state.get("room_id", "")))
		tele.enter_room(run.act, run.row, kind, rid, _t, run.hp)
		_reads.clear()
		_tells.clear()


func _poll_economy() -> void:
	var run: RunData = RunState.data
	if run.status != RunData.STATUS_ACTIVE:
		return
	if run.gold != _gold_seen:
		tele.on_gold(_gold_seen, run.gold)
		_gold_seen = run.gold
	if run.luck != _luck_seen:
		tele.on_luck(_luck_seen, run.luck)
		_luck_seen = run.luck


## Connects to the player once per room: hurt for damage taken, hit_dealt
## for crits and fumbles, and keeps the HP watermark for attribution.
func _batch_hook_player(player: Node2D, health: Health) -> void:
	if not _night_on or health == null:
		return
	if _hooked != player:
		_hooked = player
		_hp_seen = health.hp
		var hb: Variant = player.get(&"hurtbox")
		if hb is Hurtbox:
			(hb as Hurtbox).hurt.connect(_on_player_hurt.bind(health))
		if player.has_signal(&"hit_dealt"):
			player.connect(&"hit_dealt", _on_hit_dealt)
		return
	# HP lost outside a hurtbox hit (pits, scripted damage): environment.
	if health.hp < _hp_seen:
		tele.on_damage("environment", "fall_or_hazard", _hp_seen - health.hp, "hazard")
	elif health.hp > _hp_seen:
		tele.on_heal(health.hp - _hp_seen)
	_hp_seen = health.hp


func _on_player_hurt(info: HitInfo, health: Health) -> void:
	if not _night_on or info == null:
		return
	var loss: int = _hp_seen - health.hp
	_hp_seen = health.hp
	if loss <= 0:
		return
	var src: Array[String] = describe_source(info)
	var tell: String = _tell_class(info)
	tele.on_damage(src[0], src[1], loss, tell)
	var motor: Variant = _hooked.get(&"motor") if _hooked != null else null
	var dist: float = info.source.global_position.distance_to(_hooked.global_position) if info.source is Node2D and is_instance_valid(info.source) and _hooked != null else -1.0
	_log("hurt %d by %s:%s (%s) dist=%d state=%s roll_cd=%.2f evade=%.2f" % [loss, src[0], src[1], tell, int(dist),
		str((motor as Object).get(&"state")) if motor != null else "?", _roll_cd, _evade_t])


func _on_hit_dealt(_target: Variant, info: HitInfo) -> void:
	if _night_on and info != null and info.roll != null:
		tele.on_swing(info.swing_id, info.roll.is_crit, info.roll.is_fumble)


## [enemy id, attack id] for an enemy hit, as far as the hit tells.
static func describe_source(info: HitInfo) -> Array[String]:
	var src: Object = info.source if info.source != null and is_instance_valid(info.source) else null
	var enemy: String = info.attacker_id
	var attack: String = ""
	if src is EnemyBody:
		var body := src as EnemyBody
		enemy = body.enemy_id
		attack = body.brain.current.id if body.brain != null and body.brain.current != null else "contact"
	elif src is EnemyProjectile:
		var proj := src as EnemyProjectile
		if proj.owner_body != null and is_instance_valid(proj.owner_body):
			enemy = proj.owner_body.enemy_id
		attack = "shot_" + String(proj.style)
	elif src != null:
		var e: Variant = src.get(&"enemy_id")
		if e != null and str(e) != "":
			enemy = str(e)
		if info.has_tag(&"hazard"):
			attack = "hazard_" + String(info.element)
		elif info.has_tag(&"dot"):
			attack = String(info.element) + "_tick"
		else:
			attack = src.get_class().to_snake_case()
	if attack == "" and info.has_tag(&"hazard"):
		attack = "hazard_" + String(info.element)
	return [enemy, attack]


## Appends the night's record to the telemetry file (one JSON line).
func _write_record(outcome: String, result: Dictionary) -> void:
	_record_done = true
	var run: RunData = RunState.data
	var rec: Dictionary = tele.finish(outcome, run.act, run.row, result, _t, run.hp)
	rec["level"] = run.level
	rec["watchdog_s"] = watchdog_s
	# Keys other lanes stamp on the result (stakes, assist, keepsakes...).
	var extra: Dictionary = {}
	for k: Variant in result.keys():
		if not (str(k) in KNOWN_RESULT_KEYS):
			extra[str(k)] = result[k]
	rec["result_extra"] = extra
	var path: String = telemetry_path
	if not path.is_absolute_path() and not path.begins_with("user://") and not path.begins_with("res://"):
		path = "res://" + path
	path = ProjectSettings.globalize_path(path)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f == null:
		_log("TELEMETRY could not open %s" % path)
		return
	f.seek_end()
	f.store_line(JSON.stringify(rec))
	f.close()
	_log("TELEMETRY night written: %s act %d row %d killer '%s'" % [outcome, int(rec["act"]), int(rec["row"]), rec.get("killer", "")])


func _pick_node_policy(nodes: Array[MapNode]) -> MapNode:
	var run: RunData = RunState.data
	var hp_frac: float = float(run.hp) / float(maxi(run.max_hp, 1))
	var view: Array = []
	for n: MapNode in nodes:
		var lane: String = str(n.content.get("lane", n.content.get("route", "")))
		view.append({"type": String(n.type), "lane": lane})
	var i: int = maxi(policy.pick_node(view, hp_frac), 0)
	if tele != null and _night_on:
		tele.on_node(nodes[i].act, nodes[i].row, String(nodes[i].type), policy.route_tag(view[i], hp_frac))
	return nodes[i]


## Presses a button on a panel the bot does not know, choosing by route
## mode. Returns true when it pressed one.
func _press_generic_choice(where: String) -> bool:
	var all: Array[Button] = _buttons()
	if all.is_empty():
		return false
	var labels: Array = []
	for b: Button in all:
		labels.append((b.text + " " + String(b.accessibility_name)).strip_edges())
	var run: RunData = RunState.data
	var i: int = policy.pick_choice(labels, float(run.hp) / float(maxi(run.max_hp, 1)))
	if i < 0:
		return false
	_log("%s: generic choice '%s' of %s" % [where, labels[i], labels])
	if tele != null and _night_on:
		tele.on_choice(where, str(labels[i]))
	all[i].pressed.emit()
	return true


## The opening story (design/gdd/opening-story.md): the bot skips it, as a
## player can by holding Cancel, so a batch night goes straight to the
## tavern (the bot stuck here for 60 s and soft-locked).
func _prologue(gen: int) -> void:
	await _wait(0.5)
	if not _alive(gen):
		return
	var room: Node = get_tree().current_scene
	var view: Node = _find_by_method(room, &"end") if room != null else null
	if view != null:
		_log("prologue: skip")
		view.call(&"end", true)
	else:
		await _generic_scene(gen)


# The first node under [param root] (itself included) with [param method].
func _find_by_method(root: Node, method: StringName) -> Node:
	if root.has_method(method):
		return root
	for c: Node in root.get_children():
		var hit: Node = _find_by_method(c, method)
		if hit != null:
			return hit
	return null


## Any scene the bot has no script for: settle rolls, then press choices.
func _generic_scene(gen: int) -> void:
	while _alive(gen):
		await _wait(TICK_S * 3.0)
		if not _alive(gen) or SceneRouter.is_transitioning():
			continue
		if _settle_roll_panel():
			continue
		if _scene_t > 2.0:
			_press_generic_choice(String(_scene))
		if _scene_t > 60.0:
			_soft_lock("unknown scene %s never finished" % _scene)
			return


## Enemy entries for [method BotPolicy.pick_target], with the bodies.
func _enemy_view(room: Node, player: Node2D) -> Array:
	var out: Array = []
	var alive: Variant = room.get("_alive")
	if not (alive is Array):
		return out
	# Summons (the Warden's grunts) are not in the room's list: add them.
	var all: Array = (alive as Array).duplicate()
	for e: Variant in alive:
		if is_instance_valid(e) and e is EnemyBody:
			for s: Variant in (e as EnemyBody).summons:
				if is_instance_valid(s) and not all.has(s):
					all.append(s)
	for e: Variant in all:
		if not is_instance_valid(e):
			continue
		var body := e as EnemyBody
		if body == null or not is_instance_valid(body) or body.health == null or body.health.is_dead():
			continue
		var ranged: bool = false
		for a: EnemyAttack in body.def.attacks:
			if a.kind in [&"projectile", &"lob", &"die"]:
				ranged = true
		var flying: bool = String(body.def.param("move", "walker")) == "flyer"
		out.append({"body": body, "dist": body.global_position.distance_to(player.global_position), "ranged": ranged, "flying": flying})
	return out


## Policy combat: read tells as eyes would (only WINDUP state that is on
## screen, after this skill's reaction time, with its read chance decided
## once per tell), evade by rolling or stepping out, pick targets, mix
## light, heavy and spell inputs, drink when low.
func _policy_combat(room: Node, player: Node2D, health: Health, delta: float) -> void:
	var hp_frac: float = float(health.hp) / float(maxi(health.max_hp, 1))
	if policy.wants_item(hp_frac) and _item_cd <= 0.0:
		_item_cd = 3.0
		_tap(&"use_item")
	_evade_t = maxf(0.0, _evade_t - delta)
	var foes: Array = _enemy_view(room, player)
	_observe_tells(foes, player)
	if _evade_t <= 0.0 and _hazard_escape(room, player):
		return
	if _dodge_incoming(room, player):
		return
	if _evade_t > 0.0:
		_hold(&"move_right", _evade_dir > 0.0)
		_hold(&"move_left", _evade_dir < 0.0)
		return
	# Tells: every enemy in its windup that this policy reads.
	for f: Dictionary in foes:
		var body: EnemyBody = f["body"]
		var brain: EnemyBrain = body.brain
		if brain == null or brain.state != EnemyBrain.State.WINDUP:
			continue
		var key: String = "%d:%d" % [body.get_instance_id(), int((brain.clock - brain.state_time) * 100.0)]
		if not _reads.has(key):
			_reads[key] = policy.reads_tell(_brng.randf())
		if not bool(_reads[key]) or not policy.can_react(brain.state_time):
			continue
		var ranged_tell: bool = brain.current != null and brain.current.kind in [&"projectile", &"lob", &"die"]
		var d: float = float(f["dist"])
		var away: float = -1.0 if body.global_position.x > player.global_position.x else 1.0
		if ranged_tell:
			# Dodge through the shot: roll as the tell ends.
			if d < 520.0 and brain.state_left <= policy.roll_lead_s + 0.04 and _roll_cd <= 0.0:
				_hold(&"move_right", away < 0.0)
				_hold(&"move_left", away > 0.0)
				_tap(&"dash")
				_roll_cd = 0.9
				return
			continue
		var a: EnemyAttack = brain.current
		var reach_px: float = (a.range_max if a != null and a.range_max < 2000.0 else 150.0) + policy.melee_margin_px
		if d > reach_px:
			# Out of reach now: do not walk into the swing before it lands.
			if d < reach_px + RUN_SPEED_PX * brain.state_left + 40.0:
				_hold(&"move_right", false)
				_hold(&"move_left", false)
				return
			continue
		if not _reads.has(key + ":kind"):
			_reads[key + ":kind"] = policy.evade_kind(_brng.randf(), false)
		# Walking out only works when there is time to clear the reach.
		var can_walk_out: bool = (reach_px - d) < RUN_SPEED_PX * maxf(brain.state_left - policy.reaction_s, 0.0)
		if (_reads[key + ":kind"] == &"roll" or not can_walk_out) and _roll_cd <= 0.0:
			# Hold still out of the swing's way, then roll as it lands so
			# the roll's invulnerability covers the hit.
			if brain.state_left > policy.roll_lead_s:
				_hold(&"move_right", false)
				_hold(&"move_left", false)
				return
			_hold(&"move_right", away > 0.0)
			_hold(&"move_left", away < 0.0)
			_tap(&"dash")
			_roll_cd = 0.9
		else:
			_evade_dir = away
			_evade_t = brain.state_left + (a.active_s if a != null else 0.15) + 0.1
		return
	var target: Node2D = null
	var ti: int = policy.pick_target(foes)
	if ti >= 0:
		target = foes[ti]["body"]
	var goal: Vector2
	var fighting: bool = target != null
	if fighting:
		goal = target.global_position
	else:
		var built: Variant = room.get("_built")
		var exit: RoomDoor = (built as Dictionary).get("exit") as RoomDoor if built is Dictionary else null
		if exit == null:
			_release_all()
			return
		goal = exit.centre() + Vector2(0, 16)
	var dx: float = goal.x - player.global_position.x
	var dy: float = goal.y - player.global_position.y
	var reach: float = 34.0 if fighting else 4.0
	_hold(&"move_right", dx > reach)
	_hold(&"move_left", dx < -reach)
	_hop_hazard_ahead(player, dx, reach)
	if fighting and absf(dx) <= reach + 14.0 and absf(dy) < 48.0 and _attack_cd <= 0.0:
		var has_mana: bool = RunState.data.spell_id != "" and int(player.get(&"mana")) >= 40
		_tap(policy.swing_kind(_brng.randf(), has_mana))
		_attack_cd = policy.attack_cd_s
	_climb(player, dx, dy, reach, delta)


## Jumps to platforms, over walls, when stuck, and drops through floors.
func _climb(player: Node2D, dx: float, dy: float, reach: float, delta: float) -> void:
	var moved: float = absf(player.global_position.x - _last_x)
	_last_x = player.global_position.x
	_stuck_t = _stuck_t + delta if moved < 0.2 and absf(dx) > reach + 2.0 else 0.0
	var body := player as CharacterBody2D
	var wall: bool = body != null and body.is_on_wall()
	var floor_contact: bool = body == null or body.is_on_floor()
	if _jump_t <= 0.0 and floor_contact and ((dy < -40.0 and absf(dx) < 140.0) or wall or _stuck_t > 0.4):
		_tap(&"jump", 16)
		_jump_t = 0.5
		_air_jump_ready = dy < -90.0 or wall
		_stuck_t = 0.0
	elif _air_jump_ready and body != null and not floor_contact and body.velocity.y >= -20.0:
		_tap(&"jump", 14)
		_air_jump_ready = false
	if dy > 40.0 and absf(dx) < 60.0 and _jump_t <= 0.0 and floor_contact:
		_hold(&"move_down", true)
		_tap(&"jump", 4)
		_jump_t = 0.6
	elif dy <= 40.0:
		_hold(&"move_down", false)


## With --seed: reseeds the cosmetic generator the tavern draws its visit
## seed from (TavernDirector.ensure_visit), just before the night starts, so
## the same --seed gives the same run seed, Tale offer and map.
func _seed_visit() -> void:
	if fixed_seed >= 0 and Rng.streams != null:
		Rng.streams.cosmetic().seed = StableHash.fnv1a64("batch:%d" % fixed_seed)


# --- Hazards seen as a player sees them ---------------------------------------------

## Room hazards (spike traps, mould) of [param room], cached per room.
func _room_hazards(room: Node) -> Array:
	if _hazard_room != room:
		_hazard_room = room
		_hazards = room.find_children("*", "RoomHazard", true, false)
	return _hazards


## [left x, right x, floor y] of a hazard's floor run.
static func hazard_span(h: RoomHazard) -> Vector3:
	var o: Vector2 = h.global_position + h.run_origin_px()
	return Vector3(o.x, o.x + h.run_width_px(), o.y + 16.0)


## True when a hazard hurts right now or is visibly about to: mould always,
## a spike trap in its warning (rattling) or extended phase.
static func hazard_live(h: RoomHazard) -> bool:
	if h is SpikeTrap:
		return (h as SpikeTrap).phase != SpikeTrap.Phase.DORMANT
	return h is MouldPatch


## Walks out of a live hazard the player stands in, toward its nearer edge,
## when this policy reads it (once per hazard and warning). Returns true
## when it is steering.
func _hazard_escape(room: Node, player: Node2D) -> bool:
	var feet: Vector2 = player.global_position
	for v: Variant in _room_hazards(room):
		var h := v as RoomHazard
		if h == null or not is_instance_valid(h) or h.cells.is_empty() or not hazard_live(h):
			continue
		var span: Vector3 = hazard_span(h)
		if feet.x < span.x - 6.0 or feet.x > span.y + 6.0 or absf(feet.y - span.z) > 12.0:
			continue
		var cycle: int = int(_t / 3.0) if h is SpikeTrap else 0
		var key: String = "hz:%d:%d" % [h.get_instance_id(), cycle]
		if not _reads.has(key):
			_reads[key] = policy.reads_tell(_brng.randf())
		if not bool(_reads[key]):
			continue
		var right: bool = (span.y - feet.x) < (feet.x - span.x)
		_hold(&"move_right", right)
		_hold(&"move_left", not right)
		var body := player as CharacterBody2D
		if body != null and body.is_on_floor() and _jump_t <= 0.0 and (span.y - span.x) > 40.0:
			_tap(&"jump", 10)
			_jump_t = 0.5
		return true
	return false


## Jumps a live hazard lying just ahead on the way to the goal.
func _hop_hazard_ahead(player: Node2D, dx: float, reach: float) -> void:
	if absf(dx) <= reach or _jump_t > 0.0:
		return
	var body := player as CharacterBody2D
	if body == null or not body.is_on_floor():
		return
	var feet: Vector2 = player.global_position
	var dir: float = signf(dx)
	for v: Variant in _hazards:
		var h := v as RoomHazard
		if h == null or not is_instance_valid(h) or h.cells.is_empty() or not hazard_live(h):
			continue
		var span: Vector3 = hazard_span(h)
		if absf(feet.y - span.z) > 12.0:
			continue
		var edge: float = span.x if dir > 0.0 else span.y
		var gap: float = (edge - feet.x) * dir
		if gap > 0.0 and gap < 28.0:
			var key: String = "hop:%d:%d" % [h.get_instance_id(), int(_t / 3.0)]
			if not _reads.has(key):
				_reads[key] = policy.reads_tell(_brng.randf())
			if bool(_reads[key]):
				_tap(&"jump", 14)
				_jump_t = 0.5
				_air_jump_ready = (span.y - span.x) > 64.0
			return


## What the bot had seen before [param info] landed (see
## [method NightTelemetry.on_damage]).
func _tell_class(info: HitInfo) -> String:
	var src: Object = info.source if info.source != null and is_instance_valid(info.source) else null
	var body: Object = src
	if src is EnemyProjectile:
		var owner_body: Variant = (src as EnemyProjectile).owner_body
		body = owner_body if is_instance_valid(owner_body) else null
	if body == null or not (body is EnemyBody):
		return "hazard" if info.has_tag(&"hazard") or info.has_tag(&"dot") or src is RoomHazard else "no_tell"
	var seen: Variant = _tells.get(body.get_instance_id())
	if not (seen is Dictionary) or _t - float((seen as Dictionary)["t"]) > 4.0:
		return "no_tell"
	if not bool(seen["onscreen"]):
		return "offscreen"
	return "read" if bool(seen["read"]) else "missed"


## Notes every tell on screen this frame: whether this policy reads it
## (decided once per tell) and whether it was in view.
func _observe_tells(foes: Array, player: Node2D) -> void:
	for f: Dictionary in foes:
		var body: EnemyBody = f["body"]
		var brain: EnemyBrain = body.brain
		if brain == null or brain.state != EnemyBrain.State.WINDUP:
			continue
		var key: String = "%d:%d" % [body.get_instance_id(), int((brain.clock - brain.state_time) * 100.0)]
		if not _reads.has(key):
			_reads[key] = policy.reads_tell(_brng.randf())
		var off: Vector2 = (body.global_position - player.global_position).abs()
		_tells[body.get_instance_id()] = {"read": bool(_reads[key]), "onscreen": off.x <= VIEW_HALF_W and off.y <= VIEW_HALF_H, "t": _t}


## Shots and charges in flight, seen on screen: a floor shot (rolling barrel,
## shockwave) is jumped, anything else is rolled through, once it is close
## and this policy has read it (decided once per shot) after its reaction
## time. Returns true when it acted this frame.
func _dodge_incoming(room: Node, player: Node2D) -> bool:
	if Engine.get_physics_frames() % 2 == 0:
		_shots = room.find_children("*", "EnemyProjectile", true, false)
	var feet: Vector2 = player.global_position + Vector2(0, -24)
	var body := player as CharacterBody2D
	var grounded: bool = body != null and body.is_on_floor()
	for v: Variant in _shots:
		if not is_instance_valid(v):
			continue
		var p := v as EnemyProjectile
		if p == null or p.velocity.length() < 1.0:
			continue
		var to_me: Vector2 = feet - p.global_position
		if to_me.length() > 150.0 or to_me.dot(p.velocity) <= 0.0:
			continue
		var key: String = "shot:%d" % p.get_instance_id()
		if not _reads.has(key):
			_reads[key] = policy.reads_tell(_brng.randf())
			_reads[key + ":t"] = _t
		if not bool(_reads[key]) or _t - float(_reads[key + ":t"]) < policy.reaction_s:
			continue
		var eta: float = to_me.length() / maxf(p.velocity.length(), 1.0)
		if eta > 0.22:
			continue
		if not is_nan(p.floor_y) and grounded and _jump_t <= 0.0:
			_tap(&"jump", 14)
			_jump_t = 0.5
			return true
		if grounded and _roll_cd <= 0.0:
			var toward: bool = p.velocity.x < 0.0
			_hold(&"move_right", toward)
			_hold(&"move_left", not toward)
			_tap(&"dash")
			_roll_cd = 0.9
			return true
	return false
