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
# Local units per die art px (art round 3) and the oak plate painter.
var _ds: float = 1.0
var _plate: Control
var _loaded_tag: PanelContainer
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
## Art round 5: the Relic id whose icon marks the loaded tag.
const LOADED_DIE_ID: String = "the_loaded_die"


## Art round 5: the numeral size the tray die shows [param face] at with
## [param look]: [param crit_px] (2x) for a crit or a glance, else
## [param plain_px], except that a numeral the 2x size would make wider
## than the central face of a [param die_px] die (the "20" on the 32 px
## tray die) stays at [param plain_px], so it sits inside the face; the
## starburst, the Gold and the "CRIT" word carry the crit.
static func tray_numeral_px(face: int, look: StringName, crit_px: int, plain_px: int, die_px: int) -> int:
	if look == LOOK_PLAIN:
		return plain_px
	var k: int = clampi(roundi(crit_px / 12.0), 1, 3) if crit_px > 0 else (2 if die_px >= 64 else 1)
	if D20Glyph.wide_numeral(str(face), k, die_px):
		return plain_px
	return crit_px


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
## Art round 6 ([lane:combat]): no frame flips the die upside down any
## more (a point-down d20 under the ring read as an egg); every frame keeps
## the upright hexagonal silhouette and only mirrors the facets and turns
## their tones, so the die tumbles inside one shape.
const TUMBLE_FRAMES: Array = [
	[true, false, false], [false, false, false], [true, false, false], [false, false, false],
	[true, false, false], [false, false, false], [true, false, false], [false, false, true],
]
## Art round 3: the facet tones turn as the die rolls (the light moves round
## it), one step a frame, so a tumble still never reads as a settled die;
## numerals stay hidden until the landing frame.
const TUMBLE_TONE_TURNS: int = 3


## The light, mid and dark facet tones of [param cols] (a [D20Glyph]
## look) turned [param turn] steps: the tumble's moving light.
static func turned_tones(cols: Array, turn: int) -> Array:
	var t: int = posmod(turn, TUMBLE_TONE_TURNS)
	var out: Array = cols.duplicate()
	for i: int in TUMBLE_TONE_TURNS:
		out[i] = cols[(i + t) % TUMBLE_TONE_TURNS]
	# Art round 7 ([lane:combat]): the light tone never lands on the
	# shadowed underside (the dark slot): there it takes the mid tone
	# (Bone N7 on the bone die), so no flat white wedge shows at the base.
	if t != 0 and out[2] == cols[0]:
		out[2] = cols[1]
	return out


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


## Art round 3: local units per die art px for a view whose global scale
## is [param global_scale] under a HUD scale of [param hud_scale]: the die
## is drawn at the 1x HUD's whole screen px per art px (2 at 1280 x 720),
## whatever the HUD scale, so it never grows with the words.
static func die_local_px(global_scale: float, hud_scale: float) -> float:
	var g: float = absf(global_scale)
	if g <= 0.0:
		return 1.0
	var k: float = maxf(roundf(g / maxf(hud_scale, 1.0)), 1.0)
	return k / g


## Art round 3: true when a crowded HUD (large HUD scale) can keep the
## wave counter at the top centre on the second row: the counter, half
## [param half_w] wide about the middle of a [param width] wide HUD, clears
## the mana row ending at [param left_end] and the relic strip starting at
## [param right_start].
static func wave_on_second_row(width: float, half_w: float, left_end: float, right_start: float) -> bool:
	return wave_centre_x(width, half_w, left_end, right_start) == width / 2.0


## Art round 3: the centre x of the wave counter (half [param half_w]
## wide, its margins included) on the HUD's second row: the middle of a
## [param width] wide HUD, nudged only as far as it must go to clear the
## mana row ending at [param left_end] and the relic strip starting at
## [param right_start]; -1 when the gap between them is too narrow.
static func wave_centre_x(width: float, half_w: float, left_end: float, right_start: float) -> float:
	if right_start - left_end < half_w * 2.0:
		return -1.0
	return clampf(width / 2.0, left_end + half_w, right_start - half_w)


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
	_plate = DiePainter.new(_paint_plate)
	add_child(_plate)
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
	_loaded_tag = PanelContainer.new()
	_loaded_tag.theme_type_variation = &"PanelTag"
	_loaded_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Art round 5 ([lane:combat]): the tag names its cause with the Loaded
	# Die's own 16 px HUD icon, then the faces it glances on in words ("1 or
	# 2"), so it never reads as a minus sum.
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 2)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon: Texture2D = IconLibrary.texture(&"relic", LOADED_DIE_ID, IconLibrary.SIZE_HUD)
	if icon != null:
		var ir := TextureRect.new()
		ir.texture = icon
		ir.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ir.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		ir.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ir.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(ir)
	var lt := Label.new()
	lt.theme_type_variation = &"LabelMicro"
	lt.text = str(_view.get("loaded_tag", "1 or 2"))
	lt.add_theme_color_override(&"font_color", UiPalette.CANDLE)
	lt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(lt)
	_loaded_tag.add_child(row)
	_loaded_tag.visible = false
	add_child(_loaded_tag)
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
	_die.numeral_size = tray_numeral_px(front, look, crit_px, int(_view.get("numeral_px", 0)), _die.die_size)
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
	# Art round 3: the die, its plate and the small die keep the 1x HUD's
	# pixel size at any HUD scale (only the words grow); ds is local units
	# per die art px.
	var hs: float = maxf(float(_hud.get(&"_scale")) if _hud != null and is_instance_valid(_hud) and _hud.get(&"_scale") != null else 1.0, 1.0)
	_ds = die_local_px(gs, hs)
	_die_box.scale = Vector2(_ds, _ds)
	_next.scale = Vector2(_ds, _ds)
	_plate.scale = Vector2(_ds, _ds)
	var span: float = die_px * _ds
	var inset: float = float(int(_view.get("inset_px", DIE_INSET_PX))) * _ds
	# Art round 7 ([lane:combat]): room for the Luck ring and its pips
	# inside the plate: the die sits LUCK_ROOM_TOP_PX lower and
	# LUCK_ROOM_SIDE_PX further in, so the pips clear the oak top rail and
	# the ring's arcs clear the frame and the words.
	_die_origin = Vector2(inset + float(LUCK_ROOM_SIDE_PX) * _ds, inset + float(LUCK_ROOM_TOP_PX) * _ds)
	var gap: float = float(_view.get("gap_px", 3))
	var fumble_sink: float = _ds if _die.look == LOOK_FUMBLE else 0.0
	_die_box.position = _die_origin + Vector2(0, fumble_sink)
	var x: float = _die_origin.x + span + float(words_gap_px(int(_die.die_size))) * _ds  # [lane:combat] art round 7: clear of the ring
	if _next.visible:
		var next_span: float = float(_next.die_size) * _ds
		_next.position = Vector2(x, inset + span - next_span)
		x += next_span + gap
	_tag.reset_size()
	var line_h: float = _tag.get_combined_minimum_size().y
	_hint.reset_size()
	var hint_h: float = _hint.get_combined_minimum_size().y if _hint.get_child_count() > 0 else 0.0
	# The words stack beside the die, centred on it as a block.
	var block_h: float = line_h + hint_h
	var full: float = span + inset * 2.0 + float(LUCK_ROOM_TOP_PX) * _ds  # [lane:combat] art round 7
	var top: float = roundf(maxf((full - block_h) / 2.0, 8.0 * _ds))
	_tag.position = Vector2(x, top)
	_loaded_tag.visible = _loaded_glance()
	var tag_w: float = _tag.get_combined_minimum_size().x
	if _loaded_tag.visible:
		_loaded_tag.reset_size()
		_loaded_tag.position = Vector2(x + tag_w + 3.0, top + roundf((line_h - _loaded_tag.get_combined_minimum_size().y) / 2.0))
		tag_w += 3.0 + _loaded_tag.get_combined_minimum_size().x
	_hint.position = Vector2(x, top + line_h)
	var right_pad: float = 8.0 * _ds
	size = Vector2(x + maxf(tag_w, _hint.get_combined_minimum_size().x) + right_pad, maxf(full, block_h + 16.0 * _ds)).ceil()
	# The plate covers the view in die px, on whole pixels.
	_plate.position = Vector2.ZERO
	_plate.size = (size / _ds).ceil()
	_plate.queue_redraw()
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
			_die_box.position.y = _die_origin.y + (_ds if _die.look == LOOK_FUMBLE else 0.0)
		else:
			_die.visible = false
			_die_box.position.y = _die_origin.y + (float(drop_offset(k, int(_view.get("drop_px", 6)), false)) + (1.0 if _die.look == LOOK_FUMBLE else 0.0)) * _ds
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


# Art round 3: the plate behind the die and its words is the kit's oak
# panel 9-slice (art bible 7: Ink outer, Dark oak, Soot fill, Honey top-left
# light, brass studs, chamfered corners), painted in die art px so its
# pixels match the die's at any HUD scale.
func _paint_plate(ci: CanvasItem) -> void:
	if _plate == null:
		return
	# Art round 7 ([lane:combat]): a hard 2 px Ink drop shadow right and
	# below, so a plank or ledge behind the tray reads as passing under it,
	# not as running into its frame.
	var sz: Vector2 = _plate.size
	ci.draw_rect(Rect2(Vector2(sz.x, PLATE_SHADOW_PX), Vector2(PLATE_SHADOW_PX, sz.y)), UiPalette.INK)
	ci.draw_rect(Rect2(Vector2(PLATE_SHADOW_PX, sz.y), Vector2(sz.x, PLATE_SHADOW_PX)), UiPalette.INK)
	ci.draw_style_box(_plate_style(), Rect2(Vector2.ZERO, _plate.size))


## Art round 7: the plate's drop shadow, die art px.
const PLATE_SHADOW_PX: float = 2.0


static var _oak: StyleBox


static func _plate_style() -> StyleBox:
	if _oak == null:
		_oak = UiKit.nine(&"panel-oak_normal")
	return _oak


# True when the front die glances only because the Loaded Die widened the
# fumble range (a 2): the oak tag says why.
func _loaded_glance() -> bool:
	return _die != null and _die.look == LOOK_FUMBLE and _die.face > 1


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
	ci.draw_texture(_frame_texture(s, _die.look, bool(f[0]), bool(f[1]), i), Vector2.ZERO)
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


static func _frame_texture(s: int, look: StringName, fh: bool, fv: bool, turn: int = 0) -> Texture2D:
	var t: int = posmod(turn, TUMBLE_TONE_TURNS)
	var key: String = "%d|%s|%d|%d|%d" % [s, look, int(fh), int(fv), t]
	if not _frames.has(key):
		var img: Image = D20Glyph.body_image(s, look).duplicate()
		if t != 0:
			var cols: Array = D20Glyph.LOOKS.get(look, D20Glyph.LOOKS[&"bone"])
			var to: Array = turned_tones(cols, t)
			var swaps: Dictionary = {}
			for i: int in TUMBLE_TONE_TURNS:
				swaps[(cols[i] as Color).to_html(false)] = to[i]
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a > 0.0 and swaps.has(c.to_html(false)):
						img.set_pixel(x, y, Color(swaps[c.to_html(false)], c.a))
		if fh:
			img.flip_x()
		if fv:
			img.flip_y()
		_frames[key] = ImageTexture.create_from_image(img)
	return _frames[key]


# Art round 3: the glancing die's crack (art bible 7 "a crack across the
# face"): a 1 px Ink zigzag from the upper left facet down beside the 1's
# stem, crossing it once low on the face, out to the lower right. A face
# other than 1 (a Loaded Die 2) keeps its numeral clear: the crack runs
# down the left facets only. The top edge just inside the outline is lit
# Bone so the Pewter die separates from the dark plate.
func _draw_crack(ci: CanvasItem, s: int) -> void:
	for q: Vector2i in top_light_pixels(s, _die.look):
		ci.draw_rect(Rect2(Vector2(q), Vector2.ONE), UiPalette.BONE)
	for q: Vector2i in crack_pixels(s, _die.face):
		ci.draw_rect(Rect2(Vector2(q), Vector2.ONE), UiPalette.INK)


## The crack's pixels on a die of [param s] px showing [param face]
## (see [method _draw_crack]); whole pixels, 8-connected.
static func crack_pixels(s: int, face: int) -> Array[Vector2i]:
	var f: float = float(s) / 32.0
	# Art round 4: on a 1 the crack runs down beside the stem (x 11 to 12,
	# outside the numeral's outline), crosses the foot once low, and leaves
	# by the lower right facet.
	var path: Array = [Vector2(6, 9), Vector2(9, 12), Vector2(11, 14), Vector2(11, 18), Vector2(17, 21), Vector2(21, 24), Vector2(24, 27)] if face == 1 \
		else [Vector2(4, 10), Vector2(7, 13), Vector2(6, 17), Vector2(9, 21)]
	var pts: Array[Vector2i] = []
	for p: Vector2 in path:
		pts.append(Vector2i(roundi(p.x * f), roundi(p.y * f)))
	var out: Array[Vector2i] = []
	for i: int in pts.size() - 1:
		for q: Vector2i in D20Glyph.line_pixels(pts[i], pts[i + 1]):
			if out.is_empty() or out[out.size() - 1] != q:
				out.append(q)
	return out


static var _top_light: Dictionary = {}


## The first pixel inside the die's outline along its top edge (the upper
## third), for the die of [param s] px in [param look]: lit Bone on a
## glancing die.
static func top_light_pixels(s: int, look: StringName) -> Array[Vector2i]:
	var key: String = "%d|%s" % [s, look]
	if _top_light.has(key):
		return _top_light[key]
	var out: Array[Vector2i] = []
	var img: Image = D20Glyph.body_image(s, look)
	var ink: Color = UiPalette.INK
	for x: int in img.get_width():
		for y: int in mini(img.get_height(), s / 3 + 1):
			var c: Color = img.get_pixel(x, y)
			if c.a <= 0.5:
				continue
			# The outline pixel; the next one down is the facet's top.
			if y + 1 < img.get_height():
				var under: Color = img.get_pixel(x, y + 1)
				if under.a > 0.5 and not under.is_equal_approx(ink):
					out.append(Vector2i(x, y + 1))
			break
	_top_light[key] = out
	return out


# The natural 20's Candle glint on the top-left facet (two frames). Art
# round 6: a four-point star, 7 px across with a 3 x 3 core, on an Ink-free
# Gold underlay so the Candle reads against the Spark facet.
func _draw_glint(ci: CanvasItem, s: int) -> void:
	for q: Vector3i in glint_pixels(s):
		ci.draw_rect(Rect2(Vector2(q.x, q.y), Vector2.ONE), UiPalette.CANDLE if q.z == 1 else UiPalette.semantic(&"crit", _safe))


## Art round 6: the crit glint's pixels on a die of [param s] px, as
## (x, y, 1 for Candle or 0 for its Gold halo): a 3 x 3 Candle core with
## arms 2 px long, haloed in Gold one pixel round the arms.
static func glint_pixels(s: int) -> Array[Vector3i]:
	var f: float = float(s) / 32.0
	var c := Vector2i(roundi(10.0 * f), roundi(8.0 * f))
	var lit: Dictionary = {}
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if absi(dx) + absi(dy) <= 1 or (dx == 0 and dy == 0):
				lit[c + Vector2i(dx, dy)] = true
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		for i: int in range(2, 4):
			lit[c + d * i] = true
	var out: Array[Vector3i] = []
	var halo: Dictionary = {}
	for p: Variant in lit:
		for d: Vector2i in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
			var q: Vector2i = (p as Vector2i) + d
			if not lit.has(q):
				halo[q] = true
	for q: Variant in halo:
		out.append(Vector3i((q as Vector2i).x, (q as Vector2i).y, 0))
	for p: Variant in lit:
		out.append(Vector3i((p as Vector2i).x, (p as Vector2i).y, 1))
	return out


# Art round 3: the Luck reroll ring, the player's own effect: a
# whole-pixel ring of 1 px Straw over 1 px Ink round the die, inside the
# oak plate, closing from a horseshoe (open heels down) over the reroll,
# with the three Luck pips (small horseshoes) riding its top. Reduce
# motion: closed and still at full value for the whole reroll, then gone;
# Reduce flashing: no fade flicker, the same Straw ring.
func _draw_luck(ci: CanvasItem, s: int) -> void:
	# The ring stays on the plate while the die drops in under it.
	var lift: int = roundi((_die_box.position.y - _die_origin.y) / maxf(_ds, 0.001))
	var c := Vector2i(s >> 1, (s >> 1) - lift)
	var luck_s: float = maxf(float(_view.get("luck_s", 0.45)), 0.001)
	var k: float = 1.0 - _luck_t / luck_s
	var fade: float = 1.0 if (_reduce_motion or k < 0.6) else clampf(1.0 - (k - 0.6) / 0.4, 0.0, 1.0)
	# Art round 5: the ring never closes inside the die's own outline, so
	# the tumbling die can never draw over it.
	var r: int = maxi(roundi(ring_radius(k, float(_view.get("ring_px", 17)), _reduce_motion)), ring_floor_px(s))
	var sweep: float = ring_sweep(k, _reduce_motion)
	var straw := Color(UiPalette.STRAW, fade)
	var ink := Color(UiPalette.INK, fade)
	for p: Vector3 in ring_pixels(r + 1):
		if ring_lit(p.z, sweep):
			ci.draw_rect(Rect2(Vector2(c.x + int(p.x), c.y + int(p.y)), Vector2.ONE), ink)
	for p: Vector3 in ring_pixels(r):
		if ring_lit(p.z, sweep):
			ci.draw_rect(Rect2(Vector2(c.x + int(p.x), c.y + int(p.y)), Vector2.ONE), straw)
	for a: float in LUCK_PIP_ANGLES:
		var at: Vector2i = luck_pip_centre(c, r, a)
		for py: int in LUCK_PIP.size():
			var row: String = LUCK_PIP[py]
			for px: int in row.length():
				var ch: String = row[px]
				if ch == ".":
					continue
				ci.draw_rect(Rect2(Vector2(at.x - LUCK_PIP_HALF + px, at.y - LUCK_PIP_HALF + py), Vector2.ONE), straw if ch == "s" else ink)


## The Luck pips on the reroll ring (art round 5: a 5 px horseshoe, open
## end down, in a 1 px Ink edge), at these angles from straight up,
## clockwise, standing 1 px off the ring's outer edge, never on the die.
const LUCK_PIP_ANGLES: Array[float] = [-0.6, 0.0, 0.6]
## Art round 6: a true 5 px Straw horseshoe (crown, shoulders, two heels
## open at the bottom) inside its 1 px Ink edge, 7 x 7 in all.
const LUCK_PIP: PackedStringArray = [".kkkkk.", "kkssskk", "ksskssk", "kskkksk", "ksk.ksk", "ksk.ksk", "kkk.kkk"]
## Art round 5: the pip's half size, and the gap between ring and pip, px.
const LUCK_PIP_HALF: int = 3
const LUCK_PIP_GAP: int = 0


## Art round 7: the extra plate above and beside the die for the Luck
## ring's pips and arcs, px.
const LUCK_ROOM_TOP_PX: int = 4
const LUCK_ROOM_SIDE_PX: int = 2
## Art round 7: the least clear plate between the ring's outer Ink and the
## words, px.
const RING_WORDS_GAP_PX: int = 3


## Art round 7: the gap from the die's right edge to the words for a die
## of [param s] px: past the ring's outer Ink by [constant RING_WORDS_GAP_PX].
static func words_gap_px(s: int) -> int:
	return maxi(ring_floor_px(s) + 2 - (s >> 1) + RING_WORDS_GAP_PX, 3)


## Art round 5: the smallest Luck ring radius round a die of [param s] px:
## past its half width by [constant RING_CLEAR_PX] (art round 6), so the
## ring always clears the die's outline.
static func ring_floor_px(s: int) -> int:
	return (s >> 1) + RING_CLEAR_PX


## Art round 6: the Luck ring's clearance past the die's half width, px:
## enough dark plate between the die's own Ink outline and the ring's that
## the die's hexagon never merges into the round ring.
const RING_CLEAR_PX: int = 3


## Art round 5: the centre of a Luck pip at [param angle] (from straight up,
## clockwise) on a ring of radius [param r] about [param c]: outside the
## ring by [constant LUCK_PIP_GAP] px plus the ring's Ink and the pip's half.
static func luck_pip_centre(c: Vector2i, r: int, angle: float) -> Vector2i:
	var d: float = float(r + 1 + LUCK_PIP_GAP + LUCK_PIP_HALF + 1)
	return Vector2i(roundi(c.x + sin(angle) * d), roundi(c.y - cos(angle) * d))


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
				_hint.add_child(_icon(tex))
			else:
				_hint.add_child(KeyCap.make(str(cap["label"]), micro, UiPalette.BONE))
	elif scheme != InputService.SCHEME_TOUCH:
		var key: String = KeyHintModel.display_name(KeyHintModel.key_for_action(ACTION))
		if not key.is_empty():
			_hint.add_child(KeyCap.make(key, micro, UiPalette.BONE))
	# Art round 3: the HUD's own Luck horseshoe (top right), so the mark
	# reads as Luck and never as a letter.
	# Art round 6 ([lane:combat]): the full 16 x 16 horseshoe (two arms with
	# nail holes, a round toe), not the 13 x 12 HUD slot, so it never reads
	# as a letter "U" beside the key.
	_hint.add_child(_icon(reroll_shoe_texture()))
	var word := Label.new()
	word.theme_type_variation = &"LabelMicro"
	word.text = str(_view.get("luck_hint", "Reroll"))
	word.add_theme_color_override(&"font_color", UiPalette.BONE)
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.add_child(word)
	_lay_out()


## Art round 6: the Reroll hint's horseshoe, 16 x 16 ([constant HudArt.ROW_COLOURS]):
## iron Bone and Pewter arms lit from the top left, Dusk nail holes, an Ash
## underside to the toe, open end up.
const REROLL_SHOE: PackedStringArray = [
	"kkkkk......kkkkk", "kwbpk......kpbak", "kbdbk......kbdak", "kbbpk......kpbak",
	"kbbpk......kpbak", "kbdbk......kbdak", "kbbpk......kpbak", "kbbbpk....kpbbak",
	".kbdbpk..kpbdak.", ".kbbbbpkkpbbbak.", "..kbbbbbbbbbak..", "..kpbdbbbbdbak..",
	"...kppbbbbppk...", "....kkaaaakk....", "......kkkk......", "................",
]

static var _reroll_shoe: Texture2D = null


## Art round 6: [constant REROLL_SHOE] as a cached texture.
static func reroll_shoe_texture() -> Texture2D:
	if _reroll_shoe == null:
		_reroll_shoe = ImageTexture.create_from_image(HudArt.from_rows(REROLL_SHOE))
	return _reroll_shoe


## Art round 3: whole-pixel scale of an icon beside text at
## [param text_pct] %: 2x from 150 % up, so glyphs grow with the words.
static func icon_scale(text_pct: int) -> int:
	return 2 if text_pct >= 150 else 1


# A pixel icon for the hint row, scaled with the Text size.
func _icon(tex: Texture2D) -> TextureRect:
	var k: int = icon_scale(AccessibilityApplier.text_scale_pct(_settings))
	var icon := TextureRect.new()
	icon.texture = tex
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	icon.custom_minimum_size = Vector2(tex.get_width(), tex.get_height()) * k
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon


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
