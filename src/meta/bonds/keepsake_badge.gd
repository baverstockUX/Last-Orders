class_name KeepsakeBadge
extends Control
## The carried keepsake on the HUD and the pause page
## (design/gdd/scorecard/bonds-keepsakes.md rule 6). On the HUD it is a
## 20 x 20 locket (round, so it reads apart from the square relic slots:
## Ink outside, a Hearthlight bond ring, Soot inside, the 16 px keepsake
## icon) standing just left of the relic strip, tops aligned; on the pause page a row under the act line naming it and
## its rank. On the run map it sits in the header strip, left of the act
## and row. All hide when nothing is carried.
## [codeblock]
## KeepsakeBadge.attach_hud(_right, _relic_box)          # Hud._build, one line
## KeepsakeBadge.pause_row(_menu, _where)                # PauseMenu.open, one line
## KeepsakeBadge.attach_free(_strip, Vector2(600, 3))     # RunMap header strip
## [/codeblock]

## Slot size in HUD pixels (the relic strip's 20 x 20 art slots).
const SLOT: int = 20
## The locket: "." outside, "1" Ink, "K" Hearthlight H5 ring, "J" its
## shaded lower arc, "2" Soot (art critique round 2).
const LOCKET: Array = [
	".....1111111111.....",
	"...11KKKKKKKKKK11...",
	"..1KK2222222222KK1..",
	".1K22222222222222K1.",
	".1K22222222222222K1.",
	"1K2222222222222222K1",
	"1K2222222222222222K1",
	"1K2222222222222222K1",
	"1K2222222222222222K1",
	"1K2222222222222222K1",
	"1K2222222222222222K1",
	"1J2222222222222222J1",
	"1J2222222222222222J1",
	"1J2222222222222222J1",
	"1J2222222222222222J1",
	".1J22222222222222J1.",
	".1J22222222222222J1.",
	"..1JJ2222222222JJ1..",
	"...11JJJJJJJJJJ11...",
	".....1111111111.....",
]
const GAP: float = 4.0

var _follow: Control
var _id: String = ""


## Adds the HUD badge to [param parent], kept left of [param follow] (the
## relic strip). Returns the badge.
static func attach_hud(parent: Control, follow: Control) -> KeepsakeBadge:
	var b := KeepsakeBadge.new()
	b.name = "KeepsakeBadge"
	b._follow = follow
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.size = Vector2(SLOT, SLOT)
	b.custom_minimum_size = Vector2(SLOT, SLOT)
	parent.add_child(b)
	return b


## Adds the badge to [param parent] at [param at] with no relic strip to
## follow (the run map's header strip places it itself). Returns the badge.
static func attach_free(parent: Control, at: Vector2) -> KeepsakeBadge:
	var b := attach_hud(parent, null)
	b.position = at
	return b


## The live run, or null.
static func live_run() -> RunData:
	var loop: MainLoop = Engine.get_main_loop()
	if not (loop is SceneTree):
		return null
	var rs: Node = (loop as SceneTree).root.get_node_or_null("RunState")
	var data: Variant = rs.get("data") if rs != null else null
	return data as RunData if data is RunData and (data as RunData).is_active() else null


## The live GameDb, or null.
static func live_db() -> GameDb:
	var loop: MainLoop = Engine.get_main_loop()
	if not (loop is SceneTree):
		return null
	var gd: Node = (loop as SceneTree).root.get_node_or_null("GameData")
	var db: Variant = gd.get("db") if gd != null else null
	return db as GameDb


func _process(_delta: float) -> void:
	var run: RunData = live_run()
	var h: Dictionary = Keepsakes.held(run)
	var id: String = str(h.get("id", ""))
	visible = not id.is_empty()
	if id != _id:
		_id = id
		var db: GameDb = live_db()
		tooltip_text = Keepsakes.label(run, db) if db != null else id
		queue_redraw()
	if visible and _follow != null:
		var w: float = _follow.size.x
		# Tops aligned with the relic slots (they sit at the top of the strip).
		position = Vector2(roundf(_follow.position.x - (GAP if w > 0.0 else 0.0) - SLOT), roundf(_follow.position.y))


func _draw() -> void:
	if _id.is_empty():
		return
	draw_texture(locket_texture(), Vector2.ZERO)
	var db: GameDb = live_db()
	var tex: Texture2D = BondGlyphs.keepsake_texture(Keepsakes.def(db, _id) if db != null else {}, BondGlyphs.SIZE_BIG)
	draw_texture_rect(tex, Rect2(Vector2(2, 2), Vector2(16, 16)), false)


static var _locket: Texture2D


## The locket frame (cached).
static func locket_texture() -> Texture2D:
	if _locket == null:
		var rows: Array = []
		for r: String in LOCKET:
			rows.append(r)
		_locket = PaletteGrid.texture(rows, false)
	return _locket


## Shows (or hides) the "Carrying" row on the pause page in [param menu],
## right after [param after]. Safe to call on every open.
static func pause_row(menu: Container, after: Control) -> void:
	if menu == null:
		return
	var row: HBoxContainer = menu.get_node_or_null("KeepsakeRow") as HBoxContainer
	if row == null:
		row = HBoxContainer.new()
		row.name = "KeepsakeRow"
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override(&"separation", 4)
		var icon := TextureRect.new()
		icon.name = "Icon"
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		row.add_child(icon)
		var l := Label.new()
		l.name = "Text"
		l.theme_type_variation = &"LabelMicro"
		l.add_theme_color_override(&"font_color", UiPalette.DARK_OAK)
		row.add_child(l)
		menu.add_child(row)
		if after != null and after.get_parent() == menu:
			menu.move_child(row, after.get_index() + 1)
	var run: RunData = live_run()
	var db: GameDb = live_db()
	var h: Dictionary = Keepsakes.held(run)
	row.visible = not h.is_empty() and db != null
	if row.visible:
		(row.get_node("Icon") as TextureRect).texture = BondGlyphs.keepsake_texture(Keepsakes.def(db, str(h["id"])), BondGlyphs.SIZE_BIG)
		(row.get_node("Text") as Label).text = "Carrying %s" % Keepsakes.label(run, db)
