class_name RelicRevealLayer
extends CanvasLayer
## The short reveal a relic gets before it joins the tray, on any screen
## (weapons-and-relics.md; reference: a boon reveal): the icon rises at
## three times its size (nearest neighbour) at the screen centre inside a
## stepped glow ring with a few motes, over its name in the title font,
## its rarity and its one-line effect; confirm (or
## [member RelicRevealQueue.hold_s]) sends it along an arc to the relic
## tray, where it lands with a pulse. Relics that arrive together queue.
##
## It watches [code]RunState.data.relics[/code] itself
## ([RelicRevealTracker]), so every way of gaining a relic is covered by
## attaching one layer to a screen: a chest, Spoils, a Tale or event
## reward, a purchase. It never pauses the game and holds no awaits: when
## the scene changes mid-reveal it is freed with its host and the relic is
## simply in the tray. Confirm, a click or a tap is used up while a reveal
## shows; other input passes through.
## [codeblock]
## var reveal := RelicRevealLayer.attach(self, hud.relic_fly_target, hud.land_relic)
## reveal.landed.connect(func(id: String) -> void: status.refresh())
## [/codeblock]
## Cues: [code]relic_reveal[/code] as a relic rises, [code]relic_land[/code]
## when it reaches the tray.

## Relic [param id] reached the tray.
signal landed(id: String)

## Canvas layer: above the level-up panel (20) and the HUD (10).
const LAYER: int = 40
## Steps of the glow ring's turn per second.
const RING_FPS: float = 8.0

## Where relic id flies to, in canvas coordinates: [code]func(id: String) -> Vector2[/code].
## Unset: balance.ui.relic_reveal.target.
var target: Callable = Callable()
## Called with the relic id when it lands (the tray's own pulse).
var on_land: Callable = Callable()
## Replaces the audio call (tests). Takes the cue id.
var play_cue: Callable = Callable()
## Looks for new relics every frame. Off: only [method show_relic] queues.
var watch: bool = true

var _queue: RelicRevealQueue
var _motion: CardMotion
var _cfg: Dictionary = {}
var _root: Control
var _veil: ColorRect
var _art: _Art
var _text: VBoxContainer
var _name: Label
var _tier: Label
var _body: Label
var _shown: String = ""
var _time: float = 0.0
var _hold: Dictionary = {}
var _still: bool = false


## Adds a reveal layer to [param host] (any node of the screen). [param p_target]
## gives the tray position for a relic id and [param p_on_land] is called
## when it lands; both are optional.
static func attach(host: Node, p_target: Callable = Callable(), p_on_land: Callable = Callable()) -> RelicRevealLayer:
	var l := RelicRevealLayer.new()
	l.target = p_target
	l.on_land = p_on_land
	host.add_child(l)
	return l


func _ready() -> void:
	layer = LAYER
	name = &"RelicRevealLayer"
	var db: GameDb = GameData.db
	var cfg: Variant = db.balance_value("ui", "relic_reveal", {}) if db != null else {}
	_cfg = cfg if cfg is Dictionary else {}
	var reduced: bool = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	_queue = RelicRevealQueue.from_config(_cfg, reduced)
	_still = AccessibilityApplier.reduce_flashing(UiThemeBuilder.live_settings())
	_motion = CardMotion.live()
	_motion.arc_px = clampi(int(_cfg.get("arc_px", _motion.arc_px)), 0, 200)
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UiKit.shared_theme()
	add_child(_root)
	_veil = ColorRect.new()
	_veil.color = Color(UiPalette.INK, clampf(float(_cfg.get("veil_alpha", 0.6)), 0.0, 1.0))
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_veil)
	_art = _Art.new()
	_art.host = self
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_art)
	_text = VBoxContainer.new()
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.add_theme_constant_override(&"separation", 2)
	_root.add_child(_text)
	_name = _label(&"LabelTitle", UiPalette.SPARK)
	_tier = _label(&"LabelHud", UiPalette.HONEY)
	_body = _label(&"LabelHud", UiPalette.CANDLE)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.visible = false
	if OS.is_debug_build():
		# Debug (evidence shots): --reveal-hold=<rise|hold|fly|land>:<0..1>
		# freezes a reveal there; --reveal-relic=<id> shows one at once.
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--reveal-hold="):
				var kv: PackedStringArray = a.trim_prefix("--reveal-hold=").split(":")
				var names: Dictionary = {"rise": RelicRevealQueue.Phase.RISE, "hold": RelicRevealQueue.Phase.HOLD,
					"fly": RelicRevealQueue.Phase.FLY, "land": RelicRevealQueue.Phase.LAND}
				hold_at(names.get(kv[0], RelicRevealQueue.Phase.HOLD), float(kv[1]) if kv.size() > 1 else 0.5)
			elif a.begins_with("--reveal-relic="):
				show_relic.call_deferred(a.trim_prefix("--reveal-relic="))


func _exit_tree() -> void:
	# The scene is going: whatever was queued is simply in the tray.
	if _queue != null:
		for id: String in _queue.ids():
			RelicRevealTracker.set_pending(id, false)
		_queue.clear()


func _label(variation: StringName, colour: Color) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override(&"font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.add_child(l)
	return l


## Queues a reveal for relic [param id] (the watcher calls this for every
## relic the run gains). False when it is already queued or unknown.
func show_relic(id: String) -> bool:
	if _queue == null or (GameData.db != null and not GameData.db.has_entry(&"relics", id)):
		return false
	if not _queue.push(id):
		return false
	RelicRevealTracker.set_pending(id, true)
	set_process(true)
	return true


## True while a reveal is on show.
func is_showing() -> bool:
	return _queue != null and not _queue.is_idle()


## The queue (bots, tests and evidence).
func queue() -> RelicRevealQueue:
	return _queue


## Looks at the run for relics gained since the last look and queues them.
func poll() -> void:
	if not RunState.has_run() or RunState.data == null:
		return
	var run: RunData = RunState.data
	for id: String in RelicRevealTracker.sync(RelicRevealTracker.run_key(run), RelicRevealTracker.ids_of(run.relics)):
		show_relic(id)


## Debug (evidence shots): freezes a reveal at [param u] (0..1) of [param phase].
func hold_at(phase: RelicRevealQueue.Phase, u: float) -> void:
	_hold = {"phase": phase, "u": u}


func _process(delta: float) -> void:
	if watch:
		poll()
	if _queue.is_idle():
		if _root.visible:
			_root.visible = false
		return
	_time += delta
	if _shown != _queue.current():
		_begin()
	if _hold.is_empty():
		_react(_queue.advance(delta))
	else:
		# A freeze (evidence shots) is reached in small steps, so it lands
		# on the frame asked for however long this frame was.
		var left: float = delta
		while left > 0.0 and not _queue.is_idle() and (_queue.phase() != int(_hold["phase"]) or _queue.phase_u() < float(_hold["u"])):
			left -= 0.005
			_react(_queue.advance(0.005))
	_place()


func _input(event: InputEvent) -> void:
	if not is_showing() or not _hold.is_empty():
		return
	var go: bool = event.is_action_pressed(&"ui_accept")
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		go = true
	var touch := event as InputEventScreenTouch
	if touch != null and touch.pressed:
		go = true
	if go:
		get_viewport().set_input_as_handled()
		_react(_queue.confirm())


# Fills the text and the icon for the relic now on show.
func _begin() -> void:
	_shown = _queue.current()
	var db: GameDb = GameData.db
	var entry: Dictionary = db.relic(_shown) if db != null else {}
	_name.text = str(entry.get("name", _shown.capitalize()))
	var rarity: String = str(entry.get("rarity", "common"))
	_tier.text = "%s relic" % rarity.capitalize()
	_tier.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.rarity(rarity, UiThemeBuilder.live_colourblind()), UiPalette.INK))
	_body.text = str(entry.get("description", entry.get("flavour", "")))
	_art.icon = IconLibrary.texture_or_fallback(&"relic", _shown)
	_art.colour = UiPalette.rarity(rarity, UiThemeBuilder.live_colourblind())
	_root.visible = true
	_cue(&"relic_reveal")


func _react(entered: Array[RelicRevealQueue.Phase]) -> void:
	for p: RelicRevealQueue.Phase in entered:
		if p == RelicRevealQueue.Phase.LAND:
			var id: String = _shown
			RelicRevealTracker.set_pending(id, false)
			_cue(&"relic_land")
			if on_land.is_valid():
				on_land.call(id)
			landed.emit(id)


# Where the icon rests while it is on show, canvas px.
func _centre() -> Vector2:
	return Vector2(roundf(_root.size.x * 0.5), float(_cfg.get("centre_y", 124)))


func _target() -> Vector2:
	if target.is_valid():
		var v: Variant = target.call(_shown)
		if v is Vector2:
			return v
	var t: Variant = _cfg.get("target", [])
	if t is Array and (t as Array).size() >= 2:
		return Vector2(float(t[0]), float(t[1]))
	return Vector2(_root.size.x - 16.0, 11.0)


# Places the veil, the text and the art for the queue's current state.
func _place() -> void:
	if _queue.is_idle():
		_root.visible = false
		_shown = ""
		return
	var u: float = _queue.phase_u()
	var phase: RelicRevealQueue.Phase = _queue.phase()
	var a: float = 1.0
	match phase:
		RelicRevealQueue.Phase.RISE:
			a = u
		RelicRevealQueue.Phase.FLY:
			a = 1.0 - u
		RelicRevealQueue.Phase.LAND:
			a = 0.0
	_veil.modulate.a = a
	var texts: bool = phase == RelicRevealQueue.Phase.HOLD or (phase == RelicRevealQueue.Phase.RISE and u >= 0.5) \
		or (_queue.reduced and phase == RelicRevealQueue.Phase.FLY)
	_text.visible = texts
	_text.modulate.a = a if _queue.reduced else 1.0
	var w: float = minf(float(_cfg.get("text_w", 380)), _root.size.x - 24.0)
	_body.custom_minimum_size = Vector2(w, 0)
	_text.size = Vector2(w, 0)
	var c: Vector2 = _centre()
	_text.position = Vector2(roundf(c.x - w * 0.5), c.y + float(_cfg.get("text_gap", 62)))
	_art.phase = phase
	_art.u = u
	_art.time = _time
	_art.centre = c
	_art.home = _target()
	_art.queue_redraw()


func _cue(id: StringName) -> void:
	if play_cue.is_valid():
		play_cue.call(id)
	else:
		AudioDirector.play_sfx(id)


## The code-drawn half of the reveal: the icon, its glow ring and motes,
## the flight and the landing ring. Whole pixels, stepped.
class _Art:
	extends Control

	var host: RelicRevealLayer
	var icon: Texture2D
	var colour: Color = UiPalette.HONEY
	var phase: RelicRevealQueue.Phase = RelicRevealQueue.Phase.IDLE
	var u: float = 0.0
	var time: float = 0.0
	var centre: Vector2 = Vector2.ZERO
	var home: Vector2 = Vector2.ZERO

	func _draw() -> void:
		if host == null or icon == null:
			return
		var q: RelicRevealQueue = host._queue
		var m: CardMotion = host._motion
		var big: int = clampi(int(host._cfg.get("scale", 3)), 1, 4)
		match phase:
			RelicRevealQueue.Phase.RISE:
				if q.reduced:
					_ring(centre, big, u)
					_icon(centre, big, u)
				else:
					var s: float = floorf(u * 6.0) / 6.0
					var k: int = clampi(1 + int(s * float(big)), 1, big)
					var rise: float = float(int(host._cfg.get("rise_px", 14)))
					var y: float = roundf(lerpf(rise, -1.0, s / 0.84)) if s < 0.84 else 0.0
					if s >= 0.5:
						_ring(centre, big, 1.0)
					_icon(centre + Vector2(0, y), k, 1.0)
			RelicRevealQueue.Phase.HOLD:
				_ring(centre, big, 1.0)
				_motes(1.0)
				_icon(centre, big, 1.0)
			RelicRevealQueue.Phase.FLY:
				if q.reduced:
					_ring(centre, big, 1.0 - u)
					_icon(centre, big, 1.0 - u)
				else:
					var s: float = floorf(u * CardFx.FLY_STEPS) / CardFx.FLY_STEPS
					var k: int = clampi(big - int(s / 0.5 * float(big - 1)), 1, big)
					var cols: Array[Color] = [UiPalette.SPARK, UiPalette.GOLD, UiPalette.FLAME]
					for i: int in 3:
						var tu: float = s - float(i + 1) / CardFx.FLY_STEPS
						if tu > 0.0:
							var e: float = float(4 - i)
							draw_rect(Rect2(m.arc_point(centre, home, tu) - Vector2(e, e) * 0.5, Vector2(e, e)), cols[i])
					_icon(m.arc_point(centre, home, s), k, 1.0)
			RelicRevealQueue.Phase.LAND:
				var frame: int = mini(int(u * CardFx.LAND_RINGS.size()), CardFx.LAND_RINGS.size() - 1)
				var e: float = float(CardFx.LAND_RINGS[frame])
				var c: Color = [UiPalette.CANDLE, UiPalette.SPARK, UiPalette.GOLD, UiPalette.FLAME][frame]
				draw_rect(Rect2(home - Vector2(e, e) + Vector2(0.5, 0.5), Vector2(e, e) * 2.0 - Vector2.ONE), c, false, 1.0)
				for d: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
					draw_rect(Rect2(home + d * (e + 2.0) - Vector2.ONE, Vector2(2, 2)), UiPalette.SPARK)

	# The icon at [param k] times its size (nearest neighbour), centred on [param at].
	func _icon(at: Vector2, k: int, alpha: float) -> void:
		var sz := Vector2(icon.get_size()) * float(k)
		draw_texture_rect(icon, Rect2((at - sz * 0.5).round(), sz), false, Color(1, 1, 1, alpha))

	# The glow ring: a dark disc behind the icon, a 1 px circle in the
	# relic's rarity colour, a dashed gold circle that turns a step at a
	# time and eight studs that breathe in and out by a pixel.
	func _ring(at: Vector2, big: int, alpha: float) -> void:
		var r: int = int(float(icon.get_width() * big) * 0.5) + 8
		var step: int = 0 if host._steady() else int(time * RING_FPS)
		for y: int in range(-r, r + 1):
			var half: float = floorf(sqrt(float(r * r - y * y)))
			draw_rect(Rect2(at.x - half, at.y + y, half * 2.0 + 1.0, 1), Color(UiPalette.SOOT, 0.9 * alpha))
		_circle(at, r, Color(colour, alpha), 0, 0)
		_circle(at, r + 3, Color(UiPalette.GOLD, alpha), 6, step)
		var breathe: float = float(step / 2 % 2)
		for i: int in 8:
			var ang: float = TAU * float(i) / 8.0
			var p: Vector2 = (at + Vector2(cos(ang), sin(ang)) * (float(r) + 9.0 + breathe)).round()
			var e: float = 3.0 if i % 2 == 0 else 2.0
			draw_rect(Rect2(p - Vector2(floorf(e * 0.5), floorf(e * 0.5)), Vector2(e, e)), Color(UiPalette.SPARK if i % 2 == 0 else UiPalette.CANDLE, alpha))

	# A 1 px circle of whole pixels; with [param dash] > 0 only every other
	# run of that many samples is drawn, shifted by [param turn].
	func _circle(at: Vector2, r: int, c: Color, dash: int, turn: int) -> void:
		var n: int = r * 8
		var last := Vector2(INF, INF)
		for i: int in n:
			if dash > 0 and ((i + turn * 3) / dash) % 2 == 1:
				continue
			var ang: float = TAU * float(i) / float(n)
			var p: Vector2 = (at + Vector2(cos(ang), sin(ang)) * float(r)).round()
			if p != last:
				draw_rect(Rect2(p, Vector2.ONE), c)
				last = p

	# A few motes rising past the icon: fixed lanes, no randomness.
	func _motes(alpha: float) -> void:
		var n: int = clampi(int(host._cfg.get("motes", 8)), 0, 24)
		var span: float = float(icon.get_height() * 3) + 40.0
		for i: int in n:
			var lane: float = CardFx.cell_hash(i, 7, 3)
			var x: float = roundf(centre.x + (lane - 0.5) * 120.0)
			var speed: float = 14.0 + CardFx.cell_hash(i, 11, 5) * 16.0
			var rise: float = fmod(time * speed + CardFx.cell_hash(i, 13, 9) * span, span)
			var y: float = roundf(centre.y + span * 0.5 - rise)
			var fade: float = 1.0 - rise / span
			var e: float = 2.0 if i % 3 == 0 else 1.0
			draw_rect(Rect2(x, y, e, e), Color(UiPalette.SPARK if i % 2 == 0 else UiPalette.CANDLE, alpha * fade))


# Reduce flashing: the ring holds still.
func _steady() -> bool:
	return _still
