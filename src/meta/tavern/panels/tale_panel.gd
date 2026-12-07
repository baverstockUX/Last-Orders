class_name TalePanel
extends TavernPanel
## Tobin's Ledger of Tales as an open book (tales.md UI Requirements; art
## bible 7: the Ledger is drawn in ink on parchment). One Tale to a spread:
## the left page carries its name, a woodcut of it, its tags and its
## reward; the right page its setup, what changes tonight and the button
## that tells it. The player turns the pages (Left and Right, the shoulder
## buttons, or the dog-eared corners) and tells one Tale before going down
## to the cellar. The Tale already chosen tonight wears the wax seal.
##
## Art: assets/art/ui/tale_book/ (built by assets/art/_wip/tale_book/book.py).
## The turning page is drawn here ([TalePageFlip]) so it keeps whole pixels.
##
## Usage (as before):
## [codeblock]
## var panel := TalePanel.new(db, flags, director.offer(), director.chosen_tale())
## panel.chosen.connect(_on_tale_chosen)
## overlay.add_child(panel)
## panel.popup()
## [/codeblock]

## A Tale was chosen.
signal chosen(tale_id: String)

const ART: String = "res://assets/art/ui/tale_book/"
const SPREAD: Texture2D = preload(ART + "ui_tale-book_spread_584x330.png")
const RIBBON: Texture2D = preload(ART + "ui_tale-book_ribbon_9x40.png")
const SEAL: Texture2D = preload(ART + "ui_tale-book_seal_30x30.png")
const RULE: Texture2D = preload(ART + "ui_tale-book_rule_120x5.png")
const CORNER_L: Texture2D = preload(ART + "ui_tale-book_corner_left_24x24.png")
const CORNER_L_LIT: Texture2D = preload(ART + "ui_tale-book_corner_left-lit_24x24.png")
const CORNER_R: Texture2D = preload(ART + "ui_tale-book_corner_right_24x24.png")
const CORNER_R_LIT: Texture2D = preload(ART + "ui_tale-book_corner_right-lit_24x24.png")
## A Tale's woodcut: ui_tale-vignette_<id with hyphens>_224x124.png.
const VIGNETTE: String = ART + "ui_tale-vignette_%s_224x124.png"

## The book on the 640 x 360 screen, and its page geometry (book px).
const BOOK_POS := Vector2(28, 6)
const BOOK_SIZE := Vector2(584, 330)
const SPINE_X: float = 292.0
const PAGE_TOP: float = 9.0
const PAGE_BOTTOM: float = 312.0
## Writing areas inside the ruled margins (book px).
const LEFT_PAGE := Rect2(36, 20, 242, 286)
const RIGHT_PAGE := Rect2(324, 20, 238, 286)
## How long one page takes to turn, seconds.
const TURN_S: float = 0.34
## How long the seal sits before the book closes on a chosen Tale.
const STAMP_HOLD_S: float = 0.5

var db: GameDb
var flags: FlagStore
var offer: Array = []
var current: String = ""
## The spread showing now (index into the offered Tales).
var page: int = 0

var _tales: Array[Dictionary] = []
var _book: Control
var _left: Control
var _right: Control
var _ribbon: TextureRect
var _tell: Button
var _prev: TextureButton
var _next: TextureButton
var _flip: TalePageFlip
var _turning: bool = false
var _stamping: bool = false


func _init(p_db: GameDb, p_flags: FlagStore, p_offer: Array, p_current: String) -> void:
	db = p_db
	flags = p_flags
	offer = p_offer
	current = p_current
	title = "The Ledger of Tales"
	frame_size = BOOK_SIZE
	parchment = true
	footer = "Confirm: tell this tale    Cancel: close the book"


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
	for id: Variant in offer:
		var tale: Dictionary = db.tale(str(id))
		if not tale.is_empty():
			_tales.append(tale)
	_book = Control.new()
	_book.name = "Book"
	_book.position = BOOK_POS
	_book.size = BOOK_SIZE
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_book.focus_mode = Control.FOCUS_ALL
	_book.set_meta(&"key_hint_context", "book")
	add_child(_book)
	_frame = PanelContainer.new()
	# The base class's frame stays as an invisible stand-in (bots and the
	# closer measure it); the book is the panel's face.
	_frame.visible = false
	_frame.size = BOOK_SIZE
	_frame.position = BOOK_POS
	add_child(_frame)
	var spread := TextureRect.new()
	spread.texture = SPREAD
	spread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(spread)
	_left = _page_root(LEFT_PAGE)
	_right = _page_root(RIGHT_PAGE)
	# The Tell button first in the tree: it is the panel's first focus and
	# the one bots press.
	_tell = Button.new()
	_tell.name = "Tell"
	_tell.text = "Tell this tale"
	_tell.theme_type_variation = &"ButtonPrimary"
	_tell.tooltip_text = _tell.text
	_tell.pressed.connect(tell)
	_tell.focus_neighbor_left = NodePath(".")
	_tell.focus_neighbor_right = NodePath(".")
	_tell.focus_neighbor_top = NodePath(".")
	_tell.focus_neighbor_bottom = NodePath(".")
	_book.add_child(_tell)
	_prev = _corner(CORNER_L, CORNER_L_LIT, Vector2(SIDE_X_LEFT, PAGE_BOTTOM - 24), -1)
	_next = _corner(CORNER_R, CORNER_R_LIT, Vector2(BOOK_SIZE.x - SIDE_X_LEFT - 24, PAGE_BOTTOM - 24), 1)
	_ribbon = TextureRect.new()
	_ribbon.texture = RIBBON
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_ribbon)
	_flip = TalePageFlip.new()
	_flip.spine_x = SPINE_X
	_flip.page_top = PAGE_TOP
	_flip.page_bottom = PAGE_BOTTOM
	_flip.page_width = SPINE_X - 14.0
	_flip.size = BOOK_SIZE
	_flip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_flip)
	_book.move_child(_ribbon, -1)
	# Hidden title ribbon kept for the base class's API (never shown).
	title_ribbon = PanelContainer.new()
	title_ribbon.visible = false
	add_child(title_ribbon)
	body = VBoxContainer.new()
	body.visible = false
	add_child(body)
	page = maxi(0, _index_of(current))
	_fill_left(page)
	_fill_right(page)
	_sync_controls()
	_closer = ModalCloser.attach(self, _book, dismiss, close_rules)


## The dog-eared corners sit this far in from the book's outer edge.
const SIDE_X_LEFT: float = 14.0


## Shows the book: it rises into place, then takes focus.
func popup() -> void:
	var rest: Vector2 = _book.position
	_book.position = rest + Vector2(0, 14)
	_book.modulate.a = 0.0
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_book, "position", rest, 0.18)
	tw.parallel().tween_property(_book, "modulate:a", 1.0, 0.12)
	_play(&"transition_page")
	_focus_first.call_deferred()


func _first_focus() -> Control:
	return _tell


## Number of spreads (one per offered Tale).
func page_count() -> int:
	return _tales.size()


## The Tale on the spread showing now ({} when none).
func page_tale() -> Dictionary:
	return _tales[page] if page >= 0 and page < _tales.size() else {}


## Turns one page forward (+1) or back (-1); false when there is no page
## that way or a page is already turning.
func turn(dir: int) -> bool:
	var to: int = page + signi(dir)
	if _turning or _stamping or dir == 0 or to < 0 or to >= _tales.size():
		return false
	_turning = true
	var from: int = page
	page = to
	_play(&"transition_page")
	# Forward: the right page lifts off the new right page and lands on the
	# left; back: the mirror. The page underneath changes at once, the page
	# the turned leaf lands on changes when it lands.
	if dir > 0:
		_fill_right(to)
	else:
		_fill_left(to)
	_sync_controls()
	_flip.start(dir, TURN_S)
	await _flip.landed
	if dir > 0:
		_fill_left(to)
	else:
		_fill_right(to)
	_turning = false
	_sync_controls()
	if from != page:
		_tell.grab_focus()
	return true


func _input(event: InputEvent) -> void:
	if _closing or not is_visible_in_tree():
		return
	if event.is_action_pressed(&"ui_right", true) or event.is_action_pressed(&"ui_tab_next"):
		turn(1)
	elif event.is_action_pressed(&"ui_left", true) or event.is_action_pressed(&"ui_tab_prev"):
		turn(-1)
	else:
		return
	get_viewport().set_input_as_handled()


## Tells the Tale on the open page: stamps the seal, then closes the book.
func tell() -> void:
	if _turning or _stamping:
		return
	var tale: Dictionary = page_tale()
	if tale.is_empty():
		return
	_stamping = true
	close_rules.busy = true
	var id: String = str(tale["id"])
	current = id
	_fill_left(page)
	_fill_right(page)
	_sync_controls()
	_play(&"wax_drip")
	_play(&"ui_confirm")
	await get_tree().create_timer(STAMP_HOLD_S).timeout
	chosen.emit(id)
	dismiss()


# --- Pages --------------------------------------------------------------------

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


## The left page: the Tale's name, its woodcut, its tags, its reward and
## the page count.
func _fill_left(i: int) -> void:
	_clear(_left)
	if i < 0 or i >= _tales.size():
		return
	var tale: Dictionary = _tales[i]
	var id: String = str(tale["id"])
	var w: float = LEFT_PAGE.size.x
	var v := _column(_left, Rect2(Vector2.ZERO, LEFT_PAGE.size))
	var name_l := _ink(str(tale.get("name", id)), &"LabelInkTitle", UiPalette.CHAR, w)
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(name_l)
	var art_path: String = VIGNETTE % id.replace("_", "-")
	if ResourceLoader.exists(art_path):
		var art := TextureRect.new()
		art.texture = load(art_path) as Texture2D
		art.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		art.custom_minimum_size = Vector2(w, 126)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(art)
	var tags := HBoxContainer.new()
	tags.alignment = BoxContainer.ALIGNMENT_CENTER
	tags.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tags.add_theme_constant_override("separation", 6)
	if flags.get_int("tale_completed." + id) == 0:
		# Once told, the tag fades but keeps its place, so the page does not jump.
		var tag := _new_tag()
		if id == current:
			tag.modulate.a = 0.0
		tags.add_child(tag)
	if bool(tale.get("pinned", false)):
		tags.add_child(_ink("A patron's tale", &"LabelInkMicro", UiPalette.DARK_OAK, 0.0))
	if tags.get_child_count() > 0:
		v.add_child(tags)
	v.add_child(_rule())
	v.add_child(_ink("The reward", &"LabelInkMicro", UiPalette.OAK, w))
	v.add_child(_ink(str(tale.get("reward_text", "")), &"LabelInk", UiPalette.CHAR, w))
	if _tales.size() > 1:
		var foot := _ink("Tale %d of %d" % [i + 1, _tales.size()], &"LabelInkMicro", UiPalette.OAK, w)
		foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		foot.position = Vector2(0, LEFT_PAGE.size.y - 14)
		_left.add_child(foot)


## The right page: the Ledger's setup, tonight's changes, and the seal on
## the Tale already chosen.
func _fill_right(i: int) -> void:
	_clear(_right)
	if i < 0 or i >= _tales.size():
		return
	var tale: Dictionary = _tales[i]
	var id: String = str(tale["id"])
	var w: float = RIGHT_PAGE.size.x
	var v := _column(_right, Rect2(Vector2.ZERO, RIGHT_PAGE.size))
	if _tales.size() == 1:
		v.add_child(_ink("The Ledger's thin tonight. Just the one.", &"LabelInkMicro", UiPalette.OAK, w))
	v.add_child(_ink("As the Ledger tells it", &"LabelInkMicro", UiPalette.OAK, w))
	v.add_child(_ink(str(tale.get("ledger_text", "")), &"LabelInk", UiPalette.SOOT, w))
	v.add_child(_rule())
	v.add_child(_ink("Tonight", &"LabelInkMicro", UiPalette.OAK, w))
	for c: Variant in tale.get("changes", []):
		v.add_child(_change_row(str(c), w))
	if id == current:
		var seal := TextureRect.new()
		seal.texture = SEAL
		seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal.position = Vector2(w - 34, RIGHT_PAGE.size.y - 66)
		_right.add_child(seal)
		var told := _ink("Tonight's Tale", &"LabelInkMicro", UiPalette.BLOOD, 0.0)
		told.position = Vector2(w - 38 - 140, RIGHT_PAGE.size.y - 59)
		told.size = Vector2(140, 14)
		told.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_right.add_child(told)
		if _stamping:
			# The seal drops onto the page: a short fall and a Candle flash.
			var rest: Vector2 = seal.position
			seal.position = rest + Vector2(0, -6)
			seal.modulate = Color(2.0, 2.0, 2.0, 0.0)
			var tw := create_tween()
			tw.tween_property(seal, "position", rest, 0.08)
			tw.parallel().tween_property(seal, "modulate", Color.WHITE, 0.12)


func _column(parent: Control, r: Rect2) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.position = r.position
	v.size = r.size
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 3)
	parent.add_child(v)
	return v


func _change_row(text: String, w: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	var b := TalePageBullet.new()
	row.add_child(b)
	row.add_child(_ink(text, &"LabelInk", UiPalette.DARK_OAK, w - 12.0))
	return row


func _rule() -> TextureRect:
	var r := TextureRect.new()
	r.texture = RULE
	r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	r.custom_minimum_size = Vector2(0, 9)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


# "NEW" as a small Gold-on-oak tag (a new Tale is good news, not a warning).
func _new_tag() -> PanelContainer:
	var tag := PanelContainer.new()
	tag.theme_type_variation = &"PanelTag"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.theme_type_variation = &"LabelMicro"
	l.text = "NEW"
	l.add_theme_color_override("font_color", UiPalette.readable_on(UiPalette.GOLD, UiKit.surface(&"tag")))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.add_child(l)
	return tag


# A wrapped ink label of [param width] (0: unwrapped) for a Ledger page; its
# size comes from [param variation] only.
func _ink(text: String, variation: StringName, colour: Color, width: float) -> Label:
	var l := Label.new()
	l.text = _glue_units(text)
	l.theme_type_variation = variation
	l.add_theme_color_override("font_color", colour)
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(width, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# Keeps a number on the same line as the word after it ("20 HP",
# "100 gold") with a no-break space.
static func _glue_units(text: String) -> String:
	var re := RegEx.create_from_string("(\\d) (\\S)")
	return re.sub(text, "$1\u00a0$2", true)


# --- Controls -----------------------------------------------------------------

func _corner(tex: Texture2D, lit: Texture2D, at: Vector2, dir: int) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = tex
	b.texture_hover = lit
	b.texture_pressed = lit
	b.position = at
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = "Next tale" if dir > 0 else "Previous tale"
	b.accessibility_name = b.tooltip_text
	b.pressed.connect(func() -> void: turn(dir))
	_book.add_child(b)
	return b


func _sync_controls() -> void:
	var n: int = _tales.size()
	_prev.visible = page > 0
	_next.visible = page < n - 1
	_tell.disabled = n == 0
	_tell.reset_size()
	_tell.position = Vector2(RIGHT_PAGE.position.x, RIGHT_PAGE.end.y - _tell.size.y - 2.0).round()
	# The ribbon marks tonight's Tale: it lies across the spread of the
	# chosen one, and hangs from the spine on the others.
	var on_chosen: bool = not current.is_empty() and page == _index_of(current)
	_ribbon.position = Vector2(SPINE_X + 272.0, 0.0) if on_chosen else Vector2(SPINE_X + 4.0, 0.0)
	# Once a page carries the seal, the seal is the answer: no button.
	var was_focused: bool = _tell.has_focus()
	_tell.visible = not on_chosen
	_book.set_meta(&"key_hint_context", "book_told" if on_chosen else "book")
	if was_focused and not _tell.visible:
		_book.grab_focus()


func _index_of(id: String) -> int:
	for i: int in _tales.size():
		if str(_tales[i]["id"]) == id:
			return i
	return -1


func _play(cue: StringName) -> void:
	if is_instance_valid(AudioDirector) and AudioDirector.has_method(&"play_sfx"):
		AudioDirector.play_sfx(cue)


func _pick(id: String) -> void:
	chosen.emit(id)
	dismiss()
