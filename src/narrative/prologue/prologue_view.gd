class_name PrologueView
extends Control
## Composition root of the opening story (design/gdd/opening-story.md):
## Page 0, the inn, the coin, the walked road, the arrival on the lane, the
## door and Page 6, in order from [code]balance.prologue[/code]
## ([PrologueScript]). Then the tavern's first arrival, or the title for a
## replay ([member PrologueGate.replay]).
##
## Controls (rule 3): Accept (or a click or tap) completes a typing caption
## and then advances the still scenes; in the walked scenes it only
## completes typing, and at the door it opens the door. Holding Accept or
## Cancel for skip_hold_s skips the whole prologue, with a ring filling in
## the bottom-right corner ("Hold to skip"); on touch, hold the ring.
## Pause (or the window losing focus) asks Resume or Skip prologue. Walking:
## Right or the stick on the road, Left on the lane; touch holds the screen.
## With no input for auto_walk_after_s the walk goes by itself.
##
## Finishing or skipping sets [code]prologue_seen[/code] and saves at once
## ([PrologueGate.mark_seen]); a replay writes nothing.
##
## Debug builds: [code]-- --route=prologue --prologue-scene=<id>
## [--prologue-walk=<px>] [--prologue-caption=<n>] [--prologue-door-open]
## [--prologue-shot=<png> [--prologue-shot-after=<s>]] [--prologue-replay]
## [--reduce-motion][/code] start at a scene and save one evidence frame.

signal finished(skipped: bool)

const TITLE = preload("res://src/ui/title/title_screen.gd")
const THEME_PATH: String = "res://assets/ui/theme.tres"
const ART_DIR: String = "res://assets/art/scenes/prologue/"
## The caption note's width and its gap from the screen's foot.
const CAPTION_W: float = 420.0
const CAPTION_FOOT: float = 10.0
## The skip ring's corner box (touch target).
const RING_BOX := Rect2(640.0 - 64.0, 360.0 - 46.0, 64.0, 46.0)

var data: PrologueScript
## True while replaying from the title.
var is_replay: bool = false
## Clock multiplier (tests run the walk faster).
var time_scale: float = 1.0
## Scene id to start at ("" for the first); set before adding to the tree.
var start_scene: String = ""
## False in tests: the end neither routes nor saves.
var route_on_end: bool = true
var _db: GameDb
var _flags: FlagStore
var _settings: Dictionary = {}
var _reduced: bool = false
var _flashes: bool = true
var _rng: RandomNumberGenerator
var _stage: Control
var _stage_layer: Control
var _fade: ColorRect
var _flood: ColorRect
var _note: PanelContainer
var _note_name: Label
var _note_text: Label
var _prompt: Label
var _ring: Control
var _ring_hint: Label
var _bed: AudioStreamPlayer
var _ending: bool = false
var _paused: bool = false
var _accept: bool = false
var _held_s: float = 0.0
var _hold_counts_touch: bool = false
var _touch_down: bool = false
var _scene: Dictionary = {}
var _walk: PrologueWalk
var _road: PrologueRoad
var _arrival: PrologueArrival
## Typing state for the label being typed now.
var _type_label: Label
var _type_total: int = 0
var _type_t: float = 0.0
## A walked scene's caption: seconds left before it fades.
var _free_left: float = -1.0
var _prompt_left: float = -1.0
var _debug: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	UiShell.install(SceneRouter)
	theme = load(THEME_PATH) as Theme
	_db = GameData.db
	_flags = FlagStore.new(Profile.data, _db) if Profile.data != null and _db != null else null
	data = PrologueScript.new(_db.balance("prologue") if _db != null else {})
	is_replay = PrologueGate.replay
	_read_debug_args()
	_settings = Profile.data.effective_settings() if Profile.data != null else {}
	_reduced = TITLE.reduced_motion(_settings)
	_flashes = TITLE.flashes_allowed(_settings)
	_rng = Rng.streams.cosmetic() if Rng.streams != null else RandomNumberGenerator.new()
	_build_chrome()
	AudioDirector.stop_music(1.0)
	AudioDirector.set_rain_intensity(0.0)
	_run.call_deferred()


func _exit_tree() -> void:
	if not _ending:
		AudioDirector.set_rain_intensity(1.0)


# ---------------------------------------------------------------- the story

func _run() -> void:
	var scenes: Array[Dictionary] = data.scenes()
	var start: int = 0
	if _debug.has("scene"):
		start_scene = str(_debug["scene"])
	for i: int in scenes.size():
		if not start_scene.is_empty() and str(scenes[i].get("id", "")) == start_scene:
			start = i
	for i: int in range(start, scenes.size()):
		if _ending:
			return
		_scene = scenes[i]
		match str(_scene.get("kind", "")):
			PrologueScript.LEDGER:
				await _play_ledger(_scene, i == scenes.size() - 1)
			PrologueScript.STILL:
				await _play_still(_scene)
			PrologueScript.ROAD:
				await _play_road(_scene)
			PrologueScript.ARRIVAL:
				await _play_arrival(_scene)
			PrologueScript.DOOR:
				await _play_door(_scene)
		if _debug.has("scene") and _debug.has("shot"):
			return
	end(false)


## Ends the prologue (finished, or [param skipped]): records it as seen
## unless replaying, saves, and hands over to the tavern or the title.
func end(skipped: bool) -> void:
	if _ending:
		return
	_ending = true
	_stop_bed()
	if PrologueGate.mark_seen(_flags, is_replay) and route_on_end:
		SaveService.request_save(&"prologue")
	AudioDirector.set_rain_intensity(1.0)
	finished.emit(skipped)
	var to: StringName = PrologueGate.exit_scene(is_replay)
	PrologueGate.replay = false
	if is_inside_tree() and route_on_end and not _debug.has("no_route"):
		if to == &"tavern":
			AudioDirector.play_music(&"music_tavern", 2.0)
		SceneRouter.go(to)


## The walk now (road or lane), or null in the still scenes.
func walk() -> PrologueWalk:
	return _walk if _walking() else null


func _play_ledger(scene: Dictionary, last: bool) -> void:
	var page := PrologueLedger.new()
	page.build(data.word("ledger_heading", ""), data.word("ledger_sign", "") if bool(scene.get("red_line", false)) else "")
	await _swap_stage(page)
	for c: Dictionary in PrologueScript.captions(scene):
		AudioDirector.play_sfx(&"prologue_quill")
		await _say(page.body, str(c.get("text", "")), c, true)
		if _ending:
			return
	if bool(scene.get("red_line", false)):
		AudioDirector.play_sfx(&"prologue_quill")
		var t: float = 0.0
		while t < 0.6 and not _ending:
			t += await _tick()
			page.red_line = t / 0.6
		page.show_sign()
		await _hold(1.6)
	if last and not _ending:
		await _fade_to(1.0)


func _play_still(scene: Dictionary) -> void:
	var stage := Control.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art := _picture(str(scene.get("art", "")))
	stage.add_child(art)
	var after: TextureRect = null
	if scene.has("art_after"):
		after = _picture(str(scene["art_after"]))
		after.modulate.a = 0.0
		stage.add_child(after)
	await _swap_stage(stage)
	_play_bed(str(scene.get("bed", "")))
	var swap_at: int = int(scene.get("swap_on_caption", -1))
	var i: int = 0
	for c: Dictionary in PrologueScript.captions(scene):
		if _ending:
			return
		if i == swap_at and after != null:
			await _crossfade(after, 1.2)
		if c.has("cue"):
			AudioDirector.play_sfx(StringName(str(c["cue"])))
		_show_note(str(c.get("speaker", "")))
		await _say(_note_text, str(c.get("text", "")), c, true)
		i += 1
	_hide_note()


func _play_road(scene: Dictionary) -> void:
	var caps: Array[Dictionary] = PrologueScript.captions(scene)
	var triggers: Array = caps.map(func(c: Dictionary) -> float: return float(c.get("trigger_x", 0.0)))
	_walk = PrologueWalk.new(float(scene.get("length_px", 1500.0)), data.num("walk_speed_px_s", 64.0),
		data.num("auto_walk_after_s", 6.0), triggers, float(scene.get("rain_starts_x", INF)), float(scene.get("light_rise_x", INF)))
	_road = PrologueRoad.new()
	_road.build(scene, ART_DIR, _class_entity(), _rain_cfg(), _reduced, _flashes, _rng, _walk.speed)
	if _debug.has("walk"):
		_walk.x = float(_debug["walk"])
		_walk.raining = _walk.x >= _walk.rain_x
		var fired: Array[int] = _walk.step(0.0, 0.0)
		if not fired.is_empty():
			_debug["caption"] = caps[fired[-1]]
	_road.sync(_walk, 0.0)
	await _swap_stage(_road)
	_play_bed(str(scene.get("bed", "")))
	_show_prompt(_walk_words(1), 0.0)
	if _debug.has("caption"):
		_show_note("")
		_start_typing(_note_text, str((_debug["caption"] as Dictionary).get("text", "")))
		_free_left = 30.0
	await _walk_scene(caps, func(d: float) -> void:
		var was_wet: bool = _road.is_wet()
		_road.sync(_walk, d)
		if _road.is_wet() and not was_wet:
			_on_rain_cut())
	_road = null


func _play_arrival(scene: Dictionary) -> void:
	_arrival = PrologueArrival.new()
	_arrival.build(scene, ART_DIR, _rain_cfg(), _reduced, _flashes, _rng)
	var caps: Array[Dictionary] = PrologueScript.captions(scene)
	var triggers: Array = caps.map(func(c: Dictionary) -> float: return float(c.get("trigger_x", 0.0)))
	_walk = PrologueWalk.new(_arrival.length(), data.num("arrival_speed_px_s", 26.0), data.num("auto_walk_after_s", 6.0), triggers)
	if _debug.has("walk"):
		_walk.x = float(_debug["walk"])
	_arrival.sync(_walk)
	await _swap_stage(_arrival)
	_stop_bed()
	_show_prompt(_walk_words(-1), 0.0)
	await _walk_scene(caps, func(_d: float) -> void: _arrival.sync(_walk), -1)
	_arrival = null


func _play_door(scene: Dictionary) -> void:
	var stage := Control.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_picture(str(scene.get("art", ""))))
	var open := _picture(str(scene.get("art_after", "")))
	open.modulate.a = 0.0
	stage.add_child(open)
	var rain := RainLayer.new()
	rain.set_anchors_preset(Control.PRESET_FULL_RECT)
	rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(rain)
	rain.configure(_rain_cfg(), true, false, _rng)
	rain.clear_warmth()
	await _swap_stage(stage)
	var caps: Array[Dictionary] = PrologueScript.captions(scene)
	if caps.is_empty():
		return
	_show_note("")
	await _say(_note_text, str(caps[0].get("text", "")), caps[0], false)
	if not _debug.has("door_open"):
		_show_prompt(data.word("open_door", "Open the door"), 0.0)
		# Waits for Accept; with no input it opens by itself, so it cannot stall.
		var waited: float = 0.0
		_accept = false
		while not _ending and not _take_accept() and waited < data.num("auto_walk_after_s", 6.0) + data.hold_s(str(caps[0].get("text", ""))):
			waited += await _tick()
	if _ending:
		return
	_hide_prompt()
	AudioDirector.play_sfx(&"prologue_door")
	AudioDirector.play_music(&"music_tavern", 3.0)
	# The light floods out (Reduce motion: a gentle fade instead of the flood).
	open.modulate.a = 1.0 if not _reduced else 0.0
	if _reduced:
		await _crossfade(open, 1.0)
	else:
		_flood.color = Color(UiPalette.HEARTH_6, 0.0)
		var t: float = 0.0
		while t < 0.9 and not _ending:
			t += await _tick()
			_flood.color.a = 0.55 * (1.0 - clampf(t / 0.9, 0.0, 1.0)) * (1.0 if t > 0.08 else t / 0.08)
		_flood.color.a = 0.0
	rain.visible = false
	for i: int in range(1, caps.size()):
		_show_note("")
		await _say(_note_text, str(caps[i].get("text", "")), caps[i], true)
	_hide_note()


# A walked scene: input (or the auto-walk) moves the walk; captions fire at
# their distances without stopping it. [param forward] is the input
# direction that walks towards the goal (+1 right, -1 left).
func _walk_scene(caps: Array[Dictionary], place: Callable, forward: int = 1) -> void:
	while not _ending and not _walk.done():
		var d: float = await _tick()
		if _paused:
			continue
		var axis: float = _axis() * float(forward)
		if absf(axis) > 0.1 and _prompt_left < 0.0:
			_prompt_left = 2.0
		for idx: int in _walk.step(d, axis):
			var c: Dictionary = caps[idx]
			if c.has("cue"):
				AudioDirector.play_sfx(StringName(str(c["cue"])))
			_show_note(str(c.get("speaker", "")))
			_start_typing(_note_text, str(c.get("text", "")))
			_free_left = data.type_s(str(c.get("text", ""))) + data.hold_s(str(c.get("text", "")), c)
		if _jump_pressed() and _road != null:
			_road.hop()
		place.call(d)
		if _take_accept():
			_complete_typing()
	# Let the last caption be read before the scene goes.
	while not _ending and _free_left > 0.0:
		await _tick()
	_hide_prompt()


func _on_rain_cut() -> void:
	AudioDirector.set_rain_intensity(1.0)
	AudioDirector.play_sfx(&"prologue_rain_cut")
	_stop_bed()


# ---------------------------------------------------------------- captions

# Types [param text] into [param label], then holds it; Accept completes
# the typing, then (when [param blocking]) ends the hold early.
func _say(label: Label, text: String, caption: Dictionary, blocking: bool) -> void:
	_start_typing(label, text)
	_accept = false
	while not _ending and _type_label != null:
		await _tick()
		if _take_accept():
			_complete_typing()
	if blocking:
		var t: float = 0.0
		var hold: float = data.hold_s(text, caption)
		while not _ending and t < hold:
			t += await _tick()
			if _take_accept():
				break


func _start_typing(label: Label, text: String) -> void:
	label.text = text
	label.visible_characters = 0
	_type_label = label
	_type_total = text.length()
	_type_t = 0.0


func _complete_typing() -> void:
	if _type_label != null:
		_type_label.visible_characters = -1
	_type_label = null


func _show_note(speaker: String) -> void:
	_note_name.text = speaker
	_note_name.visible = not speaker.is_empty()
	_note.visible = true
	_note.modulate.a = 1.0
	_note_text.text = ""
	_place_note()


func _hide_note() -> void:
	_note.visible = false
	_free_left = -1.0


func _place_note() -> void:
	_note.reset_size()
	var top: bool = bool(_scene.get("caption_top", false))
	_note.position = Vector2(roundf((640.0 - _note.size.x) / 2.0), CAPTION_FOOT if top else roundf(360.0 - CAPTION_FOOT - _note.size.y))
	# The walk prompt keeps clear of the caption: top left, or bottom left when the caption is at the top.
	_prompt.position = Vector2(10, 360.0 - 8.0 - _prompt.get_minimum_size().y if top else 8.0)


func _show_prompt(text: String, _delay: float) -> void:
	_prompt.text = text
	_prompt.visible = true
	_prompt.modulate.a = 1.0
	_prompt_left = -1.0


func _hide_prompt() -> void:
	_prompt.visible = false


# ---------------------------------------------------------------- frame clock

func _process(delta: float) -> void:
	if _paused or _ending:
		return
	var d: float = delta * time_scale
	if _type_label != null:
		_type_t += d
		var n: int = int(_type_t * data.num("type_cps", 40.0))
		if n >= _type_total:
			_complete_typing()
		else:
			_type_label.visible_characters = n
		_place_note()
	if _free_left > 0.0 and _type_label == null:
		_free_left -= d
		if _free_left <= 0.0:
			_note.visible = false
	if _prompt_left > 0.0:
		_prompt_left -= d
		_prompt.modulate.a = clampf(_prompt_left / 0.5, 0.0, 1.0)
		if _prompt_left <= 0.0:
			_prompt.visible = false
	_tick_skip(d)


func _tick() -> float:
	await get_tree().process_frame
	return 0.0 if _paused else get_process_delta_time() * time_scale


func _hold(seconds: float) -> void:
	var t: float = 0.0
	while not _ending and t < seconds:
		t += await _tick()
		if _take_accept():
			return


func _tick_skip(d: float) -> void:
	var held: bool = Input.is_action_pressed(&"ui_accept") or Input.is_action_pressed(&"ui_cancel")
	if InputMap.has_action(&"interact"):
		held = held or Input.is_action_pressed(&"interact")
	if _touch_down and _hold_counts_touch:
		held = true
	_held_s = _held_s + d if held else 0.0
	var need: float = data.num("skip_hold_s", 0.8)
	_ring.visible = _held_s > 0.12
	_ring_hint.visible = _ring.visible
	_ring.set_meta(&"fill", clampf(_held_s / need, 0.0, 1.0))
	_ring.queue_redraw()
	if _held_s >= need:
		end(true)


# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if _ending:
		return
	if _paused:
		return
	if InputMap.has_action(&"pause") and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		_pause()
		return
	if event.is_action_pressed(&"ui_accept") or (InputMap.has_action(&"interact") and event.is_action_pressed(&"interact")):
		_accept = true
	elif event is InputEventScreenTouch or (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT):
		var pressed: bool = (event as InputEventScreenTouch).pressed if event is InputEventScreenTouch else (event as InputEventMouseButton).pressed
		if pressed:
			_touch_down = true
			# Holding the ring skips; elsewhere in a walked scene a hold walks.
			_hold_counts_touch = RING_BOX.has_point(_to_local(event)) or not _walking()
			_accept = true
		else:
			_touch_down = false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not _paused and not _ending and is_inside_tree() and not _debug.has("shot"):
		_pause.call_deferred()


func _to_local(event: InputEvent) -> Vector2:
	var p: Vector2 = (event as InputEventScreenTouch).position if event is InputEventScreenTouch else (event as InputEventMouseButton).position
	return get_global_transform_with_canvas().affine_inverse() * p


func _take_accept() -> bool:
	var a: bool = _accept
	_accept = false
	return a


func _walking() -> bool:
	return _walk != null and not _walk.done() and (_road != null or _arrival != null)


func _axis() -> float:
	var a: float = Input.get_axis(&"move_left", &"move_right") if InputMap.has_action(&"move_left") else 0.0
	if absf(a) < 0.2 and _touch_down and not _hold_counts_touch:
		# Touch: holding the screen walks towards the goal.
		a = 1.0 if _arrival == null else -1.0
	return a


func _jump_pressed() -> bool:
	return InputMap.has_action(&"jump") and Input.is_action_just_pressed(&"jump")


func _pause() -> void:
	_paused = true
	_held_s = 0.0
	var d := ConfirmDialog.new()
	add_child(d)
	d.ask(data.word("paused", "The road waits."), data.word("skip", "Skip prologue"), data.word("resume", "Resume"))
	var skip: bool = await d.answered
	_paused = false
	_accept = false
	if skip:
		end(true)


# ---------------------------------------------------------------- staging

func _build_chrome() -> void:
	var back := ColorRect.new()
	back.color = UiPalette.INK
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	_stage_layer = Control.new()
	_stage_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage_layer)
	_flood = ColorRect.new()
	_flood.color = Color(UiPalette.HEARTH_6, 0.0)
	_flood.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flood.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flood)
	_note = PanelContainer.new()
	_note.theme_type_variation = &"PanelNote"
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_note.visible = false
	UiKit.use_ink(_note)
	add_child(_note)
	var pad := MarginContainer.new()
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right"]:
		pad.add_theme_constant_override(&"margin_" + side, 6)
	for side: String in ["top", "bottom"]:
		pad.add_theme_constant_override(&"margin_" + side, 2)
	_note.add_child(pad)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override(&"separation", 1)
	pad.add_child(v)
	_note_name = Label.new()
	_note_name.theme_type_variation = &"LabelInkMicro"
	_note_name.add_theme_color_override(&"font_color", UiPalette.BLOOD)
	_note_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_note_name)
	_note_text = Label.new()
	_note_text.theme_type_variation = &"LabelInk"
	_note_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note_text.custom_minimum_size = Vector2(CAPTION_W, 0)
	_note_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(_note_text)
	_prompt = Label.new()
	_prompt.theme_type_variation = &"LabelMicro" if has_theme_stylebox(&"normal", &"LabelMicro") else &""
	_prompt.add_theme_color_override(&"font_color", UiPalette.STRAW)
	_prompt.add_theme_color_override(&"font_outline_color", UiPalette.INK)
	_prompt.add_theme_constant_override(&"outline_size", 3)
	_prompt.position = Vector2(10, 8)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.visible = false
	add_child(_prompt)
	_ring = Control.new()
	_ring.position = RING_BOX.position
	_ring.size = RING_BOX.size
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.visible = false
	_ring.draw.connect(_draw_ring)
	add_child(_ring)
	_ring_hint = Label.new()
	_ring_hint.text = data.word("skip_hint", "Hold to skip")
	_ring_hint.add_theme_color_override(&"font_color", UiPalette.BONE)
	_ring_hint.add_theme_color_override(&"font_outline_color", UiPalette.INK)
	_ring_hint.add_theme_constant_override(&"outline_size", 3)
	_ring_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring_hint.visible = false
	add_child(_ring_hint)
	_ring_hint.position = Vector2(RING_BOX.position.x - _ring_hint.get_minimum_size().x + 18.0, RING_BOX.end.y - 26.0)
	_fade = ColorRect.new()
	_fade.color = Color(UiPalette.INK, 1.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	_bed = AudioStreamPlayer.new()
	_bed.bus = &"Ambience" if AudioServer.get_bus_index(&"Ambience") != -1 else &"SFX"
	add_child(_bed)


func _draw_ring() -> void:
	var fill: float = float(_ring.get_meta(&"fill", 0.0))
	var c := Vector2(RING_BOX.size.x - 22.0, RING_BOX.size.y - 20.0)
	_ring.draw_circle(c, 11.0, Color(UiPalette.INK, 0.75))
	_ring.draw_arc(c, 9.0, 0.0, TAU, 32, UiPalette.DUSK, 2.0, false)
	if fill > 0.0:
		_ring.draw_arc(c, 9.0, -PI / 2.0, -PI / 2.0 + TAU * fill, 32, UiPalette.HONEY, 2.0, false)


func _swap_stage(stage: Control) -> void:
	if _stage != null:
		await _fade_to(1.0)
		_stage.queue_free()
	_hide_note()
	_stage = stage
	_stage_layer.add_child(stage)
	await _fade_to(0.0)


func _fade_to(alpha: float) -> void:
	var from: float = _fade.color.a
	var dur: float = data.num("fade_s", 0.8) * (0.5 if alpha > from else 1.0)
	var t: float = 0.0
	while t < dur and not _ending:
		t += await _tick()
		_fade.color.a = lerpf(from, alpha, clampf(t / dur, 0.0, 1.0))
	_fade.color.a = alpha


func _crossfade(top: CanvasItem, seconds: float) -> void:
	var t: float = 0.0
	while t < seconds and not _ending:
		t += await _tick()
		top.modulate.a = clampf(t / seconds, 0.0, 1.0)
	top.modulate.a = 1.0


func _picture(file: String) -> TextureRect:
	var r := TextureRect.new()
	var p: String = ART_DIR.path_join(file)
	r.texture = load(p) as Texture2D if ResourceLoader.exists(p) else null
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return r


func _play_bed(cue: String) -> void:
	if cue.is_empty():
		return
	var beds: Variant = data.cfg.get("beds", {})
	var entry: Variant = (beds as Dictionary).get(cue, {}) if beds is Dictionary else {}
	if not (entry is Dictionary) or not ResourceLoader.exists(str(entry.get("stream", ""))):
		return
	var s: AudioStream = load(str(entry["stream"])) as AudioStream
	if s == _bed.stream and _bed.playing:
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	_bed.stream = s
	_bed.volume_db = float(entry.get("volume_db", -10.0))
	_bed.play()


func _stop_bed() -> void:
	if _bed != null:
		_bed.stop()


func _rain_cfg() -> Dictionary:
	var ui: Dictionary = _db.balance("ui") if _db != null else {}
	var t: Variant = ui.get("title", {})
	return t if t is Dictionary else {}


func _walk_words(direction: int) -> String:
	var scheme: StringName = SceneRouter.input_service.scheme if SceneRouter.input_service != null else &""
	if scheme == InputService.SCHEME_GAMEPAD:
		return data.word("walk_pad", "Hold the stick right to walk").replace("right", "left" if direction < 0 else "right")
	if scheme == InputService.SCHEME_TOUCH:
		return data.word("walk_touch", "Hold the screen to walk")
	var w: String = data.word("walk_keys", "Hold D or Right to walk")
	return w.replace("D or Right", "A or Left") if direction < 0 else w


func _class_entity() -> String:
	if _db == null or Profile.data == null:
		return "newcomer"
	var classes := PlayerClasses.new(_db, Profile.data)
	var id: String = classes.selected()
	var sprite: String = str(classes.entry(id).get("sprite", ""))
	return sprite.get_base_dir().get_file() if not sprite.is_empty() else "newcomer"


# ---------------------------------------------------------------- debug

func _read_debug_args() -> void:
	if not OS.is_debug_build():
		return
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--prologue-scene="):
			_debug["scene"] = a.trim_prefix("--prologue-scene=")
		elif a.begins_with("--prologue-walk="):
			_debug["walk"] = a.trim_prefix("--prologue-walk=").to_float()
		elif a == "--prologue-door-open":
			_debug["door_open"] = true
		elif a == "--prologue-replay":
			is_replay = true
		elif a.begins_with("--prologue-shot="):
			_debug["shot"] = a.trim_prefix("--prologue-shot=")
		elif a.begins_with("--prologue-shot-after="):
			_debug["shot_after"] = a.trim_prefix("--prologue-shot-after=").to_float()
		elif a == "--reduce-motion" and Profile.data != null:
			Profile.data.set_setting("reduce_motion", true)
	if _debug.has("shot"):
		_debug["no_route"] = true
		_shoot.call_deferred()


func _shoot() -> void:
	await get_tree().create_timer(float(_debug.get("shot_after", 3.0))).timeout
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = str(_debug["shot"])
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	img.save_png(path)
	print("prologue shot: ", path)
	get_tree().quit()
