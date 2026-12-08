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
## After a death with a damage log, the killer card gives way to "What got
## you" ([ResultsRecapCard], [DeathRecap]): the killing hit, the last hits,
## the night's worst source and ONE advice line. Other systems add short
## lines under the ledger through [ResultsExtras]. Beside "Back to the
## tavern" sits "Straight back down" ([StraightBackDown]): the next night at
## once, with last night's Tale and a quick Fortune Roll shown inline. The
## tavern button has focus only when something new waits there
## ([TavernNews]); otherwise Straight back down has it. While the page
## writes itself any key, button or tap shows it whole.
##
## Debug builds routed here with no result show a sample night:
## [code]--demo=[/code] death (default), victory, abandon, reveal (the class
## card), boss, elite, hazard, unknown, first (died in the first room);
## [code]--results-killer=<enemy id>[/code] names the killer;
## [code]--recap=<kind>[/code] gives the sample death a damage log: melee
## (mid-swing into a wind-up), ranged (an archer off screen), hazard
## (spikes), boss, potion (died with a draught on the belt), none;
## [code]--quick-shot[/code] presses Straight back down on the sample night
## (no run starts) to show the inline Fortune Roll;
## [code]--tavern-news[/code] makes the tavern the default button;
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
## Where the seal's centre sits in from the page's top right corner when it is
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
## The seed line under the breakdown (the first thing big text gives up).  # [lane:screens]
var _seed_label: Label
## The ledger rows box (its gap tightens before anything is given up).  # [lane:screens]
var _rows_box: VBoxContainer
var _footer_row: HBoxContainer
var _mara_portrait: TextureRect
var _mara_note: PanelContainer
var _mara_plate: Label
var _row_views: Array[Dictionary] = []
var _embers_label: Label
var _embers_best: Control
var _seal: ResultsSeal
var _killer_card: ResultsKillerCard
var _recap_card: ResultsRecapCard
var _recap: Dictionary = {}
var _recap_cfg: Dictionary = {}
var _quick: Button
var _news: Label
## The small oak tag that carries [member _news] on the tavern button's corner.
var _news_tag: PanelContainer
var _tavern_first: bool = false
var _quick_panel: PanelContainer
var _quick_label: Label
var _quick_sub: Label
var _quick_night: Dictionary = {}
var _quick_t: float = -1.0
var _quick_hold: float = 0.0
var _quick_spin: float = 0.0
var _quick_routed: bool = false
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
		if OS.get_cmdline_user_args().has(StakesResults.DEBUG_SAMPLE):
			# --stakes-sample: the night was played at stakes (the bonus joins the Embers).
			_result["stakes"] = StakesResults.sample_block(str(_result.get("outcome", "")) == "victory")
			_result["embers"] = int(_result.get("embers", 0)) + int(_result["stakes"]["bonus_embers"])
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
	if _quick_t >= 0.0:
		_tick_quick(delta)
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
		"bosses_beaten": ["cellar_warden", "drowned_choirmaster", "croupier"] if won else [],
		"recap": _demo_recap(RunShot.arg("recap") if RunShot.arg("recap") != "" else ("none" if outcome != "death" else kind_recap(kind)))}


# The sample night's damage log for --recap=<kind> (see the header).
static func kind_recap(kind: String) -> String:
	return {"boss": "boss", "hazard": "hazard", "first": "melee", "unknown": "none"}.get(kind, "melee")


func _demo_recap(kind: String) -> Dictionary:
	var hits: Array = []
	var belt: Array = []
	match kind:
		"melee":
			hits = [{"src": "cellar_archer", "atk": "arrow", "dmg": 10, "hp": 62, "t": 14.0}, {"src": "drowned_thrall", "atk": "swipe", "dmg": 19, "hp": 52, "t": 16.2},
				{"src": "drowned_thrall", "atk": "swipe", "dmg": 19, "hp": 33, "t": 18.9, "st": ["stagger"]}, {"src": "rat_swarm", "atk": "leap", "dmg": 5, "hp": 14, "t": 21.0},
				{"src": "drowned_thrall", "atk": "swipe", "dmg": 19, "hp": 9, "t": 22.4, "st": ["swing"]}]
		"ranged":
			hits = [{"src": "cellar_grunt", "atk": "club_lunge", "dmg": 15, "hp": 48, "t": 6.0}, {"src": "cellar_archer", "atk": "arrow", "dmg": 10, "hp": 33, "t": 9.5, "on": false},
				{"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 23, "t": 11.0}, {"src": "cellar_archer", "atk": "arrow", "dmg": 10, "hp": 12, "t": 13.2, "on": false},
				{"src": "cellar_archer", "atk": "arrow", "dmg": 10, "hp": 2, "t": 15.8, "on": false, "st": ["air"]}]
		"hazard":
			hits = [{"src": "mould_caster", "atk": "spores", "dmg": 12, "hp": 40, "t": 8.0}, {"src": "spikes", "kind": "hazard", "dmg": 12, "hp": 28, "t": 12.0},
				{"src": "cellar_grunt", "atk": "club_lunge", "dmg": 15, "hp": 16, "t": 14.5}, {"src": "spikes", "kind": "hazard", "dmg": 12, "hp": 1, "t": 17.1}]
		"boss":
			hits = [{"src": "cellar_warden", "atk": "keg_toss", "dmg": 16, "hp": 70, "t": 20.0}, {"src": "cellar_warden", "atk": "key_sweep", "dmg": 18, "hp": 54, "t": 31.0},
				{"src": "cellar_grunt", "atk": "club_lunge", "dmg": 15, "hp": 36, "t": 35.0}, {"src": "cellar_warden", "atk": "shoulder_charge", "dmg": 22, "hp": 21, "t": 41.0, "st": ["swing"]}]
		"potion":
			belt = ["healing_draught"]
			hits = [{"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 30, "t": 10.0}, {"src": "keg_hound", "atk": "bowl_over", "dmg": 14, "hp": 19, "t": 12.0},
				{"src": "keg_hound", "atk": "bite", "dmg": 11, "hp": 5, "t": 14.0}]
		_:
			return {}
	var run := RunData.new()
	run.max_hp = 110
	run.consumables = belt
	for h: Dictionary in hits:
		var with_max: Dictionary = h.duplicate()
		with_max["max_hp"] = 110
		DamageLog.push(run, DamageLog.make(with_max), 8)
	return DamageLog.snapshot(run, 8)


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
	_recap_cfg = db.balance("recap") if db.balance_sections().has("recap") else {}
	_recap = DeathRecap.build(_result, db, _recap_cfg)
	var night: Dictionary = {
		"outcome": ResultsLedger.outcome_of(_result), "nodes": int(_result.get("nodes", 0)), "kills": int(_result.get("kills", 0)),
		"act": act, "killer_id": killer_id, "killer_kind": str(_who["kind"]), "new_best": not _marks.is_empty(),
		"killer_group": str((_recap.get("killing", {}) as Dictionary).get("group", "")) if _recap.get("killing") is Dictionary else "",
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
	# The ledger, payout and footer sit clear of the torn parchment edge by
	# the 9-slice margin (screens round 2: the rows started 5 px inside it).
	var pad := MarginContainer.new()
	var extra: int = int(layout.get("page_text_inset_px", 6))
	pad.add_theme_constant_override(&"margin_left", extra)
	pad.add_theme_constant_override(&"margin_right", extra)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(pad)
	var body := VBoxContainer.new()
	body.add_theme_constant_override(&"separation", 2)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(body)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", ROW_SEP)
	body.add_child(rows)
	_rows_box = rows  # [lane:screens]
	var ledger_rows: Array = (_page_text["rows"] as Array).duplicate()
	ledger_rows.append_array(_extra_rows())
	for r: Dictionary in ledger_rows:
		rows.add_child(_row(r))
	# The payout follows the ledger straight away; the page's spare height
	# goes above the seal, like the space left for a signature.
	body.add_child(_embers_box())
	_footer_row = _footer(outcome)
	_footer_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(_footer_row)
	if _recap.get("has", false) == true:
		_recap_card = ResultsRecapCard.new()
		_recap_card.setup(_recap, _recap_cfg)
		_place(_recap_card, _rect(_recap_layout(), "card", Rect2(352, 12, 276, 202)))
		_recap_card.gui_input.connect(_on_tap)
		add_child(_recap_card)
	else:
		_killer_card = ResultsKillerCard.new()
		_killer_card.setup(_who, layout)
		_place(_killer_card, _rect(layout, "killer_card", Rect2(352, 12, 276, 170)))
		_killer_card.gui_input.connect(_on_tap)
		add_child(_killer_card)
	_mara = _mara_card(_mara_rect())
	add_child(_mara)
	_build_buttons(layout)


# The ledger rows other systems add through [ResultsExtras], at most
# balance.recap.extras.max_lines, written like the night's own rows.
func _extra_rows() -> Array:
	var out: Array = []
	var cap: int = int((_recap_cfg.get("extras", {}) as Dictionary).get("max_lines", 3)) if _recap_cfg.get("extras") is Dictionary else 3
	var lines: Array[Dictionary] = ResultsExtras.collect(_result, GameData.db, Profile.data)
	for i: int in mini(cap, lines.size()):
		var l: Dictionary = lines[i]
		out.append({"key": "extra%d" % i, "label": str(l["label"]), "value": str(l["value"]), "count": -1,
			"tone": str(l.get("tone", ResultsExtras.TONE_PLAIN)), "icon": str(l.get("icon", ""))})
	return out


# The two ways on: back to the tavern, or straight back down. Which one has
# focus follows what waits in the tavern.
func _build_buttons(layout: Dictionary) -> void:
	var quick_words: Dictionary = _quick_words()
	var can_quick: bool = _quick_available()
	_button = Button.new()
	_button.theme_type_variation = &"ButtonPrimary"
	_button.text = str(_words.get("button", ""))
	_button.accessibility_name = _button.text
	var single: Rect2 = _rect(layout, "button", Rect2(235, 322, 170, 26))
	if not can_quick:
		if _stacked():  # [lane:screens] above the centred key hint strip
			single.position.y = minf(single.position.y, _stacked_buttons_y(single.size.y))
		_place(_button, single)
	else:
		_quick = Button.new()
		_quick.text = str(quick_words.get("button", ""))
		# Both ways on wear the same oak button; only focus (the Candle ring
		# and Straw words) marks the one selected (screens round 2: a filled
		# primary beside a focused plain button read as the wrong one chosen).
		_quick.theme_type_variation = &""
		_place_pair()
		var tale_name: String = str(GameData.db.tale(str(_result.get("tale_id", ""))).get("name", ""))
		_quick.accessibility_name = str(quick_words.get("a11y", _quick.text)).format({"tale": tale_name})
		_quick.pressed.connect(_on_quick)
		add_child(_quick)
		_tavern_first = _tavern_waits()
		_button.theme_type_variation = &""
		if _tavern_first:
			_news = _label(str(quick_words.get("waits_tag", quick_words.get("waits", ""))), &"LabelMicro")
			_news.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.STRAW, UiKit.surface(&"tag")))
			_news.mouse_filter = Control.MOUSE_FILTER_IGNORE
			# A small "New" tag pinned on the tavern button's top-right corner
			# (screens round 3: a full-height plate in the button row read as
			# a third button). A Candle dot, the player's own news, then the
			# word; the full sentence stays the button's accessible name.
			_news_tag = PanelContainer.new()
			_news_tag.theme_type_variation = &"PanelTag"
			_news_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var news_row := HBoxContainer.new()
			news_row.add_theme_constant_override(&"separation", 2)
			news_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_news_tag.add_child(news_row)
			var dot := Control.new()
			dot.custom_minimum_size = Vector2(3, 3)
			dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dot.draw.connect(func() -> void: dot.draw_rect(Rect2(Vector2.ZERO, Vector2(3, 3)), UiPalette.CANDLE))
			news_row.add_child(dot)
			news_row.add_child(_news)
			add_child(_news_tag)
			_place_pair()
			_button.accessibility_name = "%s, %s" % [_button.text, str(quick_words.get("waits", _news.text))]
	_button.pressed.connect(_on_confirm)
	# Corner close button on the ledger page, cancel and the back gesture
	# all act as confirm; a tap beside the page does nothing (the night's
	# tally is worth reading).
	var close_rules := CloseRules.new(true, CloseRules.Outside.PASS)
	# The page's own buttons already lead out: no corner X (screens round 2).
	close_rules.hide_button = true
	ModalCloser.attach(self, _page, _on_confirm, close_rules)
	add_child(_button)
	if _news_tag != null:
		move_child(_news_tag, -1)  # the badge draws over its button's frame
	var pair: Array[Button] = [_button]
	if _quick != null:
		pair.append(_quick)
	for b: Button in pair:
		var left: Button = pair[0]
		var right: Button = pair[pair.size() - 1]
		b.focus_neighbor_left = b.get_path_to(left)
		b.focus_neighbor_right = b.get_path_to(right)
		b.focus_neighbor_top = b.get_path_to(b)
		b.focus_neighbor_bottom = b.get_path_to(b)
	_default_button().grab_focus()


# Places the tavern and quick buttons side by side, centred, each at least
# its words' width (big text grows them), and clear of the key hint in the
# bottom right corner. The "New in the tavern" note sits over the tavern one.
func _place_pair() -> void:
	if _quick == null:
		return
	var rl: Dictionary = _recap_layout()
	var single: Rect2 = _rect(_sub(_cfg, "layout"), "button", Rect2(235, 322, 170, 26))
	var view: Vector2 = get_viewport_rect().size
	var gap: float = float(rl.get("button_gap", 10))
	# Words never touch the button's frame: 6 px of air each side beyond the
	# style's own margin when big text grows them (screens round 3).
	var air: float = 2.0 * float(rl.get("button_air_px", 6))
	var tw: float = maxf(float(rl.get("tavern_w", 150)), _button_need(_button).x + air)
	if _news_tag != null:
		# The "New" tag rides the button's top-right corner; the button grows
		# so its centred words end news_clear_px short of the tag (screens
		# round 5: the tag covered "tavern").  # [lane:screens]
		tw = maxf(tw, news_button_w(_button_text_w(_button), _news_tag.get_combined_minimum_size().x, float(rl.get("news_clear_px", 10))))
	var qw: float = maxf(float(rl.get("quick_w", 170)), _button_need(_quick).x + air)
	var h: float = maxf(float(rl.get("button_h", single.size.y)), maxf(_button_need(_button).y, _button_need(_quick).y))
	var y: float = minf(float(rl.get("buttons_y", single.position.y)), view.y - h - 4.0)
	var x0: float = floorf((view.x - tw - gap - qw) * 0.5)
	if _stacked():
		# The hint strip keeps the bottom line alone; the pair sits above it, centred.
		y = _stacked_buttons_y(h)
		_place(_button, Rect2(x0, y, tw, h))
		_place(_quick, Rect2(x0 + tw + gap, y, qw, h))
		_place_news(x0, y, tw)
		return
	# The hint strip's words grow with the Text size, so its clearance does too.
	var pct: float = float(AccessibilityApplier.text_scale_pct(UiThemeBuilder.live_settings())) / 100.0
	var right: float = view.x - float(rl.get("hint_clear_px", 0)) * maxf(1.0, pct)
	x0 = maxf(float(rl.get("buttons_min_x", 8)), minf(x0, right - tw - gap - qw))
	_place(_button, Rect2(x0, y, tw, h))
	_place(_quick, Rect2(x0 + tw + gap, y, qw, h))
	_place_news(x0, y, tw)


# Pins the news badge on the tavern button at ([param x0], [param y]),
# [param tw] wide.
func _place_news(x0: float, y: float, tw: float) -> void:
	if _news_tag != null:
		# A badge inside the tavern button's right end, centred on its rows
		# and NEWS_INSET_PX inside the frame; the button is widened so its
		# centred words end news_clear_px before it (screens round 5: pinned
		# on the top rail it covered the label, and above the rail there is
		# no room under the page).  # [lane:screens]
		var ns: Vector2 = _news_tag.get_combined_minimum_size()
		var h: float = _button.size.y if _button != null else ns.y
		_news_tag.position = news_tag_position(x0, y, tw, h, ns)
		_news_tag.size = ns
		_centre_left_of_badge(_button, ns.x)  # [lane:screens]


# Reserves the badge's room on [param b]'s right with a clear icon so its
# words centre in the space left of the badge, not on the whole button
# (screens round 7). An icon, not a style box override, so ButtonFeel still
# lends the focused button its lifted hover face.  # [lane:screens]
static func _centre_left_of_badge(b: Button, tag_w: float) -> void:  # [lane:screens]
	var sb: StyleBox = b.get_theme_stylebox(&"normal")
	var ml: float = sb.get_margin(SIDE_LEFT) if sb != null else 0.0
	var mr: float = sb.get_margin(SIDE_RIGHT) if sb != null else 0.0
	var w: int = int(news_label_margin_right(ml, tag_w) - mr - float(b.get_theme_constant(&"h_separation")))
	if w < 1:
		return
	var img := Image.create_empty(w, 1, false, Image.FORMAT_RGBA8)
	b.icon = ImageTexture.create_from_image(img)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.expand_icon = false


## The right content margin that centres a button's words between its left
## frame edge and the "New" badge: the badge, its inset and the same margin
## the left side keeps ([param left_margin]).
static func news_label_margin_right(left_margin: float, tag_w: float) -> float:  # [lane:screens]
	return left_margin + tag_w + NEWS_INSET_PX


## Columns between the "New" badge and the tavern button's right edge.  # [lane:screens]
const NEWS_INSET_PX: float = 7.0  # [lane:screens] round 9: clears the button's inner rim by 2 px


## Where the "New" badge [param tag] in size sits on a button at
## ([param x0], [param y]), [param tw] by [param h]: inside its right end,
## [constant NEWS_INSET_PX] from the edge, centred on its rows.
static func news_tag_position(x0: float, y: float, tw: float, h: float, tag: Vector2) -> Vector2:  # [lane:screens]
	return Vector2(roundf(x0 + tw - NEWS_INSET_PX - tag.x), roundf(y + (h - tag.y) * 0.5))


## The least width of a button whose centred words, [param text_w] wide,
## end [param clear] px before a badge [param tag_w] wide placed by
## [method news_tag_position].
static func news_button_w(text_w: float, tag_w: float, clear: float) -> float:  # [lane:screens]
	return ceilf(text_w + 2.0 * (tag_w + NEWS_INSET_PX + clear))


# The width of a button's words alone (no frame).
static func _button_text_w(b: Button) -> float:  # [lane:screens]
	return ceilf(b.get_theme_font(&"font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size(&"font_size")).x)


# The size a button's words need, measured from its font (its own minimum
# size is cached until the next layout pass, so it lags a Text size change).
static func _button_need(b: Button) -> Vector2:
	var font: Font = b.get_theme_font(&"font")
	var fs: int = b.get_theme_font_size(&"font_size")
	var frame: Vector2 = b.get_theme_stylebox(&"normal").get_minimum_size()
	return Vector2(ceilf(font.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + frame.x), ceilf(font.get_height(fs) + frame.y))


# The button that starts with focus.
func _default_button() -> Button:
	return _quick if _quick != null and not _tavern_first else _button


func _recap_layout() -> Dictionary:
	return _sub(_recap_cfg, "layout")


func _quick_words() -> Dictionary:
	return _sub(_sub(_recap_cfg, "quick"), "words")


## [param tex] without its empty top rows (an [AtlasTexture] over the
## painted part), so a portrait with clear air over its head takes only
## the height it paints (screens round 5: Mara's 17 empty rows pushed the
## recap card up off its last line). Null and fully painted textures come
## back as they are.  # [lane:screens]
static func trim_top(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		return tex
	var used: Rect2i = img.get_used_rect()
	if used.size.y <= 0 or used.position.y <= 0:
		return tex
	var at := AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(0, used.position.y, img.get_width(), img.get_height() - used.position.y)
	return at


# Mara's card: below the recap card when there is one.
func _mara_rect() -> Rect2:
	if _recap_card != null:
		return _above_buttons(_rect(_recap_layout(), "mara_card", Rect2(352, 220, 276, 94)))
	return _above_buttons(_rect(_sub(_cfg, "layout"), "mara_card", Rect2(352, 188, 276, 126)))


# True at a Text size where the buttons and the key hint strip no longer
# fit on one line (screens round 3: "ENTER Continue" butted the buttons at
# 150%): the hint keeps the bottom line and the buttons sit above it.
func _stacked() -> bool:
	# The key hint strip is centred under the buttons like every other
	# screen's (screens round 5), so the row always rides above it once the
	# recap block is loaded; recap.layout.stack_hint_text_pct can still hold
	# it down at small Text sizes.  # [lane:screens]
	if _recap_cfg.is_empty():
		return false
	var pct: int = AccessibilityApplier.text_scale_pct(UiThemeBuilder.live_settings())
	return pct >= int(_recap_layout().get("stack_hint_text_pct", 130))


# The top of the button row in stacked mode (see [method _stacked]).
func _stacked_buttons_y(h: float) -> float:
	var rl: Dictionary = _recap_layout()
	return get_viewport_rect().size.y - hint_band(rl, AccessibilityApplier.text_scale_pct(UiThemeBuilder.live_settings())) - h - float(rl.get("stack_gap_px", 2))


## The height the centred key hint strip takes at the screen's foot at
## [param text_pct] Text: [code]hint_band_px[/code] at 100%, growing by
## [code]hint_band_step_px[/code] for every 50% more (screens round 5).
static func hint_band(rl: Dictionary, text_pct: int) -> float:  # [lane:screens]
	var steps: float = maxf(0.0, float(text_pct - 100) / 50.0)
	return float(rl.get("hint_band_px", 23)) + ceilf(steps * float(rl.get("hint_band_step_px", 3)))


# [param r] with its bottom kept clear of the raised button row when stacked.
func _above_buttons(r: Rect2) -> Rect2:
	if not _stacked():
		return r
	var limit: float = _stacked_buttons_y(_button_row_h()) - float(_recap_layout().get("stack_clear_px", 4))  # [lane:screens] the row's real height
	return Rect2(r.position, Vector2(r.size.x, minf(r.end.y, limit) - r.position.y))


# The button row's height: layout.button_h, or what the words need when
# that is more (the page and Mara's card keep clear of the real row).  # [lane:screens]
func _button_row_h() -> float:
	var h: float = float(_recap_layout().get("button_h", 26))
	for b: Button in [_button, _quick]:
		if b != null:
			h = maxf(h, maxf(_button_need(b).y, b.get_combined_minimum_size().y))
	return h


# Straight back down is offered for a real ended night it can start (the
# sample night shows it too, so its look can be checked).
func _quick_available() -> bool:
	if _recap_cfg.is_empty():
		return false
	if _demo:
		return true
	return StraightBackDown.new(GameData.db, Profile.data, GameData.effects).available(RunState.data)


func _tavern_waits() -> bool:
	if _demo:
		return OS.get_cmdline_user_args().has("--tavern-news")
	return not TavernNews.what_waits(GameData.db, Profile.data, RunState.data, GameData.effects, _recap_cfg).is_empty()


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
	v.add_theme_color_override(&"font_color", _tone_colour(str(r.get("tone", ""))))
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(v)
	_row_views.append({"row": r, "node": row, "value": v, "best": best, "leader": leader})
	return row


# The ink a ledger value is written in: Soot, or an extra line's tone.
static func _tone_colour(tone: String) -> Color:
	var paper: Color = UiKit.surface(&"parchment_burnt")
	match tone:
		ResultsExtras.TONE_GOOD:
			return UiPalette.readable_on(UiPalette.MOSS_DARK, paper)
		ResultsExtras.TONE_BAD:
			return UiPalette.readable_on(UiPalette.BLOOD, paper)
		ResultsExtras.TONE_GOLD:
			return UiPalette.readable_on(UiPalette.DARK_OAK, paper)
	return UiPalette.SOOT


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
	# Embers are Flame (bible 4.1, 7), like the ember icon beside them; the 2x
	# numerals are large text, so F4 on Umbra (4.1:1) passes AA large.
	_embers_label.add_theme_color_override(&"font_color", UiPalette.embers_text(UiKit.surface(&"inset")))  # [lane:screens]
	top.add_child(_embers_label)
	# The breakdown is written under the payout on the page itself, beside
	# the seal ([method _footer]), where the page had spare room.
	return box


# Seed code at the left, the wax seal at the right.
func _footer(outcome: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 6)
	# Left: the Embers breakdown straight under the total, then the seed
	# (screens round 2: the page had a blank band above the seed while the
	# breakdown was hidden for want of room).
	var left := VBoxContainer.new()
	left.add_theme_constant_override(&"separation", 1)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(left)
	_parts_label = _label(ResultsLedger.embers_parts(_result, _words), &"LabelMicro")
	_parts_label.add_theme_color_override(&"font_color", UiPalette.SOOT)
	_parts_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(_parts_label)
	var seed_label: Label = _label(str(_words.get("seed", "{seed}")).format({"seed": str(_result.get("seed_code", ""))}), &"LabelMicro")
	_seed_label = seed_label  # [lane:screens]
	# Straight under the breakdown, not pushed to the foot (screens round 3:
	# 25 px of blank parchment sat between them); the seal keeps the corner.
	seed_label.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	left.add_child(seed_label)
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
	_mara_portrait.texture = trim_top(_mara_portrait.texture)  # [lane:screens]
	_mara_portrait.stretch_mode = TextureRect.STRETCH_KEEP
	_mara_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mara_portrait.size_flags_vertical = Control.SIZE_SHRINK_END
	_mara_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_mara_portrait)
	_mara_note = PanelContainer.new()
	_mara_note.theme_type_variation = &"PanelParchment"
	# No mug ring in the note's corner (screens round 3: it read as a stray).
	_mara_note.add_theme_stylebox_override(&"panel", UiKit.plain_parchment(UiThemeBuilder.PANEL_CONTENT[&"parchment"]))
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
	var r: Rect2 = _above_buttons(_rect(layout, "page", Rect2(12, 22, 330, 292)))
	# Room for the ribbon above the page's top edge.
	var top: float = maxf(r.position.y, float(ScreenTitle.rise(_title)) + 2.0)
	r = Rect2(r.position.x, top, r.size.x, r.end.y - top)
	var drop: Array = layout.get("compact_drop", []) if layout.get("compact_drop") is Array else []
	var step: int = 0
	# Measure what the words need, not the rect the page was given, with
	# every count at its final figure.
	for view: Dictionary in _row_views:
		(view["value"] as Label).text = str((view["row"] as Dictionary)["value"])
	_embers_label.text = str(ResultsLedger.embers_total(_result))
	_page.custom_minimum_size = Vector2.ZERO
	# What the page gives up, in order (screens round 2): the least telling
	# row first (layout.compact_drop[0]), then the Embers breakdown, the sub
	# heading, the seed line (the seal moves to the corner), then the other
	# compact_drop rows. The breakdown and subtitle outlast "Relics carried".
	# Screens round 5: first the ledger's row gap tightens a pixel, then the
	# seed goes, then the gap closes one more (Gold in hand is the player's; the seed is not), then the
	# breakdown and the seal, then layout.compact_drop_first rows, the sub
	# heading, and the other compact_drop rows (Gold in hand last).  # [lane:screens]
	var plan: Array[String] = compact_plan(drop, int(layout.get("compact_drop_first", 1)))
	_wrap_long_values(r.size.x - _page.get_theme_stylebox(&"panel").get_minimum_size().x - 2.0 * float(layout.get("page_text_inset_px", 6)))
	_break_parts(r.size.x - _page.get_theme_stylebox(&"panel").get_minimum_size().x - 2.0 * float(layout.get("page_text_inset_px", 6)))
	while _page.get_combined_minimum_size().y > r.size.y and step < plan.size():
		var what: String = plan[step]
		match what:
			"tight":
				_rows_box.add_theme_constant_override(&"separation", maxi(0, ROW_SEP - 1))
				# The theme cache refreshes on the next notification; force it so
				# the measure below sees the tighter gap.
				_rows_box.notification(NOTIFICATION_THEME_CHANGED)
				_rows_box.update_minimum_size()
			"seed":
				_seed_label.visible = false
			"tighter":
				_rows_box.add_theme_constant_override(&"separation", maxi(0, ROW_SEP - 2))
				_rows_box.notification(NOTIFICATION_THEME_CHANGED)
				_rows_box.update_minimum_size()
			"parts":
				_parts_label.visible = false
			"sub":
				_sub_label.visible = false
			"corner":
				_stamp_on_corner()
			_:
				_drop_row(what.trim_prefix("row:"))
		step += 1
	# Give back what still fits, the footer (seed and seal) first, then the
	# sub heading, then the breakdown (a wrapped value can over-count the
	# first measure).
	if _seal_on_corner:
		_parts_label.visible = false
		_unstamp()
		if _page.get_combined_minimum_size().y > r.size.y:
			_stamp_on_corner()
	for give: Label in [_sub_label, _parts_label, _seed_label]:
		if give == null or give.visible or (give != _sub_label and not _footer_row.visible):
			continue
		give.visible = true
		if _page.get_combined_minimum_size().y > r.size.y:
			give.visible = false
	var inner_w: float = r.size.x - _page.get_theme_stylebox(&"panel").get_minimum_size().x - 2.0 * float(layout.get("page_text_inset_px", 6))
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
	if _recap_card != null:
		_fit_mara(_mara_rect(), _above_buttons(_rect(_recap_layout(), "card", Rect2(352, 12, 276, 202))))
		_place_pair()
	else:
		_fit_mara(_above_buttons(_rect(layout, "mara_card", Rect2(352, 208, 276, 106))), _rect(layout, "killer_card", Rect2(352, 12, 276, 190)))  # [lane:screens] clear of the raised row


## The order the page gives things up when big text leaves no room:
## "tight" (the ledger's row gap less 1 px), "seed", "tighter" (the gap
## less 2 px), "parts" (the Embers breakdown),
## "corner" (the footer and seal), the first [param first] rows of
## [param drop] as "row:<key>", "sub" (the sub heading), then the rest.
static func compact_plan(drop: Array, first: int) -> Array[String]:  # [lane:screens]
	var plan: Array[String] = ["tight", "seed", "tighter", "parts", "corner"]
	var n: int = mini(maxi(first, 0), drop.size())
	for i: int in n:
		plan.append("row:" + str(drop[i]))
	plan.append("sub")
	for i: int in range(n, drop.size()):
		plan.append("row:" + str(drop[i]))
	return plan


# The Embers breakdown breaks between its items only, never after a "·"
# (screens round 3), in the width the footer leaves beside the seal.
func _break_parts(inner_w: float) -> void:
	if _parts_label == null:
		return
	var font: Font = _parts_label.get_theme_font(&"font")
	var fs: int = _parts_label.get_theme_font_size(&"font_size")
	var row_sep: float = float(_footer_row.get_theme_constant(&"separation")) if _footer_row != null else 6.0
	var seal_w: float = _seal.get_combined_minimum_size().x + row_sep if _seal != null and _seal.get_parent() == _footer_row else 0.0
	var sep: String = str(_words.get("embers_sep", " · "))
	var raw: String = ResultsLedger.embers_parts(_result, _words)
	_parts_label.text = ResultsLedger.wrap_parts(raw, sep, inner_w - seal_w - 2.0, func(t: String) -> float:
		return font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)


# A value too long for its row (a Tale's name at 150% Text) moves to a
# line of its own under the label, right-aligned, instead of being cut
# with an ellipsis (screens round 2: "The Missing Br..." lost the story's
# name). Only a value still too long for a whole line is then cut.
func _wrap_long_values(inner_w: float) -> void:
	for view: Dictionary in _row_views:
		var row: HBoxContainer = view["node"]
		if not row.visible or row.get_combined_minimum_size().x <= inner_w:
			continue
		var old: Label = view["value"]
		var line: Label = _label(old.text, &"LabelMicro")
		line.add_theme_color_override(&"font_color", old.get_theme_color(&"font_color"))
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		line.clip_text = true
		line.custom_minimum_size.x = 0
		old.visible = false
		var parent: Node = row.get_parent()
		parent.add_child(line)
		parent.move_child(line, row.get_index() + 1)
		view["value"] = line
		view["wrapped"] = line


# No room for the footer: the seed line goes and the seal with it (it is
# parked on the page, hidden, so the reveal can still drive it).
func _stamp_on_corner() -> void:
	_footer_row.visible = false
	_footer_row.remove_child(_seal)
	_page.add_child(_seal)
	_seal.top_level = true
	_seal.size = _seal.custom_minimum_size
	_seal_on_corner = true
	# No room in the footer means no seal: on the corner it overlapped the
	# torn edge beside the banner and read as a stray badge (screens round 4).
	_seal.visible = false  # [lane:screens]


# Takes the seal back off the corner into the footer (the first measure
# over-counted and the footer fits after all).
func _unstamp() -> void:
	_page.remove_child(_seal)
	_seal.top_level = false
	_seal.visible = true  # [lane:screens]
	_footer_row.add_child(_seal)
	_footer_row.visible = true
	_seal_on_corner = false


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
	# Beside the recap card Mara keeps her portrait and drops to the small
	# ink first: the recap needs the height more than her line needs the size.
	var modes: Array = [[true, &"LabelInk"], [false, &"LabelInk"], [false, &"LabelInkMicro"]]
	if _recap_card != null:
		modes = [[true, &"LabelInk"], [true, &"LabelInkMicro"], [false, &"LabelInkMicro"]]
	for mode: Array in modes:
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
	_balance_verdict()
	if _mara_portrait.visible:
		height = maxf(height, float(_mara_portrait.texture.get_height()))
	height = maxf(height, r.size.y if _mara_portrait.visible else 0.0)
	_mara.position = Vector2(r.position.x, r.end.y - height)
	_mara.size = Vector2(r.size.x, height)
	var card_bottom: float = minf(killer.end.y, _mara.position.y - (r.position.y - killer.end.y))
	var card_rect := Rect2(killer.position, Vector2(killer.size.x, card_bottom - killer.position.y))
	if _recap_card != null:
		# The recap sheds its strip and then its top line to keep the
		# killing hit and the lesson whole; Mara gives way if it still lacks room.
		var room: float = r.end.y - killer.position.y
		if not _recap_card.fit(card_rect.size.y, card_rect.size.x):
			# The lesson outranks Mara's line: the card takes what it needs
			# and Mara steps aside when her note no longer fits below it.
			_recap_card.fit(room, card_rect.size.x)
			card_rect.size.y = minf(room, _recap_card.needed_height())
			_mara.visible = card_rect.end.y + (r.position.y - killer.end.y) + height <= r.end.y
		else:
			# A card that shed a line holds no empty band under its lesson
			# (screens round 5).  # [lane:screens]
			card_rect.size.y = minf(card_rect.size.y, ceilf(_recap_card.needed_height()))
		_place(_recap_card, card_rect)
	else:
		_place(_killer_card, card_rect)


# Mara's line wraps to even lines: the narrowest width that keeps the
# same number of lines, so no word is left alone on the last one
# (screens round 3: "morning." sat by itself).
func _balance_verdict() -> void:
	var font: Font = _verdict_label.get_theme_font(&"font")
	var fs: int = _verdict_label.get_theme_font_size(&"font_size")
	var w: float = _verdict_label.custom_minimum_size.x
	if font == null or w <= 0.0:
		return
	var lines_at: Callable = func(width: float) -> int:
		return roundi(font.get_multiline_string_size(_verdict, HORIZONTAL_ALIGNMENT_LEFT, width, fs).y / maxf(1.0, font.get_height(fs)))
	var n: int = lines_at.call(w)
	if n < 2:
		return
	var best: float = w
	var trial: float = w - 2.0
	while trial > w * 0.6 and lines_at.call(trial) == n:
		best = trial
		trial -= 2.0
	_verdict_label.custom_minimum_size.x = best
	_verdict_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


# Starts the reveal (after the class card, when there is one).
func _begin() -> void:
	if is_instance_valid(_button):
		_button.grab_focus()
	if _demo and OS.get_cmdline_user_args().has("--quick-shot"):
		_skip()
		_on_quick.call_deferred()
		return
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
	if _killer_card != null:
		_killer_card.reveal = _reveal.progress("killer")
	if _recap_card != null:
		_recap_card.reveal = _reveal.progress("killer")
	for i: int in _row_views.size():
		var view: Dictionary = _row_views[i]
		var id: String = "row%d" % i
		var node: Control = view["node"]
		var since: float = _reveal.time - _reveal.start_of(id)
		node.modulate.a = (1.0 if _reduced else clampf(since / ROW_FADE_S, 0.0, 1.0)) if _reveal.started(id) else 0.0
		if view.has("wrapped"):
			(view["wrapped"] as Control).modulate.a = node.modulate.a
		(view["value"] as Label).text = ResultsLedger.counted(view["row"], _ease_out(_reveal.progress(id)))
		if view["best"] != null:
			_pop(view["best"], _reveal.since_finished(id), pop_s)
	_embers_label.text = str(roundi(float(ResultsLedger.embers_total(_result)) * _ease_out(_reveal.progress("embers"))))
	if _embers_best != null:
		_pop(_embers_best, _reveal.since_finished("embers"), pop_s)
	_seal.stamp = _back_out(_reveal.progress("seal"))
	if _seal_on_corner:
		# The page's top right corner, clear of the title ribbon on the left
		# (screens round 3: at the top left it sat by the ribbon's tail and
		# read as a stray mark).
		_seal.global_position = (_page.global_position + Vector2(_page.size.x - SEAL_CORNER.x, SEAL_CORNER.y) - _seal.size * 0.5).floor()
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
	if _quick_t >= 0.0:
		_finish_quick()
		return
	_button.disabled = true
	if _quick != null:
		_quick.disabled = true
	SceneRouter.go(&"tavern")


# Any key, button or tap shows the whole page at once while it writes
# itself (the press is used up: it never also presses a button).
func _input(event: InputEvent) -> void:
	if not _running or _hold_at >= 0.0:
		if _quick_t >= 0.0 and _is_press(event):
			get_viewport().set_input_as_handled()
			_finish_quick()
		return
	if _is_press(event):
		get_viewport().set_input_as_handled()
		_skip()


static func _is_press(event: InputEvent) -> bool:
	return StraightBackDown.is_press(event)


# Straight back down: the next night starts now (the same calls the
# tavern's cellar door makes), the die lands inline, then the map.
func _on_quick() -> void:
	if _quick == null or _quick.disabled:
		return
	if _running:
		_skip()
		return
	_quick.disabled = true
	_button.disabled = true
	if _demo:
		_quick_night = {"plate": "d20 (14) = 14", "label": "Coin and Charm", "tale_id": str(_result.get("tale_id", "")), "fortune": {"natural": 14, "row": 14}}
	else:
		var sbd := StraightBackDown.new(GameData.db, Profile.data, GameData.effects)
		_quick_night = sbd.start(RunState.flow, RunState.data, Rng.streams.cosmetic(), Rng.streams)
		if _quick_night.is_empty():
			SceneRouter.go(&"tavern")
			return
		SaveService.request_save(&"run_start")
	_show_quick()


func _show_quick() -> void:
	var q: Dictionary = _sub(_recap_cfg, "quick")
	var words: Dictionary = _quick_words()
	_quick_hold = float(q.get("reduced_hold_s" if _reduced else "roll_hold_s", 1.6))
	_quick_spin = 0.0 if _reduced else float(q.get("roll_spin_s", 0.5))
	_quick_panel = PanelContainer.new()
	_quick_panel.theme_type_variation = &"PanelInset"
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 0)
	_quick_panel.add_child(col)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(row)
	# Ysolde's own die, the 16 px Velvet d20 (art bible 7; screens round 3:
	# a gold coin read as money, not a roll).
	var die := D20Glyph.new()
	die.die_size = 16
	die.look = &"velvet"
	die.face = 0
	die.custom_minimum_size = Vector2(16, 16)
	die.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(die)
	var who: Label = _label(str(words.get("fortune", "")), &"LabelMicro")
	row.add_child(who)
	_quick_label = _label("", &"Label")
	_quick_label.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.GOLD, UiKit.surface(&"inset")))
	row.add_child(_quick_label)
	var tale_name: String = str(GameData.db.tale(str(_quick_night.get("tale_id", ""))).get("name", ""))
	_quick_sub = _label(str(words.get("tale", "")).format({"tale": tale_name}) if tale_name != "" else "", &"LabelMicro")
	_quick_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# The Tale is already on the page two lines up: the strip says only what
	# the die did (screens round 3); the Tale stays in the spoken name.
	_quick_sub.visible = false
	col.add_child(_quick_sub)
	_button.visible = false
	_quick.visible = false
	if _news_tag != null:
		_news_tag.visible = false
	add_child(_quick_panel)
	var rl: Dictionary = _recap_layout()
	var w: float = float(rl.get("tavern_w", 150)) + float(rl.get("button_gap", 10)) + float(rl.get("quick_w", 170))
	var min_size: Vector2 = _quick_panel.get_combined_minimum_size()
	w = maxf(w, min_size.x)
	# Centred on the screen, 6 px under the page and Mara's card (screens
	# round 2: it sat on the parchment's bottom edge), kept on screen.
	var h: float = maxf(min_size.y, float(rl.get("button_h", 26)))
	var view: Vector2 = get_viewport_rect().size
	var y: float = minf(maxf(_page.position.y + _page.size.y, _mara.position.y + _mara.size.y) + 6.0, view.y - h - float(rl.get("quick_bottom_px", 8)))
	_place(_quick_panel, Rect2(floorf((view.x - w) * 0.5), y, w, h))
	_quick_t = 0.0
	_tick_quick(0.0)
	AudioDirector.play_sfx(&"dice_roll")


func _tick_quick(delta: float) -> void:
	if _quick_routed:
		return
	if OS.get_cmdline_user_args().has("--quick-shot") and _quick_t >= _quick_spin:
		_quick_t = _quick_spin
	else:
		_quick_t += delta
	var words: Dictionary = _quick_words()
	if _quick_t < _quick_spin:
		# The die tumbles: faces flick past, slowing, before it lands.
		var face: int = 1 + int(floorf(_quick_t * 37.0 + pow(_quick_t, 0.5) * 11.0)) % 20
		_quick_label.text = str(face)
		return
	# The die's number and what it landed on, not the sum written out
	# (screens round 2: "d20 (14) = 14" said the same number twice); the full
	# plate stays in the accessible name.
	var rolled: Dictionary = _quick_night.get("fortune", {}) if _quick_night.get("fortune") is Dictionary else {}
	var row_text: String = str(int(rolled.get("row", 0))) if not rolled.is_empty() else str(_quick_night.get("plate", ""))
	if int(rolled.get("natural", 0)) == 20:
		row_text = "Natural 20"
	var landed: String = str(words.get("result", "{plate}")).format({"plate": str(_quick_night.get("plate", "")), "row": row_text, "label": str(_quick_night.get("label", ""))})
	if _quick_label.text != landed:
		_quick_label.text = landed
		AudioDirector.play_sfx(&"dice_land")
		_quick_panel.accessibility_name = "%s %s, %s. %s" % [str(words.get("fortune", "")), str(_quick_night.get("plate", "")), str(_quick_night.get("label", "")), _quick_sub.text]
	if _quick_t >= _quick_spin + _quick_hold and not OS.get_cmdline_user_args().has("--quick-shot"):
		_finish_quick()


# On to the map (any press during the hold gets there sooner).
func _finish_quick() -> void:
	if _quick_routed:
		return
	if _demo:
		if not OS.get_cmdline_user_args().has("--quick-shot"):
			_quick_routed = true
			SceneRouter.go(&"tavern")
		return
	_quick_routed = true
	SceneRouter.go(&"run_map")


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
