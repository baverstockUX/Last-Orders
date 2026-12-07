class_name RoomLightingConfig
extends RefCounted
## The room readability tuning (balance.rooms.lighting) parsed once, with a
## fallback for every key so a missing or partial block still builds a room.
## It owns the pure rules of the value hierarchy (art bible 4.5, 4.6): the
## back wall is darkest, the play plane one clear step brighter with a lit
## top edge, and warm stepped pools of light sit behind candles and the hero.
##
## [codeblock]
## var cfg := RoomLightingConfig.new(tuning.get("lighting", {}), settings)
## var radii: PackedInt32Array = cfg.pool_band_radii()
## sprite.modulate.a = cfg.pool_alpha * cfg.flicker_gain(time, phase)
## [/codeblock]

## Fallback edge colours per act: the brightest two steps of the act's ramp
## (Act 1 takes Straw from the master palette for a warmer lip).
const DEFAULT_EDGES: Dictionary = {
	"1": ["#F2CF8C", "#B8B254"],
	"2": ["#A6E0CC", "#4FA9A0"],
	"3": ["#F08CB4", "#C04F8A"],
}
const DEFAULT_BANDS: Array = [0.4, 0.7, 1.0]
const DEFAULT_BAND_ALPHA: Array = [1.0, 0.55, 0.25]
## Pool textures are painted in 2 x 2 blocks (art bible 6: ordered checker).
const BLOCK_PX: int = 2

## Brightness multiplier of the solid tile layer (1 leaves it untouched).
var plane_gain: float = 1.0
## Brightness multiplier of the one-way plank layer.
var oneway_gain: float = 1.0
## Height in pixels of the lit top edge on solid ground (0 to 2).
var edge_px: int = 2
## Height in pixels of the lit top edge on one-way planks (0 to 2).
var oneway_edge_px: int = 1
## Act ("1".."3") -> plank edge height for that act alone (0 leaves the
## plank's own painted lip showing). An act not listed uses
## [member oneway_edge_px].
var oneway_edge_px_by_act: Dictionary = {}
## Brightness multiplier of the lit edge, to hold its value under the gloom.
var edge_gain: float = 1.0
## Act ("1".."3") -> [top row colour, second row colour] as hex strings.
var edges: Dictionary = DEFAULT_EDGES
## Candle pool colour, radius, peak opacity and centre offset in the cell.
var pool_colour: Color = Color("#E07B23")
var pool_radius_px: int = 64
var pool_alpha: float = 0.4
var pool_offset_px: Vector2 = Vector2(8, 5)
## Act -> opacity multiplier for candle pools (cold acts keep them quieter).
var pool_act_scale: Dictionary = {}
## Act -> pool colour override (hex), for acts whose key light is not warm.
var pool_act_colours: Dictionary = {}
## Band outer radii as fractions of the radius, and each band's opacity share.
var bands: Array[float] = []
var band_alpha: Array[float] = []
## Width in pixels of the checker transition before each band's outer rim.
var dither_px: int = 6
## The hero pool (wall glow) and the hero's carried light.
var hero_colour: Color = Color("#FFB54D")
var hero_radius_px: int = 72
var hero_alpha: float = 0.3
var hero_offset_px: Vector2 = Vector2(0, -24)
var hero_light_energy: float = 0.5
var hero_group: StringName = &"player"
## Slow flicker of the pools: share of opacity, speed and number of steps.
var flicker_amount: float = 0.0
var flicker_hz: float = 1.5
var flicker_steps: int = 3
## Atmosphere: warm motes per pool, drips and cobwebs per 640 px, per act.
var motes_per_pool: int = 0
var mote_colour: Color = Color("#F2CF8C")
var drips_per_screen: Dictionary = {}
var drip_colours: Dictionary = {}
var drip_period_s: float = 3.5
var drip_gravity: float = 420.0
var cobwebs_per_screen: Dictionary = {}
var cobweb_alpha: float = 0.5
## Reduce flashing holds every light steady; Reduce motion drops motes and drips.
var reduce_flashing: bool = false
var reduce_motion: bool = false


## [param block]: balance.rooms.lighting (may be empty or partial).
## [param settings]: the effective settings ("reduce_flashing",
## "photosensitivity", "reduce_motion").
func _init(block: Dictionary = {}, settings: Dictionary = {}) -> void:
	var plane: Dictionary = _dict(block, "plane")
	plane_gain = clampf(_num(plane, "gain", 1.0), 0.5, 2.0)
	oneway_gain = clampf(_num(plane, "oneway_gain", 1.0), 0.5, 2.0)
	edge_px = clampi(int(_num(plane, "edge_px", 2.0)), 0, 2)
	oneway_edge_px = clampi(int(_num(plane, "oneway_edge_px", 1.0)), 0, 2)
	oneway_edge_px_by_act = _dict(plane, "oneway_edge_px_by_act")
	edge_gain = clampf(_num(plane, "edge_gain", 1.0), 0.5, 3.0)
	var e: Dictionary = _dict(plane, "edges")
	edges = e if not e.is_empty() else DEFAULT_EDGES
	var pool: Dictionary = _dict(block, "pool")
	pool_colour = _colour(pool, "colour", pool_colour)
	pool_radius_px = clampi(int(_num(pool, "radius_px", 64.0)), 8, 160)
	pool_alpha = clampf(_num(pool, "alpha", 0.4), 0.0, 1.0)
	pool_offset_px = _vec(pool, "offset_px", pool_offset_px)
	pool_act_scale = _dict(pool, "act_scale")
	pool_act_colours = _dict(pool, "act_colours")
	dither_px = clampi(int(_num(pool, "dither_px", 6.0)), 0, 32)
	_read_bands(pool)
	var hero: Dictionary = _dict(block, "hero")
	hero_colour = _colour(hero, "colour", hero_colour)
	hero_radius_px = clampi(int(_num(hero, "radius_px", 72.0)), 8, 160)
	hero_alpha = clampf(_num(hero, "alpha", 0.3), 0.0, 1.0)
	hero_offset_px = _vec(hero, "offset_px", hero_offset_px)
	hero_light_energy = clampf(_num(hero, "light_energy", 0.5), 0.0, 4.0)
	hero_group = StringName(str(hero.get("group", "player")))
	var flicker: Dictionary = _dict(block, "flicker")
	flicker_amount = clampf(_num(flicker, "amount", 0.0), 0.0, 0.5)
	flicker_hz = clampf(_num(flicker, "hz", 1.5), 0.0, 6.0)
	flicker_steps = clampi(int(_num(flicker, "steps", 3.0)), 1, 8)
	var atmos: Dictionary = _dict(block, "atmosphere")
	motes_per_pool = clampi(int(_num(atmos, "motes_per_pool", 0.0)), 0, 12)
	mote_colour = _colour(atmos, "mote_colour", mote_colour)
	drips_per_screen = _dict(atmos, "drips_per_screen")
	drip_colours = _dict(atmos, "drip_colours")
	drip_period_s = maxf(_num(atmos, "drip_period_s", 3.5), 0.5)
	drip_gravity = maxf(_num(atmos, "drip_gravity", 420.0), 10.0)
	cobwebs_per_screen = _dict(atmos, "cobwebs_per_screen")
	cobweb_alpha = clampf(_num(atmos, "cobweb_alpha", 0.5), 0.0, 1.0)
	reduce_flashing = bool(settings.get("reduce_flashing", false)) or bool(settings.get("photosensitivity", false))
	reduce_motion = bool(settings.get("reduce_motion", false))


## True when lights may flicker (off under Reduce flashing, or when the
## tuning asks for none).
func flicker_enabled() -> bool:
	return not reduce_flashing and flicker_amount > 0.0 and flicker_hz > 0.0


## The opacity multiplier of a pool at [param time_s] for a pool whose
## flicker starts at [param phase]: 1 when flicker is off, otherwise 1 plus or
## minus [member flicker_amount] in [member flicker_steps] hard steps (a slow
## stepped breath, never a smooth fade).
func flicker_gain(time_s: float, phase: float) -> float:
	if not flicker_enabled():
		return 1.0
	var w: float = time_s * flicker_hz * TAU
	var wobble: float = sin(w + phase) * 0.6 + sin(w * 2.3 + phase * 1.7) * 0.4
	var stepped: float = roundf(wobble * flicker_steps) / float(flicker_steps)
	return 1.0 + flicker_amount * clampf(stepped, -1.0, 1.0)


## Outer radii in pixels of the candle pool's bands, innermost first.
func pool_band_radii() -> PackedInt32Array:
	return band_radii(pool_radius_px, bands)


## Outer radii in pixels of the hero pool's bands, innermost first.
func hero_band_radii() -> PackedInt32Array:
	return band_radii(hero_radius_px, bands)


## Outer radii for [param fractions] of [param radius_px], snapped to whole
## 2 px blocks, strictly increasing, the last one equal to the (snapped)
## radius. Fractions out of order or out of range are clamped into order.
static func band_radii(radius_px: int, fractions: Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	var full: int = maxi(snap_block(radius_px), BLOCK_PX)
	var last: int = 0
	for i: int in fractions.size():
		var f: float = clampf(float(fractions[i]), 0.0, 1.0)
		var r: int = snap_block(int(roundf(full * f)))
		r = clampi(maxi(r, last + BLOCK_PX), BLOCK_PX, full)
		if r <= last:
			break
		out.append(r)
		last = r
	if out.is_empty() or out[out.size() - 1] != full:
		if not out.is_empty() and out.size() == fractions.size():
			out[out.size() - 1] = full
		else:
			out.append(full)
	return out


## [param px] rounded down to a whole number of 2 px blocks.
static func snap_block(px: int) -> int:
	return (px / BLOCK_PX) * BLOCK_PX


## Opacity of candle pools in [param act] (base opacity times the act scale).
func pool_alpha_for(act: int) -> float:
	return clampf(pool_alpha * _num(pool_act_scale, str(act), 1.0), 0.0, 1.0)


## Colour of candle pools in [param act] (the act's override, else the base).
func pool_colour_for(act: int) -> Color:
	return _colour(pool_act_colours, str(act), pool_colour)


## Height in pixels (0 to 2) of the lit edge drawn over one-way planks in
## [param act]: its own entry in [member oneway_edge_px_by_act], else
## [member oneway_edge_px].
func oneway_edge_px_for(act: int) -> int:
	return clampi(int(_num(oneway_edge_px_by_act, str(act), float(oneway_edge_px))), 0, 2)


## The two lit edge colours for [param act], brightest (top row) first, with
## [member edge_gain] applied. Falls back to the act's defaults.
func edge_colours(act: int) -> Array[Color]:
	var raw: Variant = edges.get(str(act), DEFAULT_EDGES.get(str(act), DEFAULT_EDGES["1"]))
	var pair: Array = raw if raw is Array and (raw as Array).size() >= 2 else DEFAULT_EDGES.get(str(act), DEFAULT_EDGES["1"])
	var out: Array[Color] = []
	for i: int in 2:
		var c: Color = Color.from_string(str(pair[i]), Color(str(DEFAULT_EDGES["1"][i])))
		out.append(Color(c.r * edge_gain, c.g * edge_gain, c.b * edge_gain, 1.0))
	return out


## The value hierarchy for [param act] before the room tint (which scales all
## three alike): {"wall", "face", "edge"} colours. The wall is the brightest
## tone a backdrop may use (Dusk, art bible 4.5) under [param wall_shade]
## (balance.rooms.parallax.mid_shade); the face is the platform surface brick
## under [member plane_gain]; the edge is the dimmer of the two lit rows.
func plane_tones(act: int, ramp_id: String, wall_shade: float) -> Dictionary:
	var wall: Color = RoomPalette.DUSK * clampf(wall_shade, 0.0, 1.0)
	var face: Color = RoomPalette.surface_face(ramp_id) * plane_gain
	return {"wall": wall, "face": face, "edge": edge_colours(act)[1]}


## Drips per 640 px of room width in [param act].
func drips_for(act: int) -> int:
	return maxi(int(_num(drips_per_screen, str(act), 0.0)), 0)


## Corner cobwebs per 640 px of room width in [param act].
func cobwebs_for(act: int) -> int:
	return maxi(int(_num(cobwebs_per_screen, str(act), 0.0)), 0)


## Drip colour in [param act] (Pewter when the tuning names none).
func drip_colour(act: int) -> Color:
	return _colour(drip_colours, str(act), RoomPalette.PEWTER)


func _read_bands(pool: Dictionary) -> void:
	var b: Variant = pool.get("bands", DEFAULT_BANDS)
	var a: Variant = pool.get("band_alpha", DEFAULT_BAND_ALPHA)
	var fr: Array = b if b is Array and not (b as Array).is_empty() else DEFAULT_BANDS
	var al: Array = a if a is Array else []
	if al.size() < fr.size():
		fr = DEFAULT_BANDS
		al = DEFAULT_BAND_ALPHA
	bands.clear()
	band_alpha.clear()
	for i: int in fr.size():
		bands.append(clampf(float(fr[i]), 0.0, 1.0))
		band_alpha.append(clampf(float(al[i]), 0.0, 1.0))


static func _dict(d: Dictionary, key: String) -> Dictionary:
	var v: Variant = d.get(key, {})
	return v if v is Dictionary else {}


static func _num(d: Dictionary, key: String, fallback: float) -> float:
	var v: Variant = d.get(key, fallback)
	return float(v) if v is float or v is int else fallback


static func _colour(d: Dictionary, key: String, fallback: Color) -> Color:
	var v: Variant = d.get(key, null)
	return Color.from_string(v, fallback) if v is String else fallback


static func _vec(d: Dictionary, key: String, fallback: Vector2) -> Vector2:
	var v: Variant = d.get(key, null)
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return fallback
