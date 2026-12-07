class_name BackgroundPanel
extends TavernPanel
## Mara's question: "Who were you, before the rain?" (tavern-hub.md pre-run
## flow 1; meta-progression.md Backgrounds). Locked backgrounds show their
## hint and cannot be chosen. Each open background wears its stat's icon and
## the detail well leads with the stat chip ("+1 Might" in the stat colour),
## as every stat choice does (hud-and-menus.md rule 16); the current one
## carries the tick at its right end.

## A background was chosen.
signal chosen(background_id: String)

var unlocks: Unlocks
var current: String = ""
var _head: Label
var _detail: Label
var _chip: StatChip


func _init(p_unlocks: Unlocks, p_current: String) -> void:
	unlocks = p_unlocks
	current = p_current
	title = "Who were you, before the rain?"
	frame_size = Vector2(500, 204)
	footer = "Confirm: choose    Cancel: not yet"


func _build() -> void:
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
	var bgs: Array[Dictionary] = unlocks.backgrounds()
	if not bgs.is_empty():
		_show(bgs[0], true)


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
