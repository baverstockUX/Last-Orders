extends Control
## Composition root of the run results screen (architecture 6.1 id
## [code]run_results[/code]; foundation-api.md 6.5). Reads
## [code]RunState.data.last_result[/code], which survives the deletion of
## run.json, and shows the night as a staged page, then returns to the tavern.
##
## The page, left to right: the burnt ledger (outcome ribbon, the night's
## rows, the Embers payout, the seed and a wax seal), and beside it the
## killer's card ("Felled by ...", or the hero under a crown after a win,
## [ResultsKillerCard]) above Mara and her one-line verdict
## ([ResultsVerdict]). Rows that beat the player's previous best wear a
## "New best" mark ([ResultsBests], kept in [member ProfileData.bests]).
##
## The reveal ([ResultsReveal]) writes the rows in one at a time with a tick
## and a count-up, counts the Embers, stamps the seal and lets Mara speak.
## Confirm (the button, cancel, or a tap on the page) skips to the end while
## it runs; the next confirm goes back to the tavern. Reduce motion lands
## everything at once. Words, timings, sounds and Mara's lines are data:
## [code]balance.ui.results[/code].
##
## As it opens it plays the run's stinger ([StingerChoice]); the scene keeps
## the run's music. After the ending, the class reveal card shows first and
## the page writes itself once the card is closed.
##
## Debug builds routed here with no result show a sample night:
## [code]--demo=[/code] death (default), victory, abandon, reveal (the class
## card), boss, elite, hazard, unknown, first (died in the first room);
## [code]--results-killer=<enemy id>[/code] names the killer;
## [code]--results-best[/code] stages a night that beats old bests;
## [code]--results-at=<seconds>[/code] holds the reveal at that moment;
## [code]--text=<pct>[/code], [code]--reduce-motion[/code] and
## [code]--reduce-flashing[/code] set those settings. With
## [code]--shot=<png> --shot-delay=<s>[/code] the screen is saved and the
## game quits ([UiShot]).

## balance.ui section and block.
const SEC: String = "ui"
const BLOCK: String = "results"
## Gap between ledger lines (px).
const ROW_SEP: int = 2
## Seconds a row takes to fade in as it starts.
const ROW_FADE_S: float = 0.08
## Gap between Mara's portrait and her note (px).
const MARA_GAP: int = 4
## Where the seal's centre sits from the page's top left corner when it is
## stamped there (px).
const SEAL_CORNER := Vector2(10, 12)

var _result: Dictionary = {}
var _cfg: Dictionary = {}
var _words: Dictionary = {}
var _page_text: Dictionary = {}
var _marks: Array[String] = []
var _who: Dictionary = {}
var _verdict: String = ""
var _reveal: ResultsReveal = ResultsReveal.new()
var _running: bool = false
var _hold_at: float = -1.0
var _reduced: bool = false
var _no_flash: bool = false
var _demo: bool = false
var _seal_on_corner: bool = false

var _page: PanelContainer
var _title: PanelContainer
var _sub_label: Label
var _parts_label: Label
var _footer_row: HBoxContainer
var _mara_portrait: TextureRect
var _mara_note: PanelContainer
var _mara_plate: Label
var _row_views: Array[Dictionary] = []
var _embers_label: Label
var _embers_best: Control
var _seal: ResultsSeal
var _killer_card: ResultsKillerCard
var _mara: Control
var _verdict_label: Label
var _button: Button


func _ready() -> void:
	RunState.flow.credit_if_ended()
	_result = RunState.data.last_result
	if _result.is_empty():
		if not OS.is_debug_build():
			# Called while the router is still fading this scene in: wait, or
			# the request is refused and the screen stays empty.
			while SceneRouter.is_transitioning():
				await get_tree().process_frame
			SceneRouter.go(&"tavern")
			return
		_demo = true
		_debug_settings()
		_result = _demo_result(RunShot.arg("demo"))
	var block: Variant = GameData.db.balance_value(SEC, BLOCK, {})
	_cfg = block if block is Dictionary else {}
	_words = _sub(_cfg, "words")
	var settings: Dictionary = UiThemeBuilder.live_settings()
	_reduced = AccessibilityApplier.motion_reduced(settings)
	_no_flash = AccessibilityApplier.reduce_flashing(settings)
	_settle_bests()
	_compose()
	_build()
	AudioDirector.play_stinger(StingerChoice.for_outcome(str(_result.get("outcome", StingerChoice.OUTCOME_DEATH))))
	# One frame for the theme and the containers to settle, then the page is
	# fitted to its rects (big text sizes) and the reveal planned for the
	# rows that stayed. Nothing shows before that: the reveal starts hidden.
	_reveal.plan(_sub(_cfg, "reveal"), _row_views.size(), _verdict.length(), false)
	_write()
	await get_tree().process_frame
	_fit()
	_reveal.plan(_sub(_cfg, "reveal"), _row_views.size(), _verdict.length(), _reduced)
	_write()
	var card: RevealCard = _class_reveal()
	if card == null:
		_begin()
	else:
		card.closed.connect(_begin)


func _process(delta: float) -> void:
	if not _running:
		return
	var began: Array[String] = _reveal.advance(delta) if _hold_at < 0.0 else _reveal.seek(_hold_at)
	for id: String in began:
		_cue_for(id)
	_write()
	if _reveal.is_done():
		_running = false
		_settled()


# After the ending, the class the finished story unlocked
# (veterans-and-classes.md rule 8). Debug: --demo=reveal shows it.
func _class_reveal() -> RevealCard:
	var demo: String = "hedge_witch" if OS.is_debug_build() and RunShot.arg("demo") == "reveal" else ""
	var card: RevealCard = LegacyCards.class_reveal(GameData.db, Profile.data, demo)
	if card == null:
		return null
	add_child(card)
	if demo.is_empty():
		SaveService.request_save(&"class_reveal")
	return card


# Debug settings for evidence captures (see the header).
func _debug_settings() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.has("--reduce-motion"):
		Profile.data.set_setting("reduce_motion", true)
	if args.has("--reduce-flashing"):
		Profile.data.set_setting("reduce_flashing", true)
	if RunShot.arg("text") != "":
		Profile.data.set_setting("text_scale_pct", RunShot.arg("text").to_int())
		AccessibilityApplier.new(load(UiKit.THEME_PATH) as Theme).apply(Profile.data.effective_settings())
	if RunShot.arg("results-at") != "":
		_hold_at = RunShot.arg("results-at").to_float()


func _demo_result(kind: String) -> Dictionary:
	var won: bool = kind in ["victory", "reveal"]
	var outcome: String = "victory" if won else ("abandon" if kind == "abandon" else "death")
	var killers: Dictionary = {"boss": "cellar_warden", "elite": "siren_matron", "hazard": "spikes", "unknown": "", "first": "rat_swarm"}
	var killer: String = str(killers.get(kind, "drowned_thrall"))
	if RunShot.arg("results-killer") != "":
		killer = RunShot.arg("results-killer")
	var first: bool = kind == "first"
	return {"outcome": outcome, "run_id": 0, "act": 3 if won else (1 if first or kind == "boss" else 2), "row": 8 if won else (1 if first else 4),
		"nodes": 27 if won else (1 if first else 12), "level": 9 if won else (1 if first else 5),
		"kills": 131 if won else (2 if first else 46), "gold": 372 if won else (9 if first else 148),
		"embers": 241 if won else (8 if first else 52), "embers_rooms": 193 if won else (0 if first else 40),
		"embers_gold": 18 if won else (3 if first else 7), "embers_tip": 5, "seed_code": "4F2A9C1E", "tale_id": "missing_brewer",
		"tale_completed": won, "first_tale_completion": false, "killed_by": "" if outcome != "death" else killer,
		"relic_ids": [] if first else ["weighted_die", "tavern_tankard", "gamblers_thumb_ring"], "bosses": 3 if won else (0 if first or kind == "boss" else 1),
		"bosses_beaten": ["cellar_warden", "drowned_choirmaster", "croupier"] if won else []}


# The New best marks for this night, and the profile's bests brought up to
# date (once per run id; the sample night never touches the profile).
func _settle_bests() -> void:
	var rules: Dictionary = _sub(_cfg, "bests")
	var keys: Array = rules.get("keys", ResultsBests.KEYS) if rules.get("keys") is Array else ResultsBests.KEYS
	var min_nights: int = int(rules.get("min_nights", 1))
	if _demo:
		if OS.get_cmdline_user_args().has("--results-best"):
			var old: Dictionary = {"best": {"depth": 203, "rooms": 14, "level": 5, "kills": 30, "gold": 400, "embers": 45}, "nights": 6}
			_marks = ResultsBests.marks(old, _result, keys, min_nights)
		return
	var out: Dictionary = ResultsBests.settle(Profile.data.bests, _result, keys, min_nights)
	_marks = out["marks"]
	if out["changed"] == true:
		Profile.data.bests = out["bests"]
		SaveService.request_save(&"results_bests")


# Works the words out: the ledger, who stands on the card, Mara's line.
func _compose() -> void:
	var db: GameDb = GameData.db
	var act: int = int(_result.get("act", 1))
	var act_name: String = str(MapGenerator.new(db).act_entry(act).get("name", ""))
	var tale_name: String = str(db.tale(str(_result.get("tale_id", ""))).get("name", ""))
	_page_text = ResultsLedger.build(_result, _words, act_name, tale_name, MapView._roman(act))
	var killer_id: String = str(_result.get("killed_by", ""))
	var enemy: Dictionary = db.enemy(killer_id) if killer_id != "" else {}
	var hero_id: String = str(_result.get("class_id", RunState.data.class_id))
	if hero_id == "" or not SpriteLibrary.has_art(hero_id):
		hero_id = "newcomer"
	_who = ResultsKiller.describe(_result, enemy, _words, hero_id)
	var night: Dictionary = {
		"outcome": ResultsLedger.outcome_of(_result), "nodes": int(_result.get("nodes", 0)), "kills": int(_result.get("kills", 0)),
		"act": act, "killer_id": killer_id, "killer_kind": str(_who["kind"]), "new_best": not _marks.is_empty(),
		"tale_completed": _result.get("tale_completed", false) == true,
	}
	var line: Dictionary = ResultsVerdict.pick(_sub(_cfg, "verdict"), night, "%s|%d" % [str(_result.get("seed_code", "")), int(_result.get("run_id", 0))])
	var killer_name: String = str(_who["name"])
	_verdict = ResultsKiller.sentence_case(ResultsVerdict.fill(str(line["text"]), {
		"killer": killer_name, "killer_a": ResultsKiller.with_article(killer_name), "act": act_name,
		"kills": int(_result.get("kills", 0)), "gold": int(_result.get("gold", 0)), "embers": int(_result.get("embers", 0)),
	}))


func _build() -> void:
	theme = UiKit.shared_theme()
	var layout: Dictionary = _sub(_cfg, "layout")
	var table := NodeBackdrop.new()
	table.results = true
	table.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(table)
	var outcome: String = ResultsLedger.outcome_of(_result)
	_page = PanelContainer.new()
	var burnt: StringName = &"PanelParchmentBurnt"
	_page.theme_type_variation = burnt if theme.has_stylebox(&"panel", burnt) else &"PanelParchment"
	_place(_page, _rect(layout, "page", Rect2(12, 22, 330, 292)))
	UiKit.use_ink(_page)
	_page.gui_input.connect(_on_tap)
	add_child(_page)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 2)
	_page.add_child(col)
	# The one title style: the kit's ribbon across the page's top edge,
	# Blood when the night was lost, Hearthlight otherwise.
	_title = ScreenTitle.crown(_page, col, str(_page_text["heading"]), ScreenTitle.MOOD_BLOOD if outcome == "death" else ScreenTitle.MOOD_HEARTH)
	_sub_label = _label(str(_page_text["sub"]), &"LabelMicro")
	_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_sub_label)
	col.add_child(UiKit.divider())
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", ROW_SEP)
	col.add_child(rows)
	for r: Dictionary in _page_text["rows"]:
		rows.add_child(_row(r))
	# The payout follows the ledger straight away; the page's spare height
	# goes above the seal, like the space left for a signature.
	col.add_child(_embers_box())
	_footer_row = _footer(outcome)
	_footer_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_footer_row)
	_killer_card = ResultsKillerCard.new()
	_killer_card.setup(_who, layout)
	_place(_killer_card, _rect(layout, "killer_card", Rect2(352, 12, 276, 170)))
	_killer_card.gui_input.connect(_on_tap)
	add_child(_killer_card)
	_mara = _mara_card(_rect(layout, "mara_card", Rect2(352, 188, 276, 126)))
	add_child(_mara)
	_button = Button.new()
	_button.theme_type_variation = &"ButtonPrimary"
	_button.text = str(_words.get("button", ""))
	_button.accessibility_name = _button.text
	_place(_button, _rect(layout, "button", Rect2(235, 322, 170, 26)))
	for side: StringName in [&"focus_neighbor_left", &"focus_neighbor_right", &"focus_neighbor_top", &"focus_neighbor_bottom"]:
		_button.set(side, _button.get_path_to(_button))
	_button.pressed.connect(_on_confirm)
	# Corner close button on the ledger page, cancel and the back gesture
	# all act as confirm; a tap beside the page does nothing (the night's
	# tally is worth reading).
	ModalCloser.attach(self, _page, _on_confirm, CloseRules.new(true, CloseRules.Outside.PASS))
	add_child(_button)
	_button.grab_focus()


func _place(c: Control, r: Rect2) -> void:
	c.position = r.position
	c.custom_minimum_size = r.size
	c.size = r.size


func _label(value: String, variation: StringName) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.text = value
	return l


# One ledger line: label, a dotted leader, the New best mark when earned,
# the value.
func _row(r: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	# Ledger lines in Soot ink at the micro size (the micro variation
	# alone would turn them Dark oak).
	var name_label: Label = _label(str(r["label"]), &"LabelMicro")
	name_label.add_theme_color_override(&"font_color", UiPalette.SOOT)
	row.add_child(name_label)
	var leader := ResultsLeader.new()
	leader.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(leader)
	var best: Control = null
	if _marks.has(str(r["key"])):
		best = _best_mark(UiKit.surface(&"parchment_burnt"))
		row.add_child(best)
		row.accessibility_name = str(_words.get("new_best_a11y", "")).format({"label": str(r["label"]), "value": str(r["value"])})
	var v: Label = _label(str(r["value"]), &"LabelMicro")
	v.add_theme_color_override(&"font_color", UiPalette.SOOT)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(v)
	_row_views.append({"row": r, "node": row, "value": v, "best": best, "leader": leader})
	return row


# The "New best" mark: a star and the words, in a colour that reads on
# [param surface].
func _best_mark(surface: Color) -> HBoxContainer:
	var mark := HBoxContainer.new()
	mark.add_theme_constant_override(&"separation", 3)
	var colour: Color = UiPalette.readable_on(UiPalette.BLOOD if surface.get_luminance() > 0.4 else UiPalette.SPARK, surface)
	var star := PixelIcon.new()
	star.icon = &"star"
	star.custom_minimum_size = Vector2(10, 10)
	star.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.add_child(star)
	var words: Label = _label(str(_words.get("new_best", "")), &"LabelMicro")
	words.add_theme_color_override(&"font_color", colour)
	mark.add_child(words)
	mark.set_meta(&"rest_colour", colour)
	return mark


# The Embers earned, on a dark inset so the count reads as the payout.
func _embers_box() -> PanelContainer:
	var box := PanelContainer.new()
	box.theme_type_variation = &"PanelInset"
	# Light text again inside the dark inset (the page turns labels to ink).
	box.theme = UiKit.shared_theme()
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 0)
	box.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 4)
	col.add_child(top)
	var icon := PixelIcon.new()
	icon.icon = &"ember"
	icon.custom_minimum_size = Vector2(14, 14)
	top.add_child(icon)
	var caption: Label = _label(str(_words.get("embers", "")), &"Label")
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(caption)
	if _marks.has("embers"):
		_embers_best = _best_mark(UiKit.surface(&"inset"))
		top.add_child(_embers_best)
	_embers_label = _label("0", &"LabelNumber")
	_embers_label.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.GOLD, UiKit.surface(&"inset")))
	top.add_child(_embers_label)
	_parts_label = _label(ResultsLedger.embers_parts(_result, _words), &"LabelMicro")
	_parts_label.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.BONE, UiKit.surface(&"inset")))
	col.add_child(_parts_label)
	return box


# Seed code at the left, the wax seal at the right.
func _footer(outcome: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	var seed_label: Label = _label(str(_words.get("seed", "{seed}")).format({"seed": str(_result.get("seed_code", ""))}), &"LabelMicro")
	seed_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_label.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(seed_label)
	_seal = ResultsSeal.new()
	_seal.outcome = outcome
	_seal.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(_seal)
	return row


# Mara beside her verdict: her portrait at native size and a parchment note
# with her name and the line ([method _fit_mara] sizes it).
func _mara_card(r: Rect2) -> Control:
	var root := HBoxContainer.new()
	root.add_theme_constant_override(&"separation", MARA_GAP)
	root.position = r.position
	root.size = r.size
	_mara_portrait = TextureRect.new()
	var path: String = str(_sub(_cfg, "layout").get("mara_portrait", ""))
	_mara_portrait.texture = load(path) as Texture2D if path != "" and ResourceLoader.exists(path) else null
	_mara_portrait.stretch_mode = TextureRect.STRETCH_KEEP
	_mara_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mara_portrait.size_flags_vertical = Control.SIZE_SHRINK_END
	_mara_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_mara_portrait)
	_mara_note = PanelContainer.new()
	_mara_note.theme_type_variation = &"PanelParchment"
	_mara_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mara_note.size_flags_vertical = Control.SIZE_SHRINK_END
	UiKit.use_ink(_mara_note)
	_mara_note.gui_input.connect(_on_tap)
	root.add_child(_mara_note)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 1)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mara_note.add_child(col)
	_mara_plate = _label(str(_words.get("mara", "")), &"LabelInkHeading")
	col.add_child(_mara_plate)
	_verdict_label = _label(_verdict, &"LabelInk")
	_verdict_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_verdict_label.accessibility_name = "%s: %s" % [_mara_plate.text, _verdict]
	col.add_child(_verdict_label)
	return root


# Fits the page to its rects once the theme has settled. At the usual text
# size nothing changes; at the big sizes the page sheds what it can spare
# (in order: the Embers breakdown, the sub heading, the seed line, then the
# rows named in layout.compact_drop), long values are cut with an ellipsis,
# the New best marks keep only their star, and Mara's note takes the room
# it needs from her portrait and the killer's card.
func _fit() -> void:
	var layout: Dictionary = _sub(_cfg, "layout")
	var r: Rect2 = _rect(layout, "page", Rect2(12, 22, 330, 292))
	# Room for the ribbon above the page's top edge.
	var top: float = maxf(r.position.y, float(ScreenTitle.rise(_title)) + 2.0)
	r = Rect2(r.position.x, top, r.size.x, r.end.y - top)
	var drop: Array = layout.get("compact_drop", []) if layout.get("compact_drop") is Array else []
	var step: int = 0
	# Measure what the words need, not the rect the page was given, with
	# every count at its final figure.
	for view: Dictionary in _row_views:
		(view["value"] as Label).text = str((view["row"] as Dictionary)["value"])
	_embers_label.text = str(int(_result.get("embers", 0)))
	_page.custom_minimum_size = Vector2.ZERO
	while _page.get_combined_minimum_size().y > r.size.y and step < 3 + drop.size():
		match step:
			0:
				_parts_label.visible = false
			1:
				_sub_label.visible = false
			2:
				_stamp_on_corner()
			_:
				_drop_row(str(drop[step - 3]))
		step += 1
	var inner_w: float = r.size.x - _page.get_theme_stylebox(&"panel").get_minimum_size().x
	for view: Dictionary in _row_views:
		var row: Control = view["node"]
		if row.get_combined_minimum_size().x > inner_w and view["best"] != null:
			((view["best"] as Control).get_child(1) as Control).visible = false
		if row.get_combined_minimum_size().x > inner_w:
			(view["leader"] as Control).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			var value: Label = view["value"]
			value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			value.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			value.clip_text = true
	if _embers_best != null and _page.get_combined_minimum_size().x > r.size.x:
		(_embers_best.get_child(1) as Control).visible = false
	_place(_page, r)
	_fit_mara(_rect(layout, "mara_card", Rect2(352, 208, 276, 106)), _rect(layout, "killer_card", Rect2(352, 12, 276, 190)))


# No room for the footer: the seed line goes and the seal is stamped over
# the page's top left corner instead, like wax on the edge of a letter.
func _stamp_on_corner() -> void:
	_footer_row.visible = false
	_footer_row.remove_child(_seal)
	_page.add_child(_seal)
	_seal.top_level = true
	_seal.size = _seal.custom_minimum_size
	_seal_on_corner = true


func _drop_row(key: String) -> void:
	for i: int in _row_views.size():
		if str((_row_views[i]["row"] as Dictionary)["key"]) == key and not _marks.has(key):
			(_row_views[i]["node"] as Control).visible = false
			_row_views.remove_at(i)
			return


# Mara's note at the size its words need: beside her portrait when that
# fits, else the whole width, else the whole width in the small text. What
# it still lacks it takes from the killer's card above.
func _fit_mara(r: Rect2, killer: Rect2) -> void:
	var frame: Vector2 = _mara_note.get_theme_stylebox(&"panel").get_minimum_size()
	var portrait_w: float = float(_mara_portrait.texture.get_width() + MARA_GAP) if _mara_portrait.texture != null else 0.0
	var plate_h: float = _mara_plate.get_combined_minimum_size().y + 1.0
	var height: float = 0.0
	for mode: Array in [[true, &"LabelInk"], [false, &"LabelInk"], [false, &"LabelInkMicro"]]:
		var with_portrait: bool = mode[0] and _mara_portrait.texture != null
		_mara_portrait.visible = with_portrait
		_verdict_label.theme_type_variation = mode[1]
		var text_w: float = floorf(r.size.x - frame.x - (portrait_w if with_portrait else 0.0))
		_verdict_label.custom_minimum_size.x = text_w
		var font: Font = _verdict_label.get_theme_font(&"font")
		var text_h: float = font.get_multiline_string_size(_verdict, HORIZONTAL_ALIGNMENT_LEFT, text_w, _verdict_label.get_theme_font_size(&"font_size")).y
		text_h += float(_verdict_label.get_theme_constant(&"line_spacing")) * 4.0
		_verdict_label.custom_minimum_size.y = ceilf(text_h)
		height = frame.y + plate_h + ceilf(text_h)
		if height <= r.size.y:
			break
	if _mara_portrait.visible:
		height = maxf(height, float(_mara_portrait.texture.get_height()))
	height = maxf(height, r.size.y if _mara_portrait.visible else 0.0)
	_mara.position = Vector2(r.position.x, r.end.y - height)
	_mara.size = Vector2(r.size.x, height)
	var card_bottom: float = minf(killer.end.y, _mara.position.y - (r.position.y - killer.end.y))
	_place(_killer_card, Rect2(killer.position, Vector2(killer.size.x, card_bottom - killer.position.y)))


# Starts the reveal (after the class card, when there is one).
func _begin() -> void:
	if is_instance_valid(_button):
		_button.grab_focus()
	if _reveal.is_done():
		_write()
		_settled()
		return
	_button.set_meta(&"key_hint_context", "results_skip")
	_running = true


# The reveal is over: confirm now continues.
func _settled() -> void:
	if _button.has_meta(&"key_hint_context"):
		_button.remove_meta(&"key_hint_context")


# Shows every part of the page where the reveal says it is.
func _write() -> void:
	var cfg: Dictionary = _sub(_cfg, "reveal")
	var pop_s: float = maxf(0.01, float(cfg.get("best_pop_s", 0.3)))
	_killer_card.reveal = _reveal.progress("killer")
	for i: int in _row_views.size():
		var view: Dictionary = _row_views[i]
		var id: String = "row%d" % i
		var node: Control = view["node"]
		var since: float = _reveal.time - _reveal.start_of(id)
		node.modulate.a = (1.0 if _reduced else clampf(since / ROW_FADE_S, 0.0, 1.0)) if _reveal.started(id) else 0.0
		(view["value"] as Label).text = ResultsLedger.counted(view["row"], _ease_out(_reveal.progress(id)))
		if view["best"] != null:
			_pop(view["best"], _reveal.since_finished(id), pop_s)
	_embers_label.text = str(roundi(float(_result.get("embers", 0)) * _ease_out(_reveal.progress("embers"))))
	if _embers_best != null:
		_pop(_embers_best, _reveal.since_finished("embers"), pop_s)
	_seal.stamp = _back_out(_reveal.progress("seal"))
	if _seal_on_corner:
		_seal.global_position = (_page.global_position + SEAL_CORNER - _seal.size * 0.5).floor()
	var said: float = _reveal.progress("verdict")
	_mara.modulate.a = 1.0 if _reveal.started("verdict") else 0.0
	_verdict_label.visible_ratio = said


# A New best mark: hidden until its row has counted up, then it lands in
# Spark and settles to its own colour (no flash with Reduce flashing).
func _pop(mark: Control, since: float, pop_s: float) -> void:
	mark.modulate.a = 1.0 if since >= 0.0 else 0.0
	var words: Label = mark.get_child(1) as Label
	var rest: Color = mark.get_meta(&"rest_colour", UiPalette.BLOOD)
	var hot: bool = since >= 0.0 and since < pop_s and not _no_flash and not _reduced
	words.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.EMBER_RED, UiKit.surface(&"parchment_burnt")) if hot and rest != UiPalette.SPARK else rest)
	(mark.get_child(0) as Control).scale = Vector2.ONE


static func _ease_out(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 4.0)


static func _back_out(t: float) -> float:
	if t <= 0.0:
		return 0.0
	var u: float = clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + 2.70158 * u * u * u + 1.70158 * u * u


# The sound of a step as it begins (ids from balance.ui.results.sounds).
func _cue_for(step: String) -> void:
	var sounds: Dictionary = _sub(_cfg, "sounds")
	var outcome: String = ResultsLedger.outcome_of(_result)
	var key: String = step
	if step.begins_with("row"):
		key = "row"
		var view: Dictionary = _row_views[step.trim_prefix("row").to_int()]
		if view["best"] != null:
			key = "best"
	elif step == "killer":
		key = "killer" if outcome == "death" else "victory"
		if outcome == "abandon":
			return
	elif step == "seal" and outcome == "death":
		key = "seal_death"
	var cue: String = str(sounds.get(key, ""))
	if cue != "":
		AudioDirector.play_sfx(StringName(cue))


func _on_tap(event: InputEvent) -> void:
	var tap: bool = (event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)
	if tap and _running:
		_skip()


func _skip() -> void:
	if _hold_at >= 0.0:
		return
	if _reveal.skip():
		var cue: String = str(_sub(_cfg, "sounds").get("skip", ""))
		if cue != "":
			AudioDirector.play_sfx(StringName(cue))
	_write()
	_running = false
	_settled()


# Confirm: skips the reveal while it runs, else back to the tavern.
func _on_confirm() -> void:
	if _button.disabled:
		return
	if _running:
		_skip()
		return
	_button.disabled = true
	SceneRouter.go(&"tavern")


static func _sub(d: Dictionary, key: String) -> Dictionary:
	return d[key] if d.get(key) is Dictionary else {}


static func _rect(layout: Dictionary, key: String, fallback: Rect2) -> Rect2:
	var a: Variant = layout.get(key)
	if a is Array and (a as Array).size() == 4:
		return Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
	return fallback


## Dotted leader between a ledger label and its value: one pixel every
## three, on the text's baseline.
class ResultsLeader:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(8, 1)

	func _draw() -> void:
		var y: float = floorf(size.y * 0.5 + 3.0)
		var x: float = 0.0
		while x < size.x:
			draw_rect(Rect2(x, y, 1, 1), UiPalette.TAN)
			x += 3.0


## The wax seal stamped on the ledger: a scalloped Blood disc with the
## outcome glyph (crown for a win, cracked heart for a death, a cross for
## leaving), drawn as whole-pixel stepped discs. [member stamp] runs 0 to 1
## as it lands.
class ResultsSeal:
	extends Control

	const R: int = 13

	var outcome: String = "death"
	var stamp: float = 0.0:
		set(v):
			stamp = v
			queue_redraw()
	var _glyph: Texture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(R * 2 + 6, R * 2 + 6)
		var id: StringName = {"victory": &"crown", "abandon": &"cross"}.get(outcome, &"heart_cracked")
		var img: Image = PixelIcon.make_image(id)
		if img != null:
			for y: int in img.get_height():
				for x: int in img.get_width():
					var px: Color = img.get_pixel(x, y)
					if px.a > 0.5:
						# Dark outline and crack pixels stay dark, the rest is gilt.
						img.set_pixel(x, y, UiPalette.WINE if px.get_luminance() < 0.2 else UiPalette.SPARK)
			_glyph = ImageTexture.create_from_image(img)

	func _draw() -> void:
		if stamp <= 0.0:
			return
		var c := Vector2i(int(size.x * 0.5), int(size.y * 0.5))
		var r: int = maxi(1, roundi(R * minf(stamp, 1.15)))
		for i: int in 10:
			var p: Vector2 = Vector2(c) + Vector2.from_angle(TAU * i / 10.0) * r * 0.85
			_disc(Vector2i(p.round()), maxi(1, roundi(r * 0.3)), UiPalette.BLOOD)
		_disc(c, r, UiPalette.BLOOD)
		_disc(c, maxi(1, r - 3), UiPalette.WINE)
		if stamp > 0.9 and _glyph != null:
			draw_texture(_glyph, Vector2(c) - (_glyph.get_size() * 0.5).floor())

	func _disc(c: Vector2i, r: int, colour: Color) -> void:
		for dy: int in range(-r, r + 1):
			var half: int = int(floor(sqrt(float(r * r - dy * dy))))
			draw_rect(Rect2(c.x - half, c.y + dy, half * 2 + 1, 1), colour)
