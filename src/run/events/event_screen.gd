extends Control
## Composition root of the Event node (scene id "event", events.md).
## Reads RunState, Profile and GameData; builds an [EventRunner] and lays the
## event out as a page of an illustrated tale: a parchment leaf (theme
## PanelParchment) with the title and a printer's rule, the painted plate
## ([EventPlate], the plate at [method EventArt.path], with the procedural
## [EventVignette] as fallback) and its odds caption ([EventCaption], with
## the stat's icon), then the typewriter text and the choices with their stat
## icon and odds ("DC 12: need 11+, 50%"). [EventPageDressing] rules the
## margin, stains the leaf and pins its corners.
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
## the typewriter to finish). [code]--skip-roll[/code] resolves a check
## without the roll panel, [code]--fx-slow=N[/code] stretches the outcome
## feedback N times, [code]--text=125|150[/code] and
## [code]--reduce-motion[/code] set those options (evidence shots).
##
## Outcome (polish A p3, [EventOutcomeLines], balance ui.events.outcome):
## once a choice resolves a stamp lands under the plate (PASSED or FAILED
## for a check, a plain wax seal for a certain choice), then each reward or
## cost line appears in turn with its icon; HP, gold and Luck lines send the
## icon to the status strip, where the number ticks. Reduce motion: nothing
## drops or flies, lines fade in and the numbers change at once.
## Cues fired: event_open, ui_confirm, event_stamp_pass, event_stamp_fail,
## coins, pickup.

const SEC: String = "economy"
## The parchment page (viewport px) and where its plate sits: the plate and
## its caption are centred in the band between the title rule and the footer
## rule, so no quarter of the leaf is left empty.
const PAGE_RECT := Rect2(8, 4, 624, 328)
const PLATE_POS := Vector2(20, 69)
## The band the page's content is centred in (viewport y), and the footer rule.
const CONTENT_TOP: float = 54.0
const CONTENT_BOTTOM: float = 314.0
const FOOTER_Y: float = 318.0
const FOOTER_W: float = 120.0
## Caption under the plate: gap above it, height of one line, the stat icon.
const CAPTION_GAP: float = 4.0
const CAPTION_LINE_H: float = 17.0
const ICON_PX: int = 16
## Where the one dried ale ring sits (viewport px, its top-left): bottom
## right of the leaf, off the page's axis (round 3 critics: two mirrored
## stains read as a pattern).
const STAINS: Array[Vector2] = [Vector2(584, 298)]
## Gap between the plate and the text column, and the column's right inset.
const COLUMN_GAP: float = 14.0
const COLUMN_RIGHT_PAD: float = 12.0
## Theme type variation per text role on the parchment (round 3 decision 1:
## text sizes come from the theme, never from overrides here).
const INK_VARIATION: Dictionary[StringName, StringName] = {
	&"title": &"LabelInkTitle", &"heading": &"LabelInkHeading", &"body": &"LabelInk", &"micro": &"LabelInkMicro",
}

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
var _act_line: Label
var _text: TypewriterLabel
var _choices: VBoxContainer
var _hint: Label
var _hint_row: HBoxContainer
var _hint_icon: TextureRect
var _hint_more: Label
## What the focused option does (and the low-HP warning), under the stats
## line in the text column, where there is room for it in the larger face.
var _outcome: RichTextLabel
var _outcome_on: bool = false
var _result_box: VBoxContainer
var _status: Label
var _gold_label: Label
var _luck_box: HBoxContainer
## The player's four stats in the status strip, the focused check's stat
## underlined (playtest 2026-12-06: stats were nowhere on this screen).
var _stats: RichTextLabel
var _preview: EventOutcomePreview
var _focus_stat: StringName = &""
var _busy: bool = false
var _closer: ModalCloser
var _stamp: _EventStamp
var _coin: PixelIcon
var _fx: Control
## ui.events.outcome timing.
var _out_cfg: Dictionary = {}
## HP, gold and Luck as the strip shows them while an outcome plays out
## (empty: the run's own values).
var _shown: Dictionary = {}
var _outcome_tween: Tween
var _fx_slow: float = 1.0


func _ready() -> void:
	# A relic won here is revealed on this page, not held back for the map.
	RelicRevealLayer.attach.call_deferred(self)
	_db = GameData.db
	_demo = NodeUiKit.ensure_demo_run(_db)
	_run = RunState.data
	_tale_id = _run.tale_id
	NodeUiKit.apply_debug_settings()
	if OS.is_debug_build():
		_fx_slow = maxf(1.0, float(NodeUiKit.user_args().get("fx-slow", "1")))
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
	var plate_w: float = float(EventArt.PLATE_SIZE.x + EventPlate.FRAME * 2)
	var dressing := EventPageDressing.new()
	dressing.setup(PAGE_RECT, PLATE_POS.x + plate_w + 7.0, STAINS, CONTENT_TOP + 2.0, CONTENT_BOTTOM)
	_page.add_child(dressing)

	_title = _ink_label(_runner.title(), &"title", HORIZONTAL_ALIGNMENT_CENTER)
	_title.position = Vector2(PAGE_RECT.position.x + 12, PAGE_RECT.position.y + 6)
	_title.size = Vector2(PAGE_RECT.size.x - 24, 24)
	_page.add_child(_title)
	_act_line = _ink_label(_subtitle(), &"micro", HORIZONTAL_ALIGNMENT_CENTER)
	_act_line.position = Vector2(PAGE_RECT.position.x + 12, PAGE_RECT.position.y + 29)
	_act_line.size = Vector2(PAGE_RECT.size.x - 24, 14)
	_page.add_child(_act_line)
	var rule := EventPageRule.new()
	rule.position = Vector2(PAGE_RECT.position.x + 40, PAGE_RECT.position.y + 45)
	rule.size = Vector2(PAGE_RECT.size.x - 80, 5)
	_page.add_child(rule)

	_plate = EventPlate.new()
	_plate.position = PLATE_POS
	_page.add_child(_plate)
	_plate.setup(_event_id, _run.act, _runner.event(), _cfg, _motion_reduced(), hash(_event_id) ^ _run.run_seed)

	# Under the plate: the odds of the focused choice, like a caption, with
	# the stat's icon ahead of it (bible 4.3: the shape backs up the colour).
	var cap_y: float = PLATE_POS.y + _plate.size.y + CAPTION_GAP
	_hint_row = HBoxContainer.new()
	_hint_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_hint_row.add_theme_constant_override(&"separation", 3)
	_hint_row.position = Vector2(PLATE_POS.x, cap_y)
	_hint_row.size = Vector2(_plate.size.x, CAPTION_LINE_H)
	_hint_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.add_child(_hint_row)
	_hint_icon = _stat_icon(&"")
	_hint_row.add_child(_hint_icon)
	_hint = _ink_label("", &"micro", HORIZONTAL_ALIGNMENT_CENTER)
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_row.add_child(_hint)
	_hint_more = _ink_label("", &"micro", HORIZONTAL_ALIGNMENT_CENTER)
	_hint_more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_more.position = Vector2(PLATE_POS.x, cap_y + CAPTION_LINE_H)
	_hint_more.size = Vector2(_plate.size.x, CAPTION_LINE_H * 2.0)
	_page.add_child(_hint_more)
	_set_hint_visible(false)
	# The outcome's stamp lands where the caption was (the caption belongs
	# to the choices, which are gone by then).
	_stamp = _EventStamp.new()
	_stamp.position = Vector2(PLATE_POS.x, cap_y)
	_stamp.size = Vector2(_plate.size.x, CAPTION_LINE_H * 2.0)
	_stamp.visible = false
	_page.add_child(_stamp)
	var out_cfg: Variant = _cfg.get("outcome", {})
	_out_cfg = out_cfg if out_cfg is Dictionary else {}

	var footer := EventPageRule.new()
	footer.position = Vector2(roundf(PAGE_RECT.get_center().x - FOOTER_W / 2.0), FOOTER_Y)
	footer.size = Vector2(FOOTER_W, 5)
	_page.add_child(footer)

	# The text column starts level with the plate's top in every layout
	# (round 3 critic B: it used to float with the number of options).
	var col: Rect2 = EventPageLayout.text_column(Rect2(PLATE_POS, _plate.size), PAGE_RECT, CONTENT_BOTTOM,
		COLUMN_GAP, COLUMN_RIGHT_PAD)
	var right := VBoxContainer.new()
	right.position = col.position
	right.size = col.size
	right.alignment = BoxContainer.ALIGNMENT_BEGIN
	right.add_theme_constant_override(&"separation", 6)
	_page.add_child(right)
	_column_w = right.size.x
	_text = TypewriterLabel.new()
	_text.chars_per_s = _db.balance_float(SEC, "events.text_chars_per_s")
	_text.theme_type_variation = &"LabelInk"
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
	strip.add_child(_build_footer())
	var outcomes: Variant = _db.balance("onboarding").get("event_outcomes", {}) if _db.balance_sections().has("onboarding") else {}
	_preview = EventOutcomePreview.new(outcomes if outcomes is Dictionary else {})
	_stats = RichTextLabel.new()
	_stats.bbcode_enabled = true
	_stats.fit_content = true
	_stats.scroll_active = false
	_stats.autowrap_mode = TextServer.AUTOWRAP_OFF
	_stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stats.add_theme_font_size_override(&"normal_font_size", UiThemeBuilder.live_role_size(&"micro"))
	_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stats.visible = bool(_preview.cfg.get("show_stats", true))
	# Under the choices, where the decision is made (the strip's right half
	# belongs to the key hints).
	_choices.add_sibling(_stats)
	_outcome = RichTextLabel.new()
	_outcome.bbcode_enabled = true
	_outcome.fit_content = true
	_outcome.scroll_active = false
	_outcome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outcome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outcome.add_theme_font_size_override(&"normal_font_size", UiThemeBuilder.live_role_size(&"micro"))
	_outcome.add_theme_color_override(&"default_color", get_theme_color(&"font_color", &"LabelInk"))
	_outcome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outcome.visible = false
	_stats.add_sibling(_outcome)
	# Icons on their way to the status strip, above everything on the page.
	_fx = Control.new()
	_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fx)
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
	l.theme_type_variation = INK_VARIATION.get(role, &"LabelInk")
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
	_settle_outcome()
	_stamp.visible = false
	_text.reveal(_runner.text())
	_result_box.visible = false
	_choices.visible = true
	_stats.visible = bool(_preview.cfg.get("show_stats", true))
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
	b.set_meta(&"view", v)
	# The odds sit at the right of the button, the stat's icon ahead of them.
	var tail := HBoxContainer.new()
	tail.set_anchors_preset(Control.PRESET_FULL_RECT)
	tail.offset_right = -8
	tail.alignment = BoxContainer.ALIGNMENT_END
	tail.add_theme_constant_override(&"separation", 3)
	tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tail)
	tail.add_child(_stat_icon(EventCaption.stat(v)))
	var odds := Label.new()
	odds.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	odds.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	odds.theme_type_variation = &"LabelMicro"
	odds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not bool(v["available"]):
		odds.text = str(v["reason"])
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.ASH, NodeUiKit.DARK_OAK))
	elif bool(v["has_check"]):
		# The icon names the stat, so the odds keep to the numbers.
		odds.text = "DC %d: need %d+, %d%%" % [int(v["dc"]), int(v["need"]), roundi(float(v["chance"]) * 100.0)]
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.STAT_COLOURS.get(String(v["stat"]), NodeUiKit.CANDLE), NodeUiKit.DARK_OAK))
	elif int(v["cost_gold"]) > 0:
		odds.text = "%d gold" % int(v["cost_gold"])
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.GOLD, NodeUiKit.DARK_OAK))
	else:
		odds.text = "Certain"
		odds.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.PEWTER, NodeUiKit.DARK_OAK))
	tail.add_child(odds)
	b.accessibility_name = "%s. %s" % [str(v["text"]), str(v.get("label", odds.text)) if bool(v["has_check"]) else odds.text]
	var id := StringName(str(v["id"]))
	b.pressed.connect(_on_choice.bind(id))
	b.focus_entered.connect(_show_hint.bind(b))
	b.mouse_entered.connect(_show_hint.bind(b))
	b.set_meta(&"option_id", id)
	b.set_meta(&"warn", bool(v.get("warn_low_hp", false)))
	return b


# The whole caption as one string (the choice's tooltip).
func _hint_text(v: Dictionary) -> String:
	var s: String = EventCaption.text(v)
	if EventCaption.warns(v):
		s += "\n" + EventCaption.LOW_HP
	return s


# A stat icon at 1x for the caption or a choice (empty and hidden for none).
func _stat_icon(stat: StringName) -> TextureRect:
	var r := TextureRect.new()
	r.custom_minimum_size = Vector2(ICON_PX, ICON_PX)
	r.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.texture = StatIcons.texture(stat) if stat != &"" else null
	r.visible = r.texture != null
	return r


func _show_hint(b: Button) -> void:
	var v: Dictionary = b.get_meta(&"view", {})
	var stat: StringName = EventCaption.stat(v)
	_hint_icon.texture = StatIcons.texture(stat) if stat != &"" else null
	_hint_icon.visible = _hint_icon.texture != null
	# One line when it fits beside the icon; else the odds go to a second
	# line whole, so no lone word wraps on its own.
	var one: String = EventCaption.text(v)
	var room: float = _plate.size.x - (float(ICON_PX) + 3.0 if _hint_icon.visible else 0.0)
	var font: Font = _hint.get_theme_font(&"font")
	var fsize: int = _hint.get_theme_font_size(&"font_size")
	var more: PackedStringArray = []
	if font == null or font.get_string_size(one, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x <= room:
		_hint.text = one
	else:
		var l: PackedStringArray = EventCaption.lines(v)
		_hint.text = l[0]
		more.append(l[1])
	_hint_more.text = "\n".join(more)
	# What the option does, so the choice is an informed one, in the text
	# column under the stats line (the caption keeps to the odds).
	var lines: PackedStringArray = []
	if EventCaption.warns(v):
		# The low-HP warning alone is Ember red (bible 4.3).
		lines.append("[color=#%s]%s[/color]" % [NodeUiKit.text_colour(NodeUiKit.EMBER_RED, NodeUiKit.STRAW).to_html(false), EventCaption.LOW_HP])
	var outcome: String = _preview.summary(_option_record(str(v.get("id", ""))))
	if _is_best_check(v):
		outcome = str((_preview.cfg.get("labels", {}) as Dictionary).get("best", "Your best odds here")) + ". " + outcome
	if not outcome.is_empty():
		# Keep a number with its unit ("8% HP", "45 gold") on one line.
		for unit: String in [" HP", " gold", " Luck", " Embers"]:
			outcome = outcome.replace(unit, "\u00a0" + unit.strip_edges())
		lines.append(outcome.replace("[", "[lb]"))
	_outcome.text = "\n".join(lines)
	_outcome_on = not lines.is_empty()
	_focus_stat = stat
	_refresh_status()
	_set_hint_visible(true)


# The raw option record for [param id] in the current round ({} if none).
func _option_record(id: String) -> Dictionary:
	for o: Dictionary in _runner.options():
		if str(o.get("id", "")) == id:
			return o
	return {}


# True when [param v] is a check and has the best odds of two or more checks.
func _is_best_check(v: Dictionary) -> bool:
	if not bool(v.get("has_check", false)) or not bool(v.get("available", false)):
		return false
	var checks: int = 0
	var best: float = -1.0
	for o: Dictionary in _runner.option_views():
		if bool(o.get("has_check", false)) and bool(o.get("available", false)):
			checks += 1
			best = maxf(best, float(o["chance"]))
	return checks >= 2 and float(v["chance"]) >= best


func _set_hint_visible(on: bool) -> void:
	_hint_row.visible = on
	_hint_more.visible = on
	if _outcome != null:
		_outcome.visible = on and _outcome_on


func _on_choice(option_id: StringName) -> void:
	if _busy or _runner.state != EventRunner.State.OPEN:
		return
	_busy = true
	_text.complete()
	# The caption belonged to the focused choice; the roll panel speaks now.
	_set_hint_visible(false)
	for c: Node in _choices.get_children():
		(c as Button).disabled = true
	var roll: RollResult = _runner.choose(option_id)
	if _runner.state != EventRunner.State.ROLLED:
		_busy = false
		_show_options()
		return
	AudioDirector.play_sfx(&"ui_confirm")
	if roll != null:
		# The roll panel's top edge would cut the act line in half (round 3
		# decision 6): the line hides while the panel is open.
		_act_line.visible = EventPageLayout.act_line_visible(true)
		if not (OS.is_debug_build() and NodeUiKit.user_args().has("skip-roll")):
			await NodeUiKit.present_roll(self, roll, _run.luck, _reroll)
		_act_line.visible = EventPageLayout.act_line_visible(false)
	# What the strip showed before the outcome: the numbers tick from here.
	var before: Dictionary = {"hp": _run.hp, "gold": _run.gold, "luck": _run.luck}
	var outcome: Dictionary = _runner.resolve()
	outcome["before"] = before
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
	_stats.visible = false
	_set_hint_visible(false)
	var narration: PackedStringArray = []
	for n: Variant in outcome.get("narration", []):
		narration.append(str(n))
	_text.reveal("\n".join(narration) if not narration.is_empty() else _runner.text())
	_fill_result(outcome.get("log", []), str(outcome.get("tier", "")), outcome.get("before", {}))
	var pending: Array = outcome.get("pending", [])
	if not pending.is_empty():
		_show_pending(pending, outcome)
		return
	_add_continue(outcome)


# Fills the result box with [param lines]. With [param before] (the strip's
# HP, gold and Luck before the outcome) the outcome is played out: the stamp
# for [param tier], then the lines one at a time ([EventOutcomeLines]);
# without it (a reloaded page) everything is simply there.
func _fill_result(lines: Array, tier: String, before: Dictionary = {}) -> void:
	_settle_outcome()
	for c: Node in _result_box.get_children():
		c.queue_free()
	_result_box.visible = true
	var animate: bool = not before.is_empty()
	# The stamp says passed or failed; the page adds the rarer tiers in words.
	if tier in ["great", "fumble"]:
		var names: Dictionary = {"great": "Great success", "fumble": "Fumble"}
		var colours: Dictionary = {"great": NodeUiKit.SPARK, "fumble": NodeUiKit.PEWTER}
		_result_box.add_child(_page_line(str(names[tier]).to_upper(), colours[tier], &"heading"))
	var reduced: bool = _motion_reduced()
	var plan: Array[Dictionary] = EventOutcomeLines.plan(lines, tier if animate else "", _out_cfg, reduced)
	var rows: Dictionary = {}
	for step: Dictionary in plan:
		if str(step["kind"]) != EventOutcomeLines.KIND_LINE:
			continue
		var row: HBoxContainer = _result_row(step)
		row.modulate.a = 0.0 if animate else 1.0
		_result_box.add_child(row)
		rows[int(step["index"])] = row
	if not animate:
		_stamp.visible = false
		return
	_shown = before.duplicate()
	_refresh_status()
	_outcome_tween = create_tween()
	var at: float = 0.0
	for step: Dictionary in plan:
		# Never in the same frame the rows were made: they are laid out first.
		_outcome_tween.tween_interval(maxf((float(step["at"]) - at) * _fx_slow, 0.02))
		at = float(step["at"])
		if str(step["kind"]) == EventOutcomeLines.KIND_STAMP:
			_outcome_tween.tween_callback(_land_stamp.bind(step))
		else:
			_outcome_tween.tween_callback(_reveal_line.bind(step, rows[int(step["index"])]))
	# Whatever the lines added up to, the strip ends on the run's own values.
	_outcome_tween.tween_interval((_o("fly_s", 0.36) + _o("tick_s", 0.3)) * _fx_slow + 0.1)
	_outcome_tween.tween_callback(_settle_outcome)


# An outcome timing value (balance ui.events.outcome).
func _o(key: String, fallback: float) -> float:
	return float(_out_cfg.get(key, fallback))


# Ends any outcome still playing: the strip shows the run's values again.
func _settle_outcome() -> void:
	if _outcome_tween != null:
		_outcome_tween.kill()
		_outcome_tween = null
	if not _shown.is_empty():
		_shown = {}
		_refresh_status()


# One result line: its icon (an empty 0 px slot for a plain line), then the
# words in their colour.
func _result_row(step: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.texture = _line_icon(step)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.visible = icon.texture != null
	row.add_child(icon)
	var text: String = str(step["text"])
	var l: Label = _page_line(text, NodeUiKit.line_colour(text), &"body")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size = Vector2(_column_w - 30.0, 0)
	row.add_child(l)
	return row


# The texture of a result line's icon (null for none).
func _line_icon(step: Dictionary) -> Texture2D:
	match str(step.get("icon", "")):
		"":
			return null
		"luck":
			return LuckToken.texture(true)
		"relic":
			for r: Dictionary in _db.pool(&"relics"):
				if str(r.get("name", "")) == str(step.get("name", "")):
					return NodeUiKit.entry_icon("relic", str(r.get("id", "")))
			return null
	return PixelIcon.make_texture(StringName(str(step["icon"])))


# The stamp comes down under the plate: three whole-pixel steps and a 1 px
# press (a fade under Reduce motion).
func _land_stamp(step: Dictionary) -> void:
	_stamp.setup(str(step.get("text", "")), bool(step.get("pass", true)), bool(step.get("seal", false)))
	_stamp.visible = true
	AudioDirector.play_sfx(StringName(str(step.get("cue", ""))))
	var t := _stamp.create_tween()
	if _motion_reduced():
		_stamp.drop = 0.0
		_stamp.modulate.a = 0.0
		t.tween_property(_stamp, "modulate:a", 1.0, _o("reduced_fade_s", 0.15))
		return
	_stamp.modulate.a = 1.0
	_stamp.drop = -6.0
	for d: float in [-3.0, 1.0, 0.0]:
		t.tween_interval(_o("stamp_s", 0.18) * _fx_slow / 3.0)
		t.tween_callback(func() -> void: _stamp.drop = d)


# A result line appears; an HP, gold or Luck line then sends its icon to the
# status strip, where the number ticks (at once under Reduce motion).
func _reveal_line(step: Dictionary, row: HBoxContainer) -> void:
	if not is_instance_valid(row):
		return
	if _motion_reduced():
		row.create_tween().tween_property(row, "modulate:a", 1.0, _o("reduced_fade_s", 0.15))
	else:
		row.modulate.a = 1.0
	var stat: String = str(step.get("stat", ""))
	if not EventOutcomeLines.STRIP_STATS.has(stat) or int(step.get("amount", 0)) == 0:
		return
	var amount: int = int(step["amount"])
	var icon: TextureRect = row.get_child(0) as TextureRect
	if not bool(step.get("fly", false)) or icon.texture == null:
		_tick_stat(stat, amount, true)
		return
	var fly := TextureRect.new()
	fly.texture = icon.texture
	fly.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fly.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.add_child(fly)
	var from: Vector2 = icon.global_position - _fx.global_position + (icon.size - icon.texture.get_size()) * 0.5
	var target: Control = _strip_target(stat)
	var to: Vector2 = target.global_position - _fx.global_position + (target.size - icon.texture.get_size()) * 0.5
	fly.position = from.round()
	var arc: float = _o("fly_arc_px", 18.0)
	var steps: int = int(_o("fly_steps", 10.0))
	var t := fly.create_tween()
	t.tween_method(func(k: float) -> void: fly.position = NodeUiKit.arc_point(from, to, arc, steps, k), 0.0, 1.0, _o("fly_s", 0.36) * _fx_slow)
	t.tween_callback(func() -> void:
		AudioDirector.play_sfx(&"coins" if stat == "gold" else &"pickup")
		_tick_stat(stat, amount, false))
	t.tween_callback(fly.queue_free)


# Where a flying icon lands in the status strip.
func _strip_target(stat: String) -> Control:
	match stat:
		"gold":
			return _coin
		"luck":
			return _luck_box
	return _status


# The strip's [param stat] moves by [param amount]: in whole ticks, or at
# once with [param instant].
func _tick_stat(stat: String, amount: int, instant: bool) -> void:
	if _shown.is_empty():
		return
	var from: int = int(_shown.get(stat, 0))
	var to: int = from + amount
	var steps: int = 1 if instant or stat == "luck" else maxi(1, mini(absi(amount), int(_o("tick_steps", 6.0))))
	var t := create_tween()
	for i: int in range(1, steps + 1):
		t.tween_callback(func() -> void:
			if _shown.is_empty():
				return
			_shown[stat] = EventOutcomeLines.tick_value(from, to, i, steps)
			_refresh_status())
		t.tween_interval(_o("tick_s", 0.3) * _fx_slow / float(steps))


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
	_stats.visible = false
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
	_settle_outcome()
	AudioDirector.play_sfx(&"ui_confirm")
	var result: Dictionary = _run.node_state.get("event", {}).get("result", _runner.completion_result())
	_runner.close()
	RunState.flow.complete_node(result)
	if _demo:
		SceneRouter.go(&"title")


# The footer strip: HP as text, gold behind the HUD's coin, Luck as the HUD's
# horseshoes (filled, then empty sockets up to the cap), so the page and the
# HUD say the same thing the same way (round 3 critic B, bible 7).
# The row sits at the strip's left end: the key hint bar holds the right
# half of the same strip.
func _build_footer() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override(&"separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_strip_gap())
	_status = _strip_label()
	row.add_child(_status)
	row.add_child(_strip_gap())
	var coin := PixelIcon.new()
	coin.icon = &"coin"
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(coin)
	_coin = coin
	_gold_label = _strip_label()
	row.add_child(_gold_label)
	row.add_child(_strip_gap())
	row.add_child(_strip_label("Luck"))
	_luck_box = HBoxContainer.new()
	_luck_box.add_theme_constant_override(&"separation", 2)
	_luck_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_luck_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_luck_box)
	return row


func _strip_label(text: String = "") -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = &"LabelMicro"
	l.add_theme_color_override(&"font_color", NodeUiKit.CANDLE)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _strip_gap() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(14, 1)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _refresh_status() -> void:
	# While an outcome plays out the strip shows the ticking values.
	var hp: int = int(_shown.get("hp", _run.hp))
	var gold: int = int(_shown.get("gold", _run.gold))
	var luck: int = int(_shown.get("luck", _run.luck))
	_status.text = "HP %d/%d" % [clampi(hp, 0, _run.max_hp), _run.max_hp]
	_gold_label.text = NodeUiKit.gold_text(maxi(gold, 0))
	for c: Node in _luck_box.get_children():
		c.queue_free()
	for filled: bool in EventPageLayout.luck_slots(luck, EconomyRules.luck_cap(_db)):
		var shoe := TextureRect.new()
		shoe.texture = LuckToken.texture(filled)
		shoe.stretch_mode = TextureRect.STRETCH_KEEP
		shoe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_luck_box.add_child(shoe)
	if _stats != null and _stats.visible:
		_stats.text = _stats_bbcode()


# "Might +1  Finesse +0  Wits +0  Charm +0", each in its stat colour, with
# the focused check's stat underlined. Values are the full check modifier
# (stat, Background, perks and relics), the number a check adds to the d20.
func _stats_bbcode() -> String:
	var parts: PackedStringArray = []
	for stat: String in ["might", "finesse", "wits", "charm"]:
		var mod: int = int(_runner.check_modifiers(StringName(stat)).get("modifier", 0))
		var col: Color = NodeUiKit.text_colour(NodeUiKit.STAT_COLOURS.get(stat, NodeUiKit.CANDLE), NodeUiKit.STRAW)
		var t: String = "%s %+d" % [stat.capitalize(), mod]
		if StringName(stat) == _focus_stat:
			t = "[u]%s[/u]" % t
		parts.append("[color=#%s]%s[/color]" % [col.to_html(false), t])
	return "[center][color=#%s]You:[/color]  %s[/center]" % [NodeUiKit.text_colour(NodeUiKit.DARK_OAK, NodeUiKit.STRAW).to_html(false), "   ".join(parts)]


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


## The outcome's mark on the page, in ink where the caption was: a boxed
## PASSED or FAILED for a check, a plain wax seal with a tick for a certain
## choice. Drawn on whole pixels; [member drop] offsets it while it lands.
class _EventStamp:
	extends Control

	var text: String = ""
	var passed: bool = true
	var seal: bool = false
	var drop: float = 0.0:
		set(v):
			drop = v
			queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	## Sets what the stamp says: [param p_text] in a box, green ink when
	## [param p_passed] and red when not, or a wordless seal with [param p_seal].
	func setup(p_text: String, p_passed: bool, p_seal: bool) -> void:
		text = p_text
		passed = p_passed
		seal = p_seal
		queue_redraw()

	func _draw() -> void:
		var paper: Color = NodeUiKit.STRAW
		var ink: Color = NodeUiKit.text_colour(NodeUiKit.MOSS if passed else NodeUiKit.EMBER_RED, paper)
		var centre := Vector2(roundf(size.x * 0.5), roundf(size.y * 0.5 + drop))
		if seal:
			# A wax seal: a round of Blood wax with a lit rim and a tick.
			var r: int = 9
			for y: int in range(-r, r + 1):
				var w: float = floorf(sqrt(float(r * r - y * y)))
				draw_rect(Rect2(centre.x - w, centre.y + float(y), w * 2.0 + 1.0, 1.0), NodeUiKit.BLOOD)
				if y < -2:
					draw_rect(Rect2(centre.x - w, centre.y + float(y), 2.0, 1.0), NodeUiKit.EMBER_RED)
			for p: Vector2 in [Vector2(-4, 0), Vector2(-3, 1), Vector2(-2, 2), Vector2(-1, 3), Vector2(0, 2), Vector2(1, 1), Vector2(2, 0), Vector2(3, -1), Vector2(4, -2), Vector2(5, -3)]:
				draw_rect(Rect2(centre + p, Vector2(1, 2)), paper)
			return
		var font: Font = get_theme_font(&"font", &"LabelInkHeading")
		var fs: int = get_theme_font_size(&"font_size", &"LabelInkHeading")
		var tw: float = ceilf(font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x)
		var th: float = ceilf(font.get_height(fs))
		var box := Rect2(roundf(centre.x - tw * 0.5 - 8.0), roundf(centre.y - th * 0.5 - 2.0), tw + 16.0, th + 4.0)
		# A double rule, like a rubber stamp's border.
		draw_rect(box, ink, false, 1.0)
		draw_rect(box.grow(-2.0), Color(ink, 0.55), false, 1.0)
		draw_string(font, Vector2(box.position.x + 8.0, roundf(box.position.y + 2.0 + font.get_ascent(fs))), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs, ink)

