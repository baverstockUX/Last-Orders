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
## Art round 4: act ("1".."3") -> solid layer gain for that act alone (an
## act not listed uses [member plane_gain]).
var plane_gain_by_act: Dictionary = {}
## Art round 4: act ("1".."3") -> the colours shown on screen, top row
## first, of the lit edge and the lip rows under it. Listed acts draw these
## rows unshaded, untouched by lights and the room tint ([method shown_edge_colours]),
## so neither a candle light nor a gain can push the edge past its listed
## step (art bible 4.6.8: Act 2 capped at T5, Act 3 at V5, 1 px of edge).
var edge_shown: Dictionary = {}
## Art round 5: act ("1".."3") -> how many of [member edge_shown]'s rows a
## one-way plank's lip shows (0 to 2; an act not listed shows none, so its
## plank keeps the lit lip of [member oneway_edge_px]). The shown rows are
## drawn unshaded, so a plank lip lands on screen at exactly the act's
## colours, like the solid floor's edge.
var oneway_shown_rows: Dictionary = {}
## Art round 5: false keeps every room light (candles, the hero's lantern)
## off the plank layer, so a candle standing on a plank cannot blow the
## plank's wood and lip out to near white. The room tint still applies.
var oneway_lit: bool = true
## Art round 8 ([lane:combat]): decor pixels (bottle racks, casks, props)
## at or over this luma show exactly as painted and take no light, so a
## candle cannot clip a pale highlight to #FFFFFF. Over 1: off.
var decor_keep_luma: float = 2.0
## Candle pool colour, radius, peak opacity and centre offset in the cell.
var pool_colour: Color = Color("#E07B23")
var pool_radius_px: int = 64
var pool_alpha: float = 0.4
var pool_offset_px: Vector2 = Vector2(8, 5)
## Act -> opacity multiplier for candle pools (cold acts keep them quieter).
var pool_act_scale: Dictionary = {}
## Act -> pool colour override (hex), for acts whose key light is not warm.
var pool_act_colours: Dictionary = {}
## Art round 4: a candle on the floor: its pool's scale (0.2 to 1) and how
## far its centre is raised, as a share of the scaled radius (0 to 1).
var floor_pool_scale: float = 1.0
var floor_pool_lift: float = 0.0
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
## Scorecard readability lift (lighting.backdrop, lighting.characters).
## Act -> brightness multiplier of the far and mid backdrop layers, on top of
## balance.rooms.parallax far_shade and mid_shade.
var far_gain: Dictionary = {}
var mid_gain: Dictionary = {}
## Act -> how far the room tint (ambience modulate) is lifted towards white.
var gloom_lift: Dictionary = {}
## Act -> the brightest luma (0 to 1, before the room tint) a far or mid
## backdrop pixel may keep (art bible 4.5 value cap; art round 2). Brighter
## pixels are scaled down to it, so the lift stays in the dark stripes.
var value_cap: Dictionary = {}
## Art round 3: true keeps the soft candle and hero lights off the backdrop
## in every act, so the wall is lit only by the stepped three-band pools
## (one round pool shape everywhere; a soft light on a pillar read as a
## searchlight cone).
var backdrop_unlit: bool = false
## Act -> energy of the character light, a [DirectionalLight2D] that lights
## only the hero and the enemies, so figures sit a clear value step above
## the lifted wall (art bible 4.5 figure and ground).
var character_energy: Dictionary = {}
var character_colour: Color = Color("#F4EDE1")
## Multiplier on the character light in boss rooms (the boss arena keeps its
## darker edges, art bible section 2).
var character_boss_scale: float = 1.0
## Art round 5: false keeps the room's own lights (candles, the hero's
## lantern) off the figures, which the character light alone then lights.
var figures_room_lit: bool = true
## Art round 6 ([lane:combat]): the brightest the hero may show on screen
## (Candle N8), the hero's top rim colour (Straw W6), and his steady light
## ([member hero_gain]). hero_cap off (characters.hero_cap false) leaves the
## hero lit by the room lights as before.
var hero_cap_on: bool = false
var hero_cap: Color = Color("#F4EDE1")
var hero_rim: Color = Color("#F2CF8C")
## How bright the capped hero is drawn: the room tint times this (the
## steady light he carries; the capped hero is drawn unshaded).
var hero_gain: float = 2.6
## Art round 7 ([lane:combat]): false draws the capped hero at his own art
## times [member hero_gain] in every channel alike, so his colours keep
## their hue (the tint-based gain turned the Steel tunic sky blue and the
## dark hair lavender); true keeps the round 6 room tint times gain.
var hero_gain_by_tint: bool = true
## Art round 7 ([lane:combat]): hero art pixels at or over this luma show as
## painted (the gain lifts only the darker steps); 2 (the default) lifts all.
var hero_keep_luma: float = 2.0
## Art round 6 ([lane:combat]): the solid floor layer's warm light. On, a
## light warms a floor pixel towards floor_warm (Hearthlight H4) in
## floor_warm_steps bands instead of adding its own colour (which lifted the
## lavender stones to pink), by at most floor_warm_mix, and leaves pixels
## brighter than floor_warm_luma (the moss lip and drips) unlit.
var floor_warm_on: bool = false
var floor_warm: Color = Color("#FFB54D")
var floor_warm_mix: float = 0.45
var floor_warm_steps: int = 3
var floor_warm_luma: float = 0.5
## Art round 7 ([lane:combat]): the most luma a warmed floor pixel may reach
## before the room tint (2: no cap), so a lit stone highlight or moss drip
## never climbs towards Spark; and the mix per act (an act missing uses
## floor_warm_mix; Act 2 keeps its cold key: 0).
var floor_warm_lit_max: float = 2.0
var floor_warm_mix_by_act: Dictionary = {}
## Art round 7 ([lane:combat]): false keeps the hero's lantern off the solid
## floor layer (the candles alone warm it), so his light never stacks on a
## candle's into near-Spark highlights or leaves a warm olive slab on the
## cold Act 2 floor. The floor then answers only lights carrying
## [constant FLOOR_LIGHT_BIT] (every candle).
var hero_lights_floor: bool = true
const FLOOR_LIGHT_BIT: int = 1 << 12
## The figure halo: a stepped dark pool on the wall right behind each
## figure (drawn under the tiles, over the candle pools), so the lit figure
## sits on its own patch of shadow (a value gap, art bible 4.5 "3:1 against
## the background directly behind them"). Alpha 0 turns it off.
var halo_colour: Color = Color("#0E0A12")
## Art round 9 ([lane:combat]): the halo colour per act where it differs
## from [member halo_colour] (act number as a string to colour), so the
## Act 2 halo is a cold shadow, not a warm Ink maroon on cold stone. An
## act's own halo colour is drawn unshaded, so it lands on that colour.
var halo_colour_by_act: Dictionary = {}
var halo_alpha: float = 0.0
var halo_radius_px: int = 40
var halo_bands: Array[float] = [0.55, 0.8, 1.0]
var halo_band_alpha: Array[float] = [1.0, 0.6, 0.3]
## Art round 7 ([lane:combat]): true draws the hero's halo over the candle
## pools (at their z, after them), so a candle behind him no longer lifts
## the wall he is seen against above a third of his rim's value.
var halo_hero_over_pools: bool = false
## The light mask bit (1 to 20) the character light and the figures share.
var character_layer: int = 10
## Debug (--readability-legacy): the pass before the scorecard lift, for
## before and after evidence on the same seed. Every lift reads as neutral.
var legacy: bool = false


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
	plane_gain_by_act = _dict(plane, "gain_by_act")
	edge_shown = _dict(plane, "edge_shown")
	oneway_shown_rows = _dict(plane, "oneway_shown_rows")
	oneway_lit = bool(plane.get("oneway_lit", true))
	decor_keep_luma = clampf(_num(plane, "decor_keep_luma", 2.0), 0.0, 2.0) if not bool(settings.get("readability_legacy", false)) else 2.0  # [lane:combat] art round 8
	var fw: Dictionary = _dict(plane, "floor_warm")  # [lane:combat] art round 6
	floor_warm_on = bool(fw.get("enabled", false)) and not bool(settings.get("readability_legacy", false))
	floor_warm = _colour(fw, "colour", floor_warm)
	floor_warm_mix = clampf(_num(fw, "mix", 0.45), 0.0, 1.0)
	floor_warm_steps = clampi(int(_num(fw, "steps", 3.0)), 1, 8)
	floor_warm_luma = clampf(_num(fw, "max_luma", 0.5), 0.0, 1.0)
	floor_warm_lit_max = clampf(_num(fw, "lit_max_luma", 2.0), 0.0, 2.0)  # [lane:combat] art round 7
	floor_warm_mix_by_act = _dict(fw, "mix_by_act")  # [lane:combat] art round 7
	hero_lights_floor = bool(fw.get("hero_lights_floor", true)) or bool(settings.get("readability_legacy", false))  # [lane:combat] art round 7
	var pool: Dictionary = _dict(block, "pool")
	pool_colour = _colour(pool, "colour", pool_colour)
	pool_radius_px = clampi(int(_num(pool, "radius_px", 64.0)), 8, 160)
	pool_alpha = clampf(_num(pool, "alpha", 0.4), 0.0, 1.0)
	pool_offset_px = _vec(pool, "offset_px", pool_offset_px)
	pool_act_scale = _dict(pool, "act_scale")
	pool_act_colours = _dict(pool, "act_colours")
	dither_px = clampi(int(_num(pool, "dither_px", 6.0)), 0, 32)
	floor_pool_scale = clampf(_num(pool, "floor_scale", 1.0), 0.2, 1.0)
	floor_pool_lift = clampf(_num(pool, "floor_lift", 0.0), 0.0, 1.0)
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
	legacy = bool(settings.get("readability_legacy", false))
	var bd: Dictionary = _dict(block, "backdrop")
	far_gain = _dict(bd, "far_gain")
	mid_gain = _dict(bd, "mid_gain")
	gloom_lift = _dict(bd, "gloom_lift")
	value_cap = _dict(bd, "value_cap")
	backdrop_unlit = bool(bd.get("unlit", false)) and not legacy
	var ch: Dictionary = _dict(block, "characters")
	character_energy = _dict(ch, "light_energy")
	character_colour = _colour(ch, "light_colour", character_colour)
	character_boss_scale = clampf(_num(ch, "boss_scale", 1.0), 0.0, 2.0)
	figures_room_lit = bool(ch.get("room_lights", true))
	hero_cap_on = bool(ch.get("hero_cap", false)) and not legacy  # [lane:combat] art round 6
	hero_cap = _colour(ch, "hero_cap_colour", hero_cap)
	hero_rim = _colour(ch, "hero_rim_colour", hero_rim)
	hero_gain = clampf(_num(ch, "hero_gain", 2.6), 0.5, 4.0)
	hero_gain_by_tint = bool(ch.get("hero_gain_by_tint", true))  # [lane:combat] art round 7
	hero_keep_luma = clampf(_num(ch, "hero_keep_luma", 2.0), 0.0, 2.0)  # [lane:combat] art round 7
	character_layer = clampi(int(_num(ch, "light_layer", 10.0)), 2, 20)
	var halo: Dictionary = _dict(ch, "halo")
	halo_colour = _colour(halo, "colour", halo_colour)
	halo_colour_by_act.clear()  # [lane:combat] art round 9
	var hc: Variant = halo.get("colour_by_act", {})
	if hc is Dictionary:
		for k: Variant in hc:
			halo_colour_by_act[str(k)] = Color.from_string(str(hc[k]), halo_colour)
	halo_alpha = clampf(_num(halo, "alpha", 0.0), 0.0, 1.0)
	halo_hero_over_pools = bool(halo.get("hero_over_pools", false))  # [lane:combat] art round 7
	halo_radius_px = clampi(int(_num(halo, "radius_px", 40.0)), 8, 128)
	var hb: Variant = halo.get("bands", null)
	var ha: Variant = halo.get("band_alpha", null)
	if hb is Array and ha is Array and (hb as Array).size() == (ha as Array).size() and not (hb as Array).is_empty():
		halo_bands.clear()
		halo_band_alpha.clear()
		for i: int in (hb as Array).size():
			halo_bands.append(clampf(float(hb[i]), 0.0, 1.0))
			halo_band_alpha.append(clampf(float(ha[i]), 0.0, 1.0))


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


## Art round 4: outer radii in pixels of a floor candle's pool bands (the
## radius times [member floor_pool_scale], whole pixels, so the blocks stay
## crisp), innermost first.
func floor_pool_band_radii() -> PackedInt32Array:
	return band_radii(int(roundf(float(pool_radius_px) * floor_pool_scale)), bands)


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


## Art round 4: the solid layer gain in [param act] (0.5 to 2).
func plane_gain_for(act: int) -> float:
	return clampf(_num(plane_gain_by_act, str(act), plane_gain), 0.5, 2.0)


## Art round 4: true when [param act] draws its edge as shown colours
## ([member edge_shown]).
func edge_is_shown(act: int) -> bool:
	return not legacy and shown_edge_rows(act) > 0


## Art round 4: how many rows (0 to 4) [param act]'s shown edge covers.
func shown_edge_rows(act: int) -> int:
	var raw: Variant = edge_shown.get(str(act), [])
	return mini((raw as Array).size(), 4) if raw is Array else 0


## Art round 5: how many shown rows (0 to the act's shown rows, at most 2)
## a plank lip in [param act] carries. 0 when the act's edge is not shown.
func shown_oneway_rows(act: int) -> int:
	if not edge_is_shown(act):
		return 0
	return clampi(int(_num(oneway_shown_rows, str(act), 0.0)), 0, mini(2, shown_edge_rows(act)))


## Art round 4: the colours of [param act]'s shown edge rows, top first.
## They are drawn unshaded (no light, no room tint), so they land on screen
## exactly as listed.
func shown_edge_colours(act: int) -> Array[Color]:
	var out: Array[Color] = []
	var raw: Variant = edge_shown.get(str(act), [])
	if not (raw is Array):
		return out
	for i: int in shown_edge_rows(act):
		out.append(Color.from_string(str((raw as Array)[i]), Color.BLACK))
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


## Brightness multiplier of the far backdrop layer in [param act] (0.5 to 3;
## 1 under [member legacy]).
func far_gain_for(act: int) -> float:
	return 1.0 if legacy else clampf(_num(far_gain, str(act), 1.0), 0.5, 3.0)


## Brightness multiplier of the mid backdrop layer in [param act].
func mid_gain_for(act: int) -> float:
	return 1.0 if legacy else clampf(_num(mid_gain, str(act), 1.0), 0.5, 3.0)


## The backdrop value cap in [param act] (luma 0.05 to 1; 1, no cap, when
## the act has none or under [member legacy]).
func value_cap_for(act: int) -> float:
	return 1.0 if legacy else clampf(_num(value_cap, str(act), 1.0), 0.05, 1.0)


## Share (0 to 0.8) by which the room tint is lifted towards white in [param act].
func gloom_lift_for(act: int) -> float:
	return 0.0 if legacy else clampf(_num(gloom_lift, str(act), 0.0), 0.0, 0.8)


## [param tint] (the act's ambience modulate) lifted by [method gloom_lift_for].
func lifted_tint(tint: Color, act: int) -> Color:
	var out: Color = tint.lerp(Color.WHITE, gloom_lift_for(act))
	out.a = 1.0
	return out


## Energy (0 to 2) of the character light in [param act]; [param boss]
## applies [member character_boss_scale]. 0 under [member legacy].
func character_energy_for(act: int, boss: bool = false) -> float:
	if legacy:
		return 0.0
	var e: float = clampf(_num(character_energy, str(act), 0.0), 0.0, 2.0)
	return e * character_boss_scale if boss else e


## Opacity of the figure halo (0 under [member legacy]).
func halo_alpha_for() -> float:
	return 0.0 if legacy else halo_alpha


## Art round 9 ([lane:combat]): the figure halo's colour in [param act].
func halo_colour_for(act: int) -> Color:
	return halo_colour_by_act.get(str(act), halo_colour)


## Outer radii in pixels of the figure halo's bands.
func halo_band_radii() -> PackedInt32Array:
	return band_radii(halo_radius_px, halo_bands)


## The light mask value of [member character_layer].
func character_mask() -> int:
	return 1 << (character_layer - 1)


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


## Art round 7 ([lane:combat]): the floor warm mix in [param act].
func floor_warm_mix_for(act: int) -> float:
	return clampf(float(floor_warm_mix_by_act.get(str(act), floor_warm_mix)), 0.0, 1.0)
