class_name LedgerFoeFigure
extends Control
## A foe as the tavern Ledger draws it (design/gdd/ledger.md, Foes Met): the
## enemy's own look ([EnemyVisual], so a Veteran form keeps its tint) standing
## in a clipped box, or an ink silhouette when it was never met. A foe too
## tall for the box is drawn at half or quarter size ([constant SCALES]), so
## the whole of it shows. Purely visual.
##
## Usage:
## [codeblock]
## var fig := LedgerFoeFigure.new()
## fig.setup(db, "cellar_warden", "iron_warden", true, Vector2(238, 124), true)
## page.add_child(fig)
## [/codeblock]

## Ink of a foe never met.
const SILHOUETTE: Color = UiPalette.CHAR
## Clear pixels under the feet.
const FOOT_PAD: float = 5.0
## How far a figure may overhang the box before it is drawn smaller (the
## body box is a little larger than most of the drawing).
const HEAD_SLACK: float = 8.0
## Sizes a figure may be drawn at, largest first (halves keep the pixel grid).
const SCALES: Array[float] = [1.0, 0.5, 0.25]

var _visual: EnemyVisual
var _animate: bool = false


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Builds the figure of [param enemy_id] (wearing [param form_id] when not
## empty) in a box of [param box] px. [param seen] false draws the
## silhouette; [param animate] plays its idle (never for a silhouette).
func setup(db: GameDb, enemy_id: String, form_id: String, seen: bool, box: Vector2, animate: bool) -> void:
	custom_minimum_size = box
	size = box
	if _visual != null:
		_visual.queue_free()
		_visual = null
	var entry: Dictionary = db.enemy(enemy_id) if db != null else {}
	if entry.is_empty():
		return
	var options: Dictionary = {}
	if not form_id.is_empty():
		options["boss_form"] = form_id
		entry = VeteranMods.apply(db, entry, options)
	var def: EnemyDef = EnemyDef.from_entry(entry, int(entry.get("act", 1)), EnemyTuning.from_dict(db.balance("enemies")), options)
	if def == null:
		return
	_visual = EnemyVisual.new()
	_visual.build(def)
	var k: float = fit_scale(def.body_size, box)
	_visual.scale = Vector2(k, k)
	_visual.position = feet(box)
	add_child(_visual)
	_animate = animate and seen
	if seen:
		_visual.tick(0.0)
	else:
		# The flash channel paints every pixel one colour: an ink silhouette.
		_visual.material_fx.set_shader_parameter(&"flash_color", SILHOUETTE)
		_visual.material_fx.set_shader_parameter(&"flash_amount", 1.0)
		_visual.material_fx.set_shader_parameter(&"outline_amount", 0.0)
	if not _animate:
		_visual.set_paused(true)
	set_process(_animate)


## The largest of [constant SCALES] at which a body of [param body] px
## stands whole in a box of [param box] px (the smallest when none fits).
static func fit_scale(body: Vector2, box: Vector2) -> float:
	for k: float in SCALES:
		if body.y * k + FOOT_PAD <= box.y + HEAD_SLACK and body.x * k <= box.x - HEAD_SLACK:
			return k
	return SCALES[SCALES.size() - 1]


## Where the feet stand in a box of [param box] px: centred on its floor.
static func feet(box: Vector2) -> Vector2:
	return Vector2(roundf(box.x / 2.0), box.y - FOOT_PAD)


func _process(delta: float) -> void:
	if _visual != null and _animate:
		_visual.tick(delta)
