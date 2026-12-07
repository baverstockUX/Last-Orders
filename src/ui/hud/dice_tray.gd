class_name DiceTrayHud
extends Control
## The dice tray on the HUD (d20-resolution.md R14, hud-and-menus.md rule 3;
## design/gdd/scorecard/dice-tray.md): the next attack d20, face up, under
## the level badge. The die is the kit's [D20Glyph] (art bible 7 "The d20")
## at [code]balance.d20.tray.view.die_px[/code], with a word under it:
## [br]- a plain die: Bone, "Next";
## [br]- a die that will crit: Gold and Spark, eight hand-placed rays behind
## it and "CRIT" (a slow glint passes over the rays unless Reduce motion);
## [br]- a 1 (or 2 with the Loaded Die): the cracked Pewter die, sat one
## pixel low, and "GLANCE" (or "FUMBLE" under the old fumble mode).
## Colour is never the only cue: rays, the crack and the word carry it, and
## the colour-blind palette swaps the colours ([UiPalette.semantic]).
##
## A new die rolls in (a short spin and drop, [code]tumble_s[/code]); a Luck
## reroll adds a horseshoe-iron ring and a one-frame flash. Reduce motion
## keeps only the ring's fade and the swap; Reduce flashing drops the flash
## frame and softens the ring. With Luck to spend, the reroll key (or pad
## button) and a horseshoe sit beside the die; on touch the LUCK button
## shows instead ([TouchControls.set_action_shown]).
##
## The HUD reads the tray; nothing needs to read it. [Hud] places it with
## one line in its layout ([method place]); the view finds the bound
## player's [member PlayerBody.dice_tray] on its own and hides itself when
## there is none (tavern, tray off in data).

## Name of the view under the HUD root.
const NODE_NAME: String = "DiceTray"
## The tip trigger the first 1 or 20 in the tray fires (onboarding.json).
const TIP_TRIGGER: String = "tray:extreme"
## The input action that spends Luck on the tray.
const ACTION: StringName = &"push_luck"
## Looks of the front die.
const LOOK_PLAIN: StringName = &"bone"
const LOOK_CRIT: StringName = &"crit"
const LOOK_FUMBLE: StringName = &"fumble"
## Rays behind a crit die: eight, alternating long and short (art bible 7
## crit star), in art px past the die's edge.
const RAY_LONG_PX: int = 5
const RAY_SHORT_PX: int = 3

var _hud: Node
var _player: Object
var _tray: DiceTray
var _view: Dictionary = {}
var _d20_cfg: Dictionary = {}
var _settings: Dictionary = {}
var _safe: bool = false
var _reduce_motion: bool = false
var _reduce_flashing: bool = false
var _glance_mode: bool = true

var _die_box: Control
var _die: D20Glyph
var _next: D20Glyph
var _tag: Label
var _hint: HBoxContainer
# Drawn over the die: the Luck ring and its sparks.
var _fx: Control
var _hint_sig: String = ""
var _touch: Node
var _touch_poll: float = 0.0
var _touch_shown: int = -1

var _shown_dice: Array[int] = []
var _crit_min: int = 20
var _fumble_max: int = 1
var _tumble_t: float = 0.0
var _luck_t: float = 0.0
var _land_t: float = 0.0
var _clock: float = 0.0
var _cosmetic := RandomNumberGenerator.new()


## Finds or makes the tray view under [param root] (the HUD's scaled root)
## and puts its top left at [param at] (art px, under the left cluster).
## Called from [method Hud._layout]; cheap when it already exists.
static func place(hud: Node, root: Control, at: Vector2) -> DiceTrayHud:
	if root == null:
		return null
	var view: DiceTrayHud = root.get_node_or_null(NODE_NAME) as DiceTrayHud
	if view == null:
		view = DiceTrayHud.new()
		view.name = NODE_NAME
		root.add_child(view)
	view._hud = hud
	var gap: float = float(view._view.get("top_gap_px", 4))
	# A crowded HUD (large HUD scale with touch) moves the wave line under
	# the level badge: the tray steps below it.
	var line := Rect2()
	var wave: Variant = hud.get(&"_wave_label") if hud != null else null
	if wave is Label and (wave as Label).visible and (wave as Label).position.x < at.x + 40.0:
		line = Rect2((wave as Label).position, (wave as Label).size)
	view.position = Vector2(roundf(at.x), top_for(at.y, line, gap))
	return view


## Where the view goes under a left cluster ending at [param left_bottom]
## with an optional line (the wave counter) at [param line_rect] in the
## same column: below whichever ends lower, plus [param gap].
static func top_for(left_bottom: float, line_rect: Rect2, gap: float) -> float:
	var top: float = left_bottom
	if line_rect.has_area() and line_rect.end.y > top - 1.0:
		top = maxf(top, line_rect.end.y)
	return roundf(top + gap)


# ------------------------------------------------------------------ rules

## The look of a die showing [param natural]: crit from [param crit_min]
## up, fumble at or under [param fumble_max], else plain.
static func look_for(natural: int, crit_min: int, fumble_max: int) -> StringName:
	if natural <= 0:
		return LOOK_PLAIN
	if natural >= crit_min:
		return LOOK_CRIT
	if natural <= fumble_max:
		return LOOK_FUMBLE
	return LOOK_PLAIN


## The word under a die of [param look] ([param view] is
## [code]balance.d20.tray.view[/code]; [param glance] the fumble mode).
static func tag_for(look: StringName, view: Dictionary, glance: bool) -> String:
	match look:
		LOOK_CRIT:
			return str(view.get("crit_tag", "CRIT"))
		LOOK_FUMBLE:
			return str(view.get("glance_tag", "GLANCE")) if glance else str(view.get("fumble_tag", "FUMBLE"))
	return str(view.get("label", "Next"))


## The word's colour for [param look]; [param safe] is the colour-blind set.
static func tag_colour(look: StringName, safe: bool) -> Color:
	match look:
		LOOK_CRIT:
			return UiPalette.semantic(&"crit_hi" if not safe else &"crit", safe)
		LOOK_FUMBLE:
			return UiPalette.semantic(&"fumble", safe)
	return UiPalette.BONE


## True when a natural is worth the first-time tip (a 1 or a 20).
static func wants_tip(natural: int) -> bool:
	return natural == 1 or natural == 20


## True when the reroll hint shows: the tray is up and Luck covers the cost.
static func hint_visible(active: bool, luck: int, cost: int) -> bool:
	return active and luck >= maxi(1, cost)


## Drop of a rolling-in die at progress [param k] (0 to 1), whole px above
## its rest; 0 with Reduce motion.
static func drop_offset(k: float, drop_px: int, reduce_motion: bool) -> int:
	if reduce_motion or k >= 1.0:
		return 0
	var eased: float = 1.0 - pow(1.0 - clampf(k, 0.0, 1.0), 3.0)
	return -roundi(float(drop_px) * (1.0 - eased))


## Radius of the Luck ring at progress [param k]: it opens out to
## [param ring_px] (stays at full size with Reduce motion, only fading).
static func ring_radius(k: float, ring_px: float, reduce_motion: bool) -> float:
	if reduce_motion:
		return ring_px
	return ring_px * (0.45 + 0.55 * (1.0 - pow(1.0 - clampf(k, 0.0, 1.0), 2.0)))


# ------------------------------------------------------------------ node

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cosmetic.randomize()


func _ready() -> void:
	_d20_cfg = GameData.db.balance("d20") if GameData.db != null else {}
	_view = DiceTray.tray_cfg(_d20_cfg).get("view", {}) if DiceTray.tray_cfg(_d20_cfg).get("view", {}) is Dictionary else {}
	_glance_mode = FumbleRules.mode(_d20_cfg) == FumbleRules.MODE_GLANCE
	_build()
	_read_settings()
	Bus.settings_changed.connect(func(_k: StringName) -> void: _read_settings())
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: _hint_sig = "")
	visible = false


func _exit_tree() -> void:
	_set_touch_shown(false)


func _build() -> void:
	var die_px: int = int(_view.get("die_px", 32))
	_die_box = Control.new()
	_die_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_die_box.size = Vector2(die_px, die_px)
	add_child(_die_box)
	_die = D20Glyph.new()
	_die.die_size = die_px
	_die.numeral_size = int(_view.get("numeral_px", 0))
	_die.face = 10
	_die_box.add_child(_die)
	_next = D20Glyph.new()
	_next.die_size = int(_view.get("next_die_px", 16))
	_next.visible = false
	add_child(_next)
	_tag = Label.new()
	_tag.theme_type_variation = &"LabelHud"
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tag)
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.draw.connect(_draw_luck)
	add_child(_fx)
	_hint = HBoxContainer.new()
	_hint.add_theme_constant_override(&"separation", 2)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)


func _read_settings() -> void:
	_settings = Profile.data.effective_settings() if Profile.data != null else {}
	_safe = AccessibilityApplier.colourblind(_settings)
	_reduce_motion = AccessibilityApplier.motion_reduced(_settings)
	_reduce_flashing = AccessibilityApplier.reduce_flashing(_settings)
	_hint_sig = ""
	_refresh_look()


func _process(delta: float) -> void:
	_clock += delta
	_bind()
	var active: bool = _tray != null and _tray.is_active()
	if not active:
		visible = false
		_set_touch_shown(false)
		return
	visible = true
	_read_build()
	var dice: Array[int] = _tray.dice()
	if dice != _shown_dice:
		# Polled as well as signalled: a load or a debug bench can change it.
		_show_dice(dice, DiceTray.REASON_FILL if _shown_dice.is_empty() else &"")
	_tick(delta)
	_update_hint()


# Follows the HUD's bound player to its tray.
func _bind() -> void:
	var p: Variant = _hud.get(&"_player") if _hud != null and is_instance_valid(_hud) else null
	var player: Object = p as Object if p is Object and is_instance_valid(p) else null
	var tray: Variant = player.get(&"dice_tray") if player != null else null
	var t: DiceTray = tray as DiceTray if tray is DiceTray else null
	if player == _player and t == _tray:
		return
	if _tray != null and _tray.changed.is_connected(_on_tray_changed):
		_tray.changed.disconnect(_on_tray_changed)
	_player = player
	_tray = t
	_shown_dice = []
	if _tray != null:
		_tray.changed.connect(_on_tray_changed)


# Crit range and fumble faces of the bound player's current weapon and build.
func _read_build() -> void:
	if _player == null:
		return
	var mods: Variant = _player.get(&"mods")
	var weapon: Variant = _player.get(&"weapon")
	var widening: int = int((weapon as Dictionary).get("crit_range_bonus", 0)) if weapon is Dictionary else 0
	var am: Dictionary = RollModifiers.attack_mods(mods if mods is Dictionary else {}, widening, _d20_cfg)
	var cm: int = int(am.get("crit_min", 20))
	var fm: int = int(am.get("fumble_max", 1))
	if cm != _crit_min or fm != _fumble_max:
		_crit_min = cm
		_fumble_max = fm
		_refresh_look()


func _on_tray_changed(reason: StringName) -> void:
	if _tray == null:
		return
	_show_dice(_tray.dice(), reason)


func _show_dice(dice: Array[int], reason: StringName) -> void:
	var old_front: int = _shown_dice[0] if not _shown_dice.is_empty() else 0
	_shown_dice = dice.duplicate()
	var front: int = dice[0] if not dice.is_empty() else 0
	if reason == DiceTray.REASON_USED or reason == DiceTray.REASON_LUCK or (reason == &"" and front != old_front and old_front != 0):
		_tumble_t = float(_view.get("tumble_s", 0.3))
	if reason == DiceTray.REASON_LUCK:
		_luck_t = float(_view.get("luck_s", 0.45))
	_refresh_look()
	if wants_tip(front):
		TipOverlay.notify(TIP_TRIGGER)


func _refresh_look() -> void:
	if _die == null:
		return
	var front: int = _shown_dice[0] if not _shown_dice.is_empty() else 0
	var look: StringName = look_for(front, _crit_min, _fumble_max)
	_die.look = look
	_die.face = front
	_tag.text = tag_for(look, _view, _glance_mode)
	_tag.add_theme_color_override(&"font_color", tag_colour(look, _safe))
	_next.visible = _shown_dice.size() > 1
	if _next.visible:
		_next.face = _shown_dice[1]
		_next.look = look_for(_shown_dice[1], _crit_min, _fumble_max)
	_lay_out()
	queue_redraw()


func _lay_out() -> void:
	var die_px: float = float(_die.die_size)
	var gap: float = float(_view.get("gap_px", 3))
	var fumble_sink: float = 1.0 if _die.look == LOOK_FUMBLE else 0.0
	_die_box.position = Vector2(0, fumble_sink)
	var x: float = die_px + gap + 1.0
	if _next.visible:
		_next.position = Vector2(x, die_px - float(_next.die_size))
		x += float(_next.die_size) + gap
	_tag.reset_size()
	var line_h: float = _tag.get_combined_minimum_size().y
	_tag.position = Vector2(x, roundf(die_px / 2.0 - line_h) + 1.0)
	_hint.reset_size()
	_hint.position = Vector2(x, roundf(die_px / 2.0) + 1.0)
	size = Vector2(x + maxf(_tag.size.x, _hint.size.x), die_px + 1.0)


func _tick(delta: float) -> void:
	var tumble_s: float = maxf(float(_view.get("tumble_s", 0.3)), 0.001)
	if _tumble_t > 0.0:
		_tumble_t = maxf(0.0, _tumble_t - delta)
		var k: float = 1.0 - _tumble_t / tumble_s
		if _reduce_motion:
			_die.spin = 0.0
			_die_box.position.y = 1.0 if _die.look == LOOK_FUMBLE else 0.0
		else:
			_die.spin = D20Glyph.roll_spin(k, float(_view.get("tumble_turns", 1.0)))
			_die_box.position.y = float(drop_offset(k, int(_view.get("drop_px", 6)), false)) + (1.0 if _die.look == LOOK_FUMBLE else 0.0)
		if _tumble_t <= 0.0:
			_die.spin = 0.0
			_land_t = 0.06
			if not _reduce_motion:
				_die.squash_px = 1
			_die.flash = not _reduce_flashing
	elif _land_t > 0.0:
		_land_t -= delta
		if _land_t <= 0.0:
			_die.squash_px = 0
			_die.flash = false
	if _luck_t > 0.0:
		_luck_t = maxf(0.0, _luck_t - delta)
		# One more redraw at the end clears the ring.
		_fx.queue_redraw()
	if _die.look == LOOK_CRIT:
		queue_redraw()


func _draw() -> void:
	if _die == null:
		return
	var die_px: float = float(_die.die_size)
	var c: Vector2 = _die_box.position + Vector2(die_px, die_px) / 2.0
	if _die.look == LOOK_CRIT and _tumble_t <= 0.0:
		_draw_rays(c, die_px / 2.0)


# The Luck reroll over the die: a ring of horseshoe iron opening out, lit
# Candle, with eight sparks thrown off its rim. Reduce flashing: a Bone ring
# at half strength and no sparks; Reduce motion: the ring stays put and fades.
func _draw_luck() -> void:
	if _luck_t <= 0.0 or _die == null:
		return
	var die_px: float = float(_die.die_size)
	var c: Vector2 = (Vector2(die_px, die_px) / 2.0).round()
	var luck_s: float = maxf(float(_view.get("luck_s", 0.45)), 0.001)
	var k: float = 1.0 - _luck_t / luck_s
	var r: float = roundf(ring_radius(k, float(_view.get("ring_px", 22)), _reduce_motion))
	var fade: float = 1.0 - k * k
	if _reduce_flashing:
		_fx.draw_arc(c, r, 0.0, TAU, 40, Color(UiPalette.BONE, 0.5 * fade), 1.0)
		return
	_fx.draw_arc(c, r + 1.0, 0.0, TAU, 40, Color(UiPalette.INK, 0.7 * fade), 1.0)
	_fx.draw_arc(c, r, 0.0, TAU, 40, Color(UiPalette.CANDLE if k < 0.5 else UiPalette.BONE, fade), 2.0)
	if _reduce_motion:
		return
	for i: int in 8:
		var ang: float = PI / 8.0 + float(i) * PI / 4.0
		var dir := Vector2(cos(ang), sin(ang))
		var at: Vector2 = (c + dir * (r + 2.0 + 6.0 * k)).round()
		_fx.draw_rect(Rect2(at, Vector2(2, 2)), Color(UiPalette.SPARK, fade))


# Eight rays on whole pixels, long on the axes, short on the diagonals; a
# glint runs round them unless motion is reduced.
func _draw_rays(c: Vector2, half: float) -> void:
	var gold: Color = UiPalette.semantic(&"crit", _safe)
	var spark: Color = UiPalette.semantic(&"crit_hi", _safe)
	var glint_s: float = maxf(float(_view.get("glint_s", 1.6)), 0.1)
	var lit: int = -1 if _reduce_motion else int(floorf(fposmod(_clock, glint_s) / glint_s * 8.0))
	for i: int in 8:
		var ang: float = -PI / 2.0 + float(i) * PI / 4.0
		var dir := Vector2(cos(ang), sin(ang))
		var long: bool = i % 2 == 0
		var from: Vector2 = c + dir * (half - (1.0 if long else 3.0))
		var to: Vector2 = c + dir * (half + float(RAY_LONG_PX if long else RAY_SHORT_PX))
		draw_line(from.round(), to.round(), spark if i == lit else gold, 2.0 if long else 1.0)


# The reroll key (or pad button) and a horseshoe, when Luck covers a reroll.
func _update_hint() -> void:
	var luck: int = 0
	var run: Variant = _player.get(&"run") if _player != null else null
	if run is RunData:
		luck = (run as RunData).luck
	var on: bool = hint_visible(_tray != null and _tray.is_active(), luck, _tray.luck_cost() if _tray != null else 1)
	var scheme: StringName = SceneRouter.input_service.scheme if SceneRouter.input_service != null else InputService.SCHEME_KEYBOARD_MOUSE
	_set_touch_shown(on)
	var sig: String = "%s/%s/%s" % [on, scheme, KeyHintModel.key_for_action(ACTION)]
	if sig == _hint_sig:
		return
	_hint_sig = sig
	for ch: Node in _hint.get_children():
		_hint.remove_child(ch)
		ch.queue_free()
	if not on:
		_lay_out()
		return
	var micro: int = UiThemeBuilder.role_size(&"micro")
	if scheme == InputService.SCHEME_GAMEPAD:
		var pos: String = KeyHintModel.pad_for_action(ACTION)
		if not pos.is_empty():
			var cap: Dictionary = KeyHintModel.pad_cap(pos, SceneRouter.input_service.prompt_family())
			var tex: Texture2D = InputPrompts.texture(str(cap["glyph"]))
			if tex != null:
				var icon := TextureRect.new()
				icon.texture = tex
				icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
				icon.custom_minimum_size = Vector2(tex.get_width(), tex.get_height())
				icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_hint.add_child(icon)
			else:
				_hint.add_child(KeyCap.make(str(cap["label"]), micro, UiPalette.BONE))
	elif scheme != InputService.SCHEME_TOUCH:
		var key: String = KeyHintModel.display_name(KeyHintModel.key_for_action(ACTION))
		if not key.is_empty():
			_hint.add_child(KeyCap.make(key, micro, UiPalette.BONE))
	var shoe := TextureRect.new()
	shoe.texture = LuckToken.texture(true)
	shoe.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	shoe.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	shoe.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	shoe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_child(shoe)
	var word := Label.new()
	word.theme_type_variation = &"LabelMicro"
	word.text = str(_view.get("luck_hint", "Reroll"))
	word.add_theme_color_override(&"font_color", UiPalette.BONE)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_child(word)
	_lay_out()


# Shows the touch LUCK button only while a reroll is possible.
func _set_touch_shown(on: bool) -> void:
	var want: int = 1 if on else 0
	if want == _touch_shown and (_touch != null and is_instance_valid(_touch)):
		return
	if _touch == null or not is_instance_valid(_touch):
		_touch_poll -= get_process_delta_time()
		if _touch_poll > 0.0 or not is_inside_tree():
			return
		_touch_poll = 1.0
		_touch = get_tree().root.find_child("TouchControls", true, false)
		if _touch == null:
			return
	if _touch.has_method(&"set_action_shown"):
		_touch.call(&"set_action_shown", ACTION, on)
	_touch_shown = want
