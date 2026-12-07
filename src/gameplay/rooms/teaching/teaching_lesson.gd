class_name TeachingLesson
extends Node2D
## Mara's teaching room (hud-and-menus.md rule 16a): the first cellar node
## of a first night. No waves and no pause: a straw man ([TeachingDummy])
## and chalk prompts ([ChalkPrompt]) on the wall near where each thing
## matters, showing the key or pad glyph the player really has bound. Each
## prompt ticks when the player does it; the door opens when the core ones
## are ticked, after a generous wait, or when the skip input is held (a tap
## on the skip mark does the same), so nobody is ever stuck. [TeachingModel]
## holds the rules; the words and places are balance.onboarding.teaching.
##
## [CombatRoom] attaches it instead of planning waves when the room's kind
## is "teaching". Debug builds accept user args after [code]--[/code]:
## --teach-done=move,jump (those steps start ticked), --teach-open (the door
## opens a moment in), --teach-pad (gamepad glyphs), --teach-text=150 (Text
## size percent), --teach-hit=heavy|attack (the straw man is struck every
## 0.45 s, for hit-reaction shots):
## [codeblock]
## godot --path . -- --route=combat_room --room=a1_teaching_cellar --teach-done=move,jump
## [/codeblock]

## The room kind (rooms.json) that gets a lesson instead of waves.
const ROOM_KIND: String = "teaching"
## Nodes in this group name the key hint strip's context ([KeyHintBar]).
const HINT_GROUP: StringName = &"key_hint_context"
const SKIP_ID: String = "skip"

## The rules and progress.
var model: TeachingModel
## The straw man.
var dummy: TeachingDummy

var _cfg: Dictionary = {}
var _player: Node2D
var _built: Dictionary = {}
var _layout: RoomLayout
var _overlay: RoomOverlay
var _alive: Array[Node2D] = []
var _prompts: Dictionary = {}
var _skip_mark: ChalkPrompt
var _last_x: float = 0.0
var _skip_tapped: bool = false
var _caption: Label
var _caption_tween: Tween


## True when [param room] (a rooms.json entry) is a teaching room.
static func wants(room: Dictionary) -> bool:
	return str(room.get("kind", "")) == ROOM_KIND


## Builds the lesson in [param room_node] (the combat room): the dummy goes
## among [param actors] and into [param alive] (so belt throws and the bots
## find it), the chalk onto [param world]'s back wall.
static func attach(room_node: Node, db: GameDb, run: RunData, player: Node2D, built: Dictionary, layout: RoomLayout,
		world: Node2D, actors: Node2D, overlay: RoomOverlay, alive: Array[Node2D]) -> TeachingLesson:
	var lesson := TeachingLesson.new()
	lesson.name = "Teaching"
	lesson._cfg = TeachingModel.block(db.balance("onboarding")) if db.balance_sections().has("onboarding") else {}
	lesson.model = TeachingModel.new(lesson._cfg, {"spell": run != null and run.spell_id != ""})
	lesson._player = player
	lesson._built = built
	lesson._layout = layout
	lesson._overlay = overlay
	lesson._alive = alive
	# Behind the actors (z 3), in front of the wall.
	lesson.z_index = 1
	world.add_child(lesson)
	lesson._build(actors)
	room_node.set_meta(&"teaching", true)
	return lesson


## The key hint strip's context while the lesson runs ([KeyHintBar] asks
## every node in [constant HINT_GROUP]).
func key_hint_context() -> String:
	return str(_cfg.get("key_hint_context", "teaching"))


## True once the door has opened.
func is_done() -> bool:
	return model.is_open()


## The prompt for step [param id], or null.
func prompt(id: String) -> ChalkPrompt:
	return _prompts.get(id) as ChalkPrompt


func _build(actors: Node2D) -> void:
	add_to_group(HINT_GROUP)
	_apply_debug_look()
	var chalk: Dictionary = _cfg.get("chalk", {}) if _cfg.get("chalk") is Dictionary else {}
	# The room's tint darkens the wall; the chalk is lifted back out of it.
	var lift: float = float(chalk.get("lift", 1.0))
	modulate = Color(lift, lift, lift)
	_neutral_lift.call_deferred(float(chalk.get("neutral", 0.0)))
	for step: Dictionary in model.steps():
		var mark := ChalkPrompt.new()
		mark.setup(step, chalk)
		mark.position = _cell_centre(step.get("cell", [0, 0]))
		add_child(mark)
		_prompts[str(step["id"])] = mark
	var skip: Dictionary = _cfg.get("skip", {}) if _cfg.get("skip") is Dictionary else {}
	if not skip.is_empty():
		_skip_mark = ChalkPrompt.new()
		var touch: bool = SceneRouter.input_service != null and SceneRouter.input_service.scheme == InputService.SCHEME_TOUCH
		_skip_mark.setup({"id": SKIP_ID, "box": false, "actions": [str(_cfg.get("skip_action", "map"))],
			"text": str(skip.get("touch_text", "")) if touch else str(skip.get("text", ""))}, chalk)
		_skip_mark.position = _cell_centre(skip.get("cell", [0, 0]))
		add_child(_skip_mark)
		# Keyboard and pad players read "hold to skip" on the key hint strip;
		# the wall mark is only for touch, which has no skip button.
		_skip_mark.visible = touch
		Bus.input_scheme_changed.connect(func(scheme: StringName) -> void:
			if _skip_mark != null and not model.is_open():
				_skip_mark.visible = scheme == InputService.SCHEME_TOUCH)
	var d: Dictionary = _cfg.get("dummy", {}) if _cfg.get("dummy") is Dictionary else {}
	dummy = TeachingDummy.new()
	dummy.name = "TrainingDummy"
	dummy.configure(d)
	var cell: Variant = d.get("cell", [25, 19])
	dummy.position = _layout.feet_px(Vector2i(int(cell[0]), int(cell[1])))
	actors.add_child(dummy)
	_alive.append(dummy)
	dummy.struck.connect(_on_dummy_struck)
	if _player != null:
		_last_x = _player.global_position.x
		if _player.has_signal(&"jumped"):
			Signal(_player, &"jumped").connect(func(_double: bool) -> void: _mark("jump"))
		if _player.has_signal(&"dashed"):
			Signal(_player, &"dashed").connect(func(_air: bool) -> void: _mark("dash"))
		if _player.has_signal(&"spell_cast"):
			Signal(_player, &"spell_cast").connect(func(_id: String) -> void: _mark("cast"))
	var lines: Dictionary = _lines()
	if str(lines.get("intro", "")) != "":
		get_tree().create_timer(float(_cfg.get("intro_delay_s", 0.8))).timeout.connect(func() -> void:
			if not model.is_open():
				_say(str(lines["intro"])))
	_start_debug()


## Chalk is white: when balance chalk.neutral is above 0, the lift is set
## per channel to undo the room's tint (its [CanvasModulate]), so the Bone
## chalk lands as Bone on screen instead of the gloom's lavender, scaled by
## [param neutral]. Without a tint in the room the uniform lift stays.
func _neutral_lift(neutral: float) -> void:
	if neutral <= 0.0 or not is_inside_tree():
		return
	var tint: Color = room_tint(get_tree().current_scene if get_tree().current_scene != null else get_parent())
	if tint == Color.WHITE:
		return
	modulate = neutral_modulate(tint, neutral)


## The modulate that turns [param tint] back to neutral, times [param neutral].
static func neutral_modulate(tint: Color, neutral: float) -> Color:
	return Color(neutral / maxf(tint.r, 0.05), neutral / maxf(tint.g, 0.05), neutral / maxf(tint.b, 0.05))


## The colour of the first [CanvasModulate] under [param root], or white.
static func room_tint(root: Node) -> Color:
	if root == null:
		return Color.WHITE
	for n: Node in root.find_children("*", "CanvasModulate", true, false):
		return (n as CanvasModulate).color
	return Color.WHITE


## Shows [param line] as a caption at the top centre for line_s seconds
## (faded in and out; Reduce motion only changes nothing here: it is a fade).
func _say(line: String) -> void:
	if _caption == null:
		var layer := CanvasLayer.new()
		layer.layer = 11
		add_child(layer)
		_caption = Label.new()
		_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UiThemeBuilder.style_world_label(_caption, &"body", UiPalette.STRAW)
		layer.add_child(_caption)
		var pos: Variant = _cfg.get("caption_px", [140, 44, 360])
		_caption.position = Vector2(float(pos[0]), float(pos[1]))
		_caption.size = Vector2(float(pos[2]), 0)
	_caption.text = tr(line)
	_caption.modulate.a = 0.0
	if _caption_tween != null:
		_caption_tween.kill()
	_caption_tween = create_tween()
	_caption_tween.tween_property(_caption, "modulate:a", 1.0, 0.25)
	_caption_tween.tween_interval(float(_cfg.get("line_s", 3.0)))
	_caption_tween.tween_property(_caption, "modulate:a", 0.0, 0.5)


## The caption on screen now ("" when none).
func caption_text() -> String:
	return _caption.text if _caption != null and _caption.modulate.a > 0.0 else ""


func _lines() -> Dictionary:
	return _cfg.get("lines", {}) if _cfg.get("lines") is Dictionary else {}


func _cell_centre(cell: Variant) -> Vector2:
	if not (cell is Array) or (cell as Array).size() < 2:
		return Vector2.ZERO
	return Vector2((float(cell[0]) + 0.5) * RoomLayout.TILE_PX, (float(cell[1]) + 0.5) * RoomLayout.TILE_PX)


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	var x: float = _player.global_position.x
	if model.add_movement(x - _last_x):
		_flourish("move")
	_last_x = x
	var motor: Object = _player.get(&"motor") as Object
	if motor != null and float(motor.get(&"drop_timer")) > 0.0:
		_mark("drop")
	var action: StringName = StringName(str(_cfg.get("skip_action", "map")))
	var held: bool = _skip_tapped or (InputMap.has_action(action) and Input.is_action_pressed(action))
	var why: StringName = model.tick(delta, held) if not _skip_tapped else model.tick(INF, true)
	if why != &"":
		_open(why)
	if _skip_mark != null and not model.is_open():
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	# A tap or a click on the skip mark skips (touch has no skip button).
	if _skip_mark == null or not _skip_mark.visible or model.is_open():
		return
	var pressed: bool = (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) \
		or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
	if not pressed:
		return
	var at: Vector2 = get_global_transform_with_canvas().affine_inverse() * (event.get("position") as Vector2)
	if skip_rect().has_point(at):
		_skip_tapped = true
		get_viewport().set_input_as_handled()


## The skip mark's tap area in this node's space, grown to a finger's size.
func skip_rect() -> Rect2:
	if _skip_mark == null:
		return Rect2()
	var s: Vector2 = _skip_mark.mark_size().max(Vector2(44, 28))
	return Rect2(_skip_mark.position - s * 0.5, s)


func _draw() -> void:
	# The skip hold fills a chalk line under the skip mark.
	if _skip_mark == null or not _skip_mark.visible or model.is_open() or model.skip_progress() <= 0.0:
		return
	var s: Vector2 = _skip_mark.mark_size()
	var at: Vector2 = _skip_mark.position + Vector2(-floorf(s.x * 0.5), floorf(s.y * 0.5) + 2.0)
	draw_rect(Rect2(at, Vector2(roundf(s.x * model.skip_progress()), 2)), UiPalette.STRAW)


func _mark(id: String) -> void:
	if model.mark(id):
		_flourish(id)


func _flourish(id: String) -> void:
	var mark: ChalkPrompt = prompt(id)
	if mark != null:
		mark.set_done(true)
	AudioDirector.play_sfx(StringName(str(_cfg.get("tick_cue", "ui_tick_lesson"))))


func _on_dummy_struck(info: HitInfo, damage: int) -> void:
	_mark(TeachingModel.step_for_move(info.move_id))
	var fx: CombatFx = _player.get(&"fx") as CombatFx if _player != null and is_instance_valid(_player) else null
	if fx == null:
		return
	var d: Dictionary = _cfg.get("dummy", {}) if _cfg.get("dummy") is Dictionary else {}
	var dir: int = 1 if info.knockback.x >= 0.0 else -1
	var at: Vector2 = dummy.chest()
	fx.number(at + Vector2(dir * 10, -14), damage, info.is_crit, info.is_fumble)
	# Straw: a painted dust puff behind the blow and a few loose stalks.
	var heavy: bool = TeachingModel.step_for_move(info.move_id) == "heavy"
	fx.puff(at + Vector2(dir * 8, -2), CombatPalette.BONE * Color(1, 1, 1, 0.55), float(d.get("puff_radius_px", 10.0)))
	fx.burst(at + Vector2(dir * 6, -4), int(d.get("straw_heavy", 9)) if heavy else int(d.get("straw_light", 5)),
		[CombatPalette.HONEY, UiPalette.STRAW, CombatPalette.OAK], float(d.get("straw_speed", 90.0)))


func _open(why: StringName) -> void:
	TeachingModel.finish(Profile.data.onboarding, why)
	SaveService.request_save(&"settings")
	_alive.erase(dummy)
	if _skip_mark != null:
		_skip_mark.visible = false
	queue_redraw()
	var lines: Dictionary = _lines()
	var line: String = str(lines.get("open_" + String(why), lines.get("open", "")))
	var exit: RoomDoor = _built.get("exit") as RoomDoor
	get_tree().create_timer(float(_cfg.get("open_delay_s", 0.5))).timeout.connect(func() -> void:
		AudioDirector.play_sfx(&"door_open_chime")
		if line != "":
			_say(line)
		if exit != null:
			exit.set_open(true, true, float(_cfg.get("door_lift_s", 0.6))))


# ------------------------------------------------------------------- debug

func _debug_arg(arg_name: String) -> String:
	if not OS.is_debug_build():
		return ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % arg_name):
			return a.trim_prefix("--%s=" % arg_name)
		if a == "--" + arg_name:
			return "1"
	return ""


func _apply_debug_look() -> void:
	if _debug_arg("teach-pad") != "" and SceneRouter.input_service != null:
		SceneRouter.input_service.set_scheme(InputService.SCHEME_GAMEPAD)
	var pct: String = _debug_arg("teach-text")
	if pct.is_valid_int():
		Profile.data.set_setting("text_scale_pct", pct.to_int())
		AccessibilityApplier.new(load(UiShell.THEME_PATH) as Theme).apply(Profile.data.effective_settings())
		Bus.settings_changed.emit(&"text_scale_pct")


func _start_debug() -> void:
	var done: String = _debug_arg("teach-done")
	if done != "":
		get_tree().create_timer(0.3).timeout.connect(func() -> void:
			for id: String in done.split(",", false):
				_mark(id))
	if _debug_arg("teach-open") != "":
		get_tree().create_timer(0.6).timeout.connect(func() -> void: _skip_tapped = true)
	# --teach-hit=heavy|attack: the straw man takes that blow from the left
	# every 0.45 s, so any shot catches a hit reaction, a number and straw.
	var hit: String = _debug_arg("teach-hit")
	if hit != "":
		var timer := Timer.new()
		timer.wait_time = 0.45
		timer.autostart = true
		add_child(timer)
		timer.timeout.connect(func() -> void:
			var info := HitInfo.new()
			info.team = &"player"
			info.move_id = &"heavy" if hit == "heavy" else &"light_1"
			info.damage = 14 if hit == "heavy" else 7
			info.knockback = Vector2(120, 0)
			dummy.hurtbox.receive(info))
