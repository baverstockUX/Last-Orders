class_name BondMarkers
extends Node2D
## Tankard pips beside each patron's name tag in the tavern
## (design/gdd/scorecard/bonds-keepsakes.md): one filled tankard per bond step,
## four in all, just right of the name (clear of the head and the candle),
## fading with the name. A patron with no bond yet shows none.
## Lives on its own camera-following layer, as [NameTags] does, and reads the
## tag's place and opacity each frame.
## [codeblock]
## BondTavern.attach_markers(names, db, profile, flags)
## [/codeblock]

## Gap in game pixels between the end of the name and the pips.
const GAP_PX: float = 3.0

var _names: NameTags
var _book: BondBook
var _flags: FlagStore
var _layer: CanvasLayer
var _root: Node2D
var _steps: Dictionary = {}


func _init(names: NameTags, db: GameDb, profile: ProfileData, flags: FlagStore) -> void:
	_names = names
	_book = BondBook.new(db, profile)
	_flags = flags
	_layer = CanvasLayer.new()
	_layer.layer = NameTags.LAYER
	_layer.follow_viewport_enabled = true
	add_child(_layer)
	_root = Node2D.new()
	_root.draw.connect(_draw_pips)
	_layer.add_child(_root)
	refresh()


## Reads every patron's step again (after a talk, a round or a scene).
func refresh() -> void:
	_steps.clear()
	for p: String in _book.patrons():
		_steps[p] = _book.step(p)
	_root.queue_redraw()


func _process(_delta: float) -> void:
	_layer.visible = is_visible_in_tree()
	_root.transform = _names.get_global_transform()
	if Engine.get_process_frames() % 30 == 0:
		for p: String in _steps:
			_steps[p] = _book.step(p)
	_root.queue_redraw()


func _draw_pips() -> void:
	for p: String in _steps:
		var step: int = int(_steps[p])
		if step <= 0 or not _names.is_showing(p):
			continue
		var r: Rect2 = _names.label_rect(p)
		var a: float = _names.alpha(p)
		_draw_row(Vector2(r.end.x + GAP_PX + 35.0 * 0.5, r.get_center().y + 1.0), step, a)


func _draw_row(centre: Vector2, step: int, alpha: float) -> void:
	var total: float = 4.0 * 8.0 + 3.0
	var x0: float = roundf(centre.x - total * 0.5)
	var y0: float = roundf(centre.y - 4.0)
	for i: int in 4:
		var tex: Texture2D = BondGlyphs.pip_texture(i < step)
		_root.draw_texture_rect(tex, Rect2(Vector2(x0 + float(i) * 9.0, y0), Vector2(8, 8)), false, Color(1, 1, 1, alpha))
