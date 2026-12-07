class_name UpgradesPanel
extends TavernPanel
## "Fix up the place" (design/gdd/tavern-upgrades.md, UI): Mara's list of
## jobs for the tavern, bought with Embers, tier by tier, and the trophies
## earned over the hearth. Paying for a job closes the panel so the room
## can show it going up ([signal bought]; the tavern plays the moment and
## opens the list again). The detail pane follows focus.
##
## Usage:
## [codeblock]
## var panel := UpgradesPanel.new(TavernUpgrades.from_db(db, profile, flags), TavernTrophies.from_db(db, profile), profile)
## panel.bought.connect(func(id: String) -> void: _play_upgrade(id))
## overlay.add_child(panel)
## panel.popup()
## [/codeblock]

## [param upgrade_id] was paid for (the model already holds it as bought).
signal bought(upgrade_id: String)

const BOARD: Color = UpgradesRow.BOARD
const ART: String = "res://assets/art/props/tavern/"

var list: TavernUpgrades
var trophies: TavernTrophies
var profile: ProfileData
## Reduce motion (set by the opener before the panel enters the tree).
var reduced_motion: bool = false
## The job focused on open ("" picks the first one that can be paid for).
var focus_id: String = ""
var _list_box: VBoxContainer
var _rows: Dictionary = {}
var _tally: Label
var _embers: Label
var _note: Label
var _detail_name: Label
var _detail_tier: Label
var _detail_desc: Label
var _detail_price: Label
var _detail_state: Label
var _trophy_row: HBoxContainer
var _trophy_tally: Label
var _selected: String = ""


func _init(p_list: TavernUpgrades, p_trophies: TavernTrophies, p_profile: ProfileData) -> void:
	list = p_list
	trophies = p_trophies
	profile = p_profile
	title = list.text("panel_title", "Fix Up the Place")
	frame_size = Vector2(584, 300)
	footer = list.text("footer", "Confirm: pay for it    Cancel: leave")


## The note under the list for its state.
static func upgrades_note(p_list: TavernUpgrades) -> String:
	if p_list.bought_count() >= p_list.total():
		return p_list.text("note_done", "")
	if p_list.bought_count() == 0:
		return p_list.text("note_start", "")
	return p_list.text("note_progress", "")


func _build() -> void:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 3)
	body.add_child(head)
	_tally = label("", 12, P.N7)
	_tally.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_tally)
	var purse := PixelIcon.new()
	purse.icon = &"ember"
	purse.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	purse.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(purse)
	_embers = label("", 12, P.F4)
	head.add_child(_embers)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(row)
	var board := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = BOARD
	sb.border_color = P.W3
	sb.set_border_width_all(2)
	sb.set_content_margin_all(5)
	board.add_theme_stylebox_override(&"panel", sb)
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(board)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(278, 0)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	board.add_child(scroll)
	_list_box = VBoxContainer.new()
	_list_box.add_theme_constant_override("separation", 1)
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.set_meta(&"key_hint_context", "upgrades")
	scroll.add_child(_list_box)
	var well := PanelContainer.new()
	well.theme_type_variation = &"PanelInset"
	well.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(well)
	# The detail scrolls inside its well, so a large Text size never pushes
	# the frame off the screen.
	var detail_scroll := ScrollContainer.new()
	detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	well.add_child(detail_scroll)
	var detail := VBoxContainer.new()
	detail.custom_minimum_size = Vector2(214, 0)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_theme_constant_override("separation", 3)
	detail_scroll.add_child(detail)
	_detail_name = para("", 214, 16, P.H5)
	_detail_tier = label("", 10, P.F5)
	_detail_desc = para("", 214, 12, P.N7)
	_detail_price = label("", 12, P.F5)
	_detail_state = para("", 214, 12, P.N8)
	for n: Control in [_detail_name, _detail_tier, _detail_price, _detail_state, _detail_desc]:
		detail.add_child(n)
	# The trophies over the hearth: earned ones in colour, the rest as shadows.
	_trophy_tally = para("", 214, 10, P.N6)
	detail.add_child(_trophy_tally)
	_trophy_row = HBoxContainer.new()
	_trophy_row.add_theme_constant_override("separation", 3)
	_trophy_row.tooltip_text = list.text("trophies_hint", "")
	detail.add_child(_trophy_row)
	_fill_trophies()
	_note = para("", frame_size.x - 40.0, 12, P.N7)
	body.add_child(_note)
	_fill()
	_refresh()


## Shows the panel; the lines appear one after another.
func popup() -> void:
	super.popup()
	if reduced_motion:
		return
	var gap: float = list.ui_num("row_stagger_s", 0.03)
	var i: int = 0
	for c: Node in _list_box.get_children():
		var item := c as Control
		item.modulate.a = 0.0
		var tw := item.create_tween()
		tw.tween_interval(gap * float(i))
		tw.tween_property(item, "modulate:a", 1.0, 0.1)
		i += 1


## The line of [param id], or null.
func row(id: String) -> UpgradesRow:
	return _rows.get(id)


## Pays for [param id] as a press on its line does. Returns true when it
## was bought; the panel then closes and [signal bought] fires.
func buy(id: String) -> bool:
	_select(id)
	if not list.buy(id, profile):
		_deny()
		return false
	bought.emit(id)
	dismiss()
	return true


func _first_focus() -> Control:
	var pick: String = focus_id
	if pick.is_empty() or row(pick) == null:
		pick = list.next_affordable(profile.embers)
	if pick.is_empty():
		for id: String in list.ordered():
			if not list.is_bought(id):
				pick = id
				break
	if pick.is_empty() and list.total() > 0:
		pick = list.ordered()[0]
	return row(pick)


func _fill() -> void:
	var last_tier: int = -1
	for id: String in list.ordered():
		var tier: int = list.tier(id)
		if tier != last_tier:
			last_tier = tier
			_list_box.add_child(label(list.tier_name(tier), 10, UiPalette.readable_on(P.W5, BOARD)))
		var line := UpgradesRow.new(list, id)
		line.still = reduced_motion
		line.focus_entered.connect(_select.bind(id))
		line.mouse_entered.connect(_select.bind(id))
		line.pressed.connect(buy.bind(id))
		_list_box.add_child(line)
		_rows[id] = line
	var first: Control = _first_focus()
	if first != null:
		_select((first as UpgradesRow).upgrade_id)


func _fill_trophies() -> void:
	var earned: int = 0
	for boss: String in trophies.bosses():
		var tr := TextureRect.new()
		var vet: bool = trophies.is_veteran(boss)
		var path: String = ART + trophies.file(boss, vet)
		tr.texture = load(path) as Texture2D if ResourceLoader.exists(path) else null
		tr.stretch_mode = TextureRect.STRETCH_KEEP
		tr.size_flags_vertical = Control.SIZE_SHRINK_END
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if trophies.is_earned(boss):
			earned += 1
		else:
			tr.modulate = Color(0, 0, 0, 0.45)
		_trophy_row.add_child(tr)
	_trophy_tally.text = "%s: %s" % [list.text("trophies_head", "Over the hearth"),
		list.text("trophies_tally", "{have} of {total}", {"have": earned, "total": trophies.bosses().size()})]


func _refresh() -> void:
	_tally.text = list.text("tally", "{done} of {total} done", {"done": list.bought_count(), "total": list.total()})
	_embers.text = embers_text(profile.embers)
	_note.text = upgrades_note(list)
	for id: String in _rows:
		(_rows[id] as UpgradesRow).refresh(profile.embers)


func _select(id: String) -> void:
	if list.def(id).is_empty():
		return
	_selected = id
	var st: TavernUpgrades.State = list.state(id, profile.embers)
	_detail_name.text = str(list.def(id).get("name", id))
	_detail_tier.text = list.tier_name(list.tier(id)).to_upper()
	_detail_desc.text = str(list.def(id).get("done" if st == TavernUpgrades.State.DONE else "desc", ""))
	_detail_price.text = embers_text(list.price(id))
	_detail_price.add_theme_color_override("font_color", P.N6 if st == TavernUpgrades.State.DONE else P.F5)
	_detail_state.text = list.state_text(id, profile.embers)
	var c: Color = P.N6
	match st:
		TavernUpgrades.State.AVAILABLE:
			c = P.F5
		TavernUpgrades.State.DONE:
			c = P.L3
		TavernUpgrades.State.SHORT:
			c = P.N7
	_detail_state.add_theme_color_override("font_color", c)


# A press on a job that cannot be paid for: the state line shakes its head.
func _deny() -> void:
	if list.is_bought(_selected):
		return
	if is_inside_tree():
		AudioDirector.play_sfx(StringName(list.ui_str("sfx_denied", "ui_denied")))
	if reduced_motion:
		return
	var x: float = _detail_state.position.x
	var tw := create_tween()
	tw.tween_property(_detail_state, "position:x", x + 3, 0.04)
	tw.tween_property(_detail_state, "position:x", x - 3, 0.04)
	tw.tween_property(_detail_state, "position:x", x, 0.04)
