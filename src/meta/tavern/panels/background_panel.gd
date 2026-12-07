class_name BackgroundPanel
extends TavernPanel
## Mara's question: "Who were you, before the rain?" (tavern-hub.md pre-run
## flow 1; meta-progression.md Backgrounds). Locked backgrounds show their
## hint and cannot be chosen. Each open background wears its stat's icon and
## the detail well leads with the stat chip ("+1 Might" in the stat colour),
## as every stat choice does (hud-and-menus.md rule 16); the current one
## carries the tick at its right end.
##
## Once a new story has opened the class choice (veterans-and-classes.md
## rule 8) the panel asks "Who are you tonight?" and shows a class row above
## the backgrounds: one button per selectable class, its one-line kit in the
## detail well. Picking a class keeps the panel open (the background is still
## to choose); the pick wears the tick.

## A background was chosen.
signal chosen(background_id: String)
## A class was picked in the class row.
signal class_chosen(class_id: String)

var unlocks: Unlocks
var current: String = ""
## The class rules ([PlayerClasses]); null hides the class row.
var classes: PlayerClasses = null
## The class picked tonight.
var current_class: String = ""
## The class row's buttons by class id (empty when the row is hidden).
var class_buttons: Dictionary = {}
var _head: Label
var _detail: Label
var _chip: StatChip


func _init(p_unlocks: Unlocks, p_current: String, p_classes: PlayerClasses = null, row_title: String = "Who are you tonight?") -> void:
	unlocks = p_unlocks
	current = p_current
	title = "Who were you, before the rain?"
	frame_size = Vector2(500, 204)
	footer = "Confirm: choose    Cancel: not yet"
	if p_classes != null and p_classes.row_visible():
		classes = p_classes
		current_class = p_classes.selected()
		title = row_title


## True when the class row is shown.
func has_class_row() -> bool:
	return classes != null


func _build() -> void:
	if has_class_row():
		_build_class_row()
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 3)
	row.add_child(grid)
	# The background's story and kit sit on the kit's inset panel.
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(well)
	var well_col := VBoxContainer.new()
	well_col.add_theme_constant_override("separation", 4)
	well.add_child(well_col)
	_head = para("", 208, 12, P.N7)
	well_col.add_child(_head)
	_chip = StatChip.new()
	_chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_chip.visible = false
	well_col.add_child(_chip)
	_detail = para("", 208, 12, P.N7)
	_detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	well_col.add_child(_detail)
	for b: Dictionary in unlocks.backgrounds():
		var id: String = str(b["id"])
		var open: bool = unlocks.is_background_unlocked(id)
		var btn := button(str(b["name"]) if open else "Locked", 12)
		btn.custom_minimum_size = Vector2(124, 22)
		btn.disabled = not open
		var stat: StringName = StringName(str(b.get("stat", "")))
		if open and StatTags.is_stat(stat):
			# The stat it raises, at a glance: the stat's own icon.
			btn.icon = StatIcons.texture(stat)
			btn.accessibility_name = "%s, %s" % [btn.text, StatChip.stat_name(stat)]
		if id == current:
			# The current background wears the kit's tick, not a typed "> ".
			var tick := TextureRect.new()
			tick.texture = PixelIcon.make_texture(&"tick")
			tick.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			tick.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tick.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
			tick.grow_horizontal = Control.GROW_DIRECTION_BEGIN
			tick.offset_right = -6
			btn.add_child(tick)
			btn.accessibility_name = "%s, current" % (btn.accessibility_name if not btn.accessibility_name.is_empty() else btn.text)
		btn.focus_entered.connect(_show.bind(b, open))
		btn.mouse_entered.connect(_show.bind(b, open))
		btn.pressed.connect(_pick.bind(id))
		grid.add_child(btn)
	if has_class_row():
		_show_class(current_class)
		return
	var bgs: Array[Dictionary] = unlocks.backgrounds()
	if not bgs.is_empty():
		_show(bgs[0], true)


func _build_class_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	body.add_child(row)
	for id: String in classes.selectable():
		var btn := button(str(classes.entry(id).get("name", id)), 12)
		btn.custom_minimum_size = Vector2(124, 22)
		btn.focus_entered.connect(_show_class.bind(id))
		btn.mouse_entered.connect(_show_class.bind(id))
		btn.pressed.connect(_pick_class.bind(id))
		row.add_child(btn)
		class_buttons[id] = btn
	# The full class select screen (cards, kit, sprites) from the row.
	row.add_child(ClassSelectScreen.row_button(self, classes, _pick_class))
	_mark_class()


# The picked class wears the kit's tick, as the current background does.
func _mark_class() -> void:
	for id: String in class_buttons:
		var btn: Button = class_buttons[id]
		var name_text: String = str(classes.entry(id).get("name", id))
		var old: Node = btn.get_node_or_null(^"Tick")
		if old != null:
			old.free()
		btn.accessibility_name = name_text
		if id == current_class:
			btn.add_child(_tick())
			btn.accessibility_name = "%s, current" % name_text


func _show_class(id: String) -> void:
	var c: Dictionary = classes.entry(id)
	_chip.visible = false
	_head.text = str(c.get("name", id))
	_detail.text = "%s\n\n%s" % [c.get("blurb", ""), classes.kit_line(id)]


func _pick_class(id: String) -> void:
	if id == current_class:
		return
	current_class = id
	_mark_class()
	_show_class(id)
	class_chosen.emit(id)


static func _tick() -> TextureRect:
	var tick := TextureRect.new()
	tick.name = "Tick"
	tick.texture = PixelIcon.make_texture(&"tick")
	tick.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tick.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tick.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	tick.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tick.offset_right = -6
	return tick


func _show(b: Dictionary, open: bool) -> void:
	var stat: String = str(b.get("stat", ""))
	var stats: Array[StringName] = []
	if open and StatTags.is_stat(StringName(stat)):
		stats.append(StringName(stat))
	_chip.setup(stats, "+1 %s" % stat.capitalize())
	_head.text = str(b.get("name", ""))
	if not open:
		_detail.text = "Not yet. Something below has to happen first."
		return
	_detail.text = "%s\n\nKit: %s" % [b.get("blurb", ""), b.get("kit", "")]
	_detail.add_theme_color_override("font_color", P.N7)


func _pick(id: String) -> void:
	chosen.emit(id)
	dismiss()
