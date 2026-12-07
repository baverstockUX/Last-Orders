extends Node
## Autoload `SceneRouter` (7 of 8): changes scenes by id with a transition, and
## hosts the persistent presentation shell (architecture section 6.2).
##
## [method go] covers the screen, frees the old scene, instantiates the new
## one, waits one frame and uncovers it. Scene changes carry no parameters:
## state passes only through RunState and Profile. While the transition runs,
## the tree is paused and the fader swallows mouse and touch, and every
## gameplay action is released, so input cannot leak across scenes.
##
## Each destination has its own way in, picked from
## balance.ui.transitions ([TransitionConfig]): a doorway closing for combat
## and boss rooms, a turning page for events, a shutter for the merchant, an
## ember fade for the hearth, a glinting iris for treasure, steps down to the
## run map. Anything unlisted, and everything with Reduce motion on, is the
## plain black fade over [member fade_s]. Each transition plays the sound cue
## "transition_<style>" (silent when the cue does not exist).
##
## An id whose scene file does not exist yet (or an unknown id) shows a
## [PlaceholderScene] with a "Back to title" button instead of crashing.
##
## The shell also owns things that must outlive scenes:
## [member input_service] (device class tracking for prompts and touch) and
## persistent overlays added with [method add_overlay] (the debug data error
## overlay). It owns no game state.
##
## Usage:
## [codeblock]
## SceneRouter.go(&"run_map")
## await SceneRouter.scene_changed
## var scheme: StringName = SceneRouter.input_service.scheme
## [/codeblock]

## A transition began towards [param id].
signal transition_started(id: StringName)
## The new scene for [param id] is in the tree and the fade-in has started.
signal scene_changed(id: StringName)

## The point a doorway or iris closes on when [method go] is given none.
const FOCUS_CENTRE: Vector2 = Vector2.INF
## Debug builds: [code]-- --transition-demo=<style>@<coverage>[/code] (add
## [code]@out[/code] for the way out's geometry) plays that style on the
## first scene change and holds it at that coverage over the new scene, for
## evidence screenshots with [code]--shot=[/code].
const DEMO_ARG: String = "--transition-demo="
## Step count that stands for unstepped motion (finer than any frame).
const UNSTEPPED: int = 1000

## Fade duration in seconds for each half of the plain fade. Boot sets it from
## balance.ui.scene_fade_s. Themed styles carry their own times; 0 or less
## makes every transition instant.
var fade_s: float = 0.25
## Overrides the transition data (tests, benches). Null: read
## balance.ui.transitions from GameData at each scene change.
var transition_config: TransitionConfig = null
## The scene table.
var catalogue: SceneCatalogue = SceneCatalogue.new()
## Bindings and active device class. Boot applies controls.json to it.
var input_service: InputService = InputService.new()

var _current_id: StringName = &"boot"
var _transitioning: bool = false
var _shell: CanvasLayer
var _fader: ColorRect
var _overlay: TransitionOverlay
var _style: StringName = TransitionConfig.FADE
var _demo: Dictionary = {}
var _cfg: TransitionConfig = TransitionConfig.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_shell = CanvasLayer.new()
	_shell.name = "FaderLayer"
	_shell.layer = 100
	add_child(_shell)
	_fader = ColorRect.new()
	_fader.name = "Fader"
	_fader.color = Color(0, 0, 0, 0)
	_fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shell.add_child(_fader)
	_overlay = TransitionOverlay.new()
	_overlay.name = "TransitionOverlay"
	_shell.add_child(_overlay)
	if OS.is_debug_build():
		_demo = parse_demo(OS.get_cmdline_user_args())
	input_service.scheme_changed.connect(func(s: StringName) -> void: Bus.input_scheme_changed.emit(s))
	# Debug builds only: `-- --autoplay` attaches the QA bot that plays whole
	# nights (src/debug/autoplay_bot.gd). Loaded by path so release exports
	# never compile it into the shell.
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--autoplay"):
		var bot_script: Script = load("res://src/debug/autoplay_bot.gd") as Script
		if bot_script != null:
			var bot: Node = bot_script.new() as Node
			bot.name = "AutoplayBot"
			add_child(bot)


func _input(event: InputEvent) -> void:
	input_service.observe(event)


## The id of the scene on screen (&"boot" at start).
func current_id() -> StringName:
	return _current_id


## True while a transition is running.
func is_transitioning() -> bool:
	return _transitioning


## The style id of the transition running now, or of the last one played.
func current_style() -> StringName:
	return _style


## Routes to scene [param id]. Returns false (and does nothing) while another
## transition runs. Await [signal scene_changed] to know when it is on screen.
## The transition's style comes from the data by destination. [param focus]
## is optional: the point, in viewport pixels (for a node,
## [code]get_global_transform_with_canvas().origin[/code]), that a doorway or
## iris closes on and opens from; the screen centre when left out.
## [codeblock]
## SceneRouter.go(&"tavern")
## SceneRouter.go(&"combat_room", door.get_global_transform_with_canvas().origin)
## [/codeblock]
func go(id: StringName, focus: Vector2 = FOCUS_CENTRE) -> bool:
	if _transitioning:
		push_warning("SceneRouter: ignoring go(%s) during a transition" % id)
		return false
	_transitioning = true
	_run_transition(id, focus)
	return true


## The style id a change to [param to] from [param from] plays with the
## player's current Reduce motion and Reduce flashing settings.
func style_for(to: StringName, from: StringName) -> StringName:
	var settings: Dictionary = Profile.data.effective_settings()
	return _config().resolve(to, from,
		AccessibilityApplier.motion_reduced(settings), AccessibilityApplier.reduce_flashing(settings))


## Reads [constant DEMO_ARG] from [param args]: {} when absent, else
## {"style": StringName, "coverage": float, "opening": bool}.
static func parse_demo(args: PackedStringArray) -> Dictionary:
	for a: String in args:
		if a.begins_with(DEMO_ARG):
			var parts: PackedStringArray = a.trim_prefix(DEMO_ARG).split("@")
			if parts.is_empty() or parts[0].is_empty():
				return {}
			return {
				"style": StringName(parts[0]),
				"coverage": clampf(parts[1].to_float(), 0.0, 1.0) if parts.size() > 1 else 0.5,
				"opening": not (parts.size() > 2 and parts[2] == "out"),
			}
	return {}


## Adds [param node] to the persistent shell (it survives scene changes).
## Use a CanvasLayer for overlays. Returns the node.
func add_overlay(node: Node) -> Node:
	add_child(node)
	return node


func _run_transition(id: StringName, focus: Vector2) -> void:
	_cfg = _config()
	var cfg: TransitionConfig = _cfg
	_style = style_for(id, _current_id)
	if not _demo.is_empty():
		_style = cfg.gate(_demo["style"], false, false)
	transition_started.emit(id)
	get_tree().paused = true
	input_service.release_all()
	_fader.mouse_filter = Control.MOUSE_FILTER_STOP
	_prepare(cfg, focus)
	_play_cue(_style)
	await _cover_to(cfg, 1.0)
	var hold: float = cfg.hold_s(_style, fade_s)
	if hold > 0.0:
		await get_tree().create_timer(hold, true, false, true).timeout
	_swap_scene(id)
	await get_tree().process_frame
	# Every scene starts unpaused; pause menus are children of their scene.
	get_tree().paused = false
	scene_changed.emit(id)
	if not _demo.is_empty():
		# Debug hold: stay at the asked coverage (no further routing).
		_show(_demo["coverage"], _demo["opening"], 0)
		return
	await _cover_to(cfg, 0.0)
	_overlay.clear()
	_fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false


# The transition data: the override, else balance.ui.transitions (read at
# each change, so a debug hot reload applies), else the plain fade only.
func _config() -> TransitionConfig:
	if transition_config != null:
		return transition_config
	var db: GameDb = GameData.db
	if db != null and db.is_loaded():
		return TransitionConfig.new(db.balance_value("ui", "transitions", {}))
	return TransitionConfig.new()


# Colours and geometry for the current style.
func _prepare(cfg: TransitionConfig, focus: Vector2) -> void:
	var cover: Color = cfg.colour(_style, "cover", Color.BLACK)
	_fader.color = Color(cover, _fader.color.a)
	_overlay.begin(cfg.shape(_style), cfg.style(_style), cover,
		cfg.colour(_style, "trim", cover), cfg.colour(_style, "accent", cover), focus)


# Moves the cover to [param target] (1 covered, 0 open) over the style's time
# for that half.
func _cover_to(cfg: TransitionConfig, target: float) -> void:
	var opening: bool = target < 0.5
	var duration: float = cfg.in_s(_style, fade_s) if opening else cfg.out_s(_style, fade_s)
	if duration <= 0.0:
		_show(target, opening, 0)
		return
	var steps: int = cfg.steps(duration) if cfg.stepped(_style) else 0
	var tween: Tween = create_tween()
	tween.tween_method(_show.bind(opening, steps), 1.0 - target, target, duration)
	await tween.finished


# Draws coverage [param t]: a colour fade on the fader, or a mask on the
# overlay. [param steps] 0 leaves the motion unstepped.
func _show(t: float, opening: bool, steps: int) -> void:
	if _cfg.shape(_style) == TransitionMasks.SHAPE_FADE:
		_fader.color.a = TransitionMasks.quantise(t, steps) if steps > 0 else t
	else:
		_overlay.set_coverage(t, opening, steps if steps > 0 else UNSTEPPED)


# Plays "transition_<style>" through the AudioDirector's UI one-shots. A cue
# with no entry in data/audio.json is silent.
func _play_cue(style: StringName) -> void:
	var audio: Node = get_node_or_null(^"/root/AudioDirector")
	if audio != null and audio.has_method(&"play_sfx"):
		audio.call(&"play_sfx", TransitionConfig.cue_id(style))


func _swap_scene(id: StringName) -> void:
	var tree: SceneTree = get_tree()
	var old: Node = tree.current_scene
	if old != null:
		tree.root.remove_child(old)
		old.queue_free()
	var next: Node = _instantiate(id)
	tree.root.add_child(next)
	tree.current_scene = next
	_current_id = id


func _instantiate(id: StringName) -> Node:
	var path: String = catalogue.path(id)
	if path.is_empty():
		push_error("SceneRouter: unknown scene id '%s'" % id)
		return PlaceholderScene.create(id, "")
	if not ResourceLoader.exists(path):
		push_warning("SceneRouter: scene '%s' not built yet (%s); showing a placeholder" % [id, path])
		return PlaceholderScene.create(id, path)
	var packed: PackedScene = load(path) as PackedScene
	if packed == null:
		push_error("SceneRouter: %s is not a PackedScene" % path)
		return PlaceholderScene.create(id, path)
	return packed.instantiate()
