extends Node2D
## A candle: the atlas candle sprite plus a flickering warm [PointLight2D]
## (art bible 4.6 rule 4, architecture section 10: soft radial texture, no
## shadows). Built by [RoomBuilder] for every light marker.

var _light: PointLight2D
var _base_energy: float = 1.0
var _flicker: float = 0.0
var _hz: float = 7.0
var _phase: float = 0.0
var _time: float = 0.0
var _rng: RandomNumberGenerator
## False holds the light steady (Reduce flashing); set by [RoomBuilder].
var flicker_enabled: bool = true


## [param params]: balance.rooms.lights.<light_id> ({"color", "energy",
## "radius_px", "flicker", "flicker_hz"}). [param rng] is cosmetic only.
func setup(sprite_tex: Texture2D, cell_px: Vector2, params: Dictionary, rng: RandomNumberGenerator) -> void:
	position = cell_px
	_rng = rng
	var sprite := Sprite2D.new()
	sprite.texture = sprite_tex
	sprite.centered = false
	sprite.material = unlit_material()  # [lane:combat] art round 7: wax shows Candle N8, never white
	add_child(sprite)
	_light = PointLight2D.new()
	_light.position = Vector2(8, 5)
	_light.color = Color(str(params.get("color", "#FFB54D")))
	_base_energy = float(params.get("energy", 1.0))
	_light.energy = _base_energy
	_flicker = float(params.get("flicker", 0.1))
	_hz = float(params.get("flicker_hz", 7.0))
	var radius: float = float(params.get("radius_px", 96.0))
	_light.texture = radial_texture(int(radius))
	_light.blend_mode = Light2D.BLEND_MODE_ADD
	_light.shadow_enabled = false
	_light.range_item_cull_mask = 1 | RoomLightingConfig.FLOOR_LIGHT_BIT  # [lane:combat] art round 7: candles also warm the floor
	add_child(_light)
	_phase = rng.randf_range(0.0, TAU) if rng != null else 0.0


static var _unlit: CanvasItemMaterial = null


## Art round 7 ([lane:combat]): the candle sprite's material: unshaded, so
## its own light never clips the wax to white and it shows its atlas
## colours (Candle N8 wax, Spark flame) exactly.
static func unlit_material() -> CanvasItemMaterial:
	if _unlit == null:
		_unlit = CanvasItemMaterial.new()
		_unlit.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _unlit


## A soft radial falloff texture of [param radius] pixels.
static func radial_texture(radius: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.35, Color(1, 1, 1, 0.55))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = radius * 2
	t.height = radius * 2
	return t


func _process(delta: float) -> void:
	if not flicker_enabled:
		_light.energy = _base_energy
		return
	_time += delta
	var wobble: float = sin(_time * _hz + _phase) * 0.6 + sin(_time * _hz * 2.3 + _phase * 1.7) * 0.4
	_light.energy = _base_energy * (1.0 + _flicker * wobble)
