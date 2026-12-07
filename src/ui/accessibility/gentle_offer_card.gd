class_name GentleOfferCard
extends Control
## Mara's one-time Gentle Nights offer (design/gdd/scorecard/gentle-nights.md
## rule 3). [GentleOffer] decides when it is due; this card asks, in the tip
## cards' style, with two plank buttons: "Gentle Nights, please" (turns the
## preset on) and "Not now" (remembered: the offer never comes back). It
## waits behind first-night tip cards and scene fades, and pauses the game
## while it is up. Keyboard, pad and touch all work; cancel means Not now.
## [codeblock]
## GentleOfferCard.maybe_offer(tip_overlay)   # on returning to the tavern
## [/codeblock]
## Debug evidence: [code]-- --gentle-offer[/code] makes the offer due.

## The card's answer (true: turned on).
signal answered(accepted: bool)

const THEME_PATH: String = "res://assets/ui/theme.tres"

var _cfg: Dictionary = {}
var _yes: Button
var _no: Button
var _was_paused: bool = false
var _done: bool = false


## Adds the card under [param host] when the offer is due. Returns the card
## or null.
static func maybe_offer(host: Node) -> GentleOfferCard:
	if host == null or not host.is_inside_tree() or Profile.data == null:
		return null
	var cfg: Dictionary = GentleNights.cfg_of(GameData.db)
	var forced: bool = OS.is_debug_build() and OS.get_cmdline_user_args().has("--gentle-offer")
	if not forced and not GentleOffer.due(Profile.data.assist, cfg, Assist.current().is_on()):
		return null
	for c: Node in host.get_children():
		if c is GentleOfferCard:
			return null
	if forced:
		# Evidence: --text=125|150 sizes the card's text as the setting would.
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with("--text="):
				Profile.data.set_setting("text_scale_pct", arg.trim_prefix("--text=").to_int())
				AccessibilityApplier.new(load(THEME_PATH) as Theme).apply(Profile.data.effective_settings())
	var card := GentleOfferCard.new()
	card._cfg = Assist.config(cfg)
	host.add_child(card)
	return card


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	if _cfg.is_empty():
		_cfg = Assist.config({})
	await get_tree().create_timer(float((_cfg["offer"] as Dictionary).get("delay_s", 1.4)), true, false, true).timeout
	# Behind any tip card, a fade or another paused modal.
	while _busy():
		await get_tree().create_timer(0.25, true, false, true).timeout
	if not is_inside_tree():
		return
	_open()


func _busy() -> bool:
	var tips: TipOverlay = TipOverlay.current()
	if tips != null:
		# A tip showing, or one waiting out its own delay, goes first.
		var queued: Variant = tips.get(&"_queue")
		if tips.is_showing() or bool(tips.get(&"_waiting")) or (queued is Array and not (queued as Array).is_empty()):
			return true
	return SceneRouter.is_transitioning() or get_tree().paused


func _text(key: String, fallback: String) -> String:
	return tr(str((_cfg.get("text", {}) as Dictionary).get(key, fallback)))


func _open() -> void:
	_was_paused = get_tree().paused
	get_tree().paused = true
	if SceneRouter.input_service != null:
		SceneRouter.input_service.release_all()
	theme = load(THEME_PATH) as Theme
	# Two answers side by side: the hint strip says left and right.
	set_meta(&"key_hint_context", "card_pair")
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = true
	AudioDirector.play_sfx(&"ui_open")
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centre)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	# Wider at larger text sizes so the words keep their lines (and the
	# card its height) within the 640x360 frame.
	var offer: Dictionary = _cfg["offer"]
	var extra_pct: float = float(AccessibilityApplier.text_scale_pct(Profile.data.effective_settings()) - 100)
	var width: float = float(offer.get("card_width_px", 380)) + extra_pct * float(offer.get("card_width_per_text_pct", 0.0))
	panel.custom_minimum_size = Vector2(width, 0)
	centre.add_child(panel)
	# The 9-slice margin inside the oak frame, so the words never touch it
	# (screens round 2: the body started 3 px from the inner edge).
	var pad := MarginContainer.new()
	var inset: int = int(offer.get("text_inset_px", 6))
	pad.add_theme_constant_override(&"margin_left", inset)
	pad.add_theme_constant_override(&"margin_right", inset)
	pad.add_theme_constant_override(&"margin_bottom", 2)
	panel.add_child(pad)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	pad.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override(&"separation", 6)
	box.add_child(head)
	var moon := GentleMoonIcon.new()
	moon.custom_minimum_size = Vector2(24, 24)
	moon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(moon)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override(&"separation", 0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(titles)
	var tag := Label.new()
	tag.theme_type_variation = &"LabelMicro"
	tag.add_theme_color_override(&"font_color", UiPalette.HONEY)
	tag.text = _text("offer_tag", "From Mara")
	titles.add_child(tag)
	var title := Label.new()
	title.theme_type_variation = &"LabelHeading"
	title.text = _text("offer_title", "Fancy a gentler night?")
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titles.add_child(title)
	var body := Label.new()
	body.theme_type_variation = &"LabelBody"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(width - 24.0 - 2.0 * float(inset), 0)
	body.text = _text("offer_text", "")
	box.add_child(body)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 6)
	foot.alignment = BoxContainer.ALIGNMENT_BEGIN
	box.add_child(foot)
	# Both answers wear the same plank at the same height, tops aligned;
	# only focus marks the one chosen (screens round 2).
	_no = _button(_text("offer_no", "Not now"), _answer.bind(false))
	_no.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	foot.add_child(_no)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gap)
	_yes = _button(_text("offer_yes", "Gentle Nights, please"), _answer.bind(true))
	_yes.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	foot.add_child(_yes)
	UiFocus.chain([_no, _yes], false)
	var closer: ModalCloser = ModalCloser.attach(self, panel, _answer.bind(false))
	closer.handle_cancel = false
	# "Not now" already closes it: no corner X as well (screens round 2).
	closer.rules.hide_button = true
	_yes.grab_focus()


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.accessibility_name = text
	b.custom_minimum_size = Vector2(90, _button_h())
	b.pressed.connect(cb)
	b.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
	return b


func _button_h() -> int:
	var touch: bool = SceneRouter.input_service != null and SceneRouter.input_service.scheme == InputService.SCHEME_TOUCH
	if not touch:
		return 22
	var ui: Dictionary = GameData.db.balance("ui") if GameData.db != null else {}
	return maxi(22, UiFormat.touch_target(float(get_window().size.y) / 360.0, float(ui.get("touch_min_target_css", 44))))


func _input(event: InputEvent) -> void:
	if not visible or _done:
		return
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventAction):
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_answer(false)
	elif event.is_action_pressed(&"ui_accept"):
		_answer(get_viewport().gui_get_focus_owner() != _no)
	elif event.is_action_pressed(&"ui_left", true) or event.is_action_pressed(&"ui_right", true):
		(_yes if get_viewport().gui_get_focus_owner() == _no else _no).grab_focus()
	get_viewport().set_input_as_handled()


func _answer(accepted: bool) -> void:
	if _done:
		return
	_done = true
	GentleOffer.answer(Profile.data.assist, accepted)
	if accepted:
		for k: String in GentleNights.set_master(Profile.data, GameData.db, true):
			Bus.settings_changed.emit(StringName(k))
		AudioDirector.play_sfx(&"ui_confirm")
		Bus.toast_requested.emit(_text("offer_yes_toast", "Gentle Nights on."))
	else:
		AudioDirector.play_sfx(&"ui_back")
		Bus.toast_requested.emit(_text("offer_no_toast", "Right you are."))
	SaveService.request_save(&"settings")
	get_tree().paused = _was_paused
	if SceneRouter.input_service != null:
		SceneRouter.input_service.release_all()
	answered.emit(accepted)
	queue_free()
