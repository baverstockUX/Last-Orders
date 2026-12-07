class_name ClassSelectScreen
extends Control
## The class select screen (veterans-and-classes.md rule 8; polish round 4),
## shown wherever a class is chosen: every class as a card ([ClassCard]) in
## a row, the locked ones as dark silhouettes with a hint of how to meet
## them. Left and right (or hover, or a tap) move between the cards; the
## focused card lights, lifts and its sprite plays a flourish. Accept, a
## click or a second tap chooses it with a short flourish, then the screen
## closes with the shared panel motion ([PanelMotion]). A locked card
## refuses with a shake. Cancel, the corner close button, the "Not yet"
## button, a tap outside the cards and the back gesture leave without
## choosing ([ModalCloser]).
##
## The screen changes nothing itself. It reports the class chosen and the
## caller applies the rule: [NewStoryFlow] begins a new story (after its
## confirmation), the tavern's class row picks tonight's class. What a
## choice would do comes from [ClassSelectModel].
## [codeblock]
## var id: String = await ClassSelectScreen.pick(overlay, GameData.db, Profile.data)
## if id.is_empty(): return   # left without choosing
## [/codeblock]
## Debug capture: [code]screens_gallery.tscn -- --screen=class_select
## --legacy=locked|unlocked|open[/code].

## The player chose [param class_id], or left without choosing ("").
## Emitted once; the screen frees itself after its exit has played.
signal finished(class_id: String)

## The UI kit theme.
const THEME_PATH: String = "res://assets/ui/theme.tres"
## Room kept clear under the content for the key hint strip, viewport px.
const KEY_HINT_CLEARANCE_PX: int = 16
## Audio cues.
const CUE_MOVE: StringName = &"ui_move"
const CUE_CONFIRM: StringName = &"ui_confirm"
const CUE_DENIED: StringName = &"ui_denied"
const CUE_BACK: StringName = &"ui_back"

## What the screen shows.
var model: ClassSelectModel
## Touch target height of the "Not yet" button, viewport px.
var min_button_h: int = 20

var _cfg: Dictionary = {}
var _cards: Array[ClassCard] = []
var _content: VBoxContainer
var _holder: Control
var _dim: ColorRect
var _back: Button
var _closer: ModalCloser
var _restore: Control
var _done: bool = false
var _last_card: ClassCard


## Shows the screen on [param host] and waits for the player. Returns the
## class id chosen, or "" when they left without choosing. [param min_h] is
## the touch target height for the "Not yet" button.
static func pick(host: Node, db: GameDb, profile: ProfileData, min_h: int = 20) -> String:
	var screen := ClassSelectScreen.new()
	screen.setup(db, profile)
	screen.min_button_h = min_h
	host.add_child(screen)
	var id: String = await screen.finished
	return id


## A button for the tavern's class row that opens this screen over
## [param panel] and calls [param on_pick] with the class chosen, when it is
## one the row could pick. The one call the tavern makes:
## [codeblock]
## row.add_child(ClassSelectScreen.row_button(self, classes, _pick_class))
## [/codeblock]
static func row_button(panel: Control, classes: PlayerClasses, on_pick: Callable) -> Button:
	var cfg: Variant = classes.db().balance_value("ui", "class_select", {}) if classes.db() != null else {}
	var b := Button.new()
	b.name = &"ClassSelectButton"
	b.theme_type_variation = &"ButtonSmall"
	b.text = str((cfg as Dictionary).get("row_button", "Size them up")) if cfg is Dictionary else "Size them up"
	b.accessibility_name = b.text
	b.pressed.connect(func() -> void:
		var host: Node = panel.get_parent() if panel.get_parent() != null else panel
		var id: String = await ClassSelectScreen.pick(host, classes.db(), classes.profile())
		if not id.is_empty() and classes.selectable().has(id) and on_pick.is_valid():
			on_pick.call(id))
	return b


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP


## Builds the model from [param db] and [param profile]. Call before the
## screen enters the tree.
func setup(db: GameDb, profile: ProfileData) -> void:
	var cfg: Variant = db.balance_value("ui", "class_select", {}) if db != null and db.balance_sections().has("ui") else {}
	_cfg = cfg if cfg is Dictionary else {}
	model = ClassSelectModel.new(db, profile, _cfg)


func _ready() -> void:
	if theme == null and ResourceLoader.exists(THEME_PATH):
		theme = load(THEME_PATH) as Theme
	if model == null:
		setup(GameData.db, Profile.data)
	_restore = get_viewport().gui_get_focus_owner()
	_build()
	PanelMotion.open(_content, _dim)
	AudioDirector.play_sfx(&"ui_open")
	_focus_default.call_deferred()


## The cards on screen, in data order.
func cards() -> Array[ClassCard]:
	return _cards


## The card for class [param id], or null.
func card_for(id: String) -> ClassCard:
	for c: ClassCard in _cards:
		if c.class_id() == id:
			return c
	return null


## Chooses class [param id] as a press on its card does: a locked class is
## refused (returns false), any other is confirmed with a short flourish
## and reported through [signal finished].
func choose(id: String) -> bool:
	var card: ClassCard = card_for(id)
	if _done or card == null:
		return false
	if model.outcome(id) == ClassSelectModel.Outcome.LOCKED:
		card.shake()
		AudioDirector.play_sfx(CUE_DENIED)
		return false
	_done = true
	_closer.rules.busy = true
	if not card.has_focus():
		card.grab_focus()
	AudioDirector.play_sfx(CUE_CONFIRM)
	var reduced: bool = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	# The flourish: the chosen card bumps up and its sprite shows off while
	# the others step back into the dark.
	for other: ClassCard in _cards:
		if other != card:
			other.modulate = Color(0.55, 0.55, 0.6, 1.0)
	card.flourish()
	card.lift_to(int(_cfg.get("focus_lift_px", 3)) + int(_cfg.get("confirm_bump_px", 2)), 0.0)
	var hold: float = float(_cfg.get("reduced_confirm_s", 0.12)) if reduced else float(_cfg.get("confirm_flourish_s", 0.4))
	if hold > 0.0:
		await get_tree().create_timer(hold, true, false, true).timeout
	_finish(id)
	return true


## Leaves without choosing.
func cancel() -> void:
	if _done:
		return
	_done = true
	AudioDirector.play_sfx(CUE_BACK)
	_finish("")


func _finish(id: String) -> void:
	# Input goes back first, then the answer; the exit is only the picture.
	PanelMotion.close(_content, queue_free, self, _dim)
	if _restore != null and is_instance_valid(_restore) and _restore.is_visible_in_tree():
		_restore.grab_focus()
	finished.emit(id)


func _focus_default() -> void:
	if _done:
		return
	var card: ClassCard = card_for(model.default_focus())
	if card == null and not _cards.is_empty():
		card = _cards[0]
	if card != null:
		card.grab_focus()
	elif _back != null:
		_back.grab_focus()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(UiPalette.INK, 0.8)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	# A plain holder, not a container: content wider than the screen (large
	# Text size) must stay centred while UiFit shrinks it, and a container
	# would grow with it and push it off to the right.
	_holder = Control.new()
	_holder.name = &"Holder"
	_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	_holder.offset_bottom = -KEY_HINT_CLEARANCE_PX
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_holder)
	_content = VBoxContainer.new()
	_content.name = &"Content"
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_holder.add_child(_content)
	_content.minimum_size_changed.connect(_place_content)
	_holder.resized.connect(_place_content)
	UiFit.keep_on_screen(_content, float(KEY_HINT_CLEARANCE_PX) / 2.0 + 2.0)
	var ribbon: PanelContainer = ScreenTitle.ribbon(model.title())
	ribbon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_content.add_child(ribbon)
	var row := HBoxContainer.new()
	row.name = &"Cards"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(row)
	var lift_room: int = int(_cfg.get("focus_lift_px", 3)) + int(_cfg.get("confirm_bump_px", 2))
	for data: Dictionary in model.cards():
		var slot := Control.new()
		slot.name = StringName("Slot_" + str(data["id"]))
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(slot)
		var card := ClassCard.new(data, _cfg)
		card.set_anchors_preset(Control.PRESET_FULL_RECT)
		slot.add_child(card)
		# The slot is as big as its card; the card rises inside it.
		var fit := func() -> void:
			slot.custom_minimum_size = card.get_combined_minimum_size()
		card.minimum_size_changed.connect(fit)
		fit.call()
		card.pressed.connect(_on_card_pressed.bind(card))
		card.focus_entered.connect(_on_card_focused.bind(card))
		_cards.append(card)
	# Headroom so a lifted card never touches the ribbon.
	_content.add_theme_constant_override(&"separation", 4 + lift_room)
	_back = Button.new()
	_back.name = &"Back"
	_back.text = model.back_text()
	_back.accessibility_name = _back.text
	_back.custom_minimum_size = Vector2(110, min_button_h)
	_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(cancel)
	_back.focus_entered.connect(func() -> void: AudioDirector.play_sfx(CUE_MOVE))
	_content.add_child(_back)
	_wire_focus()
	# Cancel, the corner close button, a tap outside the cards and the back
	# gesture all leave without choosing.
	_closer = ModalCloser.attach(self, _content, cancel)
	var hits: Array[Control] = [ribbon, _back]
	for c: ClassCard in _cards:
		hits.append(c)
	_closer.hit_controls = hits
	_place_content()


# Centres the content in the holder on whole pixels at its minimum size.
func _place_content() -> void:
	if _content == null or _holder == null:
		return
	var s: Vector2 = _content.get_combined_minimum_size()
	_content.size = s
	_content.position = ((_holder.size - s) * 0.5).round()


# Left and right walk the cards and wrap; down goes to "Not yet" and up
# from it returns to the card last focused.
func _wire_focus() -> void:
	var list: Array = []
	for c: ClassCard in _cards:
		list.append(c)
	UiFocus.chain(list, false)
	for c: ClassCard in _cards:
		c.focus_neighbor_bottom = c.get_path_to(_back)
		c.focus_neighbor_top = c.get_path_to(c)
	_back.focus_neighbor_bottom = _back.get_path_to(_back)
	_back.focus_neighbor_left = _back.get_path_to(_back)
	_back.focus_neighbor_right = _back.get_path_to(_back)
	if not _cards.is_empty():
		_back.focus_neighbor_top = _back.get_path_to(_cards[0])


func _on_card_focused(card: ClassCard) -> void:
	if _last_card != null and _last_card != card:
		AudioDirector.play_sfx(CUE_MOVE)
	_last_card = card
	_back.focus_neighbor_top = _back.get_path_to(card)


func _on_card_pressed(card: ClassCard) -> void:
	choose(card.class_id())
