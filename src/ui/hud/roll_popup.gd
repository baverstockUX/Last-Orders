class_name RollPopup
extends Control
## One piece of combat text above the player (hud-and-menus.md rule 4; art
## bible 4.3 and 7): a crit ("NAT 20! CRIT" in Spark beside a 1x pixel
## starburst in Gold, Spark and Candle), a fumble (a cracked die and
## "FUMBLE" in Pewter), a plain roll number, a save card (the kit's oak tag
## with a die, the sum and a tick or a cross) or "LEVEL UP".
##
## The popup never moves itself sideways and never scales (no non-integer
## pixel sizes, art bible 7 "UI motion"): [Hud] places it with [PopupStack]
## from its fixed [member size] and [method rise_px_now], so stacked popups
## never overlap. It fades in, rises in whole pixels, fades out and frees
## itself. Reduce motion: no rise, no drop, and the burst shows its still
## last frame. Reduce flashing: no Candle frame. Roll speed scales the entrance (Instant shows it at once).
## [codeblock]
## var p := RollPopup.new()
## layer.add_child(p)
## p.play(&"crit", "NAT 20! CRIT", 0.8)
## [/codeblock]

## &"crit", &"fumble", &"plain", &"save_ok", &"save_fail", &"level".
var style: StringName = &"plain"
## How far the popup rises over its life, in px.
var rise_px: int = 12
## Entrance time in seconds (before the Roll speed factor).
var pop_s: float = 0.12
## Roll speed factor (balance.ui.roll_speed_factors: 1, 0.5 or 0).
var speed_factor: float = 1.0
## When true, no Candle flash frame is drawn (Reduce flashing).
var reduce_flashing: bool = false
## When true, nothing rises or drops and the burst does not grow (Reduce
## motion).
var reduce_motion: bool = false
## Colour-blind safe palette.
var safe_palette: bool = false
## Text size setting percent (100, 125, 150).
var text_scale_pct: int = 100
## Seconds this popup has been alive.
var age: float = 0.0
## Total life in seconds.
var life_s: float = 0.8

## Size of the die on fumble popups and save cards (art bible 7: 16 x 16
## near the player).
const DIE_SIZE: int = 16
## Starburst icon size, frame time and frame count (art bible 7 Feedback
## VFX: 40 ms frames); the last frame holds.
const BURST_PX: int = 24
const BURST_FRAME_S: float = 0.04
const BURST_FRAMES: int = 4
## Padding inside the save card's oak tag (left, top, right, bottom).
const CARD_PAD := Vector4i(5, 3, 6, 3)
## Gap between a die or glyph and the text beside it.
const ICON_GAP: int = 3

var _label: Label
var _die: D20Glyph
var _glyph: PixelIcon
var _burst: Control
var _drop: int = 0
var _shown_frame: int = -1

static var _burst_cache: Dictionary = {}


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)


## Builds the popup of [param kind] showing [param text] for [param p_life_s]
## seconds. Sets [member size]; [Hud] positions it.
func play(kind: StringName, text: String, p_life_s: float) -> void:
	style = kind
	life_s = maxf(p_life_s, 0.2)
	age = 0.0
	var card: bool = is_card(kind)
	_label.text = text
	var ls := LabelSettings.new()
	ls.font = UiThemeBuilder.numeric_font()
	ls.font_size = font_size_for(kind, text_scale_pct)
	if card:
		# On the oak tag: panel text, AA contrast, no outline needed.
		ls.font_color = UiPalette.readable_on(_colour(), UiKit.surface(&"tag"))
	else:
		ls.font_color = UiPalette.readable_on(_colour(), UiPalette.SOOT)
		ls.outline_size = UiThemeBuilder.WORLD_OUTLINE + 1
		ls.outline_color = UiPalette.INK
		ls.shadow_size = UiThemeBuilder.WORLD_OUTLINE + 1
		ls.shadow_color = Color(UiPalette.INK, 0.6)
		ls.shadow_offset = Vector2(0, 2)
	_label.label_settings = ls
	_label.reset_size()
	var lsize: Vector2 = _label.get_combined_minimum_size().ceil()
	var x: int = 0
	var h: int = int(lsize.y)
	if kind == &"crit" or kind == &"level":
		# The starburst sits in its own slot left of the text, never under
		# it; with Reduce motion it is the still last frame.
		_burst = Control.new()
		_burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_burst.size = Vector2(BURST_PX, BURST_PX)
		_burst.draw.connect(_draw_burst)
		add_child(_burst)
		x = BURST_PX + ICON_GAP
		h = maxi(h, BURST_PX)
	if kind == &"fumble" or card:
		_die = D20Glyph.new()
		_die.die_size = DIE_SIZE
		_die.custom_minimum_size = Vector2(DIE_SIZE, DIE_SIZE)
		_die.face = 1 if kind == &"fumble" else 0
		_die.look = &"fumble" if kind == &"fumble" else &"bone"
		add_child(_die)
		x = DIE_SIZE + ICON_GAP
		h = maxi(h, DIE_SIZE)
	var text_w: int = int(lsize.x)
	if card:
		_glyph = PixelIcon.new()
		_glyph.icon = &"tick" if kind == &"save_ok" else &"cross"
		if safe_palette:
			_glyph.recolour = {"l": UiPalette.semantic(&"success", true), "R": UiPalette.semantic(&"failure", true)}
		add_child(_glyph)
	var glyph_w: int = 12 + ICON_GAP if card else 0
	if card:
		var inner_h: int = maxi(h, 12)
		size = Vector2(CARD_PAD.x + x + text_w + glyph_w + CARD_PAD.z, CARD_PAD.y + inner_h + CARD_PAD.w)
		var mid: int = CARD_PAD.y + inner_h / 2
		_die.position = Vector2(CARD_PAD.x, mid - DIE_SIZE / 2)
		_label.position = Vector2(CARD_PAD.x + x, mid - int(lsize.y) / 2)
		_glyph.position = Vector2(CARD_PAD.x + x + text_w + ICON_GAP, mid - 6)
	else:
		size = Vector2(x + text_w, h)
		_label.position = Vector2(x, (h - int(lsize.y)) / 2)
		if _die != null:
			_die.position = Vector2(0, (h - DIE_SIZE) / 2)
		if _burst != null:
			_burst.position = Vector2(0, (h - BURST_PX) / 2)
	custom_minimum_size = size
	if kind == &"fumble" and not reduce_motion:
		_drop = 2
	modulate.a = 0.0 if entrance_s() > 0.0 else 1.0
	_update_visuals()


## True for the save card kinds (drawn on the kit's oak tag).
static func is_card(kind: StringName) -> bool:
	return kind == &"save_ok" or kind == &"save_fail"


## Font size for popup [param kind] at text size [param pct]: crits are the
## biggest, level ups next, rolls a little over HUD size, save cards Micro
## (hud-and-menus.md rule 1: save pop-ups are Micro).
static func font_size_for(kind: StringName, pct: int = 100) -> int:
	match kind:
		&"crit":
			return UiThemeBuilder.role_size(&"heading", pct) + 6
		&"level":
			return UiThemeBuilder.role_size(&"heading", pct) + 2
		&"save_ok", &"save_fail":
			return UiThemeBuilder.role_size(&"micro", pct)
	return UiThemeBuilder.role_size(&"hud", pct) + 2


## Seconds the entrance takes at the current Roll speed.
func entrance_s() -> float:
	return pop_s * clampf(speed_factor, 0.0, 1.0)


## How far the popup has risen so far, in whole px (0 with Reduce motion).
func rise_px_now() -> float:
	if reduce_motion or life_s <= 0.0:
		return 0.0
	var t: float = clampf((age - entrance_s()) / maxf(life_s - entrance_s(), 0.05), 0.0, 1.0)
	# Quick start, gentle finish (ease out), in whole pixels.
	return floorf(rise_px * (1.0 - (1.0 - t) * (1.0 - t)))


## Fades the popup out within [param s] seconds (pushed off the stack).
func expire(s: float = 0.12) -> void:
	life_s = minf(life_s, age + maxf(s, 0.0))


## True once the popup has run its life.
func finished() -> bool:
	return age >= life_s


func _process(delta: float) -> void:
	age += delta
	_update_visuals()
	if finished():
		queue_free()


func _update_visuals() -> void:
	var a: float = 1.0
	var e: float = entrance_s()
	if e > 0.0 and age < e:
		a = age / e
	var fade_from: float = life_s * 0.65
	if age > fade_from:
		a = minf(a, 1.0 - (age - fade_from) / maxf(life_s - fade_from, 0.01))
	modulate.a = clampf(a, 0.0, 1.0)
	if _die != null and _drop > 0:
		var d: int = _drop if age < e * 0.5 else 0
		var base_y: float = floorf((size.y - DIE_SIZE) / 2.0)
		_die.position.y = base_y - d
	if _burst != null and _burst_frame() != _shown_frame:
		_shown_frame = _burst_frame()
		_burst.queue_redraw()


## Frame [param frame] of the 1x crit starburst (art bible 4.3 and 7): a
## chunky 8-point star, the four upright points long and the diagonals
## short, Gold (the crit colour) body, a Spark inner star, a Candle heart
## and a 1 px Ink outline like every HUD icon. The star grows over the
## frames and the last frame stays as the icon. Frame 0 has a bigger Candle
## heart; [param no_flash] (Reduce flashing) leaves Candle out entirely.
## Master palette only, alpha 0 or 1.
static func burst_image(frame: int, safe: bool = false, no_flash: bool = false) -> Image:
	var key: String = "%d|%d|%d" % [frame, int(safe), int(no_flash)]
	if _burst_cache.has(key):
		return _burst_cache[key]
	var s: int = BURST_PX
	var img := Image.create_empty(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var f: int = clampi(frame, 0, BURST_FRAMES - 1)
	var reach: float = [5.5, 8.5, 10.0, 10.5][f]
	var body: PackedVector2Array = star_points(reach, reach * 0.72, maxf(reach * 0.3, 2.2))
	var inner: PackedVector2Array = star_points(reach * 0.55, reach * 0.36, maxf(reach * 0.17, 1.2))
	var heart: float = 2.2 if f == 0 else 1.2
	var tip: Color = UiPalette.semantic(&"crit", safe)
	var c: float = s / 2.0
	for y: int in s:
		for x: int in s:
			var d := Vector2(x + 0.5 - c, y + 0.5 - c)
			if not Geometry2D.is_point_in_polygon(d, body):
				continue
			var col: Color = tip
			if Geometry2D.is_point_in_polygon(d, inner):
				col = UiPalette.SPARK
			if d.length() <= heart and not no_flash:
				col = UiPalette.CANDLE
			img.set_pixel(x, y, col)
	# 1 px Ink outline round the shape.
	var out: Image = img.duplicate() as Image
	for y: int in s:
		for x: int in s:
			if img.get_pixel(x, y).a > 0.0:
				continue
			for n: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + n
				if q.x >= 0 and q.y >= 0 and q.x < s and q.y < s and img.get_pixelv(q).a > 0.0:
					out.set_pixel(x, y, UiPalette.INK)
					break
	_burst_cache[key] = out
	return out


## The outline of an 8-point star centred on the origin: points at 0, 45,
## 90 ... degrees, [param upright] long on the four upright points,
## [param diagonal] long on the others, [param waist] between points.
static func star_points(upright: float, diagonal: float, waist: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i: int in 16:
		var ang: float = -PI / 2.0 + i * PI / 8.0
		var r: float = waist
		if i % 2 == 0:
			r = upright if (i / 2) % 2 == 0 else diagonal
		pts.append(Vector2(cos(ang), sin(ang)) * r)
	return pts


## Drops the cached starburst images and textures (the HUD calls this when
## it leaves the tree, so nothing outlives the renderer at quit).
static func clear_cache() -> void:
	_burst_cache.clear()


## The starburst frame for the current age: the still last frame with
## Reduce motion or Instant roll speed.
func _burst_frame() -> int:
	if reduce_motion or speed_factor <= 0.0:
		return BURST_FRAMES - 1
	return mini(floori(age / (BURST_FRAME_S * maxf(speed_factor, 0.5))), BURST_FRAMES - 1)


func _draw_burst() -> void:
	var f: int = _burst_frame()
	var key: String = "tex|%d|%d|%d" % [f, int(safe_palette), int(reduce_flashing)]
	if not _burst_cache.has(key):
		_burst_cache[key] = ImageTexture.create_from_image(burst_image(f, safe_palette, reduce_flashing))
	_burst.draw_texture(_burst_cache[key] as Texture2D, Vector2.ZERO)


func _draw() -> void:
	if is_card(style):
		draw_style_box(UiKit.nine(&"panel-tag_normal"), Rect2(Vector2.ZERO, size))


func _colour() -> Color:
	match style:
		&"crit":
			return UiPalette.semantic(&"crit_hi", safe_palette)
		&"level":
			return UiPalette.SPARK
		&"fumble":
			return UiPalette.semantic(&"fumble", safe_palette)
		&"save_ok":
			return UiPalette.semantic(&"success", safe_palette)
		&"save_fail":
			return UiPalette.semantic(&"failure", safe_palette)
	return UiPalette.CANDLE
