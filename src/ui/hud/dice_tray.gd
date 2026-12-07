class_name DiceTrayHud
extends Control
## The dice tray on the HUD (d20-resolution.md R14, hud-and-menus.md rule 3;
## design/gdd/scorecard/dice-tray.md): the next attack d20, face up, under
## the level badge. The die is the kit's [D20Glyph] (art bible 7 "The d20")
## at [code]balance.d20.tray.view.die_px[/code], with a word under it:
## [br]- a plain die: Bone, "Next";
## [br]- a die that will crit: Gold and Spark, an eight-ray starburst behind
## it, a two-frame Candle glint on its top-left facet and "CRIT";
## [br]- a 1 (or 2 with the Loaded Die): the Pewter die with an Ink crack
## through the numeral, sat one pixel low, and "GLANCE" (or "FUMBLE" under
## the old fumble mode).
## Colour is never the only cue: rays, the crack and the word carry it, and
## the colour-blind palette swaps the colours ([UiPalette.semantic]).
##
## Art round 2: the die and its words sit on a small oak plate (Soot fill,
## Ink and Dark oak edge, Honey light top and left). A new die rolls in over
## eight hand-stepped frames ([constant TUMBLE_FRAMES], no free rotation)
## and drops [code]drop_px[/code], lands with a squash and a Candle flash;
## a Luck reroll closes a Gold horseshoe ring round it. The words are laid
## out past the die as it is really drawn, so they never overlap it at any
## HUD or text scale. Reduce motion keeps only the ring's fade and the swap;
## Reduce flashing drops the flash frame and softens the ring. With Luck to spend, the reroll key (or pad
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
const RAY_LONG_PX: int = 4
const RAY_SHORT_PX: int = 3
## Room round the die inside the plate, in die art px, so the crit rays
## stay on the plate.
const DIE_INSET_PX: int = 6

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
# Painted in die art px under the die (crit rays) and over it (tumble
# frames, crack, glint, Luck ring).
var _under: Control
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
var _glint_t: float = 0.0
var _laid_scale: float = 0.0
var _tumble_faces: Array[int] = []
var _die_origin: Vector2 = Vector2.ZERO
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


## Radius of the Luck ring at progress [param k]: it opens out from just
## round the die (80 %) to [param ring_px] (stays at full size with Reduce
## motion, only fading). Art round 2: it never starts on the die's face.
static func ring_radius(k: float, ring_px: float, reduce_motion: bool) -> float:
	if reduce_motion:
		return ring_px
	return ring_px * (0.8 + 0.2 * (1.0 - pow(1.0 - clampf(k, 0.0, 1.0), 2.0)))


## Art round 2: the 8 hand-stepped tumble frames (art bible 7: 8 frames at
## 50 ms, whole pixels): the die is never turned by a free angle; each frame
## is the painted die flipped about its axes (point down reads as a half
## turn), and the upright frames flash a passing numeral.
## Each entry: [flip_h, flip_v, shows a numeral].
const TUMBLE_FRAMES: Array = [
	[false, true, false], [true, false, true], [true, true, false], [false, false, true],
	[false, true, false], [true, false, true], [true, true, false], [false, false, true],
]
## The tray's own filled horseshoe (Bone body, Candle light, Pewter shade,
## Ink outline): the reroll hint's Luck mark, solid with a closed toe so it
## never reads as a "U" at 1x.
const SHOE_ROWS: PackedStringArray = [
	"kkkk...kkkk",
	"kwwbk.kwbbk",
	"kwbbk.kbbpk",
	"kwbbk.kbbpk",
	"kwbbk.kbbpk",
	"kwbbbkbbbpk",
	"kbbbbbbbbpk",
	".kbbbbbbpk.",
	"..kpppppk..",
	"...kkkkk...",
]


## The tumble frame (0 to 7) at progress [param k] (0 to 1) of a roll-in.
static func tumble_frame(k: float) -> int:
	return clampi(floori(clampf(k, 0.0, 0.9999) * float(TUMBLE_FRAMES.size())), 0, TUMBLE_FRAMES.size() - 1)


## How much of the Luck ring is closed at progress [param k] (0 to 1): a
## horseshoe open at the bottom (three quarters of a turn) that closes by
## half the reroll and stays closed while it fades. Reduce motion: always
## closed.
static func ring_sweep(k: float, reduce_motion: bool) -> float:
	if reduce_motion:
		return 1.0
	return clampf(0.75 + 0.5 * clampf(k, 0.0, 1.0), 0.75, 1.0)


## The span in local px a die of [param die_px] art px takes when its
## control's global scale is [param global_scale]: the die is drawn at the
## nearest whole scale ([D20Glyph]), so at a 150 % HUD a 32 px die covers
## 32 x 2 / 1.5 local px. Labels are laid out past this, never past
## [param die_px] alone.
static func die_extent(die_px: float, global_scale: float) -> float:
	var g: float = absf(global_scale)
	if g <= 0.0:
		return die_px
	return die_px * maxf(roundf(g), 1.0) / g


## The pixels of a whole-pixel circle of radius [param r] about the origin
## (midpoint rule), each with its angle (radians from straight up,
## clockwise, 0 to TAU) in z: the Luck ring.
static func ring_pixels(r: int) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var x: int = r
	var y: int = 0
	var err: int = 1 - r
	var seen: Dictionary = {}
	while x >= y:
		for p: Vector2i in [Vector2i(x, y), Vector2i(y, x), Vector2i(-y, x), Vector2i(-x, y), Vector2i(-x, -y), Vector2i(-y, -x), Vector2i(y, -x), Vector2i(x, -y)]:
			if seen.has(p):
				continue
			seen[p] = true
			out.append(Vector3(p.x, p.y, fposmod(atan2(float(p.x), float(-p.y)), TAU)))
		y += 1
		if err < 0:
			err += 2 * y + 1
		else:
			x -= 1
			err += 2 * (y - x) + 1
	return out


## True when a ring pixel at [param angle] (from straight up, clockwise)
## is lit on a ring closed [param sweep] of the way: the gap is centred on
## the bottom, like a horseshoe's open heels turned down.
static func ring_lit(angle: float, sweep: float) -> bool:
	var gap: float = (1.0 - clampf(sweep, 0.0, 1.0)) * TAU
	return absf(fposmod(angle, TAU) - PI) >= gap * 0.5


# ------------------------------------------------------------------ node

## A control that paints through [member painter] in die art px: it draws
## at the nearest whole scale on whole pixels, as [D20Glyph] does, so its
## marks sit on the die's own pixel grid at any HUD scale.
class DiePainter:
	extends Control
	var painter: Callable

	func _init(p: Callable) -> void:
		painter = p
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var g: Transform2D = get_global_transform()
		var sc: Vector2 = g.get_scale()
		var k := Vector2(maxf(roundf(absf(sc.x)), 1.0), maxf(roundf(absf(sc.y)), 1.0))
		draw_set_transform_matrix(g.affine_inverse() * Transform2D(0.0, k, 0.0, g.origin.round()))
		painter.call(self)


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
	_under = DiePainter.new(_paint_under)
	_die_box.add_child(_under)
	_die = D20Glyph.new()
	_die.die_size = die_px
	_die.numeral_size = int(_view.get("numeral_px", 0))
	_die.face = 10
	_die_box.add_child(_die)
	_fx = DiePainter.new(_paint_over)
	_die_box.add_child(_fx)
	_next = D20Glyph.new()
	_next.die_size = int(_view.get("next_die_px", 16))
	_next.visible = false
	add_child(_next)
	_tag = Label.new()
	_tag.theme_type_variation = &"LabelHud"
	_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tag)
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
	var gs: float = get_global_transform().get_scale().x
	if not is_equal_approx(gs, _laid_scale):
		_lay_out()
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
		_tumble_t = _tumble_s()
		_tumble_faces.clear()
		for i: int in TUMBLE_FRAMES.size():
			_tumble_faces.append(_cosmetic.randi_range(2, 19))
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
	# Bible 7: 5 x 7 numerals on a die face, 2x for crits; the 1 of a
	# glancing blow is the other extreme and reads at 2x too, so the crack
	# never hides it.
	var crit_px: int = int(_view.get("crit_numeral_px", _view.get("numeral_px", 0)))
	_die.numeral_size = crit_px if look != LOOK_PLAIN else int(_view.get("numeral_px", 0))
	_tag.text = tag_for(look, _view, _glance_mode)
	_tag.add_theme_color_override(&"font_color", tag_colour(look, _safe))
	_next.visible = _shown_dice.size() > 1
	if _next.visible:
		_next.face = _shown_dice[1]
		_next.look = look_for(_shown_dice[1], _crit_min, _fumble_max)
	_lay_out()
	queue_redraw()
	_under.queue_redraw()
	_fx.queue_redraw()


func _lay_out() -> void:
	var gs: float = get_global_transform().get_scale().x if is_inside_tree() else 1.0
	_laid_scale = gs
	var die_px: float = float(_die.die_size)
	# The die and the small die are drawn at whole scales; lay the words out
	# past what they really cover (art round 2: no overlap at 150 %).
	var span: float = ceilf(die_extent(die_px, gs))
	var inset: float = ceilf(die_extent(float(DIE_INSET_PX), gs))
	_die_origin = Vector2(inset, inset)
	var gap: float = float(_view.get("gap_px", 3))
	var fumble_sink: float = 1.0 if _die.look == LOOK_FUMBLE else 0.0
	_die_box.position = _die_origin + Vector2(0, fumble_sink)
	var x: float = inset + span + inset - 1.0
	if _next.visible:
		var next_span: float = ceilf(die_extent(float(_next.die_size), gs))
		_next.position = Vector2(x, inset + span - next_span)
		x += next_span + gap
	_tag.reset_size()
	var line_h: float = _tag.get_combined_minimum_size().y
	_hint.reset_size()
	var hint_h: float = _hint.get_combined_minimum_size().y if _hint.get_child_count() > 0 else 0.0
	# The words stack beside the die, centred on it as a block.
	var block_h: float = line_h + hint_h
	var full: float = span + inset * 2.0
	var top: float = roundf(maxf((full - block_h) / 2.0, 3.0))
	_tag.position = Vector2(x, top)
	_hint.position = Vector2(x, top + line_h)
	size = Vector2(x + maxf(_tag.get_combined_minimum_size().x, _hint.get_combined_minimum_size().x) + inset, maxf(full, block_h + 6.0)).ceil()
	queue_redraw()


func _tumble_s() -> float:
	return maxf(float(_view.get("tumble_s", 0.4)), 0.001)


func _tick(delta: float) -> void:
	var tumble_s: float = _tumble_s()
	if _tumble_t > 0.0:
		_tumble_t = maxf(0.0, _tumble_t - delta)
		var k: float = 1.0 - _tumble_t / tumble_s
		_die.spin = 0.0
		if _reduce_motion:
			_die.visible = true
			_die_box.position.y = _die_origin.y + (1.0 if _die.look == LOOK_FUMBLE else 0.0)
		else:
			_die.visible = false
			_die_box.position.y = _die_origin.y + float(drop_offset(k, int(_view.get("drop_px", 6)), false)) + (1.0 if _die.look == LOOK_FUMBLE else 0.0)
		_fx.queue_redraw()
		if _tumble_t <= 0.0:
			_die.visible = true
			_land_t = 0.1
			if not _reduce_motion:
				_die.squash_px = 1
			_die.flash = not _reduce_flashing
			_glint_t = 0.1
	elif _land_t > 0.0:
		_land_t -= delta
		if _land_t <= 0.05:
			_die.flash = false
		if _land_t <= 0.0:
			_die.squash_px = 0
			_die.flash = false
	if _luck_t > 0.0:
		_luck_t = maxf(0.0, _luck_t - delta)
		# One more redraw at the end clears the ring.
		_fx.queue_redraw()
	if _die.look == LOOK_CRIT:
		var glint_s: float = maxf(float(_view.get("glint_s", 1.6)), 0.1)
		if not _reduce_motion and floorf((_clock - delta) / glint_s) != floorf(_clock / glint_s):
			_glint_t = 0.1
		_under.queue_redraw()
	if _glint_t > 0.0:
		_glint_t -= delta
		_fx.queue_redraw()


# The plate behind the die and its words (art bible 7 panels): outer 1 px
# Ink, 1 px Dark oak, Soot fill, a 1 px Honey light on the top and left
# inside edges, chamfered corners. Whole pixels at any HUD scale.
func _draw() -> void:
	if _die == null:
		return
	var r := Rect2(Vector2.ZERO, size)
	r = Rect2(r.position.round(), r.size.round())
	_bevel(r, UiPalette.INK)
	_bevel(r.grow(-1.0), UiPalette.DARK_OAK)
	var inner: Rect2 = r.grow(-2.0)
	draw_rect(inner, UiPalette.SOOT)
	draw_rect(Rect2(inner.position + Vector2(1, 0), Vector2(inner.size.x - 2.0, 1)), UiPalette.HONEY)
	draw_rect(Rect2(inner.position + Vector2(0, 1), Vector2(1, inner.size.y - 2.0)), UiPalette.HONEY)


# A rectangle with its corner pixels cut (chamfer).
func _bevel(r: Rect2, c: Color) -> void:
	draw_rect(Rect2(r.position + Vector2(1, 0), Vector2(r.size.x - 2.0, r.size.y)), c)
	draw_rect(Rect2(r.position + Vector2(0, 1), Vector2(r.size.x, r.size.y - 2.0)), c)


# Under the die, in die art px: the natural 20's starburst.
func _paint_under(ci: CanvasItem) -> void:
	if _die == null or _die.look != LOOK_CRIT or _tumble_t > 0.0:
		return
	_draw_rays(ci, _die.die_size)


# Over the die, in die art px: a tumble frame (the die itself hides while
# it tumbles), the natural 1's crack, the natural 20's Candle glint, the
# Luck ring.
func _paint_over(ci: CanvasItem) -> void:
	if _die == null:
		return
	var s: int = _die.die_size
	if _tumble_t > 0.0 and not _reduce_motion:
		_draw_tumble(ci, s)
	elif _die.look == LOOK_FUMBLE and _die.face > 0:
		_draw_crack(ci, s)
	if _die.look == LOOK_CRIT and _glint_t > 0.0 and _tumble_t <= 0.0:
		_draw_glint(ci, s)
	if _luck_t > 0.0:
		_draw_luck(ci, s)


# One of the eight tumble frames: the painted die flipped, with a passing
# numeral on the upright ones.
func _draw_tumble(ci: CanvasItem, s: int) -> void:
	var k: float = 1.0 - _tumble_t / _tumble_s()
	var i: int = tumble_frame(k)
	var f: Array = TUMBLE_FRAMES[i]
	ci.draw_texture(_frame_texture(s, _die.look, bool(f[0]), bool(f[1])), Vector2.ZERO)
	if bool(f[2]) and s >= D20Glyph.MIN_NUMERAL_DIE:
		var face: int = _tumble_faces[i] if i < _tumble_faces.size() else 10
		if i == TUMBLE_FRAMES.size() - 1:
			face = _die.face
		var text: String = str(face)
		var kk: int = _die.numeral_scale()
		var box: Vector2i = PixelNumerals.text_size(text, kk)
		var rows: Vector2i = D20Glyph.face_rows(s, 0)
		var y0: int = maxi(rows.x, rows.y - box.y - kk)
		var cols: Array = D20Glyph.LOOKS.get(_die.look, D20Glyph.LOOKS[&"bone"])
		PixelNumerals.draw(ci, Vector2((s - box.x + 1) >> 1, y0), text, cols[4], kk, cols[3])


static var _frames: Dictionary = {}


static func _frame_texture(s: int, look: StringName, fh: bool, fv: bool) -> Texture2D:
	var key: String = "%d|%s|%d|%d" % [s, look, int(fh), int(fv)]
	if not _frames.has(key):
		var img: Image = D20Glyph.body_image(s, look).duplicate()
		if fh:
			img.flip_x()
		if fv:
			img.flip_y()
		_frames[key] = ImageTexture.create_from_image(img)
	return _frames[key]


# The natural 1's crack: a 1 px Ink zigzag across the face and through the
# numeral, top left to bottom right (art bible 7 "a crack across the face").
func _draw_crack(ci: CanvasItem, s: int) -> void:
	var f: float = float(s) / 32.0
	var pts: Array[Vector2i] = []
	for p: Vector2 in [Vector2(9, 9), Vector2(13, 13), Vector2(12, 16), Vector2(17, 20), Vector2(16, 22), Vector2(21, 26)]:
		pts.append(Vector2i(roundi(p.x * f), roundi(p.y * f)))
	for i: int in pts.size() - 1:
		for q: Vector2i in D20Glyph.line_pixels(pts[i], pts[i + 1]):
			ci.draw_rect(Rect2(Vector2(q), Vector2.ONE), UiPalette.INK)


# The natural 20's Candle glint on the top-left facet (two frames).
func _draw_glint(ci: CanvasItem, s: int) -> void:
	var f: float = float(s) / 32.0
	var c := Vector2i(roundi(9.0 * f), roundi(5.0 * f))
	for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		ci.draw_rect(Rect2(Vector2(c + d), Vector2.ONE), UiPalette.CANDLE)


# The Luck reroll: a closed 1 px ring of horseshoe iron round the die (Gold
# with Spark at its two open ends while it closes over the tumble), on whole
# pixels. Reduce flashing: a Bone ring at half strength; Reduce motion: the
# ring is closed from the start and only fades.
func _draw_luck(ci: CanvasItem, s: int) -> void:
	var c := Vector2i(s >> 1, s >> 1)
	var luck_s: float = maxf(float(_view.get("luck_s", 0.45)), 0.001)
	var k: float = 1.0 - _luck_t / luck_s
	var fade: float = 1.0 if k < 0.5 else 1.0 - (k - 0.5) * 2.0
	var r: int = roundi(ring_radius(k, float(_view.get("ring_px", 22)), _reduce_motion))
	var sweep: float = ring_sweep(k, _reduce_motion)
	var gold: Color = Color(UiPalette.BONE, 0.5 * fade) if _reduce_flashing else Color(UiPalette.GOLD, fade)
	var spark: Color = gold if _reduce_flashing else Color(UiPalette.SPARK, fade)
	var gap: float = (1.0 - sweep) * TAU
	for p: Vector3 in ring_pixels(r):
		if not ring_lit(p.z, sweep):
			continue
		var at := Vector2(c.x + int(p.x), c.y + int(p.y))
		var end: bool = sweep < 1.0 and absf(absf(fposmod(p.z, TAU) - PI) - gap * 0.5) < 0.2
		ci.draw_rect(Rect2(at - Vector2(0, 1), Vector2(1, 1)), Color(UiPalette.INK, 0.6 * fade))
		ci.draw_rect(Rect2(at, Vector2.ONE), spark if end else gold)


# The natural 20's starburst (art bible 4.3, 7): eight rays on whole
# pixels, alternating long (on the axes) and short (on the diagonals), 2 px
# at the root, a Spark core with a Gold edge. The colour-blind palette swaps
# the colours; the rays and the word carry the meaning.
func _draw_rays(ci: CanvasItem, s: int) -> void:
	var gold: Color = UiPalette.semantic(&"crit", _safe)
	var spark: Color = UiPalette.semantic(&"crit_hi", _safe)
	var c: int = s >> 1
	var long_px: int = RAY_LONG_PX + 1
	var short_px: int = RAY_SHORT_PX + 1
	# Axes: 3 px wide at the root (Gold edges, Spark core), 1 px at the tip.
	for d: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		var side := Vector2i(d.y, d.x)
		var base: Vector2i = Vector2i(c - (1 if d.x < 0 else 0), c - (1 if d.y < 0 else 0)) + d * (c + 1)
		if d.x > 0:
			base.x = s
		if d.y > 0:
			base.y = s
		if d.x < 0:
			base.x = -1
		if d.y < 0:
			base.y = -1
		for i: int in long_px:
			var at: Vector2i = base + d * i
			if i < 3:
				ci.draw_rect(Rect2(Vector2(at - side), Vector2.ONE), gold)
				ci.draw_rect(Rect2(Vector2(at + side), Vector2.ONE), gold)
			ci.draw_rect(Rect2(Vector2(at), Vector2.ONE), spark if i < long_px - 2 else gold)
	# Diagonals: 2 px wide at the root, from just off the hexagon's corners.
	var q: int = floori(float(s - 1) / 4.0)
	for d: Vector2i in [Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)]:
		var corner := Vector2i(s if d.x > 0 else -1, (q - 1) if d.y < 0 else (s - q))
		for i: int in short_px:
			var at: Vector2i = corner + d * i
			ci.draw_rect(Rect2(Vector2(at), Vector2.ONE), spark if i < 2 else gold)
			if i < 2:
				ci.draw_rect(Rect2(Vector2(at + Vector2i(d.x, 0)), Vector2.ONE), gold)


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
	shoe.texture = _shoe_texture()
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


static var _shoe: Texture2D


static func _shoe_texture() -> Texture2D:
	if _shoe == null:
		_shoe = ImageTexture.create_from_image(HudArt.from_rows(SHOE_ROWS))
	return _shoe
