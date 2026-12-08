class_name LevelUpPanel
extends CanvasLayer
## The choice overlay shown on the map (progression.md R5 and UI
## Requirements; weapons-and-relics.md boss relics): a Training card row
## (levels 3, 6, 9), a perk shortlist of three cards (or "Seasoned"), or the
## boss relic offer with a Skip-for-gold card. One choice at a time; the
## composition root resolves it through RunFlow and reopens the panel for
## the next one.
##
## Cards behave like objects (src/ui/common/cards): the focused or hovered
## card lifts with a growing shadow and [code]ui_move[/code]; a pick makes
## the chosen card pulse, burns the others away and flies the chosen card to
## where it lives in the HUD ([method home_of]) before [signal chosen] is
## emitted; confirm pressed again skips to the end. A relic gained on this
## screen gets its reveal ([RelicRevealLayer], which the panel hosts for
## the map).
##
## Usage:
## [codeblock]
## panel.chosen.connect(_on_choice)
## panel.open(RunState.flow.pending_choice(), GameData.db, RunState.data)
## [/codeblock]

## The player picked [param id] for a choice of [param kind]
## ("training": a stat, "perk": a perk id or "" for Seasoned,
## "boss_relic": a relic id or "" to skip).
signal chosen(kind: String, id: String)

## Card sizes in game px (perk and relic cards; Training cards).
const CARD := Vector2(148, 196)
const STAT_CARD := Vector2(120, 164)
## The widest a row of cards may be (four Spoils cards narrow to fit).
const ROW_MAX_W: float = 612.0
const GAP: float = 12.0
## Top of the header ribbon: below the map HUD's top strip (HP, gold, LV),
## which the ribbon must never cover.
const RIBBON_Y: float = 24.0
## Top of the card row.
const ROW_Y: float = 82.0
## The tallest a card may grow (game px from ROW_Y) at large Text sizes:
## down to just above the key hint strip.
const ROW_MAX_H: float = 252.0
## The kit card frames keep this transparent rim inside the button's rect
## (room for the focus ring), game px.
const CARD_RIM: int = 3
## Width of the Spoils Skip card as a share of a relic card.
const SKIP_W_SHARE: float = 0.6
## Parchment above and below the Skip card's words, game px.
const SKIP_PAD_Y: float = 4.0
## The key hint context the cards show ("Choose", "Take").
const KEY_HINT_CONTEXT: String = "card_pick"

var _root: Control
var _veil: ColorRect
var _ribbon: PanelContainer
var _title: Label
var _subtitle: Label
var _row: Control
var _kind: String = ""
var _busy: bool = false
var _closer: ModalCloser
var _cards: Array[ChoiceCard] = []
var _slots: Array[Vector2] = []
var _reveal: CardReveal
var _reveal_t: float = -1.0
var _ids: Array[String] = []
var _lifts: Array[CardLift] = []
var _picker: CardPicker
var _motion: CardMotion
var _relics: RelicRevealLayer
var _pick_id: String = ""

## Where a picked card flies to, in canvas coordinates:
## [code]func(kind: String, id: String) -> Vector2[/code]. The screen that
## hosts the panel may set it to point at its own HUD; unset, the homes come
## from balance.ui.cards.homes (the map's top strip).
var home_provider: Callable = Callable()


func _ready() -> void:
	layer = 20
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.theme = UiKit.shared_theme()
	add_child(_root)
	_veil = ColorRect.new()
	_veil.color = Color(RunPalette.N1, 0.78)
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_veil)
	# The kit header ribbon, centred, clear of the HUD strip above it.
	var ribbon_row := CenterContainer.new()
	ribbon_row.position = Vector2(0, RIBBON_Y)
	ribbon_row.size = Vector2(640, 34)
	ribbon_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(ribbon_row)
	_ribbon = PanelContainer.new()
	_ribbon.theme_type_variation = &"PanelRibbon"
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ribbon_row.add_child(_ribbon)
	_title = Label.new()
	# The same title variation as every other screen's ribbon (ScreenTitle).
	_title.theme_type_variation = ScreenTitle.label_variation()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.custom_minimum_size = Vector2(120, 0)
	_title.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.SPARK, UiKit.surface(&"ribbon")))
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ribbon.add_child(_title)
	_subtitle = Label.new()
	_subtitle.position = Vector2(80, RIBBON_Y + 36)
	_subtitle.size = Vector2(480, 18)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Outlined text over the map (LabelHud): sizes come from the theme only.
	_subtitle.theme_type_variation = &"LabelHud"
	_subtitle.add_theme_color_override(&"font_color", UiPalette.CANDLE)
	_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_subtitle)
	_row = Control.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_row)
	# A choice that must be made: no close button; cancel, back or a tap
	# beside the cards pulses the cards instead.
	_closer = ModalCloser.attach(_root, _row, Callable(), CloseRules.new(false, CloseRules.Outside.NUDGE))
	# The pick flourish draws above the cards.
	_picker = CardPicker.new()
	_root.add_child(_picker)
	_picker.card_inset_px = CARD_RIM
	_picker.finished.connect(_on_pick_finished)
	# Relics gained on the map (Spoils, a Tale or event reward noticed on
	# arrival) get their reveal here, flying to the strip's relic count.
	_relics = RelicRevealLayer.attach(self, _relic_target)
	if OS.is_debug_build():
		# Debug (evidence shots): --card-hold=<pulse|burn|fly|land>:<0..1>
		# freezes a pick there; --card-pick=<n> picks card n once dealt.
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--card-hold="):
				var kv: PackedStringArray = a.trim_prefix("--card-hold=").split(":")
				var names: Dictionary = {"pulse": CardPick.Phase.PULSE, "burn": CardPick.Phase.BURN,
					"fly": CardPick.Phase.FLY, "land": CardPick.Phase.LAND}
				_picker.hold_at(names.get(kv[0], CardPick.Phase.BURN), float(kv[1]) if kv.size() > 1 else 0.5)
	visible = false
	set_process(false)


## True while a choice is shown.
func is_open() -> bool:
	return visible


## The Spoils subtitle for relics of [param tiers] and a skip worth
## [param skip_gold]: it says "boss relic" only when every relic on offer is
## a boss relic, and offers gold only when skipping pays.
static func spoils_subtitle(tiers: Array[String], skip_gold: int) -> String:
	var all_boss: bool = not tiers.is_empty()
	for t: String in tiers:
		if t != "boss":
			all_boss = false
	var what: String = "boss relic" if all_boss else "relic"
	var skip: String = "skip it for gold" if skip_gold > 0 else "leave them all"
	return "Take one %s for the road, or %s" % [what, skip]


## The ribbon's mood for the open choice: &"blood" or &"hearth".
func ribbon_mood() -> StringName:
	return &"blood" if _ribbon.theme_type_variation == UiKit.ribbon_type(&"blood") else &"hearth"


func _set_ribbon(mood: StringName) -> void:
	_ribbon.theme_type_variation = UiKit.ribbon_type(mood)
	var face: Color = UiKit.surface(&"ribbon" if mood == &"blood" else &"ribbon_hearth")
	_title.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.SPARK, face))


## The pick flourish (bots, tests and evidence).
func picker() -> CardPicker:
	return _picker


## The relic reveal the panel hosts (bots, tests and evidence).
func relic_reveal() -> RelicRevealLayer:
	return _relics


## Where the card for choice [param id] of [param kind] flies when picked,
## in canvas coordinates: [member home_provider] when set, else
## balance.ui.cards.homes ("perk", "training", "boss_relic"; "seasoned" for
## the Seasoned card and "skip" for Skip). [constant CardPicker.NO_HOME]
## when none is configured.
func home_of(kind: String, id: String) -> Vector2:
	if home_provider.is_valid():
		var v: Variant = home_provider.call(kind, id)
		if v is Vector2:
			return v
	var key: String = kind
	if id.is_empty():
		key = "seasoned" if kind == "perk" else "skip"
	var homes: Variant = GameData.db.balance_value("ui", "cards.homes", {}) if GameData.db != null else {}
	var at: Variant = (homes as Dictionary).get(key, []) if homes is Dictionary else []
	if at is Array and (at as Array).size() >= 2:
		return Vector2(float(at[0]), float(at[1]))
	return CardPicker.NO_HOME


func _relic_target(_id: String) -> Variant:
	var t: Variant = GameData.db.balance_value("ui", "relic_reveal.targets.map", []) if GameData.db != null else []
	return Vector2(float(t[0]), float(t[1])) if t is Array and (t as Array).size() >= 2 else null


## The cards on show, left to right (for bots, tests and evidence).
func cards() -> Array[ChoiceCard]:
	return _cards


## Shows [param choice] (a [method RunFlow.pending_choice] dictionary).
## [param db] resolves names and effects; [param run] supplies stacks and stats.
func open(choice: Dictionary, db: GameDb, run: RunData) -> void:
	for c: Node in _row.get_children():
		_row.remove_child(c)
		c.queue_free()
	_kind = str(choice.get("kind", ""))
	AudioDirector.play_sfx(StringName("levelup_" + _kind))
	_busy = false
	_ids.clear()
	_lifts.clear()
	_motion = CardMotion.live()
	# Bible 7: a focused card lifts 1 px, no overshoot.
	_motion.lift_px = 1
	_motion.overshoot_px = 0
	_picker.motion = _motion
	TipOverlay.notify("choice:" + _kind)
	# Spoils keep the Blood ribbon; Level up is good news and takes the
	# Hearthlight one (UiKit.RIBBONS: red keeps meaning harm).
	_set_ribbon(&"blood" if _kind == "boss_relic" else &"hearth")
	var cards: Array[ChoiceCard] = []
	# Which stat each offer buffs, for its stat mark (hud-and-menus.md rule 16).
	var tags: StatTags = StatTags.of(db)
	match _kind:
		"training":
			_title.text = "Level %d" % int(choice.get("level", 0))
			_subtitle.text = "Training: +1 to one stat (cap +5)"
			var avail: Array = choice.get("available", [])
			for s: Variant in choice.get("options", []):
				var stat_id: String = str(s)
				var now: int = int(run.stat_mods.get(stat_id, 0))
				# The gain itself ("+1 Might") is on the stat mark below.
				var c := _card(stat_id.capitalize(), "Now %+d" % now, STAT_CARD, stat_id)
				c.stat_name = stat_id
				# A stat has no rarity: the neutral oak card (decision 7).
				c.rarity = OakCard.RARITY
				c.icon_texture = StatIcons.texture(StringName(stat_id))
				c.set_footer("CAPPED" if not avail.has(stat_id) else "TRAINING")
				c.disabled = not avail.has(stat_id)
				# The gain in the stat's colour (hud-and-menus.md rule 16).
				var trained: Array[StringName] = [StringName(stat_id)]
				c.set_stats(trained, "+1 %s" % stat_id.capitalize())
				c.refresh_look()
				cards.append(c)
		"perk":
			_title.text = "Level %d" % int(choice.get("level", 0))
			var options: Array = choice.get("options", [])
			if options.is_empty():
				_subtitle.text = "No perk is left to learn"
				var c := _card("Seasoned", "+%d max HP" % db.balance_int("progression", "seasoned_max_hp", 10), CARD, "")
				c.rarity = "boon"
				c.icon_texture = PixelIcon.make_texture(&"heart")
				c.set_footer("SEASONED")
				c.set_stats(tags.for_effects([{"type": "build_modifier", "key": "max_hp", "value": db.balance_int("progression", "seasoned_max_hp", 10)}]))
				cards.append(c)
			else:
				_subtitle.text = "Choose a perk"
				var counts: Dictionary = ModifierStack.perk_counts(run)
				for id: Variant in options:
					var p: Dictionary = db.perk(str(id))
					var c := _card(str(p.get("name", id)), gain_text(p), CARD, str(id))
					c.rarity = db.balance_string("progression", "perk_rarity." + str(id), "common")
					c.icon_texture = IconLibrary.texture_or_fallback(&"perk", str(id))
					c.set_footer("%s  %d of %d" % [c.rarity.to_upper(), int(counts.get(str(id), 0)) + 1, int(p.get("max_stacks", 1))])
					c.set_stats(tags.for_entry(p))
					dress_build(c, p, run, db, int(counts.get(str(id), 0)) > 0)
					cards.append(c)
		"boss_relic":
			_title.text = "Spoils"
			var tiers: Array[String] = []
			for id: Variant in choice.get("options", []):
				tiers.append(str(db.relic(str(id)).get("rarity", "boss")))
			_subtitle.text = spoils_subtitle(tiers, int(choice.get("skip_gold", 0)))
			for id: Variant in choice.get("options", []):
				var r: Dictionary = db.relic(str(id))
				var c := _card(str(r.get("name", id)), gain_text(r), CARD, str(id))
				# The frame shows the relic's own tier (Spoils can hold any tier).
				c.rarity = str(r.get("rarity", "boss"))
				c.icon_texture = IconLibrary.texture_or_fallback(&"relic", str(id))
				c.dice_badge = (r.get("tags", []) as Array).has("dice")
				# The notched frame already says relic: the footer names the tier.
				c.set_footer(c.rarity.to_upper())
				c.set_stats(tags.for_entry(r))
				dress_build(c, r, run, db, false)
				cards.append(c)
			var skip_gold: int = int(choice.get("skip_gold", 0))
			var skip_text: String = "Take %d gold instead." % skip_gold if skip_gold > 0 else "Leave it on the floor."
			# Skip is the way out, not a fourth prize: a narrower card.
			var skip := _card("Skip", skip_text, Vector2(roundf(CARD.x * SKIP_W_SHARE), CARD.y), "")
			skip.rarity = OakCard.RARITY
			skip.icon_texture = PixelIcon.make_texture(&"coin")
			skip.set_footer("")
			cards.append(skip)
	_cards = cards
	_layout(cards)
	var hits: Array[Control] = []
	var live: Array[Control] = []
	for c: ChoiceCard in cards:
		hits.append(c)
		if not c.disabled:
			live.append(c)
	_closer.hit_controls = hits
	_closer.nudge_targets = live
	visible = true
	_veil.modulate.a = 0.0
	create_tween().tween_property(_veil, "modulate:a", 1.0, 0.15)
	for c: ChoiceCard in cards:
		if not c.disabled:
			c.grab_focus.call_deferred()
			break


## The rules text of a perk or relic [param entry] without its cost
## sentence (the card shows the cost on its own line).
static func gain_text(entry: Dictionary) -> String:
	var desc: String = str(entry.get("description", ""))
	var cost: String = str(entry.get("cost", ""))
	if cost != "" and desc.ends_with(cost):
		return desc.trim_suffix(cost).strip_edges()
	return desc


## Shows the cost line and the family tag of [param entry] on [param card]
## (design/gdd/scorecard/builds.md). [param owned] is true when taking it
## does not add an item (a further stack of a perk already taken).
static func dress_build(card: ChoiceCard, entry: Dictionary, run: RunData, db: GameDb, owned: bool) -> void:
	var cost: String = str(entry.get("cost", ""))
	if not str(entry.get("description", "")).ends_with(cost):
		cost = ""
	var fam: String = BuildIdentity.family_of(entry)
	card.set_build(cost, BuildIdentity.card_progress(run, db, fam, owned), BuildIdentity.colour(db, fam))


func _card(title: String, body: String, card_size: Vector2, id: String) -> ChoiceCard:
	var c := ChoiceCard.new()
	_row.add_child(c)
	c.setup(title, body, card_size)
	# The key hint strip says how to choose while a card has focus
	# (balance.ui.key_hints.contexts.card_pick; screens round 3).
	c.set_meta(&"key_hint_context", KEY_HINT_CONTEXT)
	c.pressed.connect(_on_pressed.bind(id))
	_ids.append(id)
	# The panel places its cards itself, so it adds the lift's offset.
	var lift := CardLift.attach(c, _motion)
	lift.auto_apply = false
	lift.rim_px = CARD_RIM
	lift.sound = false
	lift.glow = false
	lift.moved.connect(_apply_reveal)
	_lifts.append(lift)
	return c


func _layout(cards: Array[ChoiceCard]) -> void:
	_slots.clear()
	if cards.is_empty():
		return
	var w: float = cards[0].size.x
	var h: float = cards[0].size.y
	# A narrow Skip card counts as a share of a card.
	var share: Array[float] = []
	var units: float = 0.0
	for c: ChoiceCard in cards:
		share.append(SKIP_W_SHARE if _is_skip(c) else 1.0)
		units += share[-1]
	var fit: float = floorf((ROW_MAX_W - GAP * (cards.size() - 1)) / units)
	if fit < w:
		w = fit
	# The subtitle sits under the ribbon however tall the title's text size
	# makes it, and the cards under the subtitle.
	var sub_y: float = RIBBON_Y + maxf(36.0, _ribbon.get_combined_minimum_size().y + 2.0)
	_subtitle.position.y = sub_y
	# The gap leaves room for a focused card's lift (and its focus ring), so
	# a raised card never touches the subtitle.
	var lift_room: float = float(_motion.lift_px + _motion.overshoot_px) if _motion != null and not _motion.reduced else 0.0
	var row_y: float = maxf(ROW_Y, sub_y + _subtitle.get_combined_minimum_size().y + 6.0 + lift_room)
	# A part that cannot wrap (a stat mark at a large Text size) widens the
	# cards, up to the row's width.
	for c: ChoiceCard in cards:
		if not _is_skip(c):
			w = clampf(ceilf(c.content_width()), w, maxf(w, fit))
	# Larger Text sizes: widen the cards (up to the row's width), then grow
	# them, so no text spills out of the frame.
	var need: float = _tallest(cards, w)
	if need > h and w < fit:
		w = fit
		need = _tallest(cards, w)
	if need > h:
		# Room for a line the label's own word wrap may break that the
		# font measure did not (word-smart wrapping breaks a little sooner).
		need += float(UiThemeBuilder.live_role_size(&"micro"))
	h = maxf(h, ceilf(minf(need, ROW_MAX_H - (row_y - ROW_Y))))
	for i: int in cards.size():
		var want := Vector2(roundf(w * share[i]), h)
		if _is_skip(cards[i]):
			# Skip is only as tall as its words (screens round 3: two thirds
			# of it was bare parchment), centred on the row below.
			want.y = minf(h, ceilf(cards[i].content_height(want.x)) + SKIP_PAD_Y * 2.0)
		if cards[i].size != want:
			cards[i].resize_card(want)
	var total: float = w * units + GAP * (cards.size() - 1)
	var x: float = roundf(320.0 - total * 0.5)
	for i: int in cards.size():
		var c: ChoiceCard = cards[i]
		var target := Vector2(x, roundf(row_y + maxf(CARD.y - h, 0.0) * 0.5 + (h - c.size.y) * 0.5))
		x += c.size.x + GAP
		_slots.append(target)
		var prev: ChoiceCard = cards[(i - 1 + cards.size()) % cards.size()]
		var next: ChoiceCard = cards[(i + 1) % cards.size()]
		c.focus_neighbor_left = c.get_path_to(prev)
		c.focus_neighbor_right = c.get_path_to(next)
		c.focus_neighbor_top = c.get_path_to(c)
		c.focus_neighbor_bottom = c.get_path_to(c)
		c.focus_previous = c.get_path_to(prev)
		c.focus_next = c.get_path_to(next)
	var reduced: bool = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	var cfg: Variant = GameData.db.balance_value("ui", "screens.card_reveal", {}) if GameData.db != null else {}
	_reveal = CardReveal.from_config(cfg if cfg is Dictionary else {}, reduced)
	_reveal_t = 0.0
	_apply_reveal()
	set_process(true)
	_align_costs.call_deferred(cards)


# True for the Spoils Skip card.
func _is_skip(c: ChoiceCard) -> bool:
	return _kind == "boss_relic" and OakCard.is_oak(c.rarity) and c.title_text() == "Skip"


# The rules text of every card in the row is held to the tallest one's
# height, so the cost lines start on one baseline (after a layout pass, when
# the wrapped heights are known).
func _align_costs(cards: Array[ChoiceCard]) -> void:
	await get_tree().process_frame
	var tallest: float = 0.0
	for c: ChoiceCard in cards:
		if is_instance_valid(c) and not _is_skip(c):
			tallest = maxf(tallest, c.body_height())
	var chip_h: float = 0.0
	for c: ChoiceCard in cards:
		if is_instance_valid(c) and not _is_skip(c):
			c.hold_body_height(tallest)
			chip_h = maxf(chip_h, c.chip_height())
	# A card with no stat mark keeps the mark's room, so every family tag and
	# footer in the row sits on one line (screens round 3).
	for c: ChoiceCard in cards:
		if is_instance_valid(c) and not _is_skip(c):
			c.reserve_chip_height(chip_h)


func _process(delta: float) -> void:
	if _reveal_t < 0.0:
		set_process(false)
		return
	_reveal_t += delta
	_apply_reveal()
	if _reveal_t >= _reveal.total_s(_cards.size()):
		_reveal_t = -1.0
		set_process(false)
		# The deal is over: from here a focus change is the player's move.
		for l: CardLift in _lifts:
			l.sound = true
		if OS.is_debug_build():
			for a: String in OS.get_cmdline_user_args():
				if a.begins_with("--card-pick="):
					var i: int = clampi(int(a.trim_prefix("--card-pick=")), 0, _ids.size() - 1)
					_cards[i].grab_focus()
					_on_pressed.call_deferred(_ids[i])


## Places every card for the current reveal time: whole game px only.
func _apply_reveal() -> void:
	for i: int in mini(_cards.size(), _slots.size()):
		var c: ChoiceCard = _cards[i]
		if not is_instance_valid(c):
			continue
		var t: float = maxf(_reveal_t, 0.0) if _reveal_t >= 0.0 else 99.0
		var lifted := Vector2(_lifts[i].offset()) if i < _lifts.size() else Vector2.ZERO
		c.position = _slots[i] + Vector2(0, _reveal.offset_at(i, t)) + lifted
		if not _busy:
			c.modulate.a = _reveal.alpha_at(i, t)


func _on_pressed(id: String) -> void:
	if _busy:
		# Confirm pressed again: skip to the end of the flourish.
		_picker.skip()
		return
	var index: int = _ids.find(id)
	if index < 0 or index >= _cards.size():
		return
	_busy = true
	_pick_id = id
	# The deal ends where it is, and the cards stop answering focus.
	_reveal_t = -1.0
	set_process(false)
	_apply_reveal()
	for l: CardLift in _lifts:
		l.sound = false
	AudioDirector.play_sfx(&"ui_confirm")
	var card: ChoiceCard = _cards[index]
	var colour: Color = UiPalette.HONEY if OakCard.is_oak(card.rarity) else UiPalette.rarity(card.rarity, UiThemeBuilder.live_colourblind())
	var row: Array[Control] = []
	row.assign(_cards)
	if not _picker.play(row, index, home_of(_kind, id), card.icon_texture, colour):
		_close_and_emit()


func _on_pick_finished(_index: int) -> void:
	var skipped: bool = _picker.pick_state() != null and _picker.pick_state().was_skipped()
	var fade: float = GameData.db.balance_float("ui", "cards.exit_fade_s", 0.08) if GameData.db != null else 0.08
	if skipped or fade <= 0.0:
		_close_and_emit()
		return
	var t := create_tween()
	t.tween_property(_veil, "modulate:a", 0.0, fade)
	t.tween_callback(_close_and_emit)


# Hides the panel and reports the choice (once per pick).
func _close_and_emit() -> void:
	if not _busy or not visible:
		return
	visible = false
	chosen.emit(_kind, _pick_id)


# The most height any of [param cards] needs at [param width].
static func _tallest(cards: Array[ChoiceCard], width: float) -> float:
	var need: float = 0.0
	for c: ChoiceCard in cards:
		need = maxf(need, c.content_height(width))
	return need
