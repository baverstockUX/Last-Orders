class_name NameTags
extends Node2D
## The tavern regulars' name tags (owner playtest 2026-12-06: "Put names
## above the NPCs"): each patron's name over their head in the micro text
## role's font and size, Straw, drawn with
## [method UiThemeBuilder.draw_world_text] (on the pixel font a true 1 game
## px Ink outline, so a name stays readable where it crosses a lit hearth,
## as Ysolde's does). [NameTagLayout] decides where each sits and how
## strongly it shows; this node only applies it.
##
## The names live on their own camera-following [CanvasLayer], like the
## [InteractionPrompt]s, so the room's night CanvasModulate never greys them.
## A tag shows only while the Newcomer is walking: modest across the room,
## full beside its patron. It fades out while that patron's own prompt is up
## (the prompt names them), in conversations and panels, and while the
## patron is hidden (Hal before he is found). It sits on the figure's real
## top, never moves with the idle bob, and follows Pip's patrol and every
## turn. The patron's fresh-line candle stands beside the plate, on its left.
##
## Usage (the tavern composition root):
## [codeblock]
## var tags := NameTags.new()
## tags.cfg = NameTagLayout.config(ui_tavern.get("names", {}))
## add_child(tags)
## tags.add_tag("mara", mara_view, "Mara")
## # every frame, before the prompts read stack_top():
## tags.layout()
## tags.fade(delta, hero.position.x, walking, {"mara": prompt_up})
## [/codeblock]

## The text role (sizes follow the player's Text size setting).
const ROLE: StringName = &"micro"
## The name colour: warm and quieter than the prompts' Candle.
const COLOUR: Color = UiPalette.STRAW
## Canvas layer of the names: the prompts' layer, under the HUD (10).
const LAYER: int = 1
## The plate behind each name (art bible 7, world labels): Soot with a 1 px
## Ink edge, this many px of padding round the capitals and any trail.
const PLATE_PAD_PX: float = 2.0
## Least rows between two plates that share columns (screens round 4).  # [lane:screens]
const PLATE_AIR_PX: float = 2.0
## Plate fill and edge.
const PLATE_FILL: Color = UiPalette.SOOT
const PLATE_EDGE: Color = UiPalette.INK

## Tuning (balance.ui.tavern.names through [method NameTagLayout.config]).
var cfg: Dictionary = NameTagLayout.config({})

## Rows under a shown prompt where a name would read as that prompt's
## subject (Pip's name under "Read the House Stakes"): such a name gives way.
const PROMPT_SHADOW_PX: float = 16.0

var _layer: CanvasLayer
## The shown prompt's box (empty when none): see [method set_blocker].
var _blocker: Rect2 = Rect2()
## Mirrors this node's world placement on [member _layer].
var _root: Node2D
## id -> {"node": Node2D (draws the name), "text": String,
## "patron": PatronView, "alpha": float, "size": Vector2, "rect": Rect2,
## "top": float}
var _tags: Dictionary = {}
## Flame boxes in the room (the hearth and forge fires), in the patrons'
## parent coordinates: plates slide clear of them ([method set_lights]).  # [lane:screens]
var _lights: Array[Rect2] = []
## The role's live font and size, and its line metrics.
var _font: Font
var _px: int = 11
var _ascent: float = 10.0
var _line_h: float = 13.0
## Rows from the top of a line box to the top of its capitals.
var _cap_offset: float = 3.0
## Rows below the baseline that descenders reach (the p of "Pip").
var _descent: float = 2.0


func _init() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = LAYER
	_layer.follow_viewport_enabled = true
	add_child(_layer)
	_root = Node2D.new()
	_layer.add_child(_root)
	_measure_font()
	# Keeps running while a modal pauses the tree, so the names hide under it.
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	# Names never draw over a modal panel or card (screens round 2).
	_layer.visible = is_visible_in_tree() and ModalCloser.top() == null
	_root.transform = get_global_transform()


## Adds a tag reading [param text] over [param patron], keyed by
## [param id] (the station id). An empty [param text] adds nothing.
func add_tag(id: String, patron: PatronView, text: String) -> void:
	if text.is_empty() or patron == null:
		return
	var n := Node2D.new()
	n.name = "Name_%s" % id
	n.modulate.a = 0.0
	n.visible = false
	n.draw.connect(_draw_tag.bind(id))
	_root.add_child(n)
	_tags[id] = {"node": n, "text": text, "patron": patron, "alpha": 0.0, "size": Vector2.ZERO, "rect": Rect2(), "top": INF, "trail": 0.0}
	_measure(id)


## Widens the plate under [param id] by [param px] on the right, for marks
## drawn after the name on the same plate (the bond tankards).
func set_trail(id: String, px: float) -> void:
	if _tags.has(id) and not is_equal_approx(float(_tags[id]["trail"]), px):
		_tags[id]["trail"] = maxf(0.0, px)
		(_tags[id]["node"] as Node2D).queue_redraw()


## The plate under [param id] in the patrons' parent coordinates (empty
## when it has no tag): the name's capitals and trail, padded.
func plate_rect(id: String) -> Rect2:
	if not _tags.has(id):
		return Rect2()
	var local: Rect2 = _plate_local(id)
	return Rect2((_tags[id]["rect"] as Rect2).position + local.position, local.size)


## Measures every name again (the Text size or font style setting changed).
func restyle() -> void:
	_measure_font()
	for id: String in _tags:
		_measure(id)


## Places every tag over its patron's figure and stands the patron's candle
## over the name. Call once a frame, before the prompts read
## [method stack_top].
func layout() -> void:
	var ids: Array[String] = []
	var rects: Array[Rect2] = []
	for id: String in _tags:
		var t: Dictionary = _tags[id]
		var p: PatronView = t["patron"]
		if not is_instance_valid(p):
			continue
		var clear: float = NameTagLayout.clearance(cfg, p.bob_reach())
		ids.append(id)
		# The whole plate, the bond tankards' trail included, is centred on the
		# figure, not just the name (screens round 6: Brenna's plate read as
		# hanging off to her right).  # [lane:screens]
		var at: Vector2 = NameTagLayout.label_position(p.body_rect(), t["size"] + Vector2(float(t["trail"]), 0.0), clear)
		if not _lights.is_empty():  # [lane:screens] off the fires
			# The plate and the candle's slot on its left both keep clear.
			var lp: Rect2 = _plate_local(id).grow_individual(NameTagLayout.candle_slot(float(cfg["candle_gap_px"]), PatronView.CANDLE_GLOW_R), 0.0, 0.0, 0.0)
			at += NameTagLayout.light_offset(Rect2(at + lp.position, lp.size), _lights, cfg)  # [lane:screens] round 6: rise first, stay centred
		rects.append(Rect2(at, t["size"]))
	# Neighbours that would touch (a large Text size) step apart; hidden
	# patrons (Hal before he is found) take no room.
	var offs: Array[float] = []
	offs.resize(ids.size())
	offs.fill(0.0)
	var shown: Array[int] = []
	var room: Array[Rect2] = []
	for i: int in ids.size():
		if (_tags[ids[i]]["patron"] as PatronView).visible:
			shown.append(i)
			# The whole plate, tankards included, with PLATE_AIR_PX rows of
			# air above and below, so plates that nearly meet corner to corner
			# step apart too (screens round 4: Mara's and Old Tobin's).  # [lane:screens]
			var local: Rect2 = _plate_local(ids[i])
			# The candle's slot on the plate's left is kept clear too, lit or
			# not, so plates do not jump when news runs out.  # [lane:screens]
			var slot: float = NameTagLayout.candle_slot(float(cfg["candle_gap_px"]), PatronView.CANDLE_GLOW_R)
			room.append(Rect2(rects[i].position + local.position, local.size).grow_individual(slot, PLATE_AIR_PX * 0.5, 0.0, PLATE_AIR_PX * 0.5))
	var nudge: Array[float] = NameTagLayout.separate(room, float(cfg["separate_px"]))
	for k: int in shown.size():
		offs[shown[k]] = nudge[k]
	for i: int in ids.size():
		var t: Dictionary = _tags[ids[i]]
		var p: PatronView = t["patron"]
		var r := Rect2(rects[i].position + Vector2(offs[i], 0), rects[i].size)
		t["rect"] = r
		(t["node"] as Node2D).position = r.position
		# The candle stands beside the plate, never over it (screens round 5).  # [lane:screens]
		var local_plate: Rect2 = _plate_local(ids[i])
		var plate := Rect2(r.position + local_plate.position, local_plate.size)
		var candle: Vector2 = NameTagLayout.candle_beside(plate, float(cfg["candle_gap_px"]), PatronView.CANDLE_GLOW_R)
		p.set_marker_position(candle - p.position)
		t["top"] = minf(plate.position.y, NameTagLayout.stack_top(candle, PatronView.CANDLE_UP_PX))
		t["candle"] = candle


## Sets the room's flame boxes ([member _lights]); no plate sits within
## [code]light_clear_px[/code] of one if a slide of at most
## [code]light_shift_max_px[/code] can avoid it.  # [lane:screens]
func set_lights(boxes: Array[Rect2]) -> void:
	_lights = boxes.duplicate()


## Tells the tags where the one shown prompt is, in the patrons' parent
## coordinates ([code]Rect2()[/code] when none): a name whose plate sits in
## the prompt's box or just under it hides, so the prompt is never read as
## that patron's action.
func set_blocker(r: Rect2) -> void:
	_blocker = r


## True when the plate of [param id] lies under the shown prompt.
func is_blocked(id: String) -> bool:
	if _blocker.size == Vector2.ZERO or not _tags.has(id):
		return false
	return _blocker.grow_individual(0.0, 0.0, 0.0, PROMPT_SHADOW_PX).intersects(plate_rect(id))


## Fades each tag toward its opacity for this frame: hidden unless
## [param walking] and its patron shows, and while [param prompts] says
## its prompt is up (id -> bool); otherwise by its patron's distance from
## [param hero_x]. [param delta] in seconds.
func fade(delta: float, hero_x: float, walking: bool, prompts: Dictionary = {}) -> void:
	for id: String in _tags:
		var t: Dictionary = _tags[id]
		var p: PatronView = t["patron"]
		var n: Node2D = t["node"]
		var shown: bool = walking and is_instance_valid(p) and p.is_visible_in_tree() and not bool(prompts.get(id, false)) and not is_blocked(id)
		var centre: float = (t["rect"] as Rect2).get_center().x
		var target: float = NameTagLayout.target_alpha(shown, hero_x - centre, cfg)
		var a: float = NameTagLayout.fade(float(t["alpha"]), target, delta, cfg)
		t["alpha"] = a
		n.modulate.a = a
		n.visible = a > 0.0


## The ids that have a tag.
func ids() -> PackedStringArray:
	return PackedStringArray(_tags.keys())


## The name shown over [param id] ("" when it has no tag).
func text(id: String) -> String:
	return str(_tags[id]["text"]) if _tags.has(id) else ""


## The tag's line box over [param id] in the patrons' parent coordinates
## (empty when it has no tag).
func label_rect(id: String) -> Rect2:
	return _tags[id]["rect"] if _tags.has(id) else Rect2()


## True while the tag over [param id] is drawn at all.
func is_showing(id: String) -> bool:
	return _tags.has(id) and (_tags[id]["node"] as Node2D).visible


## The tag's opacity now (0 when it has no tag).
func alpha(id: String) -> float:
	return float(_tags[id]["alpha"]) if _tags.has(id) else 0.0


## The fresh-line candle's box beside the plate of [param id] (flame, wax
## and glow; empty when it has no tag), in the patrons' parent
## coordinates.  # [lane:screens]
func candle_rect(id: String) -> Rect2:
	if not _tags.has(id) or not (_tags[id] as Dictionary).has("candle"):
		return Rect2()
	var c: Vector2 = _tags[id]["candle"]
	var g: float = PatronView.CANDLE_GLOW_R
	return Rect2(c.x - g, c.y - PatronView.CANDLE_UP_PX, g * 2.0, PatronView.CANDLE_UP_PX + PatronView.CANDLE_DOWN_PX)


## The top of the name and candle stack over [param id] in the patrons'
## parent coordinates (INF when it has no tag): the prompt stays above it.
func stack_top(id: String) -> float:
	return float(_tags[id]["top"]) if _tags.has(id) else INF


## The name's line box: its advance by the font's line height.
func _measure(id: String) -> void:
	var t: Dictionary = _tags[id]
	t["size"] = Vector2(ceilf(UiThemeBuilder.text_width(str(t["text"]), _px, _font)), _line_h)
	(t["node"] as Node2D).queue_redraw()


## The micro role's live font and size (the player's Text size), its line
## metrics, and its cap offset (ascent less cap height), so the candle can
## stand clear of the capitals rather than the line box.
func _measure_font() -> void:
	_font = UiFonts.font_for(ROLE)
	_px = UiThemeBuilder.live_role_size(ROLE)
	if _font == null:
		return
	_ascent = roundf(_font.get_ascent(_px))
	_line_h = roundf(_font.get_height(_px))
	_descent = roundf(_font.get_descent(_px))
	_cap_offset = maxf(0.0, roundf(_ascent - UiFonts.font_cap(_font, _px)))


func _draw_tag(id: String) -> void:
	if not _tags.has(id) or _font == null:
		return
	var n: Node2D = _tags[id]["node"]
	var plate: Rect2 = _plate_local(id)
	n.draw_rect(plate, PLATE_EDGE)
	n.draw_rect(plate.grow(-1.0), PLATE_FILL)
	UiThemeBuilder.draw_world_text(n, Vector2(0, _ascent), str(_tags[id]["text"]), _px, COLOUR, -1.0, HORIZONTAL_ALIGNMENT_LEFT, _font)


# The plate in the tag node's own coordinates: from the top of the capitals
# to the font's descent, plus the trail, padded, with the Ink edge outside.
func _plate_local(id: String) -> Rect2:
	var t: Dictionary = _tags[id]
	var size: Vector2 = t["size"]
	var pad: float = PLATE_PAD_PX + 1.0
	var top: float = _cap_offset - pad
	var bottom: float = _ascent + _descent + 1.0
	return Rect2(Vector2(-pad, top), Vector2(size.x + float(t["trail"]) + pad * 2.0, bottom - top))
