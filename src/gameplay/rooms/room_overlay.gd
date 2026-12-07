class_name RoomOverlay
extends Control
## Screen-space room feedback (rooms-and-floors.md "UI Requirements"): the
## "Wave 2 / 3" banner at top centre, edge arrows for off-screen spawns, the
## last straggler and the open exit, a centred status line, and a fallback
## boss bar used only when the HUD scene is missing. Lives on the room's
## CanvasLayer, so CanvasModulate and lights never touch it.

const ARROW_MARGIN: float = 14.0

var _banner: Label
var _status: Label
var _boss_panel: Control
var _boss_name: Label
var _boss_fill: ColorRect
var _boss_health: Health
## Tracked targets: Node2D -> {"until": float (seconds left, < 0 for forever), "colour": Color}
var _tracked: Dictionary = {}
var _camera: Camera2D
## Live enemies that get an edge pip while off screen, and a full arrow with
## their tell's colour and shape while they telegraph (scorecard readability).
var _threats: Array[Node2D] = []
## Size of the tell arrow relative to the tracked arrow, and the idle pip alpha.
var tell_arrow_scale: float = 1.5
var idle_pip_alpha: float = 0.6


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner = _label(&"heading", RoomPalette.CANDLE)
	_anchor(_banner, Control.PRESET_CENTER_TOP, Rect2(-120, 26, 240, 24))
	_banner.modulate.a = 0.0
	_status = _label(&"body", RoomPalette.STRAW)
	_anchor(_status, Control.PRESET_CENTER, Rect2(-200, -10, 400, 20))
	_status.modulate.a = 0.0


## The camera used to place edge arrows.
func bind_camera(camera: Camera2D) -> void:
	_camera = camera


## Shows [param text] at top centre for [param seconds] with a slide-in.
func banner(text: String, seconds: float) -> void:
	_banner.text = text
	var t: Tween = create_tween()
	_banner.modulate.a = 0.0
	_banner.position.y = 18
	t.tween_property(_banner, "modulate:a", 1.0, 0.15)
	t.parallel().tween_property(_banner, "position:y", 26.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_interval(maxf(seconds - 0.45, 0.1))
	t.tween_property(_banner, "modulate:a", 0.0, 0.3)


## A centred status line (room cleared, errors) for [param seconds].
func status(text: String, seconds: float) -> void:
	_status.text = text
	var t: Tween = create_tween()
	t.tween_property(_status, "modulate:a", 1.0, 0.2)
	t.tween_interval(seconds)
	t.tween_property(_status, "modulate:a", 0.0, 0.4)


## Points an edge arrow at [param target] while it is off screen, for
## [param seconds] (negative: until it is freed or [method untrack]).
func track(target: Node2D, seconds: float, colour: Color) -> void:
	_tracked[target] = {"until": seconds, "colour": colour}


func untrack(target: Node2D) -> void:
	_tracked.erase(target)
	_threats.erase(target)


## Keeps an edge mark for [param body] while it lives: a small pip when it
## is off screen, and while its [Telegraph] is active a larger arrow in the
## tell's colour with its threat shape. The body's own telegraph arrow is
## switched off so only one shows.
func watch_threat(body: Node2D) -> void:
	if body == null or _threats.has(body):
		return
	_threats.append(body)
	var tel: Variant = body.get(&"telegraph")
	if tel is Telegraph:
		(tel as Telegraph).show_edge_arrow = false


## Where an edge mark for a world point goes: the view position of
## [param world] relative to the view centre [param centre] at camera
## [param zoom], pushed to the edge inset by [param margin] in a view of
## [param view] px. Returns {"on_screen": bool, "pos": Vector2, "dir": Vector2}.
static func edge_point(world: Vector2, centre: Vector2, zoom: Vector2, view: Vector2, margin: float) -> Dictionary:
	var rel: Vector2 = (world - centre) * zoom
	if absf(rel.x) < view.x * 0.5 and absf(rel.y) < view.y * 0.5:
		return {"on_screen": true, "pos": view * 0.5 + rel, "dir": Vector2.ZERO}
	var half: Vector2 = view * 0.5 - Vector2(margin, margin)
	var k: float = minf(half.x / maxf(absf(rel.x), 0.001), half.y / maxf(absf(rel.y), 0.001))
	return {"on_screen": false, "pos": view * 0.5 + rel * k, "dir": rel.normalized()}


## Fallback boss bar (only when no HUD is present).
func show_boss(display_name: String, health: Health) -> void:
	if _boss_panel == null:
		_boss_panel = Control.new()
		_anchor(_boss_panel, Control.PRESET_CENTER_BOTTOM, Rect2(-160, -34, 320, 26))
		add_child(_boss_panel)
		var back := ColorRect.new()
		back.color = RoomPalette.INK
		back.size = Vector2(320, 8)
		back.position = Vector2(0, 16)
		_boss_panel.add_child(back)
		_boss_fill = ColorRect.new()
		_boss_fill.color = RoomPalette.EMBER_RED
		_boss_fill.size = Vector2(316, 4)
		_boss_fill.position = Vector2(2, 18)
		_boss_panel.add_child(_boss_fill)
		_boss_name = _label(&"micro", RoomPalette.BONE)
		_boss_panel.add_child(_boss_name)
		_boss_name.position = Vector2(0, 0)
		_boss_name.size = Vector2(320, 14)
	_boss_name.text = display_name
	_boss_health = health
	_boss_panel.visible = true


func hide_boss() -> void:
	if _boss_panel != null:
		_boss_panel.visible = false
	_boss_health = null


func _process(delta: float) -> void:
	if _boss_health != null and _boss_fill != null:
		_boss_fill.size.x = 316.0 * clampf(float(_boss_health.hp) / maxf(float(_boss_health.max_hp), 1.0), 0.0, 1.0)
	for i: int in range(_threats.size() - 1, -1, -1):
		if not is_instance_valid(_threats[i]):
			_threats.remove_at(i)
	for t: Variant in _tracked.keys():
		if not is_instance_valid(t):
			_tracked.erase(t)
			continue
		var e: Dictionary = _tracked[t]
		if float(e["until"]) >= 0.0:
			e["until"] = float(e["until"]) - delta
			if float(e["until"]) < 0.0:
				_tracked.erase(t)
	queue_redraw()


func _draw() -> void:
	if _camera == null:
		return
	var view: Vector2 = get_viewport_rect().size
	var centre: Vector2 = _camera.get_screen_center_position()
	var zoom: Vector2 = _camera.zoom
	var telling: Dictionary = {}
	for body: Node2D in _threats:
		var tel: Telegraph = body.get(&"telegraph") as Telegraph
		var active: bool = tel != null and tel.is_active()
		var e: Dictionary = edge_point(body.global_position + Vector2(0, -20), centre, zoom, view, ARROW_MARGIN + (6.0 if active else 0.0))
		if bool(e["on_screen"]):
			continue
		if active:
			telling[body] = true
			_arrow(e["pos"], e["dir"], tel.tell_colour(), tell_arrow_scale)
			var glyph_at: Vector2 = Vector2(e["pos"]) - Vector2(e["dir"]) * 16.0 + Vector2(0, 6)
			if tel.styled():
				Telegraph.draw_glyph(self, tel.threat, glyph_at, tel.tell_colour(), 1.0)
		elif not _tracked.has(body):
			var p: Vector2 = e["pos"]
			draw_circle(p, 3.0, Color(RoomPalette.INK, idle_pip_alpha))
			draw_circle(p, 2.0, Color(RoomPalette.EMBER_RED, idle_pip_alpha))
	for t: Variant in _tracked:
		if not is_instance_valid(t) or telling.has(t):
			continue
		var node: Node2D = t
		var e: Dictionary = edge_point(node.global_position + Vector2(0, -20), centre, zoom, view, ARROW_MARGIN)
		if bool(e["on_screen"]):
			continue
		_arrow(e["pos"], e["dir"], _tracked[t]["colour"], 1.0)


func _arrow(pos: Vector2, dir: Vector2, c: Color, s: float) -> void:
	var side: Vector2 = dir.orthogonal()
	var pts := PackedVector2Array([pos + dir * 8.0 * s, pos - dir * 5.0 * s + side * 6.0 * s, pos - dir * 5.0 * s - side * 6.0 * s])
	draw_colored_polygon(pts, RoomPalette.INK)
	var inner := PackedVector2Array([pos + dir * 5.0 * s, pos - dir * 3.0 * s + side * 3.5 * s, pos - dir * 3.0 * s - side * 3.5 * s])
	draw_colored_polygon(inner, c)


## Anchors [param c] by [param preset] and places it at [param r] relative to
## the anchor point (offsets, not position), so it stays put however big the
## overlay is when this runs (it can still be zero sized in _ready).
static func _anchor(c: Control, preset: Control.LayoutPreset, r: Rect2) -> void:
	c.set_anchors_preset(preset)
	c.offset_left = r.position.x
	c.offset_top = r.position.y
	c.offset_right = r.end.x
	c.offset_bottom = r.end.y


## A centred world-text label in text role [param role] (UiThemeBuilder
## role sizes, at the player's Text size) with the Ink outline and shadow.
## It grows both ways from its centre, so longer text stays centred.
func _label(role: StringName, colour: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.grow_vertical = Control.GROW_DIRECTION_BOTH
	UiThemeBuilder.style_world_label(l, role, colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l
