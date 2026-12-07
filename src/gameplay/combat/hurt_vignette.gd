class_name HurtVignette
extends CanvasLayer
## The screen-edge vignette for damage taken and low health: a red-wine
## band in chunky pixel steps, drawn on its own canvas layer above the world
## and its ambient tint and below the HUD (layer 10), so the HUD is never
## covered. One small mask texture stretched over the view and tinted: no
## shader, no screen read, safe on the Compatibility renderer and the web.
## [VignetteState] decides the strength; the owner (the player) calls
## [method hurt], [method set_low] and [method clear].
##
## Usage:
## [codeblock]
## var v := HurtVignette.new()
## add_child(v)
## v.configure(db.balance_value("combat", "fx.vignette", {}), pulse_hz, reduce_motion, reduce_flashing)
## v.hurt()
## [/codeblock]

## 2 x 2 ordered dither thresholds.
const DITHER: Array[float] = [0.125, 0.625, 0.875, 0.375]

## The strength logic (tests read it).
var state: VignetteState = VignetteState.new()

var _cfg: Dictionary = {}
var _rect: TextureRect
var _mask_for: Vector2i = Vector2i.ZERO
var _hurt_colour: Color = CombatPalette.BLOOD
var _low_colour: Color = CombatPalette.WINE


func _ready() -> void:
	layer = int(_cfg.get("layer", 2))
	_rect = TextureRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_rect.visible = false
	add_child(_rect)


## Reads [param cfg] (balance.combat.fx.vignette), the slow pulse rate
## (balance.ui.low_hp_pulse_hz) and the accessibility flags.
func configure(cfg: Dictionary, pulse_hz: float, reduce_motion: bool, reduce_flashing: bool) -> void:
	_cfg = cfg
	state.configure(cfg, pulse_hz, reduce_motion, reduce_flashing)
	_hurt_colour = _palette(String(cfg.get("hurt_colour", "BLOOD")), CombatPalette.BLOOD)
	_low_colour = _palette(String(cfg.get("low_colour", "WINE")), CombatPalette.WINE)
	layer = int(cfg.get("layer", 2))
	_mask_for = Vector2i.ZERO


## The hero took damage.
func hurt() -> void:
	state.hurt()


## Low health began or ended.
func set_low(low: bool) -> void:
	state.set_low(low)


## Stops and hides at once.
func clear() -> void:
	state.clear()
	if _rect != null:
		_rect.visible = false


func _process(delta: float) -> void:
	var a: float = state.advance(delta)
	if a <= 0.0:
		_rect.visible = false
		return
	var view: Vector2 = get_viewport().get_visible_rect().size
	var cell: float = maxf(float(_cfg.get("cell_px", 4.0)), 1.0)
	var cells := Vector2i(maxi(2, ceili(view.x / cell)), maxi(2, ceili(view.y / cell)))
	if cells != _mask_for:
		_rect.texture = build_mask(cells, float(_cfg.get("inner", 0.7)), int(_cfg.get("bands", 5)))
		_mask_for = cells
	_rect.modulate = Color(_hurt_colour if state.hurt_leads() else _low_colour, a)
	_rect.visible = true


## The mask texture for a view of [param cells] chunky pixels: white with
## the stepped, dithered opacity of [method VignetteState.mask_alpha].
static func build_mask(cells: Vector2i, inner: float, bands: int) -> ImageTexture:
	var img: Image = Image.create(cells.x, cells.y, false, Image.FORMAT_RGBA8)
	var half := Vector2(float(cells.x - 1) * 0.5, float(cells.y - 1) * 0.5)
	for y: int in cells.y:
		for x: int in cells.x:
			var nx: float = (float(x) - half.x) / half.x
			var ny: float = (float(y) - half.y) / half.y
			var a: float = VignetteState.mask_alpha(nx, ny, inner, bands, DITHER[(x % 2) + (y % 2) * 2])
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)


static func _palette(name: String, fallback: Color) -> Color:
	var c: Variant = (CombatPalette as Script).get_script_constant_map().get(name)
	return c if c is Color else fallback
