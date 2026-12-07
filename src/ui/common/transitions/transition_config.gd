class_name TransitionConfig
extends RefCounted
## Which transition a scene change gets, read from balance.ui.transitions
## (data/balance/ui.json). Pure lookups, no nodes: the SceneRouter asks it for
## a style id by destination (and optionally source) and for that style's
## numbers and colours.
##
## The data block:
## [codeblock]
## "transitions": {
##   "frame_s": 0.04, "default_style": "fade",
##   "routes": [{"to": ["run_map"], "from": ["combat_room"], "style": "stairs"}],
##   "styles": {"stairs": {"shape": "stairs", "out_s": 0.32, "in_s": 0.32}}
## }
## [/codeblock]
## The first route whose [code]to[/code] lists the destination (and whose
## [code]from[/code], when present, lists the source) wins. Anything unlisted,
## misspelt or missing falls back to the plain fade, and so does every style
## when Reduce motion is on.
##
## Usage:
## [codeblock]
## var cfg := TransitionConfig.new(db.balance_value("ui", "transitions", {}))
## var style: StringName = cfg.resolve(&"boss_room", &"run_map", reduce_motion, reduce_flashing)
## var out_s: float = cfg.out_s(style, SceneRouter.fade_s)
## [/codeblock]

## The plain fade every fallback ends at. It needs no entry in the data.
const FADE: StringName = &"fade"
## Prefix of the sound cue fired for a style ([method cue_id]).
const CUE_PREFIX: String = "transition_"
## Colour name for pure black (the fade's colour before the palette existed).
const BLACK_NAME: String = "BLACK"

const _PALETTE_SCRIPT: Script = preload("res://src/ui/common/ui_palette.gd")

var _data: Dictionary = {}


func _init(data: Variant = null) -> void:
	if data is Dictionary:
		_data = data


## The style id configured for a change to [param to] from [param from],
## before any accessibility gating: the first matching route's style, else
## [code]default_style[/code], else [constant FADE]. A style that is not
## defined under [code]styles[/code] also becomes [constant FADE].
func style_for(to: StringName, from: StringName = &"") -> StringName:
	var routes: Variant = _data.get("routes", [])
	if routes is Array:
		for route: Variant in routes:
			if route is Dictionary and _matches(route, to, from):
				return _known(StringName(str((route as Dictionary).get("style", ""))))
	return _known(StringName(str(_data.get("default_style", FADE))))


## The style to play for [param to] from [param from] with the player's
## settings: [constant FADE] whenever [param reduce_motion] is on; with
## [param reduce_flashing] on, a style that names a
## [code]reduce_flashing_style[/code] swaps to it.
func resolve(to: StringName, from: StringName, reduce_motion: bool, reduce_flashing: bool) -> StringName:
	return gate(style_for(to, from), reduce_motion, reduce_flashing)


## [param style_id] after the accessibility settings (see [method resolve]).
func gate(style_id: StringName, reduce_motion: bool, reduce_flashing: bool) -> StringName:
	if reduce_motion:
		return FADE
	var id: StringName = _known(style_id)
	if reduce_flashing:
		var calm: Variant = style(id).get("reduce_flashing_style")
		if calm != null:
			return _known(StringName(str(calm)))
	return id


## The data of style [param id] ({} for the built-in fade or an unknown id).
func style(id: StringName) -> Dictionary:
	var styles: Variant = _data.get("styles", {})
	if styles is Dictionary and (styles as Dictionary).get(String(id)) is Dictionary:
		return (styles as Dictionary)[String(id)]
	return {}


## True when [param id] is the fade or is defined in the data.
func has_style(id: StringName) -> bool:
	return id == FADE or not style(id).is_empty()


## The geometry of style [param id] (a [TransitionMasks] shape); the fade's
## when the style does not say.
func shape(id: StringName) -> StringName:
	var s: StringName = StringName(str(style(id).get("shape", TransitionMasks.SHAPE_FADE)))
	if s == TransitionMasks.SHAPE_FADE or TransitionMasks.MASK_SHAPES.has(s):
		return s
	return TransitionMasks.SHAPE_FADE


## Seconds the way out takes for [param id]. A style without its own
## [code]out_s[/code] uses [param fade_s] (the router's fade), and a
## [param fade_s] of 0 or less makes every style instant (benches and tests
## turn transitions off that way).
func out_s(id: StringName, fade_s: float) -> float:
	return _duration(id, "out_s", fade_s)


## Seconds the way in takes for [param id]; see [method out_s].
func in_s(id: StringName, fade_s: float) -> float:
	return _duration(id, "in_s", fade_s)


## Seconds [param id] stays fully covered before the scenes swap (a heavy
## door settling); 0 when [param fade_s] turns transitions off.
func hold_s(id: StringName, fade_s: float) -> float:
	if fade_s <= 0.0:
		return 0.0
	return maxf(0.0, float(style(id).get("hold_s", 0.0)))


## Seconds per motion step ([code]frame_s[/code]); 0 means unstepped.
func frame_s() -> float:
	return maxf(0.0, float(_data.get("frame_s", 0.0)))


## How many steps a half of [param duration_s] moves in.
func steps(duration_s: float) -> int:
	return TransitionMasks.steps_for(duration_s, frame_s())


## True when style [param id] moves in steps: every mask does, a colour fade
## only when it sets [code]stepped[/code] (the plain fade stays smooth).
func stepped(id: StringName) -> bool:
	if shape(id) != TransitionMasks.SHAPE_FADE:
		return true
	return bool(style(id).get("stepped", false))


## The colour style [param id] names under [param key] ("cover", "trim" or
## "accent"), or [param fallback]. Colours are UiPalette constant names
## ("INK", "HEARTH_3"), or "BLACK".
func colour(id: StringName, key: String, fallback: Color) -> Color:
	return palette_colour(str(style(id).get(key, "")), fallback)


## The sound cue for style [param id]: "transition_" plus the id.
static func cue_id(id: StringName) -> StringName:
	return StringName(CUE_PREFIX + String(id))


## The UiPalette colour called [param name] (or black for "BLACK");
## [param fallback] when there is none.
static func palette_colour(name: String, fallback: Color) -> Color:
	if name == BLACK_NAME:
		return Color.BLACK
	var constants: Dictionary = _PALETTE_SCRIPT.get_script_constant_map()
	if constants.get(name) is Color:
		return constants[name]
	return fallback


func _known(id: StringName) -> StringName:
	return id if has_style(id) else FADE


func _duration(id: StringName, key: String, fade_s: float) -> float:
	if fade_s <= 0.0:
		return 0.0
	var v: Variant = style(id).get(key)
	if v is float or v is int:
		return maxf(0.0, float(v))
	return fade_s


static func _matches(route: Dictionary, to: StringName, from: StringName) -> bool:
	if not _lists(route.get("to"), to):
		return false
	return not route.has("from") or _lists(route["from"], from)


static func _lists(ids: Variant, id: StringName) -> bool:
	if ids is Array:
		for entry: Variant in ids:
			if str(entry) == String(id):
				return true
		return false
	return ids != null and str(ids) == String(id)
