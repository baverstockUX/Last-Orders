class_name OakCard
extends RefCounted
## The neutral oak card (art bible 7, polish round 3 decision 7): the card
## frame for choices that have no rarity (Hearth comforts, Training stats,
## the Tales in Tobin's Ledger). Rarity frames stay for things that have a
## rarity, so a plain choice is never told "common".
##
## The art is a kit-style 56 x 56 9-slice with 16 px margins, like the rarity
## cards: an oak trim lit from the top, brass corner plates with a rivet and
## the Straw card face (painted by
## production/qa/evidence/ui/screens/round3/paint_oak_card.py). A card button
## keeps the [code]CardCommon[/code] variation for its focus ring, ink text
## colours and greyed disabled frame, and takes the oak frames as overrides.
## [codeblock]
## card.theme_type_variation = UiKit.card_type("common")
## OakCard.dress(card)                  # normal, hover and pressed in oak
## draw_style_box(OakCard.style(has_focus()), Rect2(Vector2.ZERO, size))
## [/codeblock]

## The pseudo-rarity callers pass where a rarity is expected ("oak").
const RARITY: String = "oak"
const NORMAL_PATH: String = "res://assets/art/ui/frames/ui_card-oak_normal_56x56.png"
const LIT_PATH: String = "res://assets/art/ui/frames/ui_card-oak_lit_56x56.png"
## Texture margins of the 9-slice (the corner plates sit inside them).
const SLICE: int = 16
## Content margins, as the kit's rarity cards (PANEL_CONTENT card).
const CONTENT: int = 12

static var _styles: Dictionary = {}


## True when [param rarity] names the neutral oak card.
static func is_oak(rarity: String) -> bool:
	return rarity.to_lower() == RARITY


## The oak card frame, lit (hovered or focused, Candle outline) or not, as a
## tiled 9-slice. Cached; a missing file falls back to the Common frame.
static func style(lit: bool = false) -> StyleBox:
	if _styles.has(lit):
		return _styles[lit]
	var path: String = LIT_PATH if lit else NORMAL_PATH
	var sb: StyleBox
	if ResourceLoader.exists(path):
		var t := StyleBoxTexture.new()
		t.texture = load(path) as Texture2D
		t.texture_margin_left = SLICE
		t.texture_margin_top = SLICE
		t.texture_margin_right = SLICE
		t.texture_margin_bottom = SLICE
		t.content_margin_left = CONTENT
		t.content_margin_top = CONTENT
		t.content_margin_right = CONTENT
		t.content_margin_bottom = CONTENT
		t.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		t.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		sb = t
	else:
		push_error("OakCard: missing %s" % path)
		sb = UiKit.card_style("common", lit)
	_styles[lit] = sb
	return sb


## Dresses a card [param button] (variation [code]CardCommon[/code]) in oak:
## the normal frame, and the lit frame on hover and press. With
## [param lit] the normal state is lit too (focused cards).
static func dress(button: Button, lit: bool = false) -> void:
	button.add_theme_stylebox_override(&"normal", style(lit))
	for state: StringName in [&"hover", &"pressed", &"hover_pressed"]:
		button.add_theme_stylebox_override(state, style(true))


## The frame for a card of [param rarity], lit or not: the oak card for
## [constant RARITY], else the kit's rarity frame.
static func frame(rarity: String, lit: bool = false) -> StyleBox:
	return style(lit) if is_oak(rarity) else UiKit.card_style(rarity, lit)
