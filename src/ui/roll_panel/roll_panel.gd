class_name RollPanel
extends CanvasLayer
## The skill-check roll panel (d20-resolution.md R10, hud-and-menus.md
## rule 4). CONTRACT: [method present] and [signal closed].
##
## Pauses the game, swings an oak panel in like a hanging sign, tumbles a
## 64 px d20 that lands with a squash and a one-frame Candle flash on its
## numeral, slides in one oak tag per modifier, then shows the sum, the DC and
## a SUCCESS (tick) or FAILURE (cross) banner, plus NATURAL 20 or NATURAL 1.
## On a failed check with Luck held and a reroll callback, it offers
## "Spend Luck (n left)" with "Keep result" focused (hud AC 9). Accept (key,
## pad, click or tap) after 0.3 s skips to the result. Keyboard, gamepad and
## touch all work; roll speed (Normal, Fast, Instant) scales every timing.
##
## A natural 20 or natural 1 gets its moment as the die lands
## ([NaturalMoment], [NaturalBurst]; numbers in balance.d20.moments): the die
## turns gold and pops under a ring of light, gold sparks and a warm tint,
## or cracks and drops as the screen greys and dust puffs, and the plaque
## reads NATURAL 20 or NATURAL 1 with the verdict under it. It never holds
## the panel up: accept skips it, and the settings gate it. Debug builds
## take [code]--force-natural=<n>[/code] to show a chosen face (evidence).
## [codeblock]
## var panel: RollPanel = preload("res://src/ui/roll_panel/roll_panel.tscn").instantiate()
## add_child(panel)
## panel.present(result, run.luck, func() -> RollResult: return flow.reroll_check())
## var final: RollResult = await panel.closed
## [/codeblock]

## The player closed the panel; [param final] is the result that stands.
signal closed(final: RollResult)

## Canvas layer (overlays 20).
const LAYER: int = 20

var flow: RollPanelFlow

var _reroll: Callable
var _ui: Dictionary = {}
var _settings: Dictionary = {}
var _safe: bool = false
var _was_paused: bool = false
var _tumble_t: float = 0.0
var _land_frames: int = 0
var _shown_lines: int = 0
var _landed: bool = false
var _d20: Dictionary = {}
var _moment: Dictionary = {}
var _moment_t: float = 0.0
var _burst: NaturalBurst

## Resting y of the big die inside its holder (room above for the hops).
const DIE_Y: int = 12
## Text colour of each stat's modifier tag (art bible 4.3: Might Flame,
## Finesse Frost, Wits Arcane light, Charm Honey), on the tag's Soot face.
const STAT_TEXT: Dictionary[StringName, Color] = {
	&"might": UiPalette.FLAME, &"finesse": UiPalette.FROST,
	&"wits": UiPalette.ARCANE_LIGHT, &"charm": UiPalette.HONEY,
}
## Edge of a stat icon on a modifier tag, game px (StatIcons are 16 px).
const TAG_ICON: int = 16

var _root: Control
var _dim: ColorRect
var _panel: PanelContainer
var _title: Label
var _title_ribbon: PanelContainer
var _felt: PanelContainer
var _die: D20Glyph
var _die2: D20Glyph
var _dice_row: HBoxContainer
var _tags: HFlowContainer
var _sum: Label
var _target: Label
var _banner_row: HBoxContainer
var _banner_icon: PixelIcon
var _plaque: PanelContainer
var _banner: Label
var _natural: Label
var _offer_row: HBoxContainer
var _spend: Button
var _keep: Button
var _continue: Button
var _hint: Label
var _closer: ModalCloser


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_ui = GameData.db.balance("ui") if GameData.db != null else {}
	_d20 = GameData.db.balance("d20") if GameData.db != null else {}
	_build()


## Shows [param result]. [param luck_available] is the Luck the player holds;
## [param reroll] spends one token and returns the new RollResult (pass an
## empty Callable when a reroll is not allowed).
func present(result: RollResult, luck_available: int, reroll: Callable = Callable()) -> void:
	_reroll = reroll
	_read_settings()
	_debug_force(result)
	var speed: float = _speed_factor()
	flow = RollPanelFlow.new(_f("check_tumble_s", 0.8) * speed, _f("check_mod_step_s", 0.15) * speed, _f("check_skip_after_s", 0.3))
	flow.state_changed.connect(_on_state)
	_was_paused = get_tree().paused
	get_tree().paused = true
	if SceneRouter.input_service != null:
		SceneRouter.input_service.release_all()
	visible = true
	_swing_in()
	_start(result, luck_available)


func _start(result: RollResult, luck: int) -> void:
	_tumble_t = 0.0
	_land_frames = 0
	_shown_lines = 0
	_landed = false
	_moment = {}
	_moment_t = 0.0
	_burst.stop()
	_die.pop_px = 0
	for c: Node in _tags.get_children():
		c.queue_free()
	_title.text = _title_for(result)
	_sum.text = ""
	_target.text = RollText.target(result, _ui.get("dc_tiers", []))
	_target.visible = not _target.text.is_empty()
	_banner_row.modulate.a = 0.0
	_natural.text = ""
	_offer_row.visible = false
	_continue.visible = false
	_hint.visible = true
	_die.look = &"velvet" if result.kind == &"fortune" else &"bone"
	_felt.theme_type_variation = felt_type(result.kind)
	_die.face = (result.natural * 7) % 20 + 1
	_die.position.y = DIE_Y
	_die2.visible = result.dice.size() > 1
	if _die2.visible:
		_die2.look = &"dropped"
		_die2.face = _dropped_face(result)
	AudioDirector.play_sfx(&"ui_dice_tumble")
	flow.start(result, luck, _reroll.is_valid())
	if flow.state != RollPanelFlow.State.TUMBLING:
		_land()


func _process(delta: float) -> void:
	if flow == null or not visible:
		return
	_sync_close_rules()
	var before: RollPanelFlow.State = flow.state
	if before == RollPanelFlow.State.TUMBLING:
		_tumble_t += delta
		var frame_s: float = _f("tumble_frame_s", 0.05)
		var frame: int = int(_tumble_t / maxf(frame_s, 0.01))
		_die.face = (flow.result.natural * 7 + frame * 13) % 20 + 1
		var p: float = clampf(_tumble_t / maxf(flow.tumble_s, 0.01), 0.0, 1.0)
		# Two hops that shrink, whole-pixel offsets only.
		var hop: float = absf(sin(p * PI * 2.0)) * (1.0 - p) * 14.0
		_die.position.y = DIE_Y - roundf(hop)
		_die.squash_px = 0
		# It rolls as it hops, slowing to upright (turned in game pixels by
		# D20Glyph, so it stays on the grid); Reduce motion keeps it still.
		_die.spin = 0.0 if _reduce_motion() else D20Glyph.roll_spin(p, _f("check_spin_turns", 2.0))
	flow.advance(delta)
	if _land_frames > 0:
		_land_frames -= 1
		_die.squash_px = 2 if _land_frames > 1 else 0
		_die.flash = _land_frames == 1 and not _reduce_flashing()
		if _land_frames == 0:
			_die.flash = false
	elif _landed and not _moment.is_empty():
		# The natural 20 pop and the natural 1 drop, in whole pixels.
		_moment_t = _debug_hold(_moment_t + delta)
		_die.pop_px = NaturalMoment.pop_px_at(_moment_t, _moment)
		_die.position.y = DIE_Y + NaturalMoment.drop_px_at(_moment_t, _moment)


func _input(event: InputEvent) -> void:
	if not visible or flow == null:
		return
	var animating: bool = flow.state == RollPanelFlow.State.TUMBLING or flow.state == RollPanelFlow.State.REVEALING
	if not animating:
		return
	var pressed: bool = event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"ui_cancel")
	pressed = pressed or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
	pressed = pressed or (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed)
	if pressed:
		# Accept skips a natural's moment along with the rest (a skip that
		# lands the die still shows its moment once).
		var was_landed: bool = _landed
		if flow.accept():
			if was_landed:
				_end_moment()
			get_viewport().set_input_as_handled()


# ------------------------------------------------------------- state view

func _on_state(state: RollPanelFlow.State) -> void:
	match state:
		RollPanelFlow.State.REVEALING:
			_land()
			_reveal_lines()
		RollPanelFlow.State.RESOLVED, RollPanelFlow.State.OFFER:
			_land()
			_reveal_lines()
			_show_result()
			_sync_close_rules()
		RollPanelFlow.State.CLOSED:
			_close()


func _land() -> void:
	if _landed:
		return
	_landed = true
	_die.position.y = DIE_Y
	_die.spin = 0.0
	_die.face = flow.result.natural
	var fortune: bool = flow.result.kind == &"fortune"
	var kind: StringName = NaturalMoment.for_roll(flow.result, _d20)
	_die.look = NaturalMoment.look(kind, &"velvet" if fortune else &"bone")
	_land_frames = 3
	AudioDirector.play_sfx(&"ui_dice_land")
	_moment = NaturalMoment.plan(kind, NaturalMoment.FORTUNE if fortune else NaturalMoment.PANEL, _d20, _settings)
	_moment_t = 0.0
	if not _moment.is_empty():
		if not bool(_moment["flash"]):
			_land_frames = 2
		AudioDirector.play_sfx(_moment["cue"])
		_burst.play(_moment, _die.get_global_rect().get_center() - _burst.global_position, _die.die_size / 2.0)


func _reveal_lines() -> void:
	var lines: Array[Dictionary] = RollText.lines(flow.result)
	while _shown_lines < mini(flow.lines_shown, lines.size()):
		_add_tag(lines[_shown_lines])
		_shown_lines += 1


func _add_tag(line: Dictionary) -> void:
	var parts: Dictionary = tag_parts(line, _safe)
	var tag := PanelContainer.new()
	tag.theme_type_variation = &"PanelTag"
	tag.accessibility_name = RollText.tag(line)
	tag.tooltip_text = RollText.tag(line)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 2)
	tag.add_child(row)
	var icon: Texture2D = StatIcons.texture(parts["stat"]) if parts["stat"] != &"" else null
	if icon != null:
		var pic := TextureRect.new()
		pic.texture = icon
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		pic.custom_minimum_size = Vector2(TAG_ICON, TAG_ICON)
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		row.add_child(pic)
	var label := Label.new()
	label.theme_type_variation = &"LabelBody"
	label.text = str(parts["text"])
	label.add_theme_color_override(&"font_color", parts["colour"])
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	_tags.add_child(tag)
	tag.modulate.a = 0.0
	var t: Tween = tag.create_tween()
	t.tween_property(tag, "modulate:a", 1.0, 0.1)
	AudioDirector.play_sfx(&"ui_tick")


func _show_result() -> void:
	var r: RollResult = flow.result
	_hint.visible = false
	_sum.text = RollText.equation(r) if r.kind != &"fortune" else "%s  (row %d)" % [RollText.equation(r), r.total()]
	var success: bool = r.success or r.kind == &"fortune"
	_banner.text = RollText.verdict(r)
	# The verdict word sits on a plaque in its semantic colour (art bible
	# 4.3): Soot on Lichen for success, Candle on Ember red for failure.
	var face: Color = VerdictPlaque.face_colour(success, _safe)
	_plaque.add_theme_stylebox_override(&"panel", VerdictPlaque.style(face))
	_banner.add_theme_color_override(&"font_color", VerdictPlaque.text_colour(face))
	_banner_icon.icon = &"tick" if success else &"cross"
	# The 12 px pixel icon at a whole multiple, matched to the verdict text.
	var px: int = maxi(24, floori(_banner.get_theme_font_size(&"font_size") * 0.9 / 12.0) * 12)
	_banner_icon.custom_minimum_size = Vector2(px, px)
	_banner_icon.visible = r.kind != &"fortune"
	_natural.text = RollText.natural_tag(r)
	_natural.add_theme_color_override(&"font_color", UiPalette.semantic_text(&"crit_hi" if r.natural == 20 else &"fumble", UiPalette.SOOT, _safe))
	# A natural 20 or 1 takes the plaque itself (Gold, or the fumble's
	# Pewter), and the verdict moves to the line under it.
	var kind: StringName = NaturalMoment.for_roll(r, _d20)
	if kind != NaturalMoment.NONE:
		face = VerdictPlaque.natural_face(kind, _safe)
		_plaque.add_theme_stylebox_override(&"panel", VerdictPlaque.style(face))
		_banner.add_theme_color_override(&"font_color", VerdictPlaque.text_colour(face))
		_banner.text = NaturalMoment.plaque_text(kind)
		_natural.text = RollText.verdict(r)
		_natural.add_theme_color_override(&"font_color", UiPalette.semantic_text(&"success" if success else &"failure", UiPalette.SOOT, _safe))
	_banner_row.modulate.a = 1.0
	# A stamp: one frame at twice the size, then home. Whole scales only,
	# so the plaque stays on the pixel grid (art bible 8.1).
	_banner_row.pivot_offset = (_banner_row.size / 2.0).floor()
	if _reduce_motion():
		_banner_row.scale = Vector2.ONE
	else:
		_banner_row.scale = Vector2(2, 2)
		var t: Tween = create_tween()
		t.tween_interval(_screens_f("verdict_stamp_s", 0.06))
		t.tween_callback(func() -> void: _banner_row.scale = Vector2.ONE)
	AudioDirector.play_sfx(&"ui_success" if success else &"ui_failure")
	if flow.offer_visible():
		_offer_row.visible = true
		_spend.text = RollText.luck_offer(flow.luck)
		_continue.visible = false
		UiFocus.chain([_keep, _spend], false)
		_keep.grab_focus()
	else:
		_offer_row.visible = false
		_continue.visible = true
		_continue.grab_focus()


func _on_spend() -> void:
	if not _reroll.is_valid() or flow.state != RollPanelFlow.State.OFFER:
		return
	var next: Variant = _reroll.call()
	if not (next is RollResult):
		push_warning("RollPanel: reroll callback did not return a RollResult")
		flow.keep()
		return
	(next as RollResult).rerolled = true
	_offer_row.visible = false
	_start(next, flow.luck - 1)


func _on_keep() -> void:
	flow.keep()


func _sync_close_rules() -> void:
	if _closer == null or flow == null:
		return
	var st: RollPanelFlow.State = flow.state
	_closer.rules.busy = st == RollPanelFlow.State.TUMBLING or st == RollPanelFlow.State.REVEALING or st == RollPanelFlow.State.IDLE
	_closer.rules.outside = CloseRules.Outside.NUDGE if st == RollPanelFlow.State.OFFER else CloseRules.Outside.CLOSE


func _on_close_requested() -> void:
	match flow.state if flow != null else RollPanelFlow.State.IDLE:
		RollPanelFlow.State.RESOLVED:
			_on_continue()
		RollPanelFlow.State.OFFER:
			_on_keep()


func _on_continue() -> void:
	if flow.state == RollPanelFlow.State.RESOLVED:
		flow.accept()


# Ends a natural's moment early: the light goes, the die keeps its look
# (and a cracked die its drop).
func _end_moment() -> void:
	_burst.stop()
	_die.pop_px = 0
	if not _moment.is_empty():
		_die.position.y = DIE_Y + int(_moment["drop_px"])
	_moment = {}


# Debug builds: --force-natural=<n> shows face n whatever was rolled
# (evidence captures only; the caller's result object is what it changes).
func _debug_force(result: RollResult) -> void:
	if not OS.is_debug_build():
		return
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--force-natural="):
			result.natural = clampi(int(a.get_slice("=", 1)), 1, 20)
			result.dice = [result.natural]
			if result.kind != &"fortune" and result.dc > 0:
				result.success = result.total() >= result.dc


# Debug builds: --hold-moment=<s> stops a natural's moment at that many
# seconds in, so a capture can show it (the panel carries on).
func _debug_hold(t: float) -> float:
	if not OS.is_debug_build():
		return t
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--hold-moment="):
			var at: float = float(a.get_slice("=", 1))
			if t >= at:
				_burst.self_driven = false
				_burst.time = at
				_burst.advance(0.0)
				return at
	return t


func _close() -> void:
	_end_moment()
	var final: RollResult = flow.result
	var t: Tween = create_tween()
	t.tween_property(_panel, "scale:y", 0.0, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(_dim, "modulate:a", 0.0, 0.1)
	await t.finished
	visible = false
	get_tree().paused = _was_paused
	closed.emit(final)


# ----------------------------------------------------------------- build

func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.theme = preload("res://assets/ui/theme.tres")
	add_child(_root)
	_dim = ColorRect.new()
	_dim.color = Color(UiPalette.INK, 0.6)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_dim)
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(centre)
	_panel = PanelContainer.new()
	_panel.theme_type_variation = &"PanelOak"
	_panel.custom_minimum_size = Vector2(340, 0)
	centre.add_child(_panel)
	UiFit.keep_on_screen(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 4)
	_panel.add_child(box)
	# The title rides the kit's header ribbon hung across the panel's top
	# rail, like every other screen (ScreenTitle). The ribbon is a child of a
	# plain Control so the box does not lay it out, and it swings in with
	# the panel.
	_title_ribbon = ScreenTitle.crown(_panel, box, "")
	_title = _title_ribbon.get_node(^"Text") as Label
	# The dice land on felt (art bible 2 and 7, dice tables): moss for an
	# ordinary check, velvet only for Ysolde's Fortune Roll.
	_felt = PanelContainer.new()
	_felt.theme_type_variation = &"PanelFeltMoss"
	box.add_child(_felt)
	_dice_row = HBoxContainer.new()
	_dice_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_dice_row.custom_minimum_size = Vector2(0, 80)
	_dice_row.add_theme_constant_override(&"separation", 10)
	_felt.add_child(_dice_row)
	var die_holder := Control.new()
	die_holder.custom_minimum_size = Vector2(64, 78)
	_dice_row.add_child(die_holder)
	_die = D20Glyph.new()
	_die.die_size = 64
	_die.numeral_size = 24
	_die.position = Vector2(0, 0)
	die_holder.add_child(_die)
	_die.position = Vector2(0, DIE_Y)
	D20Glyph.warm_spin(64, &"bone")
	D20Glyph.warm_spin(64, &"velvet")
	_die2 = D20Glyph.new()
	_die2.die_size = 40
	_die2.numeral_size = 14
	_die2.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_dice_row.add_child(_die2)
	_tags = HFlowContainer.new()
	_tags.alignment = FlowContainer.ALIGNMENT_CENTER
	_tags.add_theme_constant_override(&"h_separation", 3)
	_tags.add_theme_constant_override(&"v_separation", 3)
	box.add_child(_tags)
	_sum = Label.new()
	_sum.theme_type_variation = &"LabelBody"
	_sum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_sum)
	_target = Label.new()
	_target.theme_type_variation = &"LabelBody"
	_target.add_theme_color_override(&"font_color", UiPalette.STRAW)
	_target.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_target)
	_banner_row = HBoxContainer.new()
	_banner_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_banner_row.add_theme_constant_override(&"separation", 4)
	box.add_child(_banner_row)
	_banner_icon = PixelIcon.new()
	_banner_icon.icon = &"tick"
	# Shown at 2x (whole-pixel scale) beside the verdict word.
	_banner_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_banner_icon.stretch_mode = TextureRect.STRETCH_SCALE
	_banner_icon.custom_minimum_size = Vector2(24, 24)
	_banner_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_banner_row.add_child(_banner_icon)
	_plaque = PanelContainer.new()
	_plaque.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_banner_row.add_child(_plaque)
	# The verdict is a word, not a title: the big-number role keeps it in the
	# readable body face (pixel font at 2x) rather than the blackletter.
	_banner = Label.new()
	_banner.theme_type_variation = &"LabelNumber"
	_plaque.add_child(_banner)
	_natural = Label.new()
	_natural.theme_type_variation = &"LabelMicro"
	_natural.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_natural)
	_offer_row = HBoxContainer.new()
	_offer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_offer_row.add_theme_constant_override(&"separation", 8)
	box.add_child(_offer_row)
	_keep = _button(tr("Keep result"), _on_keep)
	_offer_row.add_child(_keep)
	# Spending Luck is not destructive: a plain oak plank, as in Ysolde's
	# Fortune Roll (decision 5; red stays for Abandon and failure).
	_spend = _button("", _on_spend)
	_offer_row.add_child(_spend)
	_continue = _button(tr("Continue"), _on_continue)
	_continue.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(_continue)
	_hint = Label.new()
	_hint.theme_type_variation = &"LabelMicro"
	_hint.text = tr("Press to skip")
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_hint)
	# The roll is never closed while the die is in the air (the close button
	# greys out; a tap still skips). Once it lands, the close button, cancel
	# and back keep the result; a tap outside continues, or nudges Keep and
	# Spend Luck while that choice is open.
	_closer = ModalCloser.attach(_root, _panel, _on_close_requested, CloseRules.new())
	# The natural 20 and natural 1 light, over everything, never clickable.
	_burst = NaturalBurst.new()
	_root.add_child(_burst)


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.accessibility_name = text
	b.custom_minimum_size = Vector2(96, _touch_h())
	b.pressed.connect(cb)
	b.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
	return b


func _swing_in() -> void:
	_panel.pivot_offset = Vector2(roundf(_panel.size.x / 2.0), 0)
	_panel.scale = Vector2(1.0, 0.0)
	_dim.modulate.a = 0.0
	var t: Tween = create_tween()
	t.tween_property(_panel, "scale:y", 1.0, _f("panel_swing_s", 0.14)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_dim, "modulate:a", 1.0, 0.12)


# ---------------------------------------------------------------- helpers

## The felt variation for a roll of [param kind]: velvet for Ysolde's
## Fortune Roll, moss for every other check (art bible 2).
static func felt_type(kind: StringName) -> StringName:
	return &"PanelFelt" if kind == &"fortune" else &"PanelFeltMoss"


## How a modifier [param line] ({"label", "value"}) shows on its tag: a stat
## line shows the stat's icon and the signed value in the stat's colour
## ({"stat": &"finesse", "text": "+2", "colour": Frost}); any other line
## shows its signed value and name in Candle, or in the failure colour when
## it takes away. Colours are nudged to 4.5:1 on the tag's Soot face.
static func tag_parts(line: Dictionary, safe: bool = false) -> Dictionary:
	var v: int = int(line.get("value", 0))
	var stat: StringName = RollText.stat_id(str(line.get("label", "")))
	if stat != &"":
		var c: Color = STAT_TEXT.get(stat, UiPalette.CANDLE)
		return {"stat": stat, "text": UiFormat.signed(v), "colour": UiPalette.readable_on(c, UiPalette.SOOT)}
	var colour: Color = UiPalette.CANDLE if v >= 0 else UiPalette.semantic_text(&"failure", UiPalette.SOOT, safe)
	return {"stat": &"", "text": RollText.tag(line), "colour": colour}


func _title_for(r: RollResult) -> String:
	match r.kind:
		&"fortune":
			return tr("Fortune Roll")
		&"save":
			return tr("%s save") % RollText.stat_name(r.stat)
		&"attack":
			return tr("Attack roll")
	return tr("%s check") % RollText.stat_name(r.stat) if r.stat != &"" else tr("Check")


static func _dropped_face(r: RollResult) -> int:
	var kept: bool = false
	for d: int in r.dice:
		if d == r.natural and not kept:
			kept = true
			continue
		return d
	return r.natural


func _read_settings() -> void:
	var defaults: Variant = _ui.get("settings_defaults", {})
	_settings = (defaults as Dictionary).duplicate() if defaults is Dictionary else {}
	_settings.merge(Profile.data.effective_settings(), true)
	_safe = AccessibilityApplier.colourblind(_settings)


func _speed_factor() -> float:
	var factors: Variant = _ui.get("roll_speed_factors", {})
	var key: String = str(_settings.get("roll_speed", "normal"))
	if factors is Dictionary and (factors as Dictionary).has(key):
		return float(factors[key])
	return 1.0


func _reduce_flashing() -> bool:
	return AccessibilityApplier.reduce_flashing(_settings)


func _reduce_motion() -> bool:
	return AccessibilityApplier.motion_reduced(_settings)


func _touch_h() -> int:
	if SceneRouter.input_service.scheme != InputService.SCHEME_TOUCH:
		return 22
	var s: float = float(get_window().size.y) / 360.0
	return maxi(20, UiFormat.touch_target(s, _f("touch_min_target_css", 44)))


## A number from the Screens lane's section of ui.json ("screens").
func _screens_f(key: String, fallback: float) -> float:
	var section: Variant = _ui.get("screens", {})
	var v: Variant = (section as Dictionary).get(key, fallback) if section is Dictionary else fallback
	return float(v) if (v is float or v is int) else fallback


func _f(key: String, fallback: float) -> float:
	var v: Variant = _ui.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback
