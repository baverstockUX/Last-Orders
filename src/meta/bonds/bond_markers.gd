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
## Air between tankards, game px: a handle never touches the next mug.  # [lane:screens]
const PIP_GAP_PX: float = 2.0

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
	process_mode = Node.PROCESS_MODE_ALWAYS  # [lane:screens] hides under paused modals too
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
	_sync_trails()
	_root.queue_redraw()


# The tankards sit on the name's own plate: widen it for every patron with
# a bond, so plate, name and mugs read as one label.  # [lane:screens]
func _sync_trails() -> void:
	for p: String in _steps:
		_names.set_trail(p, GAP_PX + _row_w() if int(_steps[p]) > 0 else 0.0)


func _process(_delta: float) -> void:
	_layer.visible = is_visible_in_tree() and ModalCloser.top() == null  # [lane:screens] never over a modal
	_root.transform = _names.get_global_transform()
	if Engine.get_process_frames() % 30 == 0:
		for p: String in _steps:
			_steps[p] = _book.step(p)
		_sync_trails()  # [lane:screens]
	_root.queue_redraw()


func _draw_pips() -> void:
	for p: String in _steps:
		var step: int = int(_steps[p])
		if step <= 0 or not _names.is_showing(p):
			continue
		var r: Rect2 = _names.label_rect(p)
		var a: float = _names.alpha(p)
		_draw_row(Vector2(r.end.x + GAP_PX + _row_w() * 0.5, _names.plate_rect(p).get_center().y), step, a)  # [lane:screens] centred on the plate


func _draw_row(centre: Vector2, step: int, alpha: float) -> void:
	var w: float = float(BondGlyphs.PIP_PX)
	var x0: float = roundf(centre.x - _row_w() * 0.5)
	var y0: float = roundf(centre.y - w * 0.5)
	for i: int in 4:
		var tex: Texture2D = BondGlyphs.pip_texture(i < step)
		_root.draw_texture_rect(tex, Rect2(Vector2(x0 + float(i) * (w + PIP_GAP_PX), y0), Vector2(w, w)), false, Color(1, 1, 1, alpha))


# Width of a row of four tankards with their gaps, game px.
func _row_w() -> float:
	return 4.0 * float(BondGlyphs.PIP_PX) + 3.0 * PIP_GAP_PX
