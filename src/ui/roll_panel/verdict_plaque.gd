class_name VerdictPlaque
extends RefCounted
## The small plaque under a roll's verdict word (art bible 4.3 and 7):
## SUCCESS in Soot on a Lichen plaque, FAILURE in Candle on an Ember red
## plaque, so both outcomes share one shape and the failure red reads at
## 4.5:1 where Ember red text on Soot would not. The plaque is pixel art
## built in code (a 12 x 12 nine-slice: Ink outline with chamfered corners,
## a lit top row and a shaded bottom row from the face colour's own ramp),
## shown on the game grid like every kit piece.
## [codeblock]
## var face: Color = VerdictPlaque.face_colour(true, false)
## plaque.add_theme_stylebox_override(&"panel", VerdictPlaque.style(face))
## word.add_theme_color_override(&"font_color", VerdictPlaque.text_colour(face))
## [/codeblock]

## Edge of the plaque image in game px.
const SIZE: int = 12
## Nine-slice margin: outline plus the lit or shaded row.
const SLICE: int = 2
## Space between the plaque's edge and the word, game px (left, top, right, bottom).
const CONTENT := Vector4(6, 1, 6, 1)

static var _styles: Dictionary = {}


## The plaque face for a verdict: the semantic success or failure colour
## (colour-blind safe set when [param safe]).
static func face_colour(success: bool, safe: bool = false) -> Color:
	return UiPalette.semantic(&"success" if success else &"failure", safe)


## The plaque face for a natural 20 or natural 1 ([NaturalMoment] kind):
## the crit Gold, or the fumble's Pewter (colour-blind safe set when
## [param safe]). Any other kind gives the failure face.
static func natural_face(kind: StringName, safe: bool = false) -> Color:
	match kind:
		NaturalMoment.NAT20:
			return UiPalette.semantic(&"crit", safe)
		NaturalMoment.NAT1:
			return UiPalette.semantic(&"fumble", safe)
	return face_colour(false, safe)


## Text colour on a plaque of [param face]: Candle or Soot, whichever
## contrasts more.
static func text_colour(face: Color) -> Color:
	var candle: float = UiPalette.contrast_ratio(UiPalette.CANDLE, face)
	var soot: float = UiPalette.contrast_ratio(UiPalette.SOOT, face)
	return UiPalette.CANDLE if candle >= soot else UiPalette.SOOT


## The colour one step lighter ([param step] 1) or darker ([param step] -1)
## than [param face] along its palette ramp, or [param face] itself at the
## end of the ramp or when it is on none.
static func ramp_step(face: Color, step: int) -> Color:
	for ramp: PackedColorArray in UiPalette.ramps:
		var i: int = ramp.find(face)
		if i < 0:
			continue
		var j: int = i + step
		return ramp[j] if j >= 0 and j < ramp.size() else face
	return face


## The plaque as a [constant SIZE] square image: palette colours only,
## alpha 0 or 1.
static func image(face: Color) -> Image:
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var light: Color = ramp_step(face, 1)
	var shade: Color = ramp_step(face, -1)
	var last: int = SIZE - 1
	for y: int in SIZE:
		for x: int in SIZE:
			var corner: bool = (x == 0 or x == last) and (y == 0 or y == last)
			if corner:
				continue
			var edge: bool = x == 0 or y == 0 or x == last or y == last
			if edge:
				img.set_pixel(x, y, UiPalette.INK)
			elif y == 1:
				img.set_pixel(x, y, light)
			elif y == last - 1:
				img.set_pixel(x, y, shade)
			else:
				img.set_pixel(x, y, face)
	return img


## A nine-slice stylebox of the plaque for [param face] (cached).
static func style(face: Color) -> StyleBoxTexture:
	var key: String = face.to_html(false)
	if _styles.has(key):
		return _styles[key]
	var sb := StyleBoxTexture.new()
	sb.texture = ImageTexture.create_from_image(image(face))
	sb.texture_margin_left = SLICE
	sb.texture_margin_top = SLICE
	sb.texture_margin_right = SLICE
	sb.texture_margin_bottom = SLICE
	sb.content_margin_left = CONTENT.x
	sb.content_margin_top = CONTENT.y
	sb.content_margin_right = CONTENT.z
	sb.content_margin_bottom = CONTENT.w
	_styles[key] = sb
	return sb
