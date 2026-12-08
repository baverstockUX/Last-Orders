class_name PaintedFx
extends RefCounted
## The painted combat effects' data (polish plan item 6.5): which sprite
## sheet replaces which code-drawn spark, dust or puff of [CombatFx], and the
## frame maths. Pure helpers over [code]balance.combat.fx[/code]:
## [code]style[/code] is "painted" or "code" and [code]painted[/code] holds
## the sheets (horizontal strips in assets/art/vfx/, built by
## assets/art/_wip/polish_b/vfx/build_vfx.py) and the maps onto them.
##
## Usage:
## [codeblock]
## var painted: Dictionary = PaintedFx.block(fx_cfg)
## var spec: Dictionary = PaintedFx.sheet(painted, PaintedFx.puff_sheet(painted, CombatPalette.FLAME))
## var frame: int = PaintedFx.frame_at(t, float(spec["frame_s"]), int(spec["frames"]))
## [/codeblock]

const STYLE_PAINTED: String = "painted"
const STYLE_CODE: String = "code"
## Debug builds: --fx-style=code|painted overrides balance.combat.fx.style.
const ARG_PREFIX: String = "--fx-style="

static var _textures: Dictionary = {}
static var _debug_read: bool = false
static var _debug_style: String = ""


## The effect style of [param fx_cfg] (balance.combat.fx): "painted" only
## when the data says so, "code" otherwise (so a missing block changes
## nothing). [param override] wins when it names a style.
static func style(fx_cfg: Dictionary, override: String = "") -> String:
	if override == STYLE_PAINTED or override == STYLE_CODE:
		return override
	return STYLE_PAINTED if str(fx_cfg.get("style", STYLE_CODE)) == STYLE_PAINTED else STYLE_CODE


## The painted block of [param fx_cfg], or empty when the style is "code".
static func block(fx_cfg: Dictionary, override: String = "") -> Dictionary:
	if style(fx_cfg, override) != STYLE_PAINTED:
		return {}
	var v: Variant = fx_cfg.get("painted", {})
	return v if v is Dictionary else {}


## The --fx-style debug override ("" for none, and always in release builds).
static func debug_style() -> String:
	if not _debug_read:
		_debug_read = true
		if OS.is_debug_build():
			for a: String in OS.get_cmdline_user_args():
				if a.begins_with(ARG_PREFIX):
					_debug_style = a.trim_prefix(ARG_PREFIX)
	return _debug_style


## Sheet [param id]'s spec in [param painted] ({"file", "frames", "frame_s",
## "anchor", "origin_px", "overlay", ...}), or empty.
static func sheet(painted: Dictionary, id: String) -> Dictionary:
	var sheets: Variant = painted.get("sheets", {})
	if id == "" or not (sheets is Dictionary):
		return {}
	var v: Variant = (sheets as Dictionary).get(id, {})
	return v if v is Dictionary else {}


## The sheet id for a hit spark ([param buffed]: the Frost-buffed blow).
static func spark_sheet(painted: Dictionary, buffed: bool) -> String:
	return _mapped(painted, "sparks", "buffed" if buffed else "default")


## How many loose particles fly with a painted spark ([param code_count] is
## what the code style throws; the sheet already carries its own shards).
static func spark_particles(painted: Dictionary, code_count: int) -> int:
	return clampi(int(painted.get("spark_particles", code_count)), 0, code_count)


## The sheet id for ground dust of [param kind] ("land", "kick" or "step").
static func dust_sheet(painted: Dictionary, kind: String) -> String:
	return _mapped(painted, "dust", kind)


## True when a running footfall also kicks up a step-dust roll
## (painted.run_dust; off by default, and always off in the code style,
## whose block is empty).
static func run_dust(painted: Dictionary) -> bool:
	return bool(painted.get("run_dust", false)) and dust_sheet(painted, "step") != ""


## The sheet id that replaces a puff of [param colour] (alpha ignored): the
## entry of painted.puffs whose [CombatPalette] colour it is, or "".
static func puff_sheet(painted: Dictionary, colour: Color) -> String:
	var puffs: Variant = painted.get("puffs", {})
	if not (puffs is Dictionary):
		return ""
	var want := Color(colour.r, colour.g, colour.b, 1.0)
	for name: Variant in (puffs as Dictionary).keys():
		var c: Variant = palette_colour(str(name))
		if c is Color and (c as Color).is_equal_approx(want):
			return str(puffs[name])
	return ""


## The [CombatPalette] colour called [param name] ("FLAME"), or null.
static func palette_colour(name: String) -> Variant:
	var consts: Dictionary = (CombatPalette as Script).get_script_constant_map()
	var v: Variant = consts.get(name, null)
	return v if v is Color else null


## The strip frame [param t] seconds in at [param frame_s] a frame, starting
## from frame [param first] and held on the last.
static func frame_at(t: float, frame_s: float, frames: int, first: int = 0) -> int:
	return clampi(first + int(floorf(maxf(t, 0.0) / maxf(frame_s, 0.01))), 0, maxi(frames - 1, 0))


## Seconds a sheet of [param frames] cells lasts at [param frame_s] each.
static func life(frames: int, frame_s: float) -> float:
	return maxf(frame_s, 0.01) * maxi(frames, 1)


## The point of a [param cell]-sized frame that sits on the effect's
## position: spec origin_px when given, else the cell's centre, or its
## bottom centre for anchor "bottom". Whole pixels.
static func origin(spec: Dictionary, cell: Vector2) -> Vector2:
	var o: Variant = spec.get("origin_px", null)
	if o is Array and (o as Array).size() >= 2:
		return Vector2(float(o[0]), float(o[1]))
	if str(spec.get("anchor", "centre")) == "bottom":
		return Vector2(floorf(cell.x * 0.5), cell.y)
	return (cell * 0.5).floor()


## Path of the strip of [param spec] in [param painted].
static func path(painted: Dictionary, spec: Dictionary) -> String:
	return str(painted.get("dir", "")) + str(spec.get("file", ""))


## The strip texture of [param spec] (cached), or null when it is missing.
static func texture(painted: Dictionary, spec: Dictionary) -> Texture2D:
	var p: String = path(painted, spec)
	if _textures.has(p):
		return _textures[p]
	var tex: Texture2D = load(p) as Texture2D if ResourceLoader.exists(p) else null
	_textures[p] = tex
	return tex


static func _mapped(painted: Dictionary, map_key: String, key: String) -> String:
	var m: Variant = painted.get(map_key, {})
	return str((m as Dictionary).get(key, "")) if m is Dictionary else ""
