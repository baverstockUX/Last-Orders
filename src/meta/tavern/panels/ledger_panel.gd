class_name LedgerPanel
extends TavernPanel
## The tavern Ledger: the book on the bar (design/gdd/ledger.md). The same
## open book as Tobin's Ledger of Tales ([TalePanel]'s spread, corners and
## turning leaf, [TalePageFlip]) with five leather bookmarks down its fore
## edge: Foes Met, Relics Found, Tales Told, Past Nights and The Tally.
## The left page lists, the right page tells: pick a foe, relic or Tale and
## its entry is written opposite. What was never met or found stays "???".
##
## Keys: the arrows browse (and turn the page at its edge), the tab keys
## (Q and E, the shoulder buttons) change section, cancel closes. The mouse
## and touch use the tiles, the bookmarks and the dog-eared corners.
## Reduce motion drops the page turn, the staggered ink and the counting.
##
## Usage:
## [codeblock]
## var panel := LedgerPanel.for_profile(db, profile)
## overlay.add_child(panel)
## panel.popup()
## [/codeblock]

## The open section changed.
signal section_opened(section: String)

const T = preload("res://src/meta/tavern/panels/tale_panel.gd")
## Sections that pick an entry on the left page (the rest only turn pages).
const PICKING: Array[String] = ["foes", "relics", "tales"]
## Bookmark size and spacing down the fore edge (book px).
const TAB_SIZE := Vector2(31, 34)
const TAB_TOP: float = 44.0
const TAB_STEP: float = 38.0
## How far a bookmark's root tucks under the cover.
const TAB_TUCK: float = 7.0
## Clear pixels between a grid and the page number.
const GRID_FOOT: float = 3.0
## Gap between the heading and a grid, px.
const GRID_GAP: float = 8.0
const KEY_CONTEXT_PICK: String = "ledger"
const KEY_CONTEXT_PAGES: String = "ledger_pages"

var db: GameDb
var catalogue: LedgerCatalogue
## The Text size setting (percent) and Reduce motion, read when built.
var text_scale_pct: int = 100
var reduced_motion: bool = false
## The open section (one of [constant LedgerCatalogue.SECTIONS]).
var section: String = "foes"
## The spread showing now within the section.
var page: int = 0

var _selected: Dictionary = {}
var _lists: Dictionary = {}
var _shell: Control
var _book: Control
var _left: Control
var _right: Control
var _prev: TextureButton
var _next: TextureButton
var _flip: TalePageFlip
var _tabs: Dictionary = {}
var _tiles: Array[LedgerTile] = []
var _rows: Array[Control] = []
var _turning: bool = false


func _init(p_db: GameDb, p_catalogue: LedgerCatalogue, settings: Dictionary = {}) -> void:
	db = p_db
	catalogue = p_catalogue
	text_scale_pct = AccessibilityApplier.text_scale_pct(settings)
	reduced_motion = AccessibilityApplier.motion_reduced(settings)
	title = catalogue.text("title", "The Tavern Ledger")
	frame_size = T.BOOK_SIZE
	parchment = true
	footer = catalogue.text("close_hint", "Cancel: close the book")


## The Ledger of [param profile] over the loaded game data.
static func for_profile(p_db: GameDb, profile: ProfileData) -> LedgerPanel:
	var kept: int = p_db.balance_int("ledger", "nights_kept", LedgerLog.DEFAULT_NIGHTS_KEPT)
	return LedgerPanel.new(p_db, LedgerCatalogue.from_db(p_db, LedgerLog.of(profile, kept)), profile.effective_settings())


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_themed = ResourceLoader.exists(THEME_PATH)
	if _themed:
		theme = load(THEME_PATH) as Theme
	var dim := ColorRect.new()
	dim.color = Color(P.N1, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	_shell = Control.new()
	_shell.name = "Shell"
	_shell.position = T.BOOK_POS
	_shell.size = T.BOOK_SIZE
	_shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shell)
	# Bookmarks first, so the cover hides their roots.
	var hit: Array[Control] = []
	for i: int in LedgerCatalogue.SECTIONS.size():
		var id: String = LedgerCatalogue.SECTIONS[i]
		var tab := LedgerTab.new(id, catalogue.text("sections.%s.heading" % id, id.capitalize()))
		tab.name = "Tab_" + id
		tab.size = TAB_SIZE
		tab.position = Vector2(T.BOOK_SIZE.x - TAB_TUCK, TAB_TOP + TAB_STEP * float(i))
		tab.picked.connect(open_section)
		_shell.add_child(tab)
		_tabs[id] = tab
		hit.append(tab)
	_book = Control.new()
	_book.name = "Book"
	_book.size = T.BOOK_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.focus_mode = Control.FOCUS_ALL
	_book.set_meta(&"key_hint_context", KEY_CONTEXT_PICK)
	_shell.add_child(_book)
	hit.append(_book)
	# The base class's frame stays as an invisible stand-in (bots and the
	# closer measure it); the book is the panel's face.
	_frame = PanelContainer.new()
	_frame.visible = false
	_frame.size = T.BOOK_SIZE
	_frame.position = T.BOOK_POS
	add_child(_frame)
	var spread := TextureRect.new()
	spread.texture = T.SPREAD
	spread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(spread)
	_left = _page_root(T.LEFT_PAGE)
	_right = _page_root(T.RIGHT_PAGE)
	_prev = _corner(T.CORNER_L, T.CORNER_L_LIT, Vector2(T.SIDE_X_LEFT, T.PAGE_BOTTOM - 24), -1)
	_next = _corner(T.CORNER_R, T.CORNER_R_LIT, Vector2(T.BOOK_SIZE.x - T.SIDE_X_LEFT - 24, T.PAGE_BOTTOM - 24), 1)
	var ribbon := TextureRect.new()
	ribbon.texture = T.RIBBON
	ribbon.position = Vector2(T.SPINE_X + 4.0, 0.0)
	ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flip = TalePageFlip.new()
	_flip.spine_x = T.SPINE_X
	_flip.page_top = T.PAGE_TOP
	_flip.page_bottom = T.PAGE_BOTTOM
	_flip.page_width = T.SPINE_X - 14.0
	_flip.size = T.BOOK_SIZE
	_flip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_flip)
	_book.add_child(ribbon)
	# Hidden stand-ins kept for the base class's API (never shown).
	title_ribbon = PanelContainer.new()
	title_ribbon.visible = false
	add_child(title_ribbon)
	body = VBoxContainer.new()
	body.visible = false
	add_child(body)
	if not LedgerCatalogue.SECTIONS.has(section):
		section = LedgerCatalogue.SECTIONS[0]
	page = clampi(page, 0, spread_count(section) - 1)
	_show_spread(true)
	_closer = ModalCloser.attach(self, _book, dismiss, close_rules)
	_closer.hit_controls = hit


## Shows the book: it rises into place (a plain fade under Reduce motion),
## then takes focus.
func popup() -> void:
	var rest: Vector2 = _shell.position
	_shell.modulate.a = 0.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if not reduced_motion:
		_shell.position = rest + Vector2(0, 14)
		tw.tween_property(_shell, "position", rest, 0.18)
		tw.parallel().tween_property(_shell, "modulate:a", 1.0, 0.12)
	else:
		tw.tween_property(_shell, "modulate:a", 1.0, 0.08)
	_play(_cue("open"))
	_focus_first.call_deferred()


func _first_focus() -> Control:
	return _book


# --- The book's shape -----------------------------------------------------------

## The entries of [param p_section]'s list (built once per opening).
func list_of(p_section: String) -> Array[Dictionary]:
	if not _lists.has(p_section):
		var built: Array[Dictionary] = []
		match p_section:
			"foes":
				built = catalogue.foes()
			"relics":
				built = catalogue.relics()
			"tales":
				built = catalogue.tales()
			"nights":
				built = catalogue.nights()
			"stats":
				built = catalogue.stat_rows("left")
				built.append_array(catalogue.stat_rows("right"))
		_lists[p_section] = built
	return _lists[p_section]


## Entries the left page of [param p_section] holds.
func left_capacity(p_section: String) -> int:
	match p_section:
		"foes", "relics":
			return _columns(p_section) * catalogue.rows_for(p_section, text_scale_pct)
	return catalogue.rows_for(p_section, text_scale_pct)


## Entries the right page of [param p_section] holds (0 when it tells of
## the picked entry instead of listing).
func right_capacity(p_section: String) -> int:
	if PICKING.has(p_section):
		return 0
	return left_capacity(p_section) + int(catalogue.book_num(p_section + ".right_extra", 0.0))


## Spreads in [param p_section].
func spread_count(p_section: String) -> int:
	return LedgerCatalogue.spread_count(list_of(p_section).size(), left_capacity(p_section) + right_capacity(p_section))


## The entry picked in [param p_section] (its index in [method list_of]).
func selected(p_section: String) -> int:
	return clampi(int(_selected.get(p_section, 0)), 0, maxi(list_of(p_section).size() - 1, 0))


## True while a leaf is in the air.
func is_turning() -> bool:
	return _turning


# --- Moving about ---------------------------------------------------------------

## Opens [param to_section] at the spread of its picked entry. False when it
## is unknown, already open, or a page is turning.
func open_section(to_section: String) -> bool:
	if _turning or to_section == section or not LedgerCatalogue.SECTIONS.has(to_section):
		return false
	var dir: int = signi(LedgerCatalogue.SECTIONS.find(to_section) - LedgerCatalogue.SECTIONS.find(section))
	var to_page: int = 0
	if PICKING.has(to_section):
		to_page = LedgerCatalogue.spread_of(selected(to_section), left_capacity(to_section))
	_play(_cue("section"))
	_go(to_section, to_page, dir)
	section_opened.emit(section)
	return true


## Steps to the next (+1) or previous (-1) section; stops at the ends.
func step_section(dir: int) -> bool:
	var i: int = LedgerCatalogue.SECTIONS.find(section) + signi(dir)
	if i < 0 or i >= LedgerCatalogue.SECTIONS.size():
		return false
	return open_section(LedgerCatalogue.SECTIONS[i])


## Turns one spread forward (+1) or back (-1) within the section. False when
## there is no page that way or a page is already turning.
func turn(dir: int) -> bool:
	var to: int = page + signi(dir)
	if _turning or dir == 0 or to < 0 or to >= spread_count(section):
		return false
	if PICKING.has(section):
		# The pick follows the page: same place on the new page.
		var per: int = left_capacity(section)
		var local: int = selected(section) - LedgerCatalogue.spread_of(selected(section), per) * per
		_selected[section] = mini(to * per + local, list_of(section).size() - 1)
	_play(_cue("turn"))
	_go(section, to, dir)
	return true


## Picks entry [param index] of the open section (turning to its page).
func select(index: int) -> void:
	if _turning or not PICKING.has(section) or list_of(section).is_empty():
		return
	index = clampi(index, 0, list_of(section).size() - 1)
	if index == selected(section):
		return
	var was_page: int = page
	_selected[section] = index
	var to_page: int = LedgerCatalogue.spread_of(index, left_capacity(section))
	_play(_cue("select"))
	if to_page != was_page:
		_go(section, to_page, signi(to_page - was_page))
		return
	for tile: LedgerTile in _tiles:
		tile.selected = tile.index == index
	for row: Control in _rows:
		row.queue_redraw()
	_sync_rings()
	_fill_right()
	if not reduced_motion:
		_right.modulate.a = 0.4
		_right.create_tween().tween_property(_right, "modulate:a", 1.0, 0.1)


func _input(event: InputEvent) -> void:
	if _closing or not is_visible_in_tree():
		return
	var step := Vector2i.ZERO
	if event.is_action_pressed(&"ui_tab_next"):
		step_section(1)
	elif event.is_action_pressed(&"ui_tab_prev"):
		step_section(-1)
	elif event.is_action_pressed(&"ui_right", true):
		step.x = 1
	elif event.is_action_pressed(&"ui_left", true):
		step.x = -1
	elif event.is_action_pressed(&"ui_down", true):
		step.y = 1
	elif event.is_action_pressed(&"ui_up", true):
		step.y = -1
	else:
		return
	get_viewport().set_input_as_handled()
	if step == Vector2i.ZERO:
		return
	if not PICKING.has(section):
		if step.x != 0:
			turn(step.x)
		return
	var to: int = LedgerCatalogue.grid_step(selected(section), step.x, step.y, _columns(section), list_of(section).size(), left_capacity(section))
	select(to)


# Shows (to_section, to_page): at once, or behind a turning leaf.
func _go(to_section: String, to_page: int, dir: int) -> void:
	section = to_section
	page = clampi(to_page, 0, spread_count(to_section) - 1)
	if reduced_motion or dir == 0 or not is_inside_tree():
		_show_spread(true)
		return
	_turning = true
	# Forward: the right page lifts off the new right page and lands on the
	# left; back: the mirror. The page underneath changes at once, the page
	# the leaf lands on changes when it lands.
	_sync_controls()
	if dir > 0:
		_fill_right()
	else:
		_fill_left()
	_flip.start(dir, catalogue.book_num("turn_s", T.TURN_S))
	await _flip.landed
	if dir > 0:
		_fill_left()
	else:
		_fill_right()
	_turning = false
	_sync_controls()


func _show_spread(with_reveal: bool) -> void:
	_fill_left(with_reveal)
	_fill_right(with_reveal)
	_sync_controls()


func _sync_controls() -> void:
	_prev.visible = page > 0
	_next.visible = page < spread_count(section) - 1
	for id: String in _tabs:
		var tab: LedgerTab = _tabs[id]
		tab.open = id == section
	_book.set_meta(&"key_hint_context", KEY_CONTEXT_PICK if PICKING.has(section) else KEY_CONTEXT_PAGES)


# --- Pages ----------------------------------------------------------------------

func _fill_left(with_reveal: bool = true) -> void:
	_clear(_left)
	_tiles.clear()
	_rows.clear()
	var w: float = T.LEFT_PAGE.size.x
	var head := _column(_left, w)
	var heading := _ink(catalogue.text("sections.%s.heading" % section, section.capitalize()), &"LabelInkTitle", UiPalette.CHAR, w)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(heading)
	var count := _ink(catalogue.section_count(section), &"LabelInkMicro", UiPalette.OAK, w)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_child(count)
	if text_scale_pct < 125:
		head.add_child(_rule())
	var spreads: int = spread_count(section)
	var foot_h: float = 0.0
	if spreads > 1:
		var foot := _ink(catalogue.text("page", "Page %d of %d") % [page + 1, spreads], &"LabelInkMicro", UiPalette.OAK, w)
		foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		foot.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_left.add_child(foot)
		foot_h = foot.get_combined_minimum_size().y
	var fresh: Array[Control] = []
	match section:
		"foes", "relics":
			fresh = _fill_grid(head.get_combined_minimum_size().y, foot_h)
		"tales":
			fresh = _fill_tale_list(head)
		"nights":
			fresh = _fill_nights(head, page * (left_capacity(section) + right_capacity(section)), left_capacity(section))
			if list_of(section).is_empty():
				head.add_child(_ink(catalogue.text("night.empty", ""), &"LabelInk", UiPalette.DARK_OAK, w))
		"stats":
			fresh = _fill_stats(head, page * 2 * left_capacity(section), left_capacity(section))
	if with_reveal:
		_reveal(fresh)


func _fill_right(with_reveal: bool = true) -> void:
	_clear(_right)
	var w: float = T.RIGHT_PAGE.size.x
	var v := _column(_right, w)
	var fresh: Array[Control] = []
	var list: Array[Dictionary] = list_of(section)
	match section:
		"foes":
			if not list.is_empty():
				_foe_entry(v, list[selected(section)], w)
		"relics":
			if not list.is_empty():
				_relic_entry(v, list[selected(section)], w)
		"tales":
			if not list.is_empty():
				_tale_entry(v, list[selected(section)], w)
		"nights":
			fresh = _fill_nights(v, page * (left_capacity(section) + right_capacity(section)) + left_capacity(section), right_capacity(section))
		"stats":
			fresh = _fill_stats(v, page * 2 * left_capacity(section) + left_capacity(section), left_capacity(section))
			if catalogue.log.is_empty():
				v.add_child(_rule())
				v.add_child(_ink(catalogue.text("stats.empty_note", ""), &"LabelInkMicro", UiPalette.OAK, w))
	if with_reveal:
		_reveal(fresh)


# The grid of foes or relics on the left page, standing on the page's foot.
func _fill_grid(head_h: float, foot_h: float) -> Array[Control]:
	var out: Array[Control] = []
	var list: Array[Dictionary] = list_of(section)
	var cols: int = _columns(section)
	var per: int = left_capacity(section)
	var tile_px := Vector2(44, 44)
	var tp: Variant = catalogue.cfg.get("book", {}).get(section, {}).get("tile_px", [])
	if tp is Array and (tp as Array).size() == 2:
		tile_px = Vector2(float(tp[0]), float(tp[1]))
	var gap: float = catalogue.book_num(section + ".gap_px", 4.0)
	var rows: int = per / cols
	var grid_size := Vector2(float(cols) * (tile_px.x + gap) - gap, float(rows) * (tile_px.y + gap) - gap)
	# Under the heading, or hard against the page number when text is large.
	var top: float = minf(head_h + GRID_GAP, T.LEFT_PAGE.size.y - foot_h - GRID_FOOT - grid_size.y)
	var origin := Vector2(roundf((T.LEFT_PAGE.size.x - grid_size.x) / 2.0), roundf(top))
	var first: int = page * per
	var pick: int = selected(section)
	for k: int in per:
		var i: int = first + k
		if i >= list.size():
			break
		var item: Dictionary = list[i]
		var tile := LedgerTile.new()
		tile.index = i
		tile.size = tile_px
		tile.position = origin + Vector2(float(k % cols) * (tile_px.x + gap), float(k / cols) * (tile_px.y + gap))
		tile.known = bool(item.get("seen", item.get("found", false)))
		tile.selected = i == pick
		tile.picked.connect(select)
		if section == "foes":
			var fig := LedgerFoeFigure.new()
			fig.setup(db, str(item["enemy_id"]), str(item["form_id"]), tile.known, tile_px - Vector2(2, 2), false)
			fig.position = Vector2(1, 1)
			tile.add_child(fig)
			tile.tooltip_text = str(item["name"])
		else:
			tile.icon = IconLibrary.texture_or_fallback(&"relic", str(item["id"]), IconLibrary.SIZE_CARD)
			tile.pip = UiPalette.rarity(str(item.get("rarity", "common")), false)
			tile.tooltip_text = str(item["name"])
		var ring := LedgerTile.Ring.new(tile)
		ring.size = tile_px
		tile.add_child(ring)
		_left.add_child(tile)
		_tiles.append(tile)
		out.append(tile)
	return out


func _sync_rings() -> void:
	for tile: LedgerTile in _tiles:
		for c: Node in tile.get_children():
			if c is LedgerTile.Ring:
				(c as CanvasItem).queue_redraw()


# The Tales as a list of names; the picked one wears the ink diamond.
func _fill_tale_list(v: VBoxContainer) -> Array[Control]:
	var out: Array[Control] = []
	var list: Array[Dictionary] = list_of(section)
	var per: int = left_capacity(section)
	var pick: int = selected(section)
	for i: int in range(page * per, mini((page + 1) * per, list.size())):
		var item: Dictionary = list[i]
		var row := LedgerRow.new(self, i)
		row.add_theme_constant_override("separation", 4)
		row.add_child(TalePageBullet.new())
		var told: bool = bool(item["seen"])
		var name_l := _ink(str(item["name"]), &"LabelInk", UiPalette.CHAR if told else UiPalette.OAK, 0.0)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.clip_text = true
		name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		row.add_child(name_l)
		# The count gives way to the name when text is large (the entry has it).
		if told and text_scale_pct < 125:
			row.add_child(_ink(catalogue.times("tale", int(item["told"])), &"LabelInkMicro", UiPalette.OAK, 0.0))
		row.picked.connect(select)
		v.add_child(row)
		_rows.append(row)
		out.append(row)
	return out


# [param count] past nights from [param first], three or four lines each.
func _fill_nights(v: VBoxContainer, first: int, count: int) -> Array[Control]:
	var out: Array[Control] = []
	var list: Array[Dictionary] = list_of("nights")
	var w: float = v.custom_minimum_size.x
	for i: int in range(first, mini(first + count, list.size())):
		var night: Dictionary = list[i]
		var block := VBoxContainer.new()
		block.mouse_filter = Control.MOUSE_FILTER_IGNORE
		block.add_theme_constant_override("separation", 0)
		var top := HBoxContainer.new()
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var title_l := _ink(str(night["title"]), &"LabelInk", UiPalette.CHAR, 0.0)
		title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(title_l)
		top.add_child(_ink(str(night["depth"]), &"LabelInkMicro", UiPalette.OAK, 0.0))
		block.add_child(top)
		var who := _ink(str(night["who"]), &"LabelInkMicro", UiPalette.DARK_OAK, 0.0)
		who.clip_text = true
		who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		block.add_child(who)
		var tale_l := _ink(str(night["tale"]), &"LabelInkMicro", UiPalette.OAK, 0.0)
		tale_l.clip_text = true
		block.add_child(tale_l)
		var end_colour: Color = UiPalette.BLOOD
		match str(night["outcome"]):
			LedgerLog.OUTCOME_VICTORY:
				end_colour = UiPalette.MOSS
			LedgerLog.OUTCOME_ABANDON:
				end_colour = UiPalette.OAK
		var end_l := _ink(str(night["end"]), &"LabelInkMicro", end_colour, 0.0)
		end_l.clip_text = true
		block.add_child(end_l)
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(w, 4)
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		block.add_child(gap)
		v.add_child(block)
		out.append(block)
	return out


# [param count] tally rows from [param first]: the label, a dotted leader, the value.
func _fill_stats(v: VBoxContainer, first: int, count: int) -> Array[Control]:
	var out: Array[Control] = []
	var list: Array[Dictionary] = list_of("stats")
	for i: int in range(first, mini(first + count, list.size())):
		var stat: Dictionary = list[i]
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 4)
		var label_l := _ink(str(stat["label"]), &"LabelInk", UiPalette.DARK_OAK, 0.0)
		row.add_child(label_l)
		var leader := LedgerLeader.new()
		leader.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(leader)
		var value := _ink(str(stat["value"]), &"LabelInk", UiPalette.CHAR, 0.0)
		row.add_child(value)
		v.add_child(row)
		# A pair too long for one line (large text) goes on two: the label,
		# then its value against the right margin.
		if label_l.get_minimum_size().x + value.get_minimum_size().x + leader.custom_minimum_size.x + 8.0 > v.custom_minimum_size.x:
			row.remove_child(leader)
			leader.queue_free()
			row.remove_child(value)
			var stack := VBoxContainer.new()
			stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stack.add_theme_constant_override("separation", 0)
			stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.remove_child(label_l)
			stack.add_child(label_l)
			value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			stack.add_child(value)
			row.add_child(stack)
		var target: int = int(stat["number"])
		if target > 0 and not reduced_motion:
			# The tally counts up as the ink dries.
			value.text = "0"
			var delay: float = float(out.size()) * catalogue.book_num("reveal_step_s", 0.03)
			var tw := value.create_tween()
			tw.tween_interval(delay)
			tw.tween_method(func(n: float) -> void: value.text = LedgerCatalogue.UiFormatLite.thousands(int(n)),
				0.0, float(target), catalogue.book_num("count_up_s", 0.45))
		out.append(row)
	return out


# --- Entries (the right page) ---------------------------------------------------

func _foe_entry(v: VBoxContainer, foe: Dictionary, w: float) -> void:
	var seen: bool = bool(foe["seen"])
	var plate := LedgerPlate.new()
	plate.custom_minimum_size = Vector2(w, _plate_height())
	var fig := LedgerFoeFigure.new()
	fig.setup(db, str(foe["enemy_id"]), str(foe["form_id"]), seen, plate.custom_minimum_size - Vector2(4, 4), not reduced_motion)
	fig.position = Vector2(2, 2)
	plate.add_child(fig)
	v.add_child(plate)
	var name_l := _ink(str(foe["name"]), &"LabelInkTitle", UiPalette.CHAR, w)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_l)
	var kind := _ink(catalogue.foe_kind_line(foe), &"LabelInkMicro", UiPalette.OAK, w)
	kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(kind)
	v.add_child(_rule())
	v.add_child(_ink(str(foe["line"]), &"LabelInk", UiPalette.SOOT if seen else UiPalette.OAK, w))
	if not seen:
		return
	# Side by side while they fit; one under the other when text is large.
	var counts: BoxContainer = HBoxContainer.new() if text_scale_pct < 125 else VBoxContainer.new()
	counts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counts.add_theme_constant_override("separation", 6 if text_scale_pct < 125 else 0)
	counts.add_child(_pair(catalogue.text("foe.met", "Met"), catalogue.times("foe", int(foe["met"]))))
	counts.add_child(_pair(catalogue.text("foe.felled", "Felled"), catalogue.times("foe", int(foe["felled"]))))
	v.add_child(counts)
	if int(foe["deaths"]) > 0:
		v.add_child(_pair(catalogue.text("foe.ended_you", "Ended your night"), catalogue.times("foe", int(foe["deaths"])), UiPalette.BLOOD))


func _relic_entry(v: VBoxContainer, relic: Dictionary, w: float) -> void:
	var found: bool = bool(relic["found"])
	var plate := LedgerPlate.new()
	plate.custom_minimum_size = Vector2(w, minf(_plate_height(), 92.0))
	if found:
		plate.icon = IconLibrary.texture_or_fallback(&"relic", str(relic["id"]), IconLibrary.SIZE_CARD)
		plate.icon_scale = 2 if plate.custom_minimum_size.y < 84.0 else 3
	else:
		plate.question = true
	v.add_child(plate)
	var name_l := _ink(str(relic["name"]), &"LabelInkTitle", UiPalette.CHAR, w)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_l)
	if found:
		var rarity: String = str(relic["rarity"])
		var kind := _ink(catalogue.text("relic.rarity." + rarity, rarity.capitalize()), &"LabelInkMicro", UiPalette.OAK, w)
		kind.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(kind)
	v.add_child(_rule())
	v.add_child(_ink(str(relic["description"]), &"LabelInk", UiPalette.SOOT if found else UiPalette.OAK, w))
	if not found:
		return
	var n: int = int(relic["nights"])
	var carried: String = catalogue.text("relic.no_nights", "") if n <= 0 else (catalogue.text("relic.one_night", "1 night") if n == 1 \
		else catalogue.text("relic.nights", "%d nights") % n)
	v.add_child(_pair(catalogue.text("relic.carried", "Carried on"), carried))


func _tale_entry(v: VBoxContainer, tale: Dictionary, w: float) -> void:
	var told: bool = bool(tale["seen"])
	var name_l := _ink(str(tale["name"]), &"LabelInkTitle", UiPalette.CHAR, w)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_l)
	var art_path: String = T.VIGNETTE % str(tale["id"]).replace("_", "-")
	if told and text_scale_pct < 125 and ResourceLoader.exists(art_path):
		var art := TextureRect.new()
		art.texture = load(art_path) as Texture2D
		art.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		art.custom_minimum_size = Vector2(w, 126)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(art)
	v.add_child(_rule())
	if not told or text_scale_pct >= 125:
		v.add_child(_ink(str(tale["line"]), &"LabelInk", UiPalette.SOOT if told else UiPalette.OAK, w))
	if not told:
		return
	v.add_child(_pair(catalogue.text("tale.told", "Told"), catalogue.times("tale", int(tale["told"]))))
	v.add_child(_pair(catalogue.text("tale.completed", "Seen through"), catalogue.times("tale", int(tale["completed"]))))
	v.add_child(_pair(catalogue.text("tale.best", "Best night"), str(tale["best"])))


# --- Small parts ----------------------------------------------------------------

func _plate_height() -> float:
	var key: String = "150" if text_scale_pct >= 125 else "100"
	return catalogue.book_num("plate_px." + key, 124.0)


func _columns(p_section: String) -> int:
	if p_section == "foes" or p_section == "relics":
		return maxi(int(catalogue.book_num(p_section + ".columns", 5.0)), 1)
	return 1


func _page_root(r: Rect2) -> Control:
	var c := Control.new()
	c.position = r.position
	c.size = r.size
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(c)
	return c


func _clear(c: Control) -> void:
	for n: Node in c.get_children():
		c.remove_child(n)
		n.queue_free()


func _column(parent: Control, w: float) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(w, 0)
	v.size = Vector2(w, 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	parent.add_child(v)
	return v


func _rule() -> TextureRect:
	var r := TextureRect.new()
	r.texture = T.RULE
	r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	r.custom_minimum_size = Vector2(0, 9)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


# "Met  9 times": a small label and its value on one line.
func _pair(label_text: String, value: String, value_colour: Color = UiPalette.CHAR) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 4)
	row.add_child(_ink(label_text, &"LabelInkMicro", UiPalette.OAK, 0.0))
	var v := _ink(value, &"LabelInkMicro", value_colour, 0.0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.clip_text = true
	row.add_child(v)
	return row


# An ink label of [param width] (0: one line) for a Ledger page; its size
# comes from [param variation] only, so the Text size setting reaches it.
func _ink(text: String, variation: StringName, colour: Color, width: float) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.add_theme_color_override("font_color", colour)
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(width, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _corner(tex: Texture2D, lit: Texture2D, at: Vector2, dir: int) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = tex
	b.texture_hover = lit
	b.texture_pressed = lit
	b.position = at
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = catalogue.text("next_page", "Next page") if dir > 0 else catalogue.text("prev_page", "Previous page")
	b.accessibility_name = b.tooltip_text
	b.pressed.connect(func() -> void: turn(dir))
	_book.add_child(b)
	return b


# Fresh ink: each of [param nodes] fades in a beat after the one before,
# with a soft tick every few. Nothing under Reduce motion.
func _reveal(nodes: Array[Control]) -> void:
	if reduced_motion or nodes.is_empty() or not is_inside_tree():
		return
	var step: float = catalogue.book_num("reveal_step_s", 0.03)
	var fade: float = catalogue.book_num("reveal_fade_s", 0.12)
	var every: int = maxi(int(catalogue.book_num("tick_every", 3.0)), 1)
	for i: int in nodes.size():
		var n: Control = nodes[i]
		n.modulate.a = 0.0
		var tw := n.create_tween()
		tw.tween_interval(step * float(i))
		if i % every == 0 and i > 0:
			tw.tween_callback(_play.bind(_cue("reveal")))
		tw.tween_property(n, "modulate:a", 1.0, fade)


func _cue(what: String) -> StringName:
	var sounds: Variant = catalogue.cfg.get("sounds", {})
	return StringName(str((sounds as Dictionary).get(what, ""))) if sounds is Dictionary else &""


func _play(cue: StringName) -> void:
	if cue != &"" and is_instance_valid(AudioDirector) and AudioDirector.has_method(&"play_sfx"):
		AudioDirector.play_sfx(cue)


# --- Debug captures -------------------------------------------------------------

## Debug builds: stages the book from [code]--ledger-*[/code] arguments
## (after [code]--[/code]) for evidence captures:
## [code]--ledger-section=<foes|relics|tales|nights|stats>[/code],
## [code]--ledger-select=<n>[/code] picks entry n, [code]--ledger-page=<n>[/code]
## opens spread n, [code]--ledger-turn-at=<s>[/code] turns a page then
## ([code]--ledger-turn=-1[/code] back, [code]--ledger-turn=section[/code]
## steps to the next section). See [method demo_panel] for
## [code]--ledger-fake[/code] and [code]--ledger-text[/code].
func stage_demo(args: Dictionary) -> void:
	if args.has("section") and LedgerCatalogue.SECTIONS.has(str(args["section"])):
		section = str(args["section"])
	if args.has("select"):
		_selected[section] = int(args["select"])
		page = LedgerCatalogue.spread_of(selected(section), left_capacity(section)) if PICKING.has(section) else 0
	if args.has("page"):
		page = int(args["page"])
		if PICKING.has(section):
			_selected[section] = mini(page * left_capacity(section), list_of(section).size() - 1)
	if args.has("turn-at"):
		var how: String = str(args.get("turn", "1"))
		ready.connect(func() -> void:
			get_tree().create_timer(float(args["turn-at"])).timeout.connect(func() -> void:
				if how == "section":
					step_section(1)
				else:
					turn(signi(int(how)))))


## The [code]--ledger-*[/code] arguments as a dictionary (debug builds only).
static func demo_args() -> Dictionary:
	var out: Dictionary = {}
	if not OS.is_debug_build():
		return out
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ledger-"):
			var kv: PackedStringArray = a.trim_prefix("--ledger-").split("=", true, 1)
			out[kv[0]] = kv[1] if kv.size() > 1 else "1"
	return out


## The panel a tavern demo opens: [param profile]'s own Ledger, or with
## [code]--ledger-fake[/code] a representative fake history ([LedgerFake]),
## at Text size [code]--ledger-text=<pct>[/code] and with
## [code]--ledger-reduced[/code] under Reduce motion. Outside debug builds
## this is [method for_profile].
static func demo_panel(p_db: GameDb, profile: ProfileData) -> LedgerPanel:
	var args: Dictionary = demo_args()
	if args.is_empty():
		return for_profile(p_db, profile)
	var settings: Dictionary = profile.effective_settings()
	if args.has("text"):
		settings["text_scale_pct"] = int(args["text"])
		if ResourceLoader.exists(THEME_PATH):
			AccessibilityApplier.new(load(THEME_PATH) as Theme).apply(settings)
	if args.has("reduced"):
		settings["reduce_motion"] = true
	var kept: int = p_db.balance_int("ledger", "nights_kept", LedgerLog.DEFAULT_NIGHTS_KEPT)
	var log: LedgerLog = LedgerLog.new({}, kept) if args.has("fake") else LedgerLog.of(profile, kept)
	var cat: LedgerCatalogue = LedgerCatalogue.from_db(p_db, log)
	if args.has("fake"):
		LedgerFake.fill(log, cat)
	var panel := LedgerPanel.new(p_db, cat, settings)
	panel.stage_demo(args)
	return panel


## A Tale's line in the list: click or tap picks it; the picked one is underlined.
class LedgerRow:
	extends HBoxContainer
	signal picked(index: int)
	var index: int = 0
	var _panel: LedgerPanel

	func _init(panel: LedgerPanel, p_index: int) -> void:
		_panel = panel
		index = p_index
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed \
				and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			picked.emit(index)

	func _draw() -> void:
		if _panel.selected(_panel.section) == index:
			draw_rect(Rect2(-3, 0, size.x + 6.0, size.y), Color(UiPalette.HONEY, 0.55))
			draw_rect(Rect2(-3, size.y - 1.0, size.x + 6.0, 1), UiPalette.BLOOD)


## The dotted leader between a tally's label and its value.
class LedgerLeader:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(8, 4)

	func _draw() -> void:
		var y: float = roundf(size.y * 0.72)
		var x: float = 1.0
		while x < size.x - 1.0:
			draw_rect(Rect2(x, y, 1, 1), UiPalette.TAN)
			x += 3.0


## The inked frame an entry's picture stands in.
class LedgerPlate:
	extends Control
	var icon: Texture2D = null
	var icon_scale: int = 3
	var question: bool = false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, UiPalette.DARK_OAK)
		draw_rect(r.grow(-1.0), UiPalette.STRAW)
		draw_rect(r.grow(-2.0), UiPalette.HONEY)
		# A floor line and a soft pool of light, like a woodcut's ground.
		draw_rect(Rect2(8, size.y - 8.0, size.x - 16.0, 1), UiPalette.TAN)
		draw_rect(Rect2(20, size.y - 6.0, size.x - 40.0, 1), Color(UiPalette.TAN, 0.6))
		if icon != null:
			var s: Vector2 = icon.get_size() * float(icon_scale)
			draw_texture_rect(icon, Rect2(((size - s) / 2.0).round(), s), false)
		elif question:
			var c: Vector2 = (size / 2.0).floor()
			var k: float = 3.0
			for px: Vector2 in [Vector2(-2, -5), Vector2(-1, -6), Vector2(0, -6), Vector2(1, -6), Vector2(2, -5), Vector2(2, -4),
					Vector2(1, -3), Vector2(0, -2), Vector2(0, -1), Vector2(0, 0), Vector2(0, 3), Vector2(-2, -4)]:
				draw_rect(Rect2(c + px * k, Vector2(k * 2.0, k)), UiPalette.OAK)
