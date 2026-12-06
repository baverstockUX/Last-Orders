class_name ChestView
extends Control
## The Treasure chest in its alcove, drawn as 1:1 pixel art (art bible 8):
## the act's alcove (cellar brick, cistern stone or velvet vault) with a
## stone dais, a barrel-lidded oak chest bound in iron with a brass hasp, a
## padlock while locked, and a lid that opens in five frames over a hoard
## of gold whose warm light fills the niche. A glint plays over the coins
## (or the padlock), gold motes rise from the open chest, and the chest
## rattles when the lock is tried. Cosmetic randomness only.
##
## Usage:
## [codeblock]
## var chest := ChestView.new()
## chest.act = run.act
## chest.locked = true
## chest.rattle()
## chest.open()      # tweens [member open_amount] to 1
## chest.tapped.connect(_on_chest_tapped)   # a tap or click on the chest
## [/codeblock]

## The chest itself was tapped or clicked (owner playtest 2026-12-06: tap
## the thing to use it). The chest hops as press feedback; the screen
## decides what a tap means.
signal tapped

## Seconds the lid takes to open.
const OPEN_S: float = 0.7
## Height of the stone floor strip under the chest, game px.
const FLOOR_H: float = 28.0
## The chest strip's cell and frame count (shut, cracked, half, high, open).
const CELL := Vector2i(128, 104)
const FRAMES: int = 5
## The dais the chest stands on rises this far above the floor, game px.
const DAIS_H: int = 7
## Alcove art size (drawn centred, its floor on the view's floor line).
const ALCOVE := Vector2i(640, 140)
## Padlock: its top left in the chest cell, and its size.
const LOCK_AT := Vector2i(58, 58)
const LOCK_SIZE := Vector2i(12, 14)
## Glint strip: cell, frames, seconds per frame, seconds between glints.
const GLINT_CELL := Vector2i(7, 7)
const GLINT_FRAMES: int = 4
const GLINT_FRAME_S: float = 0.06
const GLINT_EVERY_S: float = 1.3
## Where glints may play, in chest cell px (the hoard's crest; the lock).
const HOARD_GLINTS: Array[Vector2i] = [Vector2i(39, 52), Vector2i(54, 50), Vector2i(64, 49), Vector2i(71, 50), Vector2i(87, 52), Vector2i(47, 54)]
const LOCK_GLINT := Vector2i(59, 62)
## Sconce candle flames (Acts 1 and 3): their cells' top left in the alcove
## art, the strip's cell, frames and seconds per frame (art bible 6: 100 ms).
const SCONCE_FLAMES: Array[Vector2i] = [Vector2i(148, 42), Vector2i(488, 42)]
const SCONCE_CELL := Vector2i(5, 8)
const SCONCE_FRAMES: int = 6
const SCONCE_FRAME_S: float = 0.1

## Act 1 to 3 (which alcove).
var act: int = 1:
	set(v):
		act = clampi(v, 1, 3)
		queue_redraw()
## Show the padlock.
var locked: bool = false:
	set(v):
		locked = v
		queue_redraw()
## 0 shut to 1 fully open.
var open_amount: float = 0.0:
	set(v):
		open_amount = clampf(v, 0.0, 1.0)
		queue_redraw()
## The chest holds a hoard (gold shows when it opens, motes rise, the coins
## glint). False shows the bare inside of an empty chest.
var loot: bool = true:
	set(v):
		loot = v
		queue_redraw()

var _t: float = 0.0
var _rattle: float = 0.0
var _pop: float = 0.0
var _motes: Array[Dictionary] = []
var _rng: RandomNumberGenerator
var _glint_at: Vector2i = Vector2i(-1, -1)
var _glint_t: float = 0.0


func _init() -> void:
	# Only the chest and its plinth take taps (see _has_point).
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_rng = Rng.streams.cosmetic() if Rng != null and Rng.streams != null else RandomNumberGenerator.new()


## Shakes the chest (a lock attempt, a sprung trap).
func rattle() -> void:
	_rattle = 1.0


## Swings the lid open and drops the padlock.
func open() -> void:
	locked = false
	var tw := create_tween()
	tw.tween_property(self, "open_amount", 1.0, OPEN_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The chest's tap target in local px: body, lid and plinth, padded and
## grown to the 44 CSS px finger minimum.
func chest_rect() -> Rect2:
	var c := Vector2(size.x * 0.5, size.y - FLOOR_H)
	var r := Rect2(c.x - 70.0, c.y - 84.0, 140.0, 96.0).grow(6.0)
	return TapTargeting.ensure_min(r, TapTargeting.min_target_px(TapTargeting.MIN_TARGET_CSS, TapTargeting.live_css_scale()))


## The lid frame for [param amount] (0 shut to 1 open): one of
## [constant FRAMES] whole frames, so the lid never sits between drawings.
static func frame_for(amount: float) -> int:
	return clampi(roundi(clampf(amount, 0.0, 1.0) * float(FRAMES - 1)), 0, FRAMES - 1)


## The alcove art for [param act_no] (1 to 3) and its hoard-light layer.
static func alcove_files(act_no: int) -> PackedStringArray:
	var a: int = clampi(act_no, 1, 3)
	return PackedStringArray(["bg_treasure-alcove_act%d_640x140.png" % a, "bg_treasure-alcove-lit_act%d_640x140.png" % a])


func _has_point(point: Vector2) -> bool:
	return chest_rect().has_point(point)


func _gui_input(event: InputEvent) -> void:
	if TapTargeting.is_tap_press(event):
		accept_event()
		_pop = 1.0
		tapped.emit()


func _process(delta: float) -> void:
	_t += delta
	_rattle = maxf(0.0, _rattle - delta * 2.5)
	_pop = maxf(0.0, _pop - delta * 5.0)
	if loot and open_amount > 0.5 and _motes.size() < 24 and _rng.randf() < delta * 14.0:
		_motes.append({"pos": _mouth() + Vector2(_rng.randf_range(-36.0, 36.0), 0),
			"vy": -_rng.randf_range(10.0, 26.0), "life": 1.6, "phase": _rng.randf_range(0.0, TAU)})
	for m: Dictionary in _motes:
		m["life"] = float(m["life"]) - delta
		m["pos"] = (m["pos"] as Vector2) + Vector2(sin(_t * 2.0 + float(m["phase"])) * 6.0 * delta, float(m["vy"]) * delta)
	_motes = _motes.filter(func(m: Dictionary) -> bool: return float(m["life"]) > 0.0)
	_glint_t += delta
	if _glint_t >= GLINT_EVERY_S:
		_glint_t = 0.0
		_glint_at = Vector2i(-1, -1)
		if open_amount >= 0.99 and loot:
			_glint_at = HOARD_GLINTS[_rng.randi_range(0, HOARD_GLINTS.size() - 1)]
		elif locked and open_amount <= 0.0 and _rng.randf() < 0.5:
			_glint_at = LOCK_GLINT
	queue_redraw()


## Bottom centre of the chest on its dais (whole pixels), with the rattle
## shake and the tap hop.
func _centre() -> Vector2:
	var shake: float = roundf(sin(_t * 60.0) * 3.0 * _rattle)
	var hop: float = roundf(sin(_pop * PI) * 4.0)
	return Vector2(roundf(size.x * 0.5) + shake, size.y - FLOOR_H - float(DAIS_H) - hop)


func _mouth() -> Vector2:
	return _centre() + Vector2(0, -52)


## Top left of the chest cell for a chest standing at [param c].
func _cell_at(c: Vector2) -> Vector2:
	return Vector2(c.x - float(CELL.x / 2), c.y - float(CELL.y))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), NodeUiKit.INK)
	var files: PackedStringArray = alcove_files(act)
	var at := Vector2(floorf((size.x - ALCOVE.x) * 0.5), size.y - float(ALCOVE.y))
	var alcove: Texture2D = NodeBackdrop.art(files[0])
	if alcove != null:
		draw_texture(alcove, at)
	# The hoard's warm light on the niche, rising as the lid lifts (runtime
	# light over the dark alcove; it breathes a little once open).
	if loot and open_amount > 0.05:
		var lit: Texture2D = NodeBackdrop.art(files[1])
		if lit != null:
			var a: float = clampf((open_amount - 0.05) / 0.6, 0.0, 1.0) * (0.88 + 0.12 * sin(_t * 3.0))
			draw_texture(lit, at, Color(1, 1, 1, a))
	if act != 2:
		var flame: Texture2D = NodeBackdrop.art("vfx_candle-flame_sconce_strip06.png")
		for i: int in SCONCE_FLAMES.size():
			var f: int = NodeBackdrop.loop_frame(_t + float(i) * 0.25, SCONCE_FRAMES, SCONCE_FRAME_S)
			NodeBackdrop.draw_cell(self, flame, SCONCE_CELL, f, at + Vector2(SCONCE_FLAMES[i]))
	var cell: Vector2 = _cell_at(_centre())
	var strip: Texture2D = NodeBackdrop.art("prop_chest_open-loot_strip05.png" if loot else "prop_chest_open-empty_strip05.png")
	NodeBackdrop.draw_cell(self, strip, CELL, frame_for(open_amount), cell)
	if locked and open_amount <= 0.0:
		var lock: Texture2D = NodeBackdrop.art("prop_chest_padlock_12x14.png")
		if lock != null:
			draw_texture(lock, cell + Vector2(LOCK_AT))
	if _glint_at.x >= 0:
		var g: int = int(floor(_glint_t / GLINT_FRAME_S))
		if g < GLINT_FRAMES:
			var gt: Texture2D = NodeBackdrop.art("vfx_glint_strip04.png")
			NodeBackdrop.draw_cell(self, gt, GLINT_CELL, g, cell + Vector2(_glint_at) - Vector2(3, 3))
	for m: Dictionary in _motes:
		var a: float = clampf(float(m["life"]) / 1.6, 0.0, 1.0)
		if a > 0.15:
			draw_rect(Rect2((m["pos"] as Vector2).round(), Vector2(2, 2) if a > 0.5 else Vector2(1, 1)), NodeUiKit.SPARK if a > 0.5 else NodeUiKit.GOLD)
