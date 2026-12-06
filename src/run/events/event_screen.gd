extends Control
## Composition root of the Event node (scene id "event", events.md).
## Reads RunState, Profile and GameData; builds an [EventRunner] and lays the
## event out as a page of an illustrated tale: a parchment leaf (theme
## PanelParchment) with the title and a printer's rule, the painted plate
## ([EventPlate], assets/art/events/<event_id>.png, with the procedural
## [EventVignette] as fallback) and its odds caption, then the typewriter
## text and the choices with their odds ("Finesse 12: need 11+, 50%").
## Page text uses the theme's LabelInk, so the shared UI kit restyles it;
## outcome lines print in ink, or in their colour darkened to read on the
## parchment. Plate ambience knobs: data/balance/ui.json ui.events.
## Checks go through the roll panel contract
## (with [EventRollPanel] as fallback). Saves after every choice and calls
## [code]RunState.flow.complete_node(result)[/code] on Continue.
##
## Debug: [code]-- --route=event --demo --event=<id> --act=N --tale=<id>
## --auto=<option_id> --shot=<png> --seconds=6 --shot-delay=6[/code] previews
## an event without a run ([code]--demo[/code] keeps the saved run out; two
## shot timers listen to --shot, so give both the same delay, long enough for
## the typewriter to finish).

const SEC: String = "economy"
## The parchment page (viewport px) and where its plate sits.
const PAGE_RECT := Rect2(8, 4, 624, 328)
const PLATE_POS := Vector2(20, 58)

var _db: GameDb
var _run: RunData
var _demo: bool = false
var _runner: EventRunner
var _event_id: String = ""
var _tale_id: String = ""

var _page: Control
var _plate: EventPlate
var _cfg: Dictionary = {}
var _column_w: float = 322.0
var _title: Label
var _text: TypewriterLabel
var _choices: VBoxContainer
var _hint: Label
var _result_box: VBoxContainer
var _status: Label
var _busy: bool = false
var _closer: ModalCloser


func _ready() -> void:
	_db = GameData.db
	_demo = NodeUiKit.ensure_demo_run(_db)
	_run = RunState.data
	_tale_id = _run.tale_id
	NodeUiKit.apply_theme(self)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_runner = EventRunner.new(_db, Rng.streams, _run, Profile.data, GameData.effects, D20.new(Rng.streams),
		NodeUiKit.stat_provider(_run, _demo))
	_event_id = _resolve_event_id()
	_runner.open(_event_id, _tale_id)
	_build()
	var saved: Dictionary = _run.node_state.get("event", {})
	if str(saved.get("node_id", "")) == _run.node_id and str(saved.get("event_id", "")) == _event_id and bool(saved.get("resolved", false)):
		_show_saved(saved)
	else:
		_show_options()
	_intro()
	PauseMenu.attach(self)
	NodeUiKit.schedule_shot(self)
	var auto: String = str(NodeUiKit.user_args().get("auto", ""))
	if OS.is_debug_build() and not auto.is_empty():
		get_tree().create_timer(1.0).timeout.connect(_on_choice.bind(StringName(auto)))


func _resolve_event_id() -> String:
	var forced: String = str(NodeUiKit.user_args().get("event", ""))
	if OS.is_debug_build() and _db.has_entry(&"events", forced):
		return forced
	var id: String = str(_run.node_state.get("event_id", ""))
	if _db.has_entry(&"events", id):
		return id
	var saved: Dictionary = _run.node_state.get("event", {})
	if str(saved.get("node_id", "")) == _run.node_id and _db.has_entry(&"events", str(saved.get("event_id", ""))):
		return str(saved["event_id"])
	# No event assigned by the map: draw one now and remember it for the run.
	var assigned := PackedStringArray(_run.run_flags.get("events_assigned", []))
	var picker := EventPicker.new(_db, Rng.streams, func(f: String) -> Variant: return EventEffects.read_flag(_db, _run, Profile.data, f))
	id = picker.pick(_run.act, _tale_id, assigned)
	assigned.append(id)
	_run.run_flags["events_assigned"] = Array(assigned)
	_run.node_state["event_id"] = id
	return id


func _build() -> void:
	_cfg = _events_cfg(_db)
	var backdrop := NodeBackdrop.new()
	backdrop.act = _run.act
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	# The page: one parchment leaf (theme PanelParchment) holding the plate,
	# the tale's text and the choices, like a page of an illustrated book.
	_page = Control.new()
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.size = Vector2(640, 360)
	add_child(_page)
	var leaf := PanelContainer.new()
	leaf.theme_type_variation = &"PanelParchment"
	leaf.position = PAGE_RECT.position
	leaf.size = PAGE_RECT.size
	leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.add_child(leaf)

	_title = _ink_label(_runner.title(), &"heading", HORIZONTAL_ALIGNMENT_CENTER)
	_title.position = Vector2(PAGE_RECT.position.x + 12, PAGE_RECT.position.y + 6)
	_title.size = Vector2(PAGE_RECT.size.x - 24, 24)
	_page.add_child(_title)
	var sub: Label = _ink_label(_subtitle(), &"micro", HORIZONTAL_ALIGNMENT_CENTER)
	sub.position = Vector2(PAGE_RECT.position.x + 12, PAGE_RECT.position.y + 29)
	sub.size = Vector2(PAGE_RECT.size.x - 24, 14)
	_page.add_child(sub)
	var rule := EventPageRule.new()
	rule.position = Vector2(PAGE_RECT.position.x + 40, PAGE_RECT.position.y + 45)
	rule.size = Vector2(PAGE_RECT.size.x - 80, 5)
	_page.add_child(rule)

	_plate = EventPlate.new()
	_plate.position = PLATE_POS
	_page.add_child(_plate)
	_plate.setup(_event_id, _run.act, _runner.event(), _cfg, _motion_reduced(), hash(_event_id) ^ _run.run_seed)

	# Under the plate: the odds of the focused choice, like a caption.
	_hint = _ink_label("", &"micro", HORIZONTAL_ALIGNMENT_CENTER)
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.position = Vector2(PLATE_POS.x, PLATE_POS.y + _plate.size.y + 6)
	_hint.size = Vector2(_plate.size.x, 54)
	_page.add_child(_hint)

	var right := VBoxContainer.new()
	right.position = Vector2(PLATE_POS.x + _plate.size.x + 14, PLATE_POS.y)
	right.size = Vector2(PAGE_RECT.end.x - 12 - right.position.x, PAGE_RECT.end.y - 8 - PLATE_POS.y)
	right.add_theme_constant_override(&"separation", 6)
	_page.add_child(right)
	_column_w = right.size.x
	_text = TypewriterLabel.new()
	_text.chars_per_s = _db.balance_float(SEC, "events.text_chars_per_s")
	_text.theme_type_variation = &"LabelInk"
	_text.add_theme_font_size_override(&"font_size", UiThemeBuilder.live_role_size(&"body"))
	_text.custom_minimum_size = Vector2(_column_w, 86)
	right.add_child(_text)

	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override(&"separation", 4)
	right.add_child(_choices)
	_result_box = VBoxContainer.new()
	_result_box.add_theme_constant_override(&"separation", 3)
	_result_box.visible = false
	right.add_child(_result_box)

	var strip: PanelContainer = NodeUiKit.panel(NodeUiKit.strip_box())
	strip.position = Vector2(PAGE_RECT.position.x, 336)
	strip.size = Vector2(PAGE_RECT.size.x, 20)
	add_child(strip)
	_status = NodeUiKit.label("", NodeUiKit.CANDLE, &"micro")
	strip.add_child(_status)
	_refresh_status()
	if Bus.has_signal(&"settings_changed"):
		Bus.settings_changed.connect(_on_settings_changed)


## The ui.events balance section (plate ambience and page timing), or empty.
static func _events_cfg(db: GameDb) -> Dictionary:
	if db == null:
		return {}
	var v: Variant = db.balance("ui").get("events", {})
	return v if v is Dictionary else {}


func _ink_label(text: String, role: StringName, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = &"LabelInk"
	l.add_theme_font_size_override(&"font_size", UiThemeBuilder.live_role_size(role))
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# A result line printed on the page: plain lines in the theme's ink, gains,
# losses and tiers in their colour darkened until it reads on the parchment.
func _page_line(text: String, colour: Color, role: StringName) -> Label:
	var l: Label = _ink_label(text, role)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if colour != NodeUiKit.CANDLE:
		l.add_theme_color_override(&"font_color", NodeUiKit.text_colour(colour, NodeUiKit.STRAW))
	return l


func _subtitle() -> String:
	var tags: PackedStringArray = EventCatalogue.tags(_runner.event())
	var s: String = "Act %d" % _run.act
	var act_name: String = str(_db.entry(&"acts", "act_%d" % _run.act).get("name", ""))
	if not act_name.is_empty():
		s += ", " + act_name
	if not EventCatalogue.tale_only(_runner.event()).is_empty():
		s += "  ·  A Tale event"
	elif tags.has("story"):
		s += "  ·  A thread of the story"
	return s


func _motion_reduced() -> bool:
	var settings: Dictionary = Profile.data.effective_settings() if Profile.data != null else {}
	return AccessibilityApplier.motion_reduced(settings)


func _on_settings_changed(key: StringName) -> void:
	if key == &"reduce_motion" and _plate != null:
		_plate.set_reduced_motion(_motion_reduced())


func _intro() -> void:
	# The page swings in like a hanging sign (bible 7, UI motion), or only
	# fades in under Reduce motion.
	var t_s: float = float(_cfg.get("page_swing_s", 0.16))
	_page.modulate.a = 0.0
	var t := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_page, "modulate:a", 1.0, t_s * 0.9)
	if not _motion_reduced():
		_page.position.y = -6.0
		t.parallel().tween_property(_page, "position:y", 0.0, t_s)
	AudioDirector.play_sfx(&"event_open")


func _show_options() -> void:
	if _closer != null:
		_closer.rules.closable = false
	_text.reveal(_runner.text())
	_result_box.visible = false
	_choices.visible = true
	for c: Node in _choices.get_children():
		c.queue_free()
	var first: Button = null
	for v: Dictionary in _runner.option_views():
		var b: Button = _make_choice(v)
		_choices.add_child(b)
		if first == null and not b.disabled:
			first = b
	_wire_focus(_choices)
	if first != null:
		first.grab_focus.call_deferred()


func _make_choice(v: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(_column_w, 26)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.text = "  " + str(v["text"])
	b.disabled = not bool(v["available"])
	b.tooltip_text = _hint_text(v)
	b.set_meta(&"hint", _hint_text(v))
	var odds := Label.new()
	odds.set_anchors_preset(Control.PRESET_FULL_RECT)
	odds.offset_right = -8
	odds.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	odds.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	odds.add_theme_font_size_override(&"font_size", UiThemeBuilder.live_role_size(&"micro"))
	odds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not bool(v["available"]):
		odds.text = str(v["reason"])
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.ASH, NodeUiKit.DARK_OAK))
	elif bool(v["has_check"]):
		odds.text = "%s %d: need %d+, %d%%" % [String(v["stat"]).capitalize(), int(v["dc"]), int(v["need"]), roundi(float(v["chance"]) * 100.0)]
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.STAT_COLOURS.get(String(v["stat"]), NodeUiKit.CANDLE), NodeUiKit.DARK_OAK))
	elif int(v["cost_gold"]) > 0:
		odds.text = "%d gold" % int(v["cost_gold"])
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.GOLD, NodeUiKit.DARK_OAK))
	else:
		odds.text = "Certain"
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.PEWTER, NodeUiKit.DARK_OAK))
	b.add_child(odds)
	b.accessibility_name = "%s. %s" % [str(v["text"]), odds.text]
	var id := StringName(str(v["id"]))
	b.pressed.connect(_on_choice.bind(id))
	b.focus_entered.connect(_show_hint.bind(b))
	b.mouse_entered.connect(_show_hint.bind(b))
	b.set_meta(&"option_id", id)
	b.set_meta(&"warn", bool(v.get("warn_low_hp", false)))
	return b


func _hint_text(v: Dictionary) -> String:
	if not bool(v["available"]):
		return str(v["reason"])
	var s: String = ""
	if bool(v["has_check"]):
		var parts: PackedStringArray = []
		for p: Dictionary in v["parts"]:
			if int(p["value"]) != 0 or parts.is_empty():
				parts.append("%+d %s" % [int(p["value"]), str(p["label"])])
		s = "%s  ·  DC %d %s  ·  %d%% (%d%% with a Luck reroll)" % [", ".join(parts), int(v["dc"]), str(v["dc_name"]),
			roundi(float(v["chance"]) * 100.0), roundi(float(v["chance_luck"]) * 100.0)]
		if int(v.get("advantage", 0)) > 0:
			s += "  ·  Advantage"
		elif int(v.get("advantage", 0)) < 0:
			s += "  ·  Disadvantage"
	else:
		s = "No roll. The outcome is certain."
	if bool(v.get("warn_low_hp", false)):
		s += "\nYou are badly hurt, and this could end in a fight."
	return s


func _show_hint(b: Button) -> void:
	_hint.text = str(b.get_meta(&"hint", ""))
	# Ink from the theme; the low-HP warning alone is Ember red (bible 4.3).
	if bool(b.get_meta(&"warn", false)):
		_hint.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.EMBER_RED, NodeUiKit.STRAW))
	else:
		_hint.remove_theme_color_override(&"font_color")


func _on_choice(option_id: StringName) -> void:
	if _busy or _runner.state != EventRunner.State.OPEN:
		return
	_busy = true
	_text.complete()
	for c: Node in _choices.get_children():
		(c as Button).disabled = true
	var roll: RollResult = _runner.choose(option_id)
	if _runner.state != EventRunner.State.ROLLED:
		_busy = false
		_show_options()
		return
	AudioDirector.play_sfx(&"ui_confirm")
	if roll != null:
		await NodeUiKit.present_roll(self, roll, _run.luck, _reroll)
	var outcome: Dictionary = _runner.resolve()
	for f: Variant in outcome.get("flags_changed", []):
		Bus.flag_changed.emit(StringName(str(f)), EventEffects.read_flag(_db, _run, Profile.data, str(f)))
	_save_progress(outcome)
	_show_outcome(outcome)
	_busy = false


func _reroll() -> RollResult:
	return _runner.reroll() if _runner.can_reroll() else _runner.roll()


func _show_outcome(outcome: Dictionary) -> void:
	_refresh_status()
	_choices.visible = false
	_hint.text = ""
	var narration: PackedStringArray = []
	for n: Variant in outcome.get("narration", []):
		narration.append(str(n))
	_text.reveal("\n".join(narration) if not narration.is_empty() else _runner.text())
	_fill_result(outcome.get("log", []), str(outcome.get("tier", "")))
	var pending: Array = outcome.get("pending", [])
	if not pending.is_empty():
		_show_pending(pending, outcome)
		return
	_add_continue(outcome)


func _fill_result(lines: Array, tier: String) -> void:
	for c: Node in _result_box.get_children():
		c.queue_free()
	_result_box.visible = true
	if tier in ["great", "success", "failure", "fumble"]:
		var names: Dictionary = {"great": "Great success", "success": "Success", "failure": "Failure", "fumble": "Fumble"}
		var colours: Dictionary = {"great": NodeUiKit.SPARK, "success": NodeUiKit.LICHEN, "failure": NodeUiKit.EMBER_RED, "fumble": NodeUiKit.PEWTER}
		_result_box.add_child(_page_line(str(names[tier]).to_upper(), colours[tier], &"heading"))
	for l: Variant in lines:
		var line: Label = _page_line(str(l), NodeUiKit.line_colour(str(l)), &"body")
		line.modulate.a = 0.0
		_result_box.add_child(line)
		var t := create_tween()
		t.tween_interval(0.12 * float(line.get_index()))
		t.tween_property(line, "modulate:a", 1.0, 0.12)


func _show_pending(pending: Array, outcome: Dictionary) -> void:
	var p: Dictionary = pending[0]
	_result_box.add_child(_ink_label(str(p.get("prompt", "Choose")), &"body"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	_result_box.add_child(row)
	for option: Variant in p.get("options", []):
		var b := Button.new()
		var id: String = str(option)
		b.text = str(_db.spell(id).get("name", id.capitalize())) if str(p.get("kind", "")) == "spell_scroll" else id.capitalize()
		b.custom_minimum_size = Vector2(80, 24)
		b.pressed.connect(func() -> void:
			_runner.resolve_pending(p, id)
			pending.remove_at(0)
			_save_progress(outcome)
			row.queue_free()
			_result_box.add_child(_page_line(b.text + " chosen", NodeUiKit.LICHEN, &"body"))
			if pending.is_empty():
				_add_continue(outcome)
			else:
				_show_pending(pending, outcome))
		row.add_child(b)
	_wire_focus(row)
	(row.get_child(0) as Button).grab_focus.call_deferred()


func _add_continue(outcome: Dictionary) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(160, 26)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	if not bool(outcome.get("finished", true)):
		b.text = "Next hand"
		b.pressed.connect(func() -> void:
			b.queue_free()
			_show_options())
	elif not (outcome.get("start_fight", {}) as Dictionary).is_empty():
		b.text = "Fight!"
		b.pressed.connect(_finish)
	else:
		b.text = "Continue"
		b.pressed.connect(_finish)
		_offer_close()
	_result_box.add_child(b)
	b.grab_focus.call_deferred()


# The corner close button appears once the node is settled and does what
# Continue does (finger-sized on a phone). Esc stays the pause key here.
func _offer_close() -> void:
	if _closer == null:
		_closer = ModalCloser.attach(self, self, _finish, CloseRules.new(true, CloseRules.Outside.PASS))
		_closer.handle_cancel = false
	_closer.rules.closable = true


func _show_saved(saved: Dictionary) -> void:
	_text.reveal("\n".join(PackedStringArray(saved.get("narration", []))))
	_choices.visible = false
	_fill_result(saved.get("lines", []), "")
	_add_continue({"finished": true, "start_fight": saved.get("result", {}).get("start_fight", {})})


func _save_progress(outcome: Dictionary) -> void:
	var lines: Array = []
	var narration: Array = []
	var prev: Dictionary = _run.node_state.get("event", {})
	if str(prev.get("node_id", "")) == _run.node_id:
		lines = prev.get("lines", [])
		narration = prev.get("narration", [])
	lines.append_array(outcome.get("log", []))
	narration.append_array(outcome.get("narration", []))
	_run.node_state["event"] = {"node_id": _run.node_id, "event_id": _event_id,
		"resolved": _runner.state == EventRunner.State.RESOLVED, "result": _runner.completion_result(),
		"lines": lines, "narration": narration}
	if not _demo:
		SaveService.request_save(&"node_choice")


func _finish() -> void:
	if _busy:
		return
	_busy = true
	AudioDirector.play_sfx(&"ui_confirm")
	var result: Dictionary = _run.node_state.get("event", {}).get("result", _runner.completion_result())
	_runner.close()
	RunState.flow.complete_node(result)
	if _demo:
		SceneRouter.go(&"title")


func _refresh_status() -> void:
	_status.text = NodeUiKit.status_text(_run, EconomyRules.luck_cap(_db))


func _wire_focus(box: Container) -> void:
	var buttons: Array[Button] = []
	for c: Node in box.get_children():
		if c is Button and not (c as Button).disabled:
			buttons.append(c)
	for i: int in buttons.size():
		var prev: Button = buttons[(i - 1 + buttons.size()) % buttons.size()]
		var next: Button = buttons[(i + 1) % buttons.size()]
		buttons[i].focus_neighbor_top = buttons[i].get_path_to(prev)
		buttons[i].focus_neighbor_bottom = buttons[i].get_path_to(next)
		buttons[i].focus_neighbor_left = buttons[i].get_path_to(prev)
		buttons[i].focus_neighbor_right = buttons[i].get_path_to(next)
		buttons[i].focus_previous = buttons[i].get_path_to(prev)
		buttons[i].focus_next = buttons[i].get_path_to(next)
