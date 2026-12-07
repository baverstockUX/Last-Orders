class_name EventPlateGrade
extends RefCounted
## The draw-time regrade of an event's painted plate (owner playtest
## 2026-12-07: the plates read dark and muddy on the parchment). A levels
## lift done in a canvas_item shader on the plate's TextureRect: a black
## point and a white point stretch the range, a gamma above 1 opens the
## mid-tones, and a slight warm tint keeps the lantern mood. The PNG files
## are not touched. Data: balance.ui.events.plate_grade
## ({"enabled", "default": {"black", "white", "gamma", "tint": [r, g, b]},
## "per_event": {"<event id>": {any of the same keys}}}).
## [codeblock]
## var g: Dictionary = EventPlateGrade.resolve(cfg.get("plate_grade", {}), "a1_strongbox")
## if not EventPlateGrade.is_identity(g):
##     rect.material = EventPlateGrade.material(g)
## [/codeblock]

const SHADER_PATH: String = "res://src/run/events/canvas_event_plate_grade.gdshader"
## A grade that changes nothing (what a missing or broken config falls back to).
const IDENTITY: Dictionary = {"black": 0.0, "white": 1.0, "gamma": 1.0, "tint": [1.0, 1.0, 1.0]}
## Limits a config value is clamped to, so a typo cannot blank a plate.
const BLACK_MAX: float = 0.4
const WHITE_MIN: float = 0.6
const GAMMA_RANGE := Vector2(0.5, 2.5)
const TINT_RANGE := Vector2(0.5, 1.5)


## The grade of [param event_id] from [param cfg] (ui.events.plate_grade):
## the "default" block over [constant IDENTITY], then the event's own block
## under "per_event" key by key; every value clamped to a safe range.
## "enabled": false, or a config that is not a Dictionary, gives
## [constant IDENTITY].
static func resolve(cfg: Variant, event_id: String) -> Dictionary:
	var out: Dictionary = IDENTITY.duplicate(true)
	if not (cfg is Dictionary) or not bool((cfg as Dictionary).get("enabled", true)):
		return out
	var d: Dictionary = cfg
	_merge(out, d.get("default", {}))
	var per: Variant = d.get("per_event", {})
	if per is Dictionary:
		_merge(out, (per as Dictionary).get(event_id, {}))
	return out


static func _merge(out: Dictionary, src: Variant) -> void:
	if not (src is Dictionary):
		return
	var s: Dictionary = src
	if _is_number(s.get("black")):
		out["black"] = clampf(float(s["black"]), 0.0, BLACK_MAX)
	if _is_number(s.get("white")):
		out["white"] = clampf(float(s["white"]), WHITE_MIN, 1.0)
	if _is_number(s.get("gamma")):
		out["gamma"] = clampf(float(s["gamma"]), GAMMA_RANGE.x, GAMMA_RANGE.y)
	var t: Variant = s.get("tint")
	if t is Array and (t as Array).size() == 3:
		var tint: Array = []
		for c: Variant in t:
			if not _is_number(c):
				return
			tint.append(clampf(float(c), TINT_RANGE.x, TINT_RANGE.y))
		out["tint"] = tint


static func _is_number(v: Variant) -> bool:
	return v is float or v is int


## True when [param grade] leaves the picture as painted (no material needed).
static func is_identity(grade: Dictionary) -> bool:
	var t: Array = grade.get("tint", [1.0, 1.0, 1.0])
	return is_zero_approx(float(grade.get("black", 0.0))) and is_equal_approx(float(grade.get("white", 1.0)), 1.0) \
		and is_equal_approx(float(grade.get("gamma", 1.0)), 1.0) \
		and is_equal_approx(float(t[0]), 1.0) and is_equal_approx(float(t[1]), 1.0) and is_equal_approx(float(t[2]), 1.0)


## What the shader does to one colour, for tests and tools: levels, gamma,
## then the tint, clamped to 0..1.
static func apply(colour: Color, grade: Dictionary) -> Color:
	var black: float = float(grade.get("black", 0.0))
	var white: float = float(grade.get("white", 1.0))
	var inv_gamma: float = 1.0 / maxf(float(grade.get("gamma", 1.0)), 0.01)
	var t: Array = grade.get("tint", [1.0, 1.0, 1.0])
	var out := Color(colour)
	for i: int in 3:
		var v: float = clampf((colour[i] - black) / maxf(white - black, 0.001), 0.0, 1.0)
		out[i] = clampf(pow(v, inv_gamma) * float(t[i]), 0.0, 1.0)
	return out


## A ShaderMaterial carrying [param grade] (Compatibility renderer and web:
## one texture read, a pow and a multiply per fragment).
static func material(grade: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADER_PATH) as Shader
	var t: Array = grade.get("tint", [1.0, 1.0, 1.0])
	m.set_shader_parameter(&"black_point", float(grade.get("black", 0.0)))
	m.set_shader_parameter(&"white_point", float(grade.get("white", 1.0)))
	m.set_shader_parameter(&"gamma", float(grade.get("gamma", 1.0)))
	m.set_shader_parameter(&"tint", Vector3(float(t[0]), float(t[1]), float(t[2])))
	return m
