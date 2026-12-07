class_name TitleCellarLayer
extends Node2D
## The close detail of the threat under the title's tavern, drawn over the
## painting on its own 640 x 360 grid: the bulkhead doors beside the
## outbuilding with a sickly light breathing through their seam (they
## strain a pixel now and then), eyes that open in the dark behind the
## cellar windows' bars and in the gap of the left door's broken planks and
## glance about (their pupils move; the pair stays put), rats
## along the wall, the doors jolting with dust and a swinging lantern, and
## on a lightning flash the doors ajar with something looking out.
## [TitleThreat] decides what and when; [TitleCellarArt] holds the pixels;
## this node bakes them into textures once and redraws only when the
## picture changes. Hard pixels, whole-pixel motion, stepped time.
## [TitleUnderglowLayer], under it, draws the cellar windows, their light
## and the large pieces from the same [member threat]; this node draws
## their ironwork last, so the eyes are behind bars.
##
## Debug builds take
## [code]--title-threat=<calm|build|glow|eyes|rats|tendrils|window|jolt|big|peek|shadow>[/code]
## after [code]--[/code] to play a beat about a second in (or at
## [code]--title-threat-at=<seconds>[/code]), and
## [code]--title-threat-hold[/code] to freeze on its key pose (evidence).
## [codeblock]
## cellar.configure(cfg.get("threat", {}), reduced_motion, flashes_allowed, rng, art_texture)
## cellar.beat_event.connect(_on_threat_event)
## [/codeblock]

## A [TitleThreat] event happened (&"thud", &"growl", &"rats", &"strike",
## &"slam", &"eyes"): the title answers with sound, lightning and the
## windows' reaction.
signal beat_event(event: StringName)

## Where each piece sits on the art (px).
const HATCH_AT := Vector2(404, 261)
const LEAF_LEFT_AT := Vector2(408, 265)
const LEAF_RIGHT_AT := Vector2(423, 265)
const PEEK_LEFT_AT := Vector2(408, 265)
const PEEK_RIGHT_AT := Vector2(430, 265)
const LURKER_AT := Vector2(415, 265)
const CLAWS_LEFT_AT := Vector2(412, 281)
const CLAWS_RIGHT_AT := Vector2(427, 273)
const CHEEK_AT := Vector2(398, 263)
## Where eyes can open: behind the cellar windows' bars and in the gap of
## the left door's broken planks. Nowhere else.
const EYE_SPOTS: Array[Vector2] = TitleUnderglowArt.EYE_SPOTS
## The ironwork of the three cellar windows, in the order of
## [constant TitleUnderglowArt.GRILLES_AT].
const BARS: Array[PackedStringArray] = [
	TitleUnderglowArt.GRILLE_A_BARS, TitleUnderglowArt.GRILLE_B_BARS, TitleUnderglowArt.GRILLE_C_BARS,
]
## The painted lantern (it swings after a jolt).
const LANTERN := Rect2(445, 261, 16, 20)
## The barrel the rats run behind: nothing of a rat is drawn left of this x.
const RAT_HIDE_X: float = 367.0
## Dust shaken off the doors: start x, y and drift x, y in px per second.
const DUST: Array[Vector4] = [
	Vector4(409, 264, -5, 12), Vector4(415, 263, -2, 16), Vector4(421, 264, 1, 10), Vector4(427, 263, 3, 15),
	Vector4(433, 264, 6, 11), Vector4(437, 265, 8, 14), Vector4(423, 266, 0, 20),
]

## The beats.
var threat: TitleThreat

var _art: Texture2D
var _tex: Dictionary = {}
var _signature: String = ""
var _debug_beat: StringName = &""
var _debug_hold: bool = false
var _debug_wait: float = -1.0


## Sets up the threat from balance.ui.title.threat [param cfg] with reduced
## motion [param reduced], whether lightning may flash [param flashes], a
## cosmetic [param rng] and the title art [param art] (for the lantern).
func configure(cfg: Dictionary, reduced: bool, flashes: bool, rng: RandomNumberGenerator, art: Texture2D) -> void:
	_art = art
	if threat == null:
		threat = TitleThreat.new(rng)
	threat.eye_spots = EYE_SPOTS.size()
	threat.configure(cfg, reduced, flashes)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_signature = ""
	queue_redraw()


## Reduced motion or Reduce flashing changed in Settings.
func set_flags(reduced: bool, flashes: bool) -> void:
	if threat != null and (threat.reduced != reduced or threat.flashes != flashes):
		threat.configure({}, reduced, flashes)


## Lightning struck over the title.
func on_lightning() -> void:
	if threat != null:
		threat.on_lightning()


func _ready() -> void:
	if not OS.is_debug_build():
		return
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--title-threat="):
			_debug_beat = StringName(a.trim_prefix("--title-threat="))
			_debug_wait = maxf(_debug_wait, 1.0)
		elif a.begins_with("--title-threat-at="):
			_debug_wait = maxf(a.trim_prefix("--title-threat-at=").to_float(), 0.0)
		elif a == "--title-threat-hold":
			_debug_hold = true


func _process(delta: float) -> void:
	if threat == null:
		return
	if _debug_wait >= 0.0:
		_debug_wait -= delta
		if _debug_wait < 0.0:
			threat.force(_debug_beat, _debug_hold)
			if _debug_beat == &"big":
				beat_event.emit(TitleThreat.EV_BIG)
			if _debug_beat == &"big" or _debug_beat == &"jolt":
				beat_event.emit(TitleThreat.EV_THUD)
	threat.step(delta)
	for e: StringName in threat.events:
		beat_event.emit(e)
	var sig: String = _state_signature()
	if sig != _signature:
		_signature = sig
		queue_redraw()


# Everything the picture depends on, so a still picture is not redrawn.
func _state_signature() -> String:
	var eyes: String = ""
	for i: int in EYE_SPOTS.size():
		eyes += "%d%d" % [int(threat.eye_state(i)), threat.eye_look(i) + 1]
	var dust: int = int(threat.dust_age() / 0.05) if threat.dust_age() >= 0.0 else -1
	return "%d|%s|%.2f|%s|%s|%d|%d" % [
		threat.glow_level(), threat.leaf_offsets(), threat.peek_alpha(), eyes, threat.rats(), threat.lantern_dx(), dust]


func _draw() -> void:
	if threat == null or not threat.enabled:
		return
	var glow: int = threat.glow_level()
	var peek: float = threat.peek_alpha()
	_draw_rats()
	_blit(TitleCellarArt.CHEEK, CHEEK_AT, 0)
	_blit(TitleCellarArt.HATCH_FRAME, HATCH_AT, glow)
	var lift: Vector2i = threat.leaf_offsets()
	if peek < 1.0:
		_blit(TitleCellarArt.LEAF_LEFT, LEAF_LEFT_AT + Vector2(0, lift.x), glow)
		_blit(TitleCellarArt.LEAF_RIGHT, LEAF_RIGHT_AT + Vector2(0, lift.y), glow)
	if peek > 0.0:
		# The glimpse: drawn whole on a flash, or stepped in over the shut
		# doors under Reduce flashing (the cellar behind is redrawn first).
		var m := Color(1, 1, 1, peek)
		if peek < 1.0:
			draw_rect(Rect2(LURKER_AT, Vector2(15, 31)), Color(TitleCellarArt.PALETTE["5"], peek))
		_blit(TitleCellarArt.PEEK_LEFT, PEEK_LEFT_AT, glow, m)
		_blit(TitleCellarArt.PEEK_RIGHT, PEEK_RIGHT_AT, glow, m)
		_blit(TitleCellarArt.LURKER, LURKER_AT, glow, m)
		_blit(TitleCellarArt.CLAWS_LEFT, CLAWS_LEFT_AT, glow, m)
		_blit(TitleCellarArt.CLAWS_RIGHT, CLAWS_RIGHT_AT, glow, m)
	for i: int in EYE_SPOTS.size():
		var state: TitleThreat.Eye = threat.eye_state(i)
		if state == TitleThreat.Eye.SHUT or (i == TitleUnderglowArt.DOOR_SPOT and peek > 0.0):
			continue
		_blit(TitleCellarArt.EYES_HALF if state == TitleThreat.Eye.HALF else _eyes_map(threat.eye_look(i)), _eyes_at(i, lift.x), 0)
	# The cellar windows' ironwork goes over the eyes and whatever passes.
	for i: int in BARS.size():
		_blit(BARS[i], TitleUnderglowArt.GRILLES_AT[i], 0)
	_draw_dust()
	var dx: int = threat.lantern_dx()
	if dx != 0 and _art != null:
		draw_texture_rect_region(_art, Rect2(LANTERN.position + Vector2(dx, 0), LANTERN.size), LANTERN)


# The open pair glancing [param look] (-1 left, 0 ahead, 1 right): only the
# pupils move.
static func _eyes_map(look: int) -> PackedStringArray:
	if look < 0:
		return TitleCellarArt.EYES_LEFT
	return TitleCellarArt.EYES_RIGHT if look > 0 else TitleCellarArt.EYES_OPEN


# Where the eyes at spot [param i] are drawn: either side of a bar of their
# window, or in the gap of the door's planks, riding with the door.
func _eyes_at(i: int, door_lift: int) -> Vector2:
	if TitleUnderglowArt.EYE_GRILLE[i] < 0:
		return EYE_SPOTS[i] + Vector2(0, door_lift)
	return EYE_SPOTS[i]


func _draw_rats() -> void:
	for r: Vector3i in threat.rats():
		var tex: Texture2D = _texture(TitleCellarArt.RAT_A if r.z == 0 else TitleCellarArt.RAT_B, 0)
		# Hidden behind the barrel: only the part right of it is drawn.
		var cut: float = clampf(RAT_HIDE_X - float(r.x), 0.0, float(tex.get_width()))
		if cut >= float(tex.get_width()):
			continue
		var src := Rect2(cut, 0, float(tex.get_width()) - cut, tex.get_height())
		draw_texture_rect_region(tex, Rect2(Vector2(r.x + cut, r.y), src.size), src)


func _draw_dust() -> void:
	var age: float = threat.dust_age()
	if age < 0.0:
		return
	# Stepped: the motes move every 50 ms and thin out as they fall.
	var t: float = floorf(age / 0.05) * 0.05
	var left: float = 1.0 - age / threat.dust_life()
	for i: int in DUST.size():
		if float(i) / float(DUST.size()) > left + 0.2:
			continue
		var d: Vector4 = DUST[i]
		var p := Vector2(floorf(d.x + d.z * t), floorf(d.y + d.w * t + 14.0 * t * t))
		draw_rect(Rect2(p, Vector2.ONE), UiPalette.PEWTER if left > 0.5 else UiPalette.ASH)


func _blit(map: PackedStringArray, at: Vector2, glow: int, tint: Color = Color.WHITE) -> void:
	draw_texture(_texture(map, glow), at, tint)


# Baked on first use: one texture per map and, for maps that glow, per level.
func _texture(map: PackedStringArray, glow: int) -> Texture2D:
	var id: int = hash(map)
	if not _tex.has(id):
		_tex[id] = {"glows": TitleCellarArt.glows(map)}
	var entry: Dictionary = _tex[id]
	var level: int = glow if bool(entry["glows"]) else 0
	if not entry.has(level):
		entry[level] = TitleCellarArt.texture(map, level)
	return entry[level]
