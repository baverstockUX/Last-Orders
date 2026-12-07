class_name ResultsKillerCard
extends PanelContainer
## The top right card of the run results page: the enemy that dealt the
## killing blow, standing in a pool of cold light under "Felled by", or the
## hero under a crown after a win. Draws a [ResultsKiller] description with
## the enemy's own idle animation (or the procedural art when it has no
## sprite), a cracked heart for a hazard or an unknown end.
##
## [member reveal] runs 0 to 1 as the figure comes out of the dark; the page
## drives it from [ResultsReveal]. Ignores input.
## [codeblock]
## var card := ResultsKillerCard.new()
## card.setup(who, layout)
## add_child(card)
## card.reveal = 1.0
## [/codeblock]

## Feet line above the stage's bottom edge, px.
const FLOOR_PX: int = 10
## Share of [member reveal] by which the card itself has faded in.
const CARD_IN: float = 0.35

## How far out of the dark the figure is, 0 to 1.
var reveal: float = 0.0:
	set(v):
		reveal = clampf(v, 0.0, 1.0)
		_apply()

var _who: Dictionary = {}
var _layout: Dictionary = {}
var _stage: Stage
var _figure: Node2D
var _art: ProceduralEnemyArt
var _crown: TextureRect
var _name: Label
var _note: Label
var _drawn: Vector2 = Vector2.ZERO
var _flip: float = 1.0


## Sets what the card shows: [param who] from [method ResultsKiller.describe],
## [param layout] from [code]balance.ui.results.layout[/code].
func setup(who: Dictionary, layout: Dictionary) -> void:
	_who = who
	_layout = layout


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	var kind: String = str(_who.get("kind", "unknown"))
	var good: bool = kind in ["victory", "abandon"]
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	var caption: Label = _label(str(_who.get("caption", "")), &"LabelMicro")
	# No caption after a win: the heading alone says it (screens round 2).
	caption.visible = caption.text != ""
	col.add_child(caption)
	_stage = Stage.new()
	_stage.warm = good
	_stage.custom_minimum_size = Vector2(0, int(_layout.get("stage_min_h", 60)))
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_stage)
	_name = _label(str(_who.get("name", "")), &"LabelHeading")
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if kind == "boss":
		_name.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.EMBER_RED, UiKit.surface(&"oak")))
	col.add_child(_name)
	_note = _label(str(_who.get("note", "")), &"LabelMicro")
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.visible = _note.text != ""
	if kind == "elite":
		_note.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.GOLD, UiKit.surface(&"oak")))
	col.add_child(_note)
	accessibility_name = ("%s %s" % [caption.text, _name.text]).strip_edges()
	_build_figure(kind)
	_stage.resized.connect(_place)
	_place()
	_apply()


func _process(delta: float) -> void:
	if _art != null:
		_art.advance(delta)


func _label(value: String, variation: StringName) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.text = value
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# The sprite when the art exists, the procedural figure for an enemy
# without one, else the cracked heart.
func _build_figure(kind: String) -> void:
	var id: String = str(_who.get("sprite_id", ""))
	var entry: Dictionary = _who.get("entry", {}) if _who.get("entry") is Dictionary else {}
	var sprite: AnimatedSprite2D = SpriteLibrary.make_sprite(id) if id != "" else null
	if sprite != null:
		_drawn = _drawn_size(sprite, id)
		_figure = sprite
	elif not entry.is_empty():
		_art = ProceduralEnemyArt.new()
		_art.archetype = str(entry.get("id", id))
		_art.act = int(entry.get("act", 1))
		_art.elite = kind == "elite"
		var body: Array = entry.get("body", [28, 44]) if entry.get("body") is Array else [28, 44]
		if body.size() == 2:
			_art.body_size = Vector2(float(body[0]), float(body[1]))
		# Procedural figures draw past their body box (weapons, hats, rims).
		_drawn = _art.body_size * float(_layout.get("procedural_margin", 1.6))
		_figure = _art
	if _figure != null:
		_figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# Enemies face the ledger (art faces right); the hero keeps facing out.
		_flip = -1.0 if kind in ["boss", "elite", "normal"] else 1.0
		_stage.add_child(_figure)
	else:
		var heart := TextureRect.new()
		heart.texture = PixelIcon.make_texture(&"heart_cracked")
		heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		heart.stretch_mode = TextureRect.STRETCH_SCALE
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		heart.name = &"Heart"
		_stage.add_child(heart)
	if kind == "victory":
		_crown = TextureRect.new()
		_crown.texture = PixelIcon.make_texture(&"crown")
		_crown.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_crown.stretch_mode = TextureRect.STRETCH_SCALE
		_crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stage.add_child(_crown)


## The scale a figure of [param drawn] px (its painted size) is shown at:
## the first of [param scales] (largest first, from
## [code]layout.figure_scales[/code]) at which it fits [param room]; the
## last one when none fits.
static func figure_scale(drawn: Vector2, room: Vector2, scales: Array) -> float:
	var out: float = 1.0
	for s: Variant in scales:
		out = float(s)
		if drawn.x * out <= room.x and drawn.y * out <= room.y:
			return out
	return out


# The painted size of the sprite's first idle frame (its frame size when the
# pixels cannot be read).
static func _drawn_size(sprite: AnimatedSprite2D, id: String) -> Vector2:
	var cell: Array = SpriteLibrary.spec(id).get("cell", [96, 80])
	var fallback := Vector2(float(cell[0]), float(cell[1]))
	var sf: SpriteFrames = sprite.sprite_frames
	if sf == null or not sf.has_animation(&"idle") or sf.get_frame_count(&"idle") == 0:
		return fallback
	var tex: Texture2D = sf.get_frame_texture(&"idle", 0)
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return fallback
	var used: Rect2i = img.get_used_rect()
	# Feet stay on the anchor, so the height that matters runs to the frame's foot.
	return Vector2(float(used.size.x), float(img.get_height() - used.position.y)) if used.size.x > 0 else fallback


func _place() -> void:
	if _stage == null:
		return
	var feet := Vector2(floorf(_stage.size.x * 0.5), _stage.size.y - FLOOR_PX)
	_stage.feet = feet
	var crown_size: Vector2 = Vector2.ZERO
	if _crown != null and _crown.texture != null:
		crown_size = _crown.texture.get_size() * 2.0
	var gap: float = float(_layout.get("crown_gap_px", 1))
	var top: float = feet.y
	if _figure != null:
		# The largest scale at which the figure (and its crown) fits the stage.
		var room := Vector2(_stage.size.x - 16.0, feet.y - 2.0 - (crown_size.y + gap if _crown != null else 0.0))
		var scales: Array = _layout.get("figure_scales", [1.0]) if _layout.get("figure_scales") is Array else [1.0]
		var k: float = figure_scale(_drawn, room, scales)
		_figure.scale = Vector2(k * _flip, k)
		_figure.position = feet
		top = feet.y - _drawn.y * k
	var heart: TextureRect = _stage.get_node_or_null(^"Heart") as TextureRect
	if heart != null and heart.texture != null:
		var s: Vector2 = heart.texture.get_size() * 4.0
		heart.size = s
		heart.position = Vector2(feet.x - s.x * 0.5, feet.y - s.y - 14.0).floor()
	if _crown != null:
		_crown.size = crown_size
		_crown.position = Vector2(feet.x - crown_size.x * 0.5, top - gap - crown_size.y).floor()
	_stage.queue_redraw()


func _apply() -> void:
	if _stage == null:
		return
	modulate.a = clampf(reveal / CARD_IN, 0.0, 1.0)
	# The figure starts as a silhouette and takes its colours in steps.
	var lit: float = clampf((reveal - CARD_IN) / (1.0 - CARD_IN), 0.0, 1.0)
	var step: float = floorf(lit * 4.0) / 4.0
	var shade := Color(step, step, step, 1.0)
	for n: Node in _stage.get_children():
		if n is CanvasItem:
			(n as CanvasItem).modulate = shade
	_stage.light = lit
	_name.modulate.a = lit
	_note.modulate.a = lit


## The pool of light the figure stands in: stepped palette ellipses on whole
## pixels, cold after a death and warm after a win.
class Stage:
	extends Control

	var warm: bool = false
	var feet: Vector2 = Vector2.ZERO
	var light: float = 1.0:
		set(v):
			light = v
			queue_redraw()

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true

	func _draw() -> void:
		var tones: Array[Color] = [UiPalette.UMBRA, UiPalette.DUSK, UiPalette.SLATE]
		if warm:
			tones = [UiPalette.HEARTH_1, UiPalette.HEARTH_2, UiPalette.HEARTH_3]
		var steps: int = clampi(ceili(light * tones.size()), 0, tones.size())
		for i: int in steps:
			_ellipse(feet, 92 - i * 26, 14 - i * 4, tones[i])
		# The figure's own shadow.
		_ellipse(feet, 22, 3, UiPalette.INK)

	func _ellipse(c: Vector2, rx: int, ry: int, colour: Color) -> void:
		for dy: int in range(-ry, ry + 1):
			var half: int = int(floor(float(rx) * sqrt(maxf(0.0, 1.0 - float(dy * dy) / float(ry * ry)))))
			draw_rect(Rect2(c.x - half, c.y + dy, half * 2 + 1, 1), colour)
