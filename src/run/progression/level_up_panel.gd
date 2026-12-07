class_name LevelUpPanel
extends CanvasLayer
## The choice overlay shown on the map (progression.md R5 and UI
## Requirements; weapons-and-relics.md boss relics): a Training card row
## (levels 3, 6, 9), a perk shortlist of three cards (or "Seasoned"), or the
## boss relic offer with a Skip-for-gold card. One choice at a time; the
## composition root resolves it through RunFlow and reopens the panel for
## the next one.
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
					var c := _card(str(p.get("name", id)), str(p.get("description", "")), CARD, str(id))
					c.rarity = db.balance_string("progression", "perk_rarity." + str(id), "common")
					c.icon_texture = IconLibrary.texture_or_fallback(&"perk", str(id))
					c.set_footer("%s  %d of %d" % [c.rarity.to_upper(), int(counts.get(str(id), 0)) + 1, int(p.get("max_stacks", 1))])
					c.set_stats(tags.for_entry(p))
					cards.append(c)
		"boss_relic":
			_title.text = "Spoils"
			var tiers: Array[String] = []
			for id: Variant in choice.get("options", []):
				tiers.append(str(db.relic(str(id)).get("rarity", "boss")))
			_subtitle.text = spoils_subtitle(tiers, int(choice.get("skip_gold", 0)))
			for id: Variant in choice.get("options", []):
				var r: Dictionary = db.relic(str(id))
				var c := _card(str(r.get("name", id)), str(r.get("description", "")), CARD, str(id))
				# The frame shows the relic's own tier (Spoils can hold any tier).
				c.rarity = str(r.get("rarity", "boss"))
				c.icon_texture = IconLibrary.texture_or_fallback(&"relic", str(id))
				c.dice_badge = (r.get("tags", []) as Array).has("dice")
				c.set_footer("%s RELIC" % c.rarity.to_upper())
				c.set_stats(tags.for_entry(r))
				cards.append(c)
			var skip_gold: int = int(choice.get("skip_gold", 0))
			var skip_text: String = "Take %d gold instead" % skip_gold if skip_gold > 0 else "Leave it on the floor"
			var skip := _card("Skip", skip_text, CARD, "")
			skip.rarity = OakCard.RARITY
			skip.icon_texture = PixelIcon.make_texture(&"coin")
			skip.set_footer("GOLD")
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


func _card(title: String, body: String, card_size: Vector2, id: String) -> ChoiceCard:
	var c := ChoiceCard.new()
	_row.add_child(c)
	c.setup(title, body, card_size)
	c.pressed.connect(_on_pressed.bind(id))
	return c


func _layout(cards: Array[ChoiceCard]) -> void:
	_slots.clear()
	if cards.is_empty():
		return
	var w: float = cards[0].size.x
	var h: float = cards[0].size.y
	var fit: float = floorf((ROW_MAX_W - GAP * (cards.size() - 1)) / cards.size())
	if fit < w:
		w = fit
	# The subtitle sits under the ribbon however tall the title's text size
	# makes it, and the cards under the subtitle.
	var sub_y: float = RIBBON_Y + maxf(36.0, _ribbon.get_combined_minimum_size().y + 2.0)
	_subtitle.position.y = sub_y
	var row_y: float = maxf(ROW_Y, sub_y + _subtitle.get_combined_minimum_size().y + 6.0)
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
	for c: ChoiceCard in cards:
		if c.size != Vector2(w, h):
			c.resize_card(Vector2(w, h))
	var total: float = w * cards.size() + GAP * (cards.size() - 1)
	var x0: float = roundf(320.0 - total * 0.5)
	for i: int in cards.size():
		var c: ChoiceCard = cards[i]
		var target := Vector2(x0 + i * (w + GAP), roundf(row_y + maxf(CARD.y - c.size.y, 0.0) * 0.5))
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


func _process(delta: float) -> void:
	if _reveal_t < 0.0:
		set_process(false)
		return
	_reveal_t += delta
	_apply_reveal()
	if _reveal_t >= _reveal.total_s(_cards.size()):
		_reveal_t = -1.0
		set_process(false)


## Places every card for the current reveal time: whole game px only.
func _apply_reveal() -> void:
	for i: int in mini(_cards.size(), _slots.size()):
		var c: ChoiceCard = _cards[i]
		if not is_instance_valid(c):
			continue
		var t: float = maxf(_reveal_t, 0.0) if _reveal_t >= 0.0 else 99.0
		c.position = _slots[i] + Vector2(0, _reveal.offset_at(i, t))
		c.modulate.a = _reveal.alpha_at(i, t)


func _on_pressed(id: String) -> void:
	if _busy:
		return
	_busy = true
	var kind: String = _kind
	var t := create_tween()
	t.tween_property(_veil, "modulate:a", 0.0, 0.12)
	t.tween_callback(func() -> void:
		visible = false
		chosen.emit(kind, id))


# The most height any of [param cards] needs at [param width].
static func _tallest(cards: Array[ChoiceCard], width: float) -> float:
	var need: float = 0.0
	for c: ChoiceCard in cards:
		need = maxf(need, c.content_height(width))
	return need
