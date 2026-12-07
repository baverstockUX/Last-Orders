class_name NaturalBurst
extends Control
## The light and dust of a natural 20 or natural 1 around a die
## ([NaturalMoment] decides what and for how long; this draws it). Lay it
## over the whole screen, above the die's panel:
##
## - natural 20: a ring of light opening from the die's edge, a shower of
##   gold sparks and small coins, and a brief warm tint over the screen;
## - natural 1: the screen loses its colour for a moment and a dust puff
##   spreads from under the die.
##
## Everything is drawn in code in master palette colours on whole game
## pixels (pixel circles, 1 and 2 px sparks, 3 px coins). The tint is a soft
## wash, never a flash; the plan it is given has already been through the
## Reduce motion, Reduce flashing and Screen shake settings. It never takes
## input and runs while the tree is paused.
## [codeblock]
## var burst := NaturalBurst.new()
## layer.add_child(burst)
## burst.play(NaturalMoment.plan(NaturalMoment.NAT20, NaturalMoment.PANEL, d20, settings), die_centre, 32.0)
## [/codeblock]

## The moment ran its course (or was stopped).
signal finished

## The warm wash of a natural 20 (Gold, art bible 4.3 crit).
const TINT: Color = UiPalette.GOLD
const DESATURATE_SHADER: Shader = preload("res://src/ui/roll_panel/canvas_vfx_desaturate.gdshader")

## Seconds into the moment.
var time: float = 0.0
## When false the owner advances the moment with [method advance] (the
## combat view runs it on its own clock; tests step it).
var self_driven: bool = true
## When false only the screen wash (tint or grey) shows: the owner draws
## the ring, sparks and dust itself (the combat view draws them in the
## world).
var world_marks: bool = true

var _plan: Dictionary = {}
var _centre: Vector2 = Vector2.ZERO
var _edge: float = 0.0
var _playing: bool = false
var _tint: ColorRect
var _grey: ColorRect


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _ready() -> void:
	_tint = _wash()
	_tint.color = Color(TINT, 0.0)
	_grey = _wash()
	var mat := ShaderMaterial.new()
	mat.shader = DESATURATE_SHADER
	_grey.material = mat
	_sync()


## Starts the moment of [param plan] ([method NaturalMoment.plan]) around
## [param centre] (the die's centre, in this control's coordinates);
## [param edge_px] is the die's half-size, where the ring starts. An empty
## plan stops it.
func play(plan: Dictionary, centre: Vector2, edge_px: float = 32.0) -> void:
	_plan = plan
	_centre = centre.round()
	_edge = edge_px
	time = 0.0
	_playing = not plan.is_empty() and float(plan.get("duration_s", 0.0)) > 0.0
	_sync()


## Ends the moment now (the player skipped it, or the panel closed).
func stop() -> void:
	if not _playing:
		return
	_playing = false
	_sync()
	finished.emit()


## True while the moment is running.
func is_playing() -> bool:
	return _playing


## Moves the moment on by [param delta] seconds.
func advance(delta: float) -> void:
	if not _playing:
		return
	time += delta
	if time >= float(_plan.get("duration_s", 0.0)):
		stop()
		return
	_sync()


## The tint's opacity now (tests and evidence).
func tint_alpha() -> float:
	return NaturalMoment.tint_at(time, _plan) if _playing else 0.0


## How much colour the screen has lost now, 0 to 1.
func desaturation() -> float:
	return NaturalMoment.desaturate_at(time, _plan) if _playing else 0.0


## [code]balance.d20[/code] from the loaded game data, or empty when the
## GameData autoload is not there (a bare tool script). Looked up by path,
## so views that use it still compile when run without the autoloads.
static func shipped_d20() -> Dictionary:
	var data: Node = _autoload(^"GameData")
	var db: GameDb = data.get(&"db") as GameDb if data != null else null
	return db.balance("d20") if db != null else {}


## Plays one-shot [param cue] through the AudioDirector autoload when it is
## there (nothing otherwise).
static func play_cue(cue: StringName) -> void:
	var director: Node = _autoload(^"AudioDirector")
	if director != null and cue != &"":
		director.call(&"play_sfx", cue)


static func _autoload(path: NodePath) -> Node:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null(path) if tree != null and tree.root != null else null


func _process(delta: float) -> void:
	if self_driven:
		advance(delta)


func _wash() -> ColorRect:
	var r := ColorRect.new()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.visible = false
	add_child(r)
	return r


func _sync() -> void:
	if _tint != null:
		var a: float = tint_alpha()
		_tint.visible = a > 0.0
		_tint.color = Color(TINT, a)
	if _grey != null:
		var g: float = desaturation()
		# Hidden when idle, so the screen is only read during the moment.
		_grey.visible = g > 0.0
		(_grey.material as ShaderMaterial).set_shader_parameter(&"amount", g)
	queue_redraw()


func _draw() -> void:
	if not _playing or not world_marks:
		return
	var r: float = NaturalMoment.ring_radius_at(time, _plan, _edge)
	if r > 0.0:
		# Holds its light, then goes quickly: a ring, not a haze.
		var a: float = sqrt(NaturalMoment.fade_at(time, _plan, "ring_s"))
		_pixel_ring(_centre, roundi(r), Color(UiPalette.SPARK, a), 2 if a > 0.45 else 1)
		if r > _edge + 6.0:
			_pixel_ring(_centre, roundi(r) - 4, Color(UiPalette.GOLD, a * 0.8), 2 if a > 0.7 else 1)
	for i: int in int(_plan.get("sparks", 0)):
		var off: Vector2 = NaturalMoment.spark_offset(i, time, _plan, _edge * 0.75)
		if off == Vector2.INF:
			continue
		var p: Vector2 = _centre + off
		if NaturalMoment.is_coin(i):
			# A 3 px coin: Gold with a Spark glint and an Oak underside.
			draw_rect(Rect2(p + Vector2(-1, -1), Vector2(3, 3)), UiPalette.GOLD)
			draw_rect(Rect2(p + Vector2(-1, 1), Vector2(3, 1)), UiPalette.OAK)
			draw_rect(Rect2(p + Vector2(-1, -1), Vector2(1, 1)), UiPalette.SPARK)
		else:
			var young: bool = time < float(_plan.get("spark_s", 0.0)) * 0.5
			var edge: int = 2 if young else 1
			draw_rect(Rect2(p, Vector2(edge, edge)), UiPalette.SPARK if i % 2 == 0 else UiPalette.CANDLE)
	var dust: float = float(_plan.get("dust_px", 0.0))
	var ds: float = float(_plan.get("dust_s", 0.0))
	if dust > 0.0 and ds > 0.0 and time < ds:
		var k: float = time / ds
		var spread: float = dust * (1.0 - pow(1.0 - k, 2.0))
		var fade: float = 1.0 - k
		var foot: Vector2 = _centre + Vector2(0, _edge - 2.0)
		# Three puffs: one each side sliding out, a small one lifting.
		_pixel_disc(foot + Vector2(-_edge * 0.6 - spread, -roundf(2.0 * k)), 4 + roundi(3.0 * k), Color(UiPalette.BONE, 0.7 * fade))
		_pixel_disc(foot + Vector2(_edge * 0.6 + spread, -roundf(2.0 * k)), 4 + roundi(3.0 * k), Color(UiPalette.BONE, 0.7 * fade))
		_pixel_disc(foot + Vector2(-_edge * 0.2 - spread * 0.5, -roundf(6.0 * k)), 3 + roundi(2.0 * k), Color(UiPalette.PEWTER, 0.6 * fade))
		_pixel_disc(foot + Vector2(_edge * 0.3 + spread * 0.6, -roundf(5.0 * k)), 2 + roundi(2.0 * k), Color(UiPalette.PEWTER, 0.6 * fade))


# A circle outline through whole pixels (midpoint circle), [param thick] px.
func _pixel_ring(c: Vector2, radius: int, colour: Color, thick: int) -> void:
	if radius <= 0:
		return
	var x: int = radius
	var y: int = 0
	var err: int = 1 - radius
	var px := Vector2(thick, thick)
	while x >= y:
		for q: Vector2 in [Vector2(x, y), Vector2(y, x), Vector2(-y, x), Vector2(-x, y),
				Vector2(-x, -y), Vector2(-y, -x), Vector2(y, -x), Vector2(x, -y)]:
			draw_rect(Rect2(c + q, px), colour)
		y += 1
		if err < 0:
			err += 2 * y + 1
		else:
			x -= 1
			err += 2 * (y - x) + 1


# A filled, flattened disc in whole-pixel rows.
func _pixel_disc(c: Vector2, radius: int, colour: Color) -> void:
	var cc: Vector2 = c.round()
	for dy: int in range(-radius, radius + 1):
		var half: int = floori(sqrt(float(radius * radius - dy * dy)))
		# Wider than tall: dust lies along the cloth.
		half = roundi(half * 1.7)
		draw_rect(Rect2(cc.x - half, cc.y + dy, half * 2 + 1, 1), colour)
