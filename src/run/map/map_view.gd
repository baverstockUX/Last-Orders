class_name MapView
extends Control
## The act map as the cellar cutaway (run-map.md "Presentation" and
## "Navigation"): a side-on slice through the cellars below the Hollow
## Flagon, laid out by [CutawayLayout]. Chambers are cavities in the rock,
## joined by ladders, rope drops, stairs and crawl tunnels. The hero's
## lantern lights the chambers near them; visited chambers keep a dim glow
## and a chalk mark; chambers more than two rows ahead sit in darkness as
## silhouettes marked "?". The hero (the 1x map figure of the run's class, see
## [method MapArt.hero_frames]) walks the passage to the chosen chamber, and
## any confirm skips the walk. Nothing is drawn over the hero: the darkness
## leaves the lantern's pool clear and the footprints keep off his spot.
##
## Input: left / right move between reachable chambers, accept or attack
## confirms, up / down and the wheel look ahead; the mouse hovers to select
## and clicks to go; touch taps to select, taps again (or the panel's Go) to
## go, and drags to look ahead. The view only reports intent:
## [signal node_chosen] fires after the walk; the composition root asks
## RunFlow to move. The graph, seeds and saves are untouched.
##
## Usage:
## [codeblock]
## view.setup(graph, run.visited, run.node_id, flow.reachable_nodes(), {"act": 1, "act_name": "The Cellars"})
## view.node_chosen.connect(func(id: String) -> void: RunState.flow.choose_node(id))
## [/codeblock]

## The player confirmed a reachable chamber (after the walk).
signal node_chosen(node_id: String)
## The selected or inspected chamber changed. [param node] may be null;
## [param known] is false for an unlit chamber, whose type must stay hidden.
signal selection_changed(node: MapNode, reachable: bool, known: bool)
## The pointer (or a tap) is on the boss teaser at the bottom of the view.
signal boss_teased
## The selected chamber scrolled out of view ([param in_view] false) or back
## in (true), so the side card never describes a chamber the player cannot
## see (screens round 2: the card and header lagged a free look).
signal look_changed(in_view: bool)

## Movement under which a press still counts as a tap (game px).
const TAP_SLOP: float = 8.0
## Extra hit area around chambers for the mouse and for touch (game px).
const HIT_PAD_MOUSE: float = 8.0
const HIT_PAD_TOUCH: float = 16.0
## Walk speed along a passage (game px per second) and the cap on the walk
## as a multiple of the data's move time.
const WALK_SPEED: float = 150.0
const WALK_MAX_FACTOR: float = 3.0
const MAX_LIGHTS: int = 32
const SHADER: Shader = preload("res://src/run/map/canvas_map_cutaway_light.gdshader")
const H := CutawayTheme.H

var graph: MapGraph
var visited: Array[String] = []
var current_id: String = ""
## Blocks input (panel open, walk running, routing).
var input_locked: bool = false
## Touch scheme: taps select first, then confirm.
var touch_mode: bool = false
## The cutaway layout of [member graph].
var plan: CutawayLayout
## Selection state.
var cursor: CutawayCursor

var _info: Dictionary = {}
## Sprite entity of the run's class; picks the map figure ([method MapArt.hero_figure]).
var _hero_entity: String = ""
var _th: CutawayTheme
var _tiers: Dictionary = {}
var _states: Dictionary = {}
var _flame_fps: float = 10.0
var _pulse_hz: float = 1.0
var _arrow_bob_px: float = 2.0
var _lantern_rows: int = CutawayCursor.LANTERN_ROWS
var _lantern_lift: float = 0.4
var _lantern_glow_px: float = 44.0
var _lantern_pool_px: float = 118.0
var _max_dark: float = 0.86
## balance.ui.map.boss_teaser ([BossTeaser]).
var _teaser: Dictionary = {}
## Band at the bottom of the view kept clear of chamber floors (key hints).
var _hint_clear: float = 20.0
## Seconds a toast stays up (balance.ui.toast_s) and the teaser label's fade.
var _toast_s: float = 2.5
var _toast_left: float = 0.0
var _teaser_alpha: float = 1.0
var _world: Control
var _terrain: CutawayTerrain
var _fx: Control
var _front: Control
var _hero: Node2D
var _sprite: AnimatedSprite2D
var _lamp: Node2D
var _shade: ColorRect
var _mat: ShaderMaterial
var _marks: Control
var _scroll: float = 0.0
var _sel_in_view: bool = true
var _scroll_target: float = 0.0
var _time: float = 0.0
var _hero_pos: Vector2 = Vector2.ZERO
var _facing: float = 1.0
var _walking: bool = false
var _walk_tween: Tween
var _walk_path: PackedVector2Array = PackedVector2Array()
var _walk_to: MapNode = null
var _inspect: MapNode = null
var _pressing: bool = false
var _teased: bool = false
var _dragged: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _last_drag_y: float = 0.0


## Shows [param p_graph]. [param info]: "act" (int), "act_name",
## "boss_name", "final_name", "move_time" (s), "look_seed" (int, look only),
## "start_label", "lantern_rows" (int, default 2: rows the lantern reveals),
## "flame_fps", "pulse_hz", "arrow_bob_px", "lantern_lift", "lantern_glow_px"
## "lantern_pool_px", "max_dark" (look tuning, ui.json section map),
## "boss_label" (what the lair is called: [method BossTeaser.label]),
## "boss_teaser" (the ui.map.boss_teaser block) and "hero_entity" (the
## class's sprite entity, [method PlayerClasses.sprite_entity]: the map
## figure the hero wears; the Newcomer's when absent or unknown).
func setup(p_graph: MapGraph, p_visited: Array[String], p_current: String, p_reachable: Array[MapNode], info: Dictionary) -> void:
	graph = p_graph
	visited = p_visited.duplicate()
	current_id = p_current
	_info = info
	_hero_entity = str(info.get("hero_entity", ""))
	_lantern_rows = int(info.get("lantern_rows", CutawayCursor.LANTERN_ROWS))
	_flame_fps = float(info.get("flame_fps", _flame_fps))
	_pulse_hz = float(info.get("pulse_hz", _pulse_hz))
	_arrow_bob_px = float(info.get("arrow_bob_px", _arrow_bob_px))
	_lantern_lift = float(info.get("lantern_lift", _lantern_lift))
	_lantern_glow_px = float(info.get("lantern_glow_px", _lantern_glow_px))
	_hint_clear = float(info.get("hint_clear_px", _hint_clear))
	_lantern_pool_px = float(info.get("lantern_pool_px", _lantern_pool_px))
	_max_dark = clampf(float(info.get("max_dark", _max_dark)), 0.0, 1.0)
	var teaser: Variant = info.get("boss_teaser", {})
	_teaser = teaser if teaser is Dictionary else {}
	_toast_s = float(info.get("toast_s", _toast_s))
	if not Bus.toast_requested.is_connected(_on_toast):
		Bus.toast_requested.connect(_on_toast)
	clip_contents = true
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	plan = CutawayLayout.new()
	plan.width = size.x
	plan.build(graph, int(info.get("look_seed", 1)))
	cursor = CutawayCursor.new(plan)
	_th = CutawayTheme.for_act(int(info.get("act", 1)))
	_build_layers()
	_hero_pos = _stand_of(current_id)
	_place_hero()
	cursor.set_reachable(p_reachable, _hero_pos.x)
	_refresh_tiers()
	_emit_selection()
	_scroll_target = _focus_scroll()
	_scroll = _scroll_target
	_apply_scroll()
	_update_lights()


## Replaces the reachable set (after a choice panel closes).
func set_reachable(p_reachable: Array[MapNode]) -> void:
	cursor.set_reachable(p_reachable, _hero_pos.x)
	_refresh_tiers()
	_inspect = null
	_emit_selection()
	_scroll_target = _focus_scroll()


## Scrolls smoothly to the top of the cutaway (the act banner and the tavern).
func scroll_to_top() -> void:
	_scroll_target = 0.0


## Scrolls to the bottom of the cutaway (the lair and anything below it).
func scroll_to_bottom() -> void:
	_scroll_target = _max_scroll()


## The selected reachable node, or null.
func selected_node() -> MapNode:
	return cursor.selected() if cursor != null else null


## Starts the walk to the selected chamber (the panel's Go and confirm keys).
func confirm_selected() -> void:
	var n: MapNode = selected_node()
	if n != null and not input_locked:
		_confirm(n)


## True when the type of [param node] may be shown to the player now.
func is_known(node: MapNode) -> bool:
	return node != null and CutawayCursor.type_known(node, _tier(node))


## How the hero would get from here into [param node]: "ladder", "rope",
## "stairs" or "tunnel" ("" when no passage leads there from here).
func route_kind(node: MapNode) -> StringName:
	if node == null or plan == null:
		return &""
	var p: CutawayLayout.Passage = plan.passage(current_id if current_id != "" else CutawayLayout.START_ID, node.id())
	return p.kind if p != null else &""


## The theme of the shown act (the panel shares its colours).
func cutaway_theme() -> CutawayTheme:
	return _th


# --- Layers ------------------------------------------------------------------

func _build_layers() -> void:
	if _world == null:
		_world = Control.new()
		_world.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_world)
		_terrain = CutawayTerrain.new()
		_world.add_child(_terrain)
		_fx = Control.new()
		_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_world.add_child(_fx)
		_fx.draw.connect(_draw_fx)
		_shade = ColorRect.new()
		_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
		_shade.material = _mat
		add_child(_shade)
		# The hero and his lantern sit above the light and darkness (art
		# bible 6: no dither on characters; 4.5: an Ink outline at 3:1 or
		# better against the wall behind him), scrolled with the world.
		_front = Control.new()
		_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_front)
		_hero = Node2D.new()
		_front.add_child(_hero)
		# The map figure at 1x, on the same pixel grid as every prop.
		_sprite = AnimatedSprite2D.new()
		_sprite.sprite_frames = MapArt.hero_frames(_hero_entity)
		_sprite.centered = false
		_sprite.offset = MapArt.hero_offset()
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.play(&"idle")
		_hero.add_child(_sprite)
		# The lantern in his leading hand, in front of the figure.
		_lamp = Node2D.new()
		_hero.add_child(_lamp)
		_lamp.draw.connect(_draw_lamp)
		_marks = Control.new()
		_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_marks.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(_marks)
		_marks.draw.connect(_draw_marks)
	_world.size = plan.world_size
	_fx.size = plan.world_size
	# The shade follows the view through its anchors; only the shader needs
	# telling the size.
	_mat.set_shader_parameter(&"rect_size", size)
	_mat.set_shader_parameter(&"dark_colour", _th.dark)
	_mat.set_shader_parameter(&"max_dark", _max_dark)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _mat != null:
		_mat.set_shader_parameter(&"rect_size", size)


func _refresh_tiers() -> void:
	_tiers.clear()
	_states.clear()
	var ahead: Dictionary = ChamberArt.descendants(graph, current_id)
	for n: MapNode in graph.all_nodes():
		var t: CutawayCursor.Tier = _tier(n)
		_tiers[n.id()] = t
		_states[n.id()] = ChamberArt.state_of(n, t, cursor != null and cursor.is_reachable(n), ahead.has(n.id()))
	_terrain.paint(plan, _th, _tiers, int(_info.get("look_seed", 1)), _states)


## The [enum ChamberArt.State] of the chamber of [param node_id] as drawn now.
func chamber_state(node_id: String) -> ChamberArt.State:
	return _states.get(node_id, ChamberArt.State.UNKNOWN) as ChamberArt.State


func _current_row() -> int:
	var n: MapNode = graph.node(current_id) if current_id != "" else null
	return n.row if n != null else 0


func _tier(n: MapNode) -> CutawayCursor.Tier:
	return CutawayCursor.tier(n, current_id, _current_row(), visited, _lantern_rows)


func _stand_of(id: String) -> Vector2:
	var c: CutawayLayout.Chamber = plan.chamber(id if id != "" else CutawayLayout.START_ID)
	if c == null:
		c = plan.start_chamber()
	return c.stand()


func _emit_selection() -> void:
	var n: MapNode = cursor.selected()
	selection_changed.emit(n, n != null, n == null or is_known(n))


# --- Frame -------------------------------------------------------------------

func _process(delta: float) -> void:
	_time += delta
	_toast_left = maxf(0.0, _toast_left - delta)
	_teaser_alpha = BossTeaser.label_alpha(_teaser_alpha, _toast_left, delta, float(_teaser.get("toast_fade_s", 0.2)))
	if not input_locked:
		var stick: float = Input.get_axis(&"ui_up", &"ui_down")
		if absf(stick) > 0.5:
			_scroll_by(stick * 260.0 * delta)
	if _walking:
		_scroll_target = clampf(_hero_pos.y - size.y * 0.45, 0.0, _max_scroll())
	_scroll = lerpf(_scroll, _scroll_target, 1.0 - exp(-9.0 * delta))
	if absf(_scroll - _scroll_target) < 0.25:
		_scroll = _scroll_target
	_apply_scroll()
	_track_look()
	_place_hero()
	_update_lights()
	_fx.queue_redraw()
	_lamp.queue_redraw()
	_marks.queue_redraw()


## Raises [signal look_changed] when the selected chamber leaves or
## re-enters the view (at rest, not while walking).
func _track_look() -> void:
	if plan == null or cursor == null or _walking:
		return
	var sel: MapNode = cursor.selected()
	var inside: bool = true
	if sel != null and _inspect == null:
		var c: CutawayLayout.Chamber = plan.chamber(sel.id())
		if c != null:
			var top: float = c.rect.position.y - roundf(_scroll)
			inside = top + c.rect.size.y > 0.0 and top < size.y
	if inside != _sel_in_view:
		_sel_in_view = inside
		look_changed.emit(inside)


func _apply_scroll() -> void:
	if _world != null:
		_world.position = Vector2(0.0, -roundf(_scroll))
		_front.position = _world.position


func _max_scroll() -> float:
	return maxf(0.0, plan.world_size.y - size.y) if plan != null else 0.0


func _scroll_by(dy: float) -> void:
	_scroll_target = clampf(_scroll_target + dy, 0.0, _max_scroll())


## Frames the hero and the selected chamber together (the hero a little
## above the middle, so the way down is in view).
func _focus_scroll() -> float:
	# The hero's chamber near the top, the way down (and the dark beyond the
	# lantern) below it.
	# On the landing the tavern above stays in view.
	var here: CutawayLayout.Chamber = plan.chamber(current_id)
	var y: float = here.rect.position.y - 26.0 if here != null else 0.0
	var sel: MapNode = cursor.selected() if cursor != null else null
	if sel != null:
		y = maxf(y, plan.chamber(sel.id()).rect.end.y + 24.0 - size.y)
	y = clampf(y, 0.0, _max_scroll())
	return clear_hint_band(plan, y, size.y, _hint_clear, here.rect.position.y if here != null else INF)


## The scroll nearest [param y] at which no chamber floor of [param p_plan]
## (where its props stand) lies in the key hint band, the bottom
## [param band] px of a view [param view_h] tall: it scrolls on until such a
## floor clears the band, or back until its props drop out of view if going
## on would hide the top of [param keep_top] (the hero's chamber). Pure, for
## tests.
static func clear_hint_band(p_plan: CutawayLayout, y: float, view_h: float, band: float, keep_top: float = INF) -> float:
	if p_plan == null or band <= 0.0:
		return y
	var max_y: float = maxf(0.0, p_plan.world_size.y - view_h)
	for pass_i: int in 3:
		var moved: bool = false
		for c: CutawayLayout.Chamber in p_plan.chambers.values():
			var floor_y: float = c.rect.end.y
			var reach: float = float(MapArt.prop_size(c.node.type if c.node != null else &"").y)
			if floor_y <= y + view_h - band or floor_y - reach >= y + view_h:
				continue
			var on: float = minf(floor_y + band - view_h, max_y)
			var back: float = floor_y - reach - view_h
			if on <= keep_top - 2.0 and floor_y <= on + view_h - band:
				y = on
			elif back >= 0.0:
				y = back
			else:
				continue
			moved = true
		if not moved:
			break
	return y


func _place_hero() -> void:
	if _hero == null:
		return
	_hero.position = _hero_pos.round()
	_sprite.flip_h = _facing < 0.0


func _update_lights() -> void:
	var lights: Array[Vector4] = []
	var tints: Array[Vector4] = []
	var lifts := PackedFloat32Array()
	var off := Vector2(0.0, -roundf(_scroll))
	# p centre, r radius, s strength, tint, warmth (how warm the dark bands
	# near it turn), lift (how much it brightens what it falls on).
	var add := func(p: Vector2, r: float, s: float, tint: Color, warmth: float, lift: float) -> void:
		var v: Vector2 = p + off
		if lights.size() >= MAX_LIGHTS or v.y < -r or v.y > size.y + r:
			return
		lights.append(Vector4(v.x, v.y, r, s))
		tints.append(Vector4(tint.r, tint.g, tint.b, warmth))
		lifts.append(lift)
	var flicker: float = sin(_time * 9.0) * 1.5 + sin(_time * 23.0) * 1.0
	# The hero's lantern first, so it is never culled: a wide pool that
	# holds the dark back, then a close glow that lights the wall behind
	# him (art bible 4.5: his Ink outline at 3:1 or better against it).
	add.call(_hero_pos + Vector2(0, -14), _lantern_pool_px + flicker, 1.0, H[4], 0.3, 0.0)
	add.call(_hero_pos + Vector2(_facing * 3.0, -16.0), _lantern_glow_px + flicker, 1.0, H[4], 0.0, _lantern_lift)
	# The room above and the landing.
	var land: CutawayLayout.Chamber = plan.start_chamber()
	add.call(Vector2(plan.world_size.x * 0.5, 28.0), plan.world_size.x * 0.62, 1.0 if _th.act == 1 else 0.8, H[4] if _th.act == 1 else _th.accent[4], 0.22 if _th.act == 1 else 0.08, 0.1)
	add.call(land.centre(), 110.0, 0.75, H[4], 0.15, 0.1)
	var cur_row: int = _current_row()
	var sel: MapNode = cursor.selected()
	if sel != null:
		var p: CutawayLayout.Passage = plan.passage(current_id if current_id != "" else CutawayLayout.START_ID, sel.id())
		if p != null:
			add.call((p.a + p.b) * 0.5, 34.0, 0.55, H[4], 0.25, 0.0)
	for c: CutawayLayout.Chamber in plan.chambers.values():
		if c.node == null:
			continue
		var t: CutawayCursor.Tier = _tiers.get(c.id, CutawayCursor.Tier.DARK)
		var span: float = maxf(c.rect.size.x, c.rect.size.y)
		match t:
			CutawayCursor.Tier.CURRENT:
				add.call(c.centre(), span * 0.9, 1.0, H[4], 0.2, 0.1)
			CutawayCursor.Tier.LIT:
				# Two rows ahead still reads: a pool nearly as strong as the
				# next row's (the velvet of Act 3 swallows a weaker one).
				var near: bool = c.row <= cur_row + 1
				var far_k: float = 0.95 if _th.act == 3 else 0.88
				add.call(c.centre(), span * (0.85 if near else 0.8), 0.95 if near else far_k, H[4], 0.12, 0.1 if near else 0.0)
			CutawayCursor.Tier.VISITED:
				add.call(c.centre(), span * 0.6, 0.5, H[3], 0.35, 0.0)
			CutawayCursor.Tier.PASSED:
				add.call(c.centre(), span * 0.45, 0.22, H[3], 0.1, 0.0)
			CutawayCursor.Tier.DARK:
				if c.node.type == MapNode.BOSS or c.node.type == MapNode.FINAL:
					add.call(c.centre() + Vector2(0, -20), 36.0, float(_teaser.get("lair_glow", 0.2)), RunPalette.F3, 0.6, 0.0)
		var st: ChamberArt.State = _states.get(c.id, ChamberArt.State.UNKNOWN) as ChamberArt.State
		var burning: bool = st == ChamberArt.State.REACHABLE or st == ChamberArt.State.UNVISITED
		if burning and c.node.type == MapNode.HEARTH:
			add.call(ChamberArt.fire_point(CutawayTerrain.vignette_base(c)) + Vector2(0, -6), 30.0 + flicker, 0.5, H[4], 0.5, 0.2)
		if burning and c.node.type == MapNode.EVENT:
			add.call(ChamberArt.event_glow_point(CutawayTerrain.vignette_base(c)), 26.0, 0.45, RunPalette.A3, 0.5, 0.2)
		if st == ChamberArt.State.REACHABLE and c.shape != CutawayLayout.LAIR:
			add.call(CutawayTerrain.lantern_pos(c) + Vector2(3, 4), 22.0 + flicker * 0.5, 0.55, H[4], 0.35, 0.2)
	# The boss teaser at the bottom of the view: a faint ember glow behind
	# the lair's silhouette (view space, so the scroll offset is taken out).
	var tr: Rect2 = boss_teaser_rect()
	if tr.size.x > 0.0:
		var breathe: float = 1.0 + 0.08 * sin(_time * 1.7)
		add.call(Vector2(tr.get_center().x, tr.end.y - 10.0) - off, float(_teaser.get("glow_px", 58.0)), clampf(float(_teaser.get("glow", 0.5)) * breathe, 0.0, 1.0), RunPalette.F3, 0.7, float(_teaser.get("glow_lift", 0.2)))
	var packed_l := PackedVector4Array(lights)
	var packed_t := PackedVector4Array(tints)
	packed_l.resize(MAX_LIGHTS)
	packed_t.resize(MAX_LIGHTS)
	lifts.resize(MAX_LIGHTS)
	_mat.set_shader_parameter(&"lights", packed_l)
	_mat.set_shader_parameter(&"tints", packed_t)
	_mat.set_shader_parameter(&"lifts", lifts)
	_mat.set_shader_parameter(&"light_count", lights.size())


# --- Input -------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or cursor == null:
		return
	if _walking:
		if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"attack"):
			_finish_walk()
			get_viewport().set_input_as_handled()
		return
	if input_locked:
		return
	if event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"move_left"):
		_cycle(-1)
	elif event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"move_right"):
		_cycle(1)
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"attack"):
		confirm_selected()
	elif event.is_action_pressed(&"ui_up"):
		_scroll_by(-60.0)
	elif event.is_action_pressed(&"ui_down"):
		_scroll_by(60.0)
	else:
		return
	get_viewport().set_input_as_handled()


func _cycle(dir: int) -> void:
	if cursor.cycle(dir) == null:
		return
	_inspect = null
	_emit_selection()
	_scroll_target = _focus_scroll()


func _gui_input(event: InputEvent) -> void:
	if cursor == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			if not input_locked:
				_scroll_by(-28.0)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			if not input_locked:
				_scroll_by(28.0)
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_pressing = true
				_dragged = false
				_press_pos = mb.position
				_last_drag_y = mb.position.y
			elif _pressing:
				_pressing = false
				if not _dragged:
					_tap(mb.position)
		accept_event()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _pressing and (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			if not _dragged and mm.position.distance_to(_press_pos) > TAP_SLOP:
				_dragged = true
			if _dragged and not _walking:
				# Drag to look ahead (touch arrives here as emulated mouse).
				_scroll_target = clampf(_scroll_target + (_last_drag_y - mm.position.y), 0.0, _max_scroll())
				_scroll = _scroll_target
				_last_drag_y = mm.position.y
		elif not touch_mode and not input_locked:
			_hover(mm.position)


func _world_point(view_pos: Vector2) -> Vector2:
	return view_pos + Vector2(0.0, roundf(_scroll))


func _hover(view_pos: Vector2) -> void:
	if _on_teaser(view_pos):
		return
	var n: MapNode = cursor.hit(_world_point(view_pos), HIT_PAD_MOUSE)
	if n == null:
		return
	if cursor.is_reachable(n):
		if n != cursor.selected() or _inspect != null:
			cursor.select(n)
			_inspect = null
			_emit_selection()
	elif _inspect != n:
		_inspect = n
		selection_changed.emit(n, false, is_known(n))


func _tap(view_pos: Vector2) -> void:
	if _walking:
		_finish_walk()
		return
	if input_locked:
		return
	if _on_teaser(view_pos):
		# A tap also looks down at the lair itself.
		scroll_to_bottom()
		return
	var n: MapNode = cursor.hit(_world_point(view_pos), HIT_PAD_TOUCH if touch_mode else HIT_PAD_MOUSE)
	if n == null:
		return
	if not cursor.is_reachable(n):
		_inspect = n
		selection_changed.emit(n, false, is_known(n))
		return
	if touch_mode and (n != cursor.selected() or _inspect != null):
		cursor.select(n)
		_inspect = null
		_emit_selection()
		_scroll_target = _focus_scroll()
		return
	cursor.select(n)
	_confirm(n)


# --- The walk ------------------------------------------------------------------

func _confirm(n: MapNode) -> void:
	input_locked = true
	_inspect = null
	_walk_to = n
	_walk_path = plan.walk_path(current_id if current_id != "" else CutawayLayout.START_ID, n.id())
	if _walk_path.size() < 2:
		_walk_path = PackedVector2Array([_hero_pos, plan.chamber(n.id()).stand()])
	var total: float = 0.0
	for i: int in _walk_path.size() - 1:
		total += _walk_path[i].distance_to(_walk_path[i + 1])
	var move_time: float = float(_info.get("move_time", 0.4))
	var dur: float = clampf(total / WALK_SPEED, move_time, move_time * WALK_MAX_FACTOR)
	_walking = true
	_walk_tween = create_tween()
	_walk_tween.tween_method(_walk_at.bind(total), 0.0, 1.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_walk_tween.tween_callback(_finish_walk)


func _walk_at(k: float, total: float) -> void:
	var d: float = k * total
	for i: int in _walk_path.size() - 1:
		var a: Vector2 = _walk_path[i]
		var b: Vector2 = _walk_path[i + 1]
		var seg: float = a.distance_to(b)
		if d <= seg or i == _walk_path.size() - 2:
			_hero_pos = a.lerp(b, clampf(d / maxf(seg, 0.001), 0.0, 1.0))
			var dir: Vector2 = (b - a)
			if absf(dir.x) > 0.5:
				_facing = signf(dir.x)
			_animate(&"fall" if absf(dir.y) > absf(dir.x) * 1.2 else &"run")
			return
		d -= seg


func _animate(anim: StringName) -> void:
	if _sprite.sprite_frames.has_animation(anim) and _sprite.animation != anim:
		_sprite.play(anim)


## Ends the walk at once (a confirm or tap during it skips the rest).
func _finish_walk() -> void:
	if not _walking:
		return
	_walking = false
	if _walk_tween != null and _walk_tween.is_valid():
		_walk_tween.kill()
	var n: MapNode = _walk_to
	_hero_pos = plan.chamber(n.id()).stand()
	_facing = 1.0
	_animate(&"idle")
	current_id = n.id()
	visited.append(n.id())
	cursor.clear()
	_refresh_tiers()
	node_chosen.emit(n.id())


# --- Effects (under the darkness) ------------------------------------------------

func _draw_fx() -> void:
	if plan == null:
		return
	var t: float = _time
	if _th.act == 1:
		MapArt.draw_flame(_fx, MapArt.CAMPFIRE, CutawayTerrain.taproom_fire() + Vector2(0, 2), t, _flame_fps)
	for c: CutawayLayout.Chamber in plan.chambers.values():
		if c.node == null:
			continue
		var st: ChamberArt.State = _states.get(c.id, ChamberArt.State.UNKNOWN) as ChamberArt.State
		if st != ChamberArt.State.REACHABLE and st != ChamberArt.State.UNVISITED:
			continue
		var b: Vector2 = CutawayTerrain.vignette_base(c)
		var phase: float = float(c.look & 15) * 0.37
		match c.node.type:
			MapNode.HEARTH:
				var fp: Vector2 = ChamberArt.fire_point(b)
				MapArt.draw_flame(_fx, MapArt.CAMPFIRE, fp, t + phase, _flame_fps)
				# Sparks rising on the whole-pixel grid.
				for i: int in 3:
					var ph: float = fmod(t * 0.9 + float(i) * 0.33 + phase, 1.0)
					var sp: Vector2 = fp + Vector2(roundf(sin(ph * 9.0 + float(i)) * 3.0), -18.0 - roundf(ph * 14.0))
					_fx.draw_rect(Rect2(sp, Vector2(1, 1)), RunPalette.F6 if ph < 0.5 else RunPalette.F4)
			MapNode.EVENT:
				# Strange motes drifting up from the lantern glass.
				var g: Vector2 = ChamberArt.event_glow_point(b)
				for i: int in 4:
					var ph: float = fmod(t * 0.45 + float(i) * 0.25 + phase, 1.0)
					var mp: Vector2 = g + Vector2(roundf(sin(ph * 7.0 + float(i) * 2.1) * 10.0), -4.0 - roundf(ph * 18.0))
					_fx.draw_rect(Rect2(mp, Vector2(1, 1)), RunPalette.A3 if i % 2 == 0 else RunPalette.A2)
			MapNode.BOSS:
				for bp: Vector2 in ChamberArt.brazier_points(b):
					MapArt.draw_flame(_fx, MapArt.BRAZIER, bp, t + bp.x * 0.01, _flame_fps)
		if st == ChamberArt.State.REACHABLE and c.shape != CutawayLayout.LAIR:
			# The wall lantern's flame flickers inside its glass.
			var lp: Vector2 = CutawayTerrain.lantern_pos(c)
			if MapArt.flame_frame(MapArt.CANDLE, t + phase, _flame_fps) % 3 == 0:
				_fx.draw_rect(Rect2(lp + Vector2(3, 4), Vector2(1, 1)), RunPalette.N8)
	if _th.act == 2:
		# Drips from the ceilings of lit chambers.
		for c: CutawayLayout.Chamber in plan.chambers.values():
			if c.node == null or not is_known(c.node):
				continue
			var ph: float = fmod(t * 0.7 + float(c.look & 31) / 31.0, 1.0)
			var x: float = c.rect.position.x + 12.0 + float(posmod(c.look >> 5, int(c.rect.size.x) - 24))
			var y: float = c.rect.position.y + 16.0 + ph * ph * (c.rect.size.y - 20.0)
			_fx.draw_rect(Rect2(Vector2(x, y).round(), Vector2(1, 2)), _th.accent[5])
	# Dust motes drifting in the lantern light.
	for i: int in 6:
		var ph: float = fmod(t * 0.12 + float(i) * 0.167, 1.0)
		var mp: Vector2 = _hero_pos + Vector2(sin(float(i) * 2.3 + t * 0.5) * 34.0, -50.0 + ph * 60.0)
		_fx.draw_rect(Rect2(mp.round(), Vector2(1, 1)), Color(H[5], 0.5 * sin(ph * PI)))


# --- The lantern (above the darkness, with the hero) ------------------------------

## The hero's lantern hangs from the figure's anchor ([method MapArt.hero_hand],
## one per map figure frame: the Newcomer's leading hand, the Witch's crook) on a 1 px bail, and swings a whole pixel
## at most. Drawn in the hero's own space, mirrored with the sprite.
func _draw_lamp() -> void:
	if _sprite == null:
		return
	var hand: Vector2i = MapArt.hero_hand(_sprite.animation, _sprite.frame, _hero_entity)
	var swing: int = roundi(sin(_time * 3.0) * 0.6 + (sin(_time * 14.0) * 0.9 if _walking else 0.0))
	for part: Array in MapArt.lantern_rects(hand, swing):
		var r: Rect2i = part[0]
		if _facing < 0.0:
			# Mirror about the hero's origin, as the sprite's flip does.
			r.position.x = -(r.position.x + r.size.x)
		_lamp.draw_rect(Rect2(r), part[1])


# --- Marks (above the darkness) --------------------------------------------------

func _draw_marks() -> void:
	if plan == null:
		return
	_marks.draw_set_transform(Vector2(0.0, -roundf(_scroll)))
	_draw_gauge()
	_draw_banner()
	var land: CutawayLayout.Chamber = plan.start_chamber()
	_plaque(str(_info.get("start_label", "Stairs down")), Vector2(land.centre().x, land.rect.position.y + 12.0))
	var pulse: float = 0.5 + 0.5 * sin(_time * TAU * _pulse_hz)
	var sel: MapNode = cursor.selected()
	_draw_route(sel)
	for c: CutawayLayout.Chamber in plan.chambers.values():
		if c.node == null:
			continue
		var t: CutawayCursor.Tier = _tiers.get(c.id, CutawayCursor.Tier.DARK)
		var outline: PackedVector2Array = CutawayTerrain.outline_of(c)
		outline.append(outline[0])
		var known: bool = CutawayCursor.type_known(c.node, t)
		if not known:
			# Unlit chambers keep their shape in Dusk N4, so what is coming still
			# reads on the dark rock (screens round 2).
			_marks.draw_polyline(outline, Color(RunPalette.N4, 0.95), 1.0)
		if cursor.is_reachable(c.node):
			if c.node == sel:
				_draw_selection(c, outline)
			else:
				_marks.draw_polyline(outline, Color(RunPalette.F5, 0.35 + 0.5 * pulse), 1.0)
		elif _inspect == c.node:
			_marks.draw_polyline(outline, Color(RunPalette.N7, 0.85), 1.0)
		if c.node.type == MapNode.BOSS or c.node.type == MapNode.FINAL:
			var bname: String = str(_info.get("final_name", "")) if c.node.type == MapNode.FINAL else str(_info.get("boss_label", _info.get("boss_name", "")))
			if bname != "":
				_glyph(bname, Vector2(c.centre().x, c.rect.end.y + 14.0), &"LabelMicro", RunPalette.W6)
		elif known and c.node.content.get("tale_pin", false):
			# Tobin's quill pinned on the wall at the top right of the
			# chamber's picture (clear of the ladders at the chamber's sides).
			var qs: Vector2i = MapArt.MARKS[&"quill"]
			var ps: Vector2i = MapArt.prop_size(c.node.type)
			var po: Vector2 = MapArt.prop_origin(CutawayTerrain.vignette_base(c), ps)
			MapArt.draw_mark(_marks, &"quill", po + Vector2(ps.x - qs.x, -2.0))
	# The greedy and safe lanes: pennants, purses and the lane tallies.
	# Nothing pokes out from under the key hint strip, which grows with the
	# Text size (screens round 4).  # [lane:screens]
	var pct: float = maxf(1.0, float(AccessibilityApplier.text_scale_pct(UiThemeBuilder.live_settings())) / 100.0)
	LaneMarks.draw(_marks, plan, graph, is_known, _tfont(&"LabelMicro"), _tsize(&"LabelMicro"), roundf(_scroll) + size.y - _hint_clear * pct)
	_marks.draw_set_transform(Vector2.ZERO)
	_draw_boss_teaser()


# --- The boss teaser (pinned to the bottom of the view) -----------------------------

# A toast is going up (bottom centre, over the teaser's label): the label
# steps aside for its stay and fade (map-routes.md, toast fix).
func _on_toast(text: String) -> void:
	# Toasts now have their own lane under the strip (run_map.gd), so the
	# label stays unless the config asks it to step aside.
	if not text.is_empty() and bool(_teaser.get("hide_under_toast", false)):
		_toast_left = _toast_s + float(_teaser.get("toast_fade_s", 0.2))


## The teaser label's opacity now (1 shown, 0 hidden under a toast).
func teaser_label_alpha() -> float:
	return _teaser_alpha


## The lair's chamber, or null when the act has none.
func _lair() -> CutawayLayout.Chamber:
	if plan == null:
		return null
	for c: CutawayLayout.Chamber in plan.chambers.values():
		if c.node != null and c.node.type == MapNode.BOSS:
			return c
	return null


## The boss teaser's rect in view px (the silhouette and its label), or an
## empty rect while the lair itself is in view or the teaser is off
## ([method BossTeaser.pinned]).
func boss_teaser_rect() -> Rect2:
	var lair: CutawayLayout.Chamber = _lair()
	if lair == null or not BossTeaser.pinned(lair.rect.position.y - roundf(_scroll), size.y, _hint_clear, _teaser):
		return Rect2()
	var peek: float = clampf(float(_teaser.get("peek_px", 40.0)), 8.0, float(MapArt.LAIR_SIZE.y))
	var half: float = float(MapArt.LAIR_SIZE.x) * 0.5
	var cx: float = BossTeaser.anchor_x(lair.centre().x, size.x, half, float(_teaser.get("left_clear_px", 296.0)))
	return Rect2(cx - half, size.y - peek, half * 2.0, peek)


# True (and the card is told) when [param view_pos] is on the boss teaser.
func _on_teaser(view_pos: Vector2) -> bool:
	var r: Rect2 = boss_teaser_rect()
	if r.size.x <= 0.0 or not r.grow_individual(0.0, 16.0, 0.0, 0.0).has_point(view_pos):
		return false
	_inspect = null
	if not _teased:
		_teased = true
		AudioDirector.play_sfx(&"map_boss_reveal")
	boss_teased.emit()
	return true


# The lair's silhouette standing at the bottom of the view, dark against
# its ember glow (the glow is a light in the darkness shader), two brazier
# embers that wink on whole pixels, and what the boss is called above it.
func _draw_boss_teaser() -> void:
	var r: Rect2 = boss_teaser_rect()
	if r.size.x <= 0.0:
		return
	var region := Rect2(MapArt.prop_region(&"boss", MapArt.Look.GHOST))
	region.size.y = r.size.y
	# The unlit look, dimmed and warmed: a shape in the glow, not a picture.
	_marks.draw_texture_rect_region(MapArt.lair_sheet(int(_info.get("act", 1))), r, region, Color(0.95, 0.6, 0.55, 1.0))
	for b: Vector2i in MapArt.LAIR_BRAZIERS:
		if float(b.y) - 6.0 >= r.size.y:
			continue
		var on: bool = fmod(_time * 1.3 + float(b.x) * 0.07, 1.0) < 0.6
		_marks.draw_rect(Rect2(r.position + Vector2(b) + Vector2(-1.0, -5.0), Vector2(2, 2)), RunPalette.F3 if on else RunPalette.F2)
	var text: String = str(_info.get("boss_label", ""))
	if text.is_empty() or _teaser_alpha <= 0.01:
		return
	var font: Font = _tfont(&"LabelMicro")
	var fs: int = _tsize(&"LabelMicro")
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	# 8 px clear of the left edge and 16 px of the side card's frame, so a
	# long line at a large Text size never reads as touching it (screens round 3).
	var cx: float = clampf(r.get_center().x, w * 0.5 + 8.0, size.x - w * 0.5 - 16.0)
	# Straw W6: an atmospheric line, not a warning (art bible 4.3; no off-palette tint).
	_glyph(text, Vector2(cx, r.position.y - 4.0), &"LabelMicro", Color(RunPalette.W6, _teaser_alpha), true, _teaser_alpha)


## Gold footprints along the way to the selected chamber: on the floor
## line across a room (below the props, which stand on that line), down
## the ladders and stairs in the lanes beside them, and never on the hero.
func _draw_route(sel: MapNode) -> void:
	if sel == null or _walking:
		return
	var path: PackedVector2Array = plan.walk_path(current_id if current_id != "" else CutawayLayout.START_ID, sel.id())
	if path.size() < 2:
		return
	var step: float = 7.0
	var march: float = fmod(_time * 14.0, step)
	var acc: float = 0.0
	var hero := Rect2(_hero_pos + Vector2(-10.0, -38.0), Vector2(20.0, 44.0))
	for i: int in path.size() - 1:
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var seg: float = a.distance_to(b)
		# Across a floor the prints sit in the floor strip, under the feet line.
		var sink := Vector2(0.0, 2.0) if is_equal_approx(a.y, b.y) else Vector2.ZERO
		var d: float = fmod(step - fmod(acc, step), step) + march
		while d < seg:
			var p: Vector2 = a.lerp(b, d / seg).round() + sink
			d += step
			if hero.has_point(p):
				continue
			_marks.draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color(RunPalette.N1, 0.6))
			_marks.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), RunPalette.F6)
		acc += seg


## The cursor on the selected chamber: an H4 rim, Candle corner brackets and a
## bobbing arrow, strong enough to read at a glance on a pad or a phone.
func _draw_selection(c: CutawayLayout.Chamber, outline: PackedVector2Array) -> void:
	MapFocusMarks.draw_ring(_marks, outline)  # [lane:screens] round 6: focus is Candle outside H4, never Gold
	var r: Rect2 = c.rect.grow(3.0)
	var bob: float = roundf(sin(_time * TAU * _pulse_hz) * _arrow_bob_px)
	var inset: float = 1.0 if fmod(_time * _pulse_hz, 1.0) < 0.5 else 0.0
	var tl := Vector2(r.position.x + inset, r.position.y + inset)
	var br := Vector2(r.end.x - 5.0 - inset, r.end.y - 5.0 - inset)
	MapFocusMarks.draw_corner(_marks, tl, false, false)  # [lane:screens]
	MapFocusMarks.draw_corner(_marks, Vector2(br.x, tl.y), true, false)  # [lane:screens]
	MapFocusMarks.draw_corner(_marks, Vector2(tl.x, br.y), false, true)  # [lane:screens]
	MapFocusMarks.draw_corner(_marks, br, true, true)  # [lane:screens]
	MapFocusMarks.draw_arrow(_marks, Vector2(roundf(c.centre().x - 4.0), r.position.y - 8.0 + bob))  # [lane:screens]


func _draw_gauge() -> void:
	var land: CutawayLayout.Chamber = plan.start_chamber()
	var x: float = 8.0
	var y0: float = land.rect.end.y + 8.0
	var deepest: float = y0
	for c: CutawayLayout.Chamber in plan.chambers.values():
		deepest = maxf(deepest, c.rect.end.y)
	_marks.draw_rect(Rect2(x - 1, y0, 6, deepest - y0), RunPalette.N1)
	_marks.draw_rect(Rect2(x, y0, 4, deepest - y0), RunPalette.W2)
	_marks.draw_rect(Rect2(x, y0, 1, deepest - y0), RunPalette.W3)
	var cur_row: int = _current_row()
	var rows: Dictionary = {}
	for c: CutawayLayout.Chamber in plan.chambers.values():
		if c.node == null:
			continue
		if not rows.has(c.row):
			rows[c.row] = [0.0, 0]
		rows[c.row][0] += c.centre().y
		rows[c.row][1] += 1
	for r: int in rows:
		var y: float = roundf(float(rows[r][0]) / float(rows[r][1]))
		var first: MapNode = graph.row_nodes(r)[0]
		var big: bool = first.type == MapNode.BOSS or first.type == MapNode.FINAL
		var here: bool = r == cur_row
		var ahead: bool = r > cur_row and r <= cur_row + _lantern_rows
		var col: Color = RunPalette.F5 if here else (RunPalette.N7 if ahead or r < cur_row else RunPalette.N5)
		_marks.draw_rect(Rect2(x - 2, y - 1, 8, 3), RunPalette.N1)
		_marks.draw_rect(Rect2(x - 1, y, 6, 1), col)
		if big:
			MapIcons.draw_node_icon(_marks, &"boss" if first.type == MapNode.BOSS else &"final", Vector2(x + 13, y), 0.62, col)
		var num_w: float = 6.0
		if not big:
			_glyph(str(r), Vector2(x + 13, y + 4), &"LabelMicro", col, false)
			num_w = _tfont(&"LabelMicro").get_string_size(str(r), HORIZONTAL_ALIGNMENT_LEFT, -1, _tsize(&"LabelMicro")).x
		if here:
			# The candle stub marks where the hero stands (art bible 7), 3 px
			# clear of the numeral at any Text size.
			var sx: float = roundf(maxf(x + 20.0, x + 13.0 + num_w * 0.5 + 3.0))
			MapArt.draw_mark(_marks, &"candle_stub", Vector2(sx, y - 4))
			MapArt.draw_flame(_marks, MapArt.CANDLE, Vector2(sx + 2.0, y - 2), _time, _flame_fps)


## The act sign at the top of the cutaway: a carved oak board hung on chains
## between two lanterns (the Hollow Flagon's sign style), the act's emblem in
## its roundels, the act and its name in the board's free area.
func _draw_banner() -> void:
	var act: int = int(_info.get("act", 1))
	var tex: Texture2D = MapArt.sign_texture(act)
	var origin := Vector2(roundf(plan.world_size.x * 0.5 - MapArt.SIGN_SIZE.x * 0.5), 2.0)
	_marks.draw_texture(tex, origin)
	var area := Rect2(origin + Vector2(MapArt.SIGN_TEXT.position), Vector2(MapArt.SIGN_TEXT.size))
	# Two lines in the board's text area: the act in LabelMicro, its name in
	# LabelHud when both fit, else LabelMicro too (the theme has no small
	# heading; decision 1: fonts and sizes come from the theme's type
	# variations, so the font switch reaches them).
	var name_text: String = str(_info.get("act_name", ""))
	var name_var: StringName = &"LabelHud"
	var h1: float = _tfont(&"LabelMicro").get_height(_tsize(&"LabelMicro"))
	if h1 + _tfont(name_var).get_height(_tsize(name_var)) > area.size.y + 4.0 \
			or _tfont(name_var).get_string_size(name_text, HORIZONTAL_ALIGNMENT_LEFT, -1, _tsize(name_var)).x > area.size.x:
		name_var = &"LabelMicro"
	var h2: float = _tfont(name_var).get_height(_tsize(name_var))
	var top: float = area.position.y + (area.size.y - h1 - h2) * 0.5
	_sign_text(&"LabelMicro", "ACT %s" % _roman(act), Vector2(area.get_center().x, top + _tfont(&"LabelMicro").get_ascent(_tsize(&"LabelMicro"))), RunPalette.F5)
	_sign_text(name_var, name_text, Vector2(area.get_center().x, top + h1 + _tfont(name_var).get_ascent(_tsize(name_var))), RunPalette.W6)


## The font of theme type [param variation] (never set here: decision 1).
func _tfont(variation: StringName) -> Font:
	return _marks.get_theme_font(&"font", variation)


## The font size of theme type [param variation], which follows Text size.
func _tsize(variation: StringName) -> int:
	return _marks.get_theme_font_size(&"font_size", variation)


## Carved lettering: a dark cut one pixel below, then the gilded or bleached face.
func _sign_text(variation: StringName, t: String, centre: Vector2, col: Color) -> void:
	var font: Font = _tfont(variation)
	var fs: int = _tsize(variation)
	var w: float = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := Vector2(roundf(centre.x - w * 0.5), roundf(centre.y))
	_marks.draw_string(font, p + Vector2(0, 1), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, RunPalette.W1)
	_marks.draw_string(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _plaque(text: String, centre: Vector2) -> void:
	var font: Font = _tfont(&"LabelMicro")
	var fs: int = _tsize(&"LabelMicro")
	var tw: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var asc: float = roundf(font.get_ascent(fs))
	var h: float = roundf(font.get_height(fs)) + 2.0
	var r := Rect2(roundf(centre.x - tw * 0.5 - 6.0), roundf(centre.y - 8.0), roundf(tw + 12.0), h)
	_marks.draw_rect(r.grow(1), RunPalette.N1)
	_marks.draw_rect(r, RunPalette.W2)
	_marks.draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), RunPalette.W3)
	_marks.draw_string(font, Vector2(roundf(centre.x - tw * 0.5), r.position.y + 1.0 + asc), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, RunPalette.W6)


func _glyph(t: String, centre: Vector2, variation: StringName, col: Color, outline: bool = true, alpha: float = 1.0) -> void:
	var font: Font = _tfont(variation)
	var fs: int = _tsize(variation)
	var w: float = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var p := Vector2(roundf(centre.x - w * 0.5), roundf(centre.y))
	if outline:
		_marks.draw_string_outline(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 3, Color(RunPalette.N1, 0.9 * alpha))
	_marks.draw_string(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## Roman numeral for acts 1 to 5 (results screen and the HUD strip use it too).
static func _roman(n: int) -> String:
	return ["", "I", "II", "III", "IV", "V"][clampi(n, 0, 5)]
