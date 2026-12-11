class_name CombatFx
extends Node2D
## World-space combat VFX (combat.md R12, art-bible.md 7 feedback VFX): hit
## sparks, the hand-drawn crit starburst and gold puff, fumble puffs, dust,
## rising damage numbers and words, the Frost Nova ring, Ward shell flashes
## and dash afterimages. Drawn in master palette colours. A thin view:
## callers decide what to show.
##
## The crit starburst (assets/art/vfx/vfx_hit-spark_crit_strip07.png, 7
## frames of 48 x 48 at balance.combat.fx crit_frame_s each) and every
## number and word are drawn on an overlay canvas layer that follows the
## camera: above the act's ambient tint (a [CanvasModulate] only reaches its
## own canvas), so their palette colours stay true, and below the HUD.
## With Reduce flashing the starburst's Candle pixels draw in Spark.
##
## Damage numbers are [PixelNumerals] on the game pixel grid (art bible 7):
## Candle normally, Spark at 2x for crits, Ember red for damage to the
## player (the colour-blind palette swaps the semantic ones). Each rises in
## whole pixels, holds, then fades as one piece (fill and outline together).
## A new number never overlaps a live one: it takes the first free slot of
## [method free_offset], sideways first, then lifted clear of the row below;
## when every slot is busy the oldest numbers in its way end early.
##
## A natural 20 crit and a natural 1 fumble add their moment on top
## ([method natural]; [NaturalMoment], balance.d20.moments, combat context):
## a ring of light, gold coins and a warm wash, or a dust puff and a
## moment of grey, with cue "nat20_combat" or "nat1_combat". It is all over
## inside 0.35 s, takes no input and follows Reduce motion and Reduce
## flashing. The wash sits on its own canvas layer under the HUD.
##
## Hit sparks, ground dust and spell puffs are painted sprite sheets when
## balance.combat.fx style is "painted" ([PaintedFx]; assets/art/vfx/): 4 to
## 6 hand-authored frames each, drawn 1:1 on the pixel grid and never faded
## (they end by breaking up). Style "code" keeps the old code-drawn shards
## and soft puffs for comparison; a missing sheet falls back to them too.
## Debug builds: --fx-style=code|painted overrides the data.
##
## The node is top level, so add it anywhere (the player keeps one as a child)
## and pass world positions. Randomness is cosmetic only ([member rng]).

const KIND_SPARK: int = 0
const KIND_PUFF: int = 1
const KIND_TEXT: int = 2
const KIND_PARTICLE: int = 3
const KIND_RING: int = 4
const KIND_GHOST: int = 5
const KIND_SHARDS: int = 6
## A painted sprite-sheet effect ([PaintedFx], balance.combat.fx.painted).
const KIND_SHEET: int = 7
## The Gambler Signature's arc (build-progression.md A1): a jagged gold bolt.
const KIND_ARC: int = 8

## The overlay canvas layer: above the world and its ambient tint (layer 0),
## below the HUD (layer 10).
const OVERLAY_LAYER: int = 1

## Cosmetic generator (Rng.streams.cosmetic()); never a game stream.
var rng: RandomNumberGenerator = null
## Timings from balance.combat.fx; the owner fills it on setup.
var cfg: Dictionary = {}
## [code]balance.d20[/code] (its moments section); read from the loaded
## data at the first natural 20 or 1 when left empty.
var d20_config: Dictionary = {}

var _fx: Array[Dictionary] = []
var _overlay_layer: CanvasLayer
var _overlay: Node2D
var _wash: NaturalBurst


func _ready() -> void:
	top_level = true
	z_index = 50
	global_position = Vector2.ZERO
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = TellMarks.unshaded_material()  # [lane:combat] art round 9: sparks and puffs sample their palette, no light lifts them to white
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = OVERLAY_LAYER
	_overlay_layer.follow_viewport_enabled = true
	add_child(_overlay_layer)
	_overlay = Node2D.new()
	_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_overlay.draw.connect(_draw_overlay)
	_overlay_layer.add_child(_overlay)
	# Cut the starburst frames now, so the first crit never waits on them.
	for f: int in HudArt.CRIT_FRAMES:
		HudArt.crit_frame(f, false)
		HudArt.crit_frame(f, true)
	_start_debug_demo()


# Debug builds: --fx-demo=<seconds> plays every spark, dust and puff once
# round this node's parent (the player) that many seconds in, for evidence
# captures in a real room. With --fx-demo-frame=<n> each painted effect is
# held on frame n (and dropped when it has no such frame), so a capture at
# any later moment shows that exact frame.
func _start_debug_demo() -> void:
	if not OS.is_debug_build():
		return
	var at: float = -1.0
	var hold: int = -1
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--fx-demo="):
			at = a.trim_prefix("--fx-demo=").to_float()
		elif a.begins_with("--fx-demo-frame="):
			hold = a.trim_prefix("--fx-demo-frame=").to_int()
	if at < 0.0:
		return
	await get_tree().create_timer(at).timeout
	var host: Node2D = get_parent() as Node2D
	var o: Vector2 = host.global_position if host != null else Vector2.ZERO
	var before: int = _fx.size()
	_spark(o + Vector2(50, -30), HitFeedback.STYLE_NORMAL, 1)
	_spark(o + Vector2(50, -70), HitFeedback.STYLE_BUFFED, -1)
	_spark(o + Vector2(284, -44), HitFeedback.STYLE_CRIT, 1)
	dust(o + Vector2(112, 0), 0)
	dust(o + Vector2(190, 0), 1)
	step_dust(o + Vector2(232, 0), 1)
	puff(o + Vector2(104, -36), CombatPalette.CANDLE, 14.0)
	puff(o + Vector2(144, -36), CombatPalette.PEWTER, 10.0)
	puff(o + Vector2(184, -36), CombatPalette.BONE, 10.0)
	puff(o + Vector2(104, -80), CombatPalette.ARCANE_LIGHT, 8.0)
	puff(o + Vector2(148, -80), CombatPalette.FLAME, 10.0)
	puff(o + Vector2(192, -80), CombatPalette.EMBER_RED, 16.0)
	puff(o + Vector2(232, -76), CombatPalette.LICHEN, 14.0)
	if hold < 0:
		return
	for i: int in range(_fx.size() - 1, before - 1, -1):
		var e: Dictionary = _fx[i]
		var gone: bool = int(e["k"]) == KIND_SPARK and hold >= HudArt.CRIT_FRAMES
		if gone or int(e["k"]) == KIND_PARTICLE or (int(e["k"]) == KIND_SHEET and hold >= int(e["frames"])):
			_fx.remove_at(i)
			continue
		if int(e["k"]) == KIND_SPARK:
			e["frame_s"] = _f("crit_frame_s", 0.04)
		e["hold"] = true
		e["t"] = (float(hold) + 0.5) * float(e.get("frame_s", float(e["life"]) / 5.0))


func _f(key: String, fallback: float) -> float:
	return float(cfg.get(key, fallback))


func _r(lo: float, hi: float) -> float:
	return rng.randf_range(lo, hi) if rng != null else (lo + hi) * 0.5


## Hit spark at [param pos]. [param style] is a HitFeedback.STYLE_* value;
## [param dir] is the hit direction (+1 right, -1 left). A crit plays the
## hand-drawn starburst strip and a small gold puff.
func spark(pos: Vector2, style: StringName, dir: int = 1) -> void:
	_spark(pos, _debug_style(style), dir)


func _spark(pos: Vector2, style: StringName, dir: int) -> void:
	match style:
		HitFeedback.STYLE_CRIT:
			var nf: bool = AccessibilityApplier.reduce_flashing(UiThemeBuilder.live_settings())
			_add({"k": KIND_SPARK, "p": pos, "life": crit_life(_f("crit_frame_s", 0.04)), "nf": nf, "dir": dir})
			burst(pos, int(_f("crit_particles", 6)), [CombatPalette.GOLD, CombatPalette.SPARK], 180.0)
		HitFeedback.STYLE_NAT20:
			_spark(pos, HitFeedback.STYLE_CRIT, dir)
			natural(pos, NaturalMoment.NAT20)
		HitFeedback.STYLE_NAT1:
			_spark(pos, HitFeedback.STYLE_FUMBLE, dir)
			natural(pos, NaturalMoment.NAT1)
		HitFeedback.STYLE_FUMBLE:
			puff(pos, CombatPalette.PEWTER, 10.0)
		HitFeedback.STYLE_BUFFED:
			if _sheet(PaintedFx.spark_sheet(_painted(), true), pos, dir):
				burst(pos, PaintedFx.spark_particles(_painted(), 4), [CombatPalette.ICE, CombatPalette.FROST], 140.0)
				return
			_add({"k": KIND_SHARDS, "p": pos, "life": _f("spark_s", 0.2), "dir": dir, "c0": CombatPalette.ICE, "c1": CombatPalette.FROST})
			burst(pos, 4, [CombatPalette.ICE, CombatPalette.FROST], 140.0)
		_:
			if _sheet(PaintedFx.spark_sheet(_painted(), false), pos, dir):
				burst(pos, PaintedFx.spark_particles(_painted(), 6), [CombatPalette.STRAW, CombatPalette.CANDLE], 160.0)
				return
			_add({"k": KIND_SHARDS, "p": pos, "life": _f("spark_s", 0.2), "dir": dir, "c0": CombatPalette.CANDLE, "c1": CombatPalette.STRAW})
			burst(pos, 6, [CombatPalette.STRAW, CombatPalette.CANDLE], 160.0)


## The natural 20 or natural 1 moment at [param pos] ([param kind] is a
## [NaturalMoment] kind), on top of the crit starburst or fumble puff the
## caller already showed: plays its cue, opens the ring and throws the
## coins (20) or puffs dust (1), and washes the screen. Returns the plan it
## played (empty for no moment), for tests.
func natural(pos: Vector2, kind: StringName) -> Dictionary:
	if d20_config.is_empty():
		d20_config = NaturalBurst.shipped_d20()
	var p: Dictionary = NaturalMoment.plan(kind, NaturalMoment.COMBAT, d20_config, UiThemeBuilder.live_settings())
	if p.is_empty():
		return p
	NaturalBurst.play_cue(p["cue"])
	if float(p["ring_px"]) > 0.0:
		ring(pos, float(p["ring_px"]), CombatPalette.SPARK, float(p["ring_s"]), CombatPalette.GOLD)
	for i: int in int(p["sparks"]):
		var a: float = _r(-PI, 0.0)
		var s: float = float(p["spark_travel_px"]) / maxf(float(p["spark_s"]), 0.05) * _r(1.2, 2.2)
		_add({"k": KIND_PARTICLE, "p": pos, "v": Vector2(cos(a), sin(a)) * s, "life": float(p["spark_s"]) * _r(0.7, 1.0),
			"c": CombatPalette.GOLD if NaturalMoment.is_coin(i) else CombatPalette.SPARK})
	if float(p["dust_px"]) > 0.0:
		puff(pos + Vector2(-6, 4), CombatPalette.BONE * Color(1, 1, 1, 0.6), float(p["dust_px"]) * 0.6, float(p["dust_s"]))
		puff(pos + Vector2(6, 4), CombatPalette.PEWTER * Color(1, 1, 1, 0.5), float(p["dust_px"]) * 0.5, float(p["dust_s"]))
	if float(p["tint_alpha"]) > 0.0 or float(p["desaturate"]) > 0.0:
		_screen_wash().play(p, Vector2.ZERO, 0.0)
	return p


# Debug builds: --force-natural=20 (or 1) shows every crit spark with the
# natural 20 (or natural 1) moment, for evidence captures on a bench that
# stages a plain crit.
static func _debug_style(style: StringName) -> StringName:
	if style != HitFeedback.STYLE_CRIT or not OS.is_debug_build():
		return style
	for a: String in OS.get_cmdline_user_args():
		if a == "--force-natural=20":
			return HitFeedback.STYLE_NAT20
		if a == "--force-natural=1":
			return HitFeedback.STYLE_NAT1
	return style


# The screen wash (warm tint or grey) on its own layer: above the world and
# its ambient tint, below the HUD. Built at the first natural 20 or 1. The
# ring, coins and dust are drawn in the world by this node, so the wash is
# given a plan and draws nothing else at the origin worth seeing.
func _screen_wash() -> NaturalBurst:
	if _wash == null:
		var layer := CanvasLayer.new()
		layer.layer = OVERLAY_LAYER
		add_child(layer)
		_wash = NaturalBurst.new()
		_wash.world_marks = false
		layer.add_child(_wash)
	return _wash


## Life of the crit starburst: every frame of the strip once, at
## [param frame_s] seconds a frame.
static func crit_life(frame_s: float) -> float:
	return maxf(frame_s, 0.01) * HudArt.CRIT_FRAMES


## Strip frame of the crit starburst [param t] seconds in, at
## [param frame_s] seconds a frame (held on the last frame).
static func crit_frame_at(t: float, frame_s: float) -> int:
	return clampi(int(floorf(t / maxf(frame_s, 0.01))), 0, HudArt.CRIT_FRAMES - 1)


## A puff (dust, hurt, fumble, a spell's cast or landing) of [param radius]
## px in [param colour]. Painted style: the sheet mapped to that colour in
## balance.combat.fx.painted.puffs plays instead, at its own size and pace.
func puff(pos: Vector2, colour: Color, radius: float, life: float = -1.0) -> void:
	if _sheet(PaintedFx.puff_sheet(_painted(), colour), pos, 1):
		return
	_add({"k": KIND_PUFF, "p": pos, "life": life if life > 0.0 else _f("puff_s", 0.35), "c": colour, "r": radius})


## Ground dust at the feet [param pos]: [param dir] 0 is a landing (dust
## rolls out both ways); +1 or -1 is the way the mover leaves, and the dust
## is thrown the other way (a dash kicks it back). Code style: three small
## puffs spreading sideways.
func dust(pos: Vector2, dir: int = 0) -> void:
	if _sheet(PaintedFx.dust_sheet(_painted(), "land" if dir == 0 else "kick"), pos, dir if dir != 0 else 1):
		return
	var r: float = _f("dust_puff_radius", 12.0)
	puff(pos + Vector2(-6 - 4 * dir, -3), CombatPalette.BONE * Color(1, 1, 1, 0.55), r * 0.6)
	puff(pos + Vector2(6 - 4 * dir, -3), CombatPalette.BONE * Color(1, 1, 1, 0.55), r * 0.6)
	puff(pos + Vector2(-10 * dir, -5), CombatPalette.PEWTER * Color(1, 1, 1, 0.45), r * 0.8)


## A footfall's dust at the feet [param pos] of a runner facing [param dir]
## (+1 right, -1 left): a small roll thrown back from the heel. Painted
## style only: the code style never drew one, so there it does nothing.
func step_dust(pos: Vector2, dir: int) -> void:
	_sheet(PaintedFx.dust_sheet(_painted(), "step"), pos, dir if dir != 0 else 1)


## The painted-effects block of balance.combat.fx, or empty when the style
## is "code" (see [PaintedFx]).
func _painted() -> Dictionary:
	return PaintedFx.block(cfg, PaintedFx.debug_style())


# Starts sheet [param id] at [param pos]; [param dir] -1 mirrors it. False
# when the painted style is off or the sheet or its texture is missing, so
# the caller draws the code version.
func _sheet(id: String, pos: Vector2, dir: int) -> bool:
	var painted: Dictionary = _painted()
	var spec: Dictionary = PaintedFx.sheet(painted, id)
	if spec.is_empty():
		return false
	var tex: Texture2D = PaintedFx.texture(painted, spec)
	if tex == null:
		return false
	var frames: int = maxi(int(spec.get("frames", 1)), 1)
	var frame_s: float = maxf(float(spec.get("frame_s", 0.04)), 0.01)
	var first: int = 0
	if bool(spec.get("skip_first_if_no_flash", false)) and AccessibilityApplier.reduce_flashing(UiThemeBuilder.live_settings()):
		first = 1
	var cell := Vector2(tex.get_width() / float(frames), tex.get_height())
	_add({"k": KIND_SHEET, "p": pos, "tex": tex, "frames": frames, "frame_s": frame_s, "first": first,
		"life": PaintedFx.life(frames - first, frame_s), "flip": dir < 0, "cell": cell,
		"origin": PaintedFx.origin(spec, cell), "overlay": bool(spec.get("overlay", false))})
	return true


## [param n] particles flying out of [param pos] in [param colours].
func burst(pos: Vector2, n: int, colours: Array, speed: float) -> void:
	for i: int in n:
		var a: float = _r(0.0, TAU)
		var s: float = _r(speed * 0.4, speed)
		_add({"k": KIND_PARTICLE, "p": pos, "v": Vector2(cos(a), sin(a)) * s - Vector2(0, speed * 0.3),
			"life": _r(0.25, 0.45), "c": colours[i % colours.size()]})


## A rising word or short number line (the heal "+4"). Text that
## [PixelNumerals] can draw uses it at [param scale] (1 or 2); any other
## text uses the live body font at the HUD role (2 or more: Heading role)
## with a 1 px Ink drop shadow. [param pos] is the bottom centre.
func word(pos: Vector2, text: String, colour: Color, scale: int = 1, rise: float = -1.0, life: float = -1.0) -> void:
	var r: float = rise if rise >= 0.0 else _f("roll_text_rise_px", 12.0)
	var l: float = life if life > 0.0 else _f("roll_text_s", 0.8)
	_add_text(pos, text, colour, number_scale(scale >= 2, UiThemeBuilder.live_text_pct()) if PixelNumerals.supports(text) else 0,
		r, l * 0.5, l, &"heading" if scale >= 2 else &"hud")


## A shout word at [param pos] (bottom centre) with a full Ink outline, for
## moments such as OVERKILL (build-progression.md A5): rises [param rise] px
## over the first half of [param life] s, holds, then fades.
## When a damage number has just gone up near [param pos], the word sits
## [constant SHOUT_GAP_PX] px above that number and rises with it (critic
## round 6: it read as a separate label when it floated a row higher).
func shout(pos: Vector2, text: String, colour: Color, rise: float = 8.0, life: float = 0.7) -> void:
	var anchor: Dictionary = shout_anchor(_fx, pos)
	if anchor.is_empty():
		_add_text(pos, text, colour, 0, rise, life * 0.45, life, &"hud")
	else:
		var fs: int = text_size(&"hud")
		var size: Vector2 = (ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs) + Vector2(1, 1)).ceil()
		var a_size: Vector2 = anchor["size"]
		# The word's measured box includes the font's descent below its
		# capitals; drop it so the visible gap is SHOUT_GAP_PX (round 8).
		var at: Vector2 = (anchor["p"] as Vector2) - Vector2(0, a_size.y + SHOUT_GAP_PX) + Vector2(0, roundf(ThemeDB.fallback_font.get_descent(fs)))
		_add({"k": KIND_TEXT, "p": at, "text": text, "c": colour, "sc": 0, "fs": fs, "size": size,
			"rise": float(anchor["rise"]), "rise_s": float(anchor["rise_s"]), "life": maxf(life, float(anchor["rise_s"]))})
	_fx.back()["ol"] = true


## The shout's shake offset [param t] s in: a pixel down for its first
## frame, a pixel right for its second, then still.
static func shout_shake(t: float) -> Vector2:
	if t < 1.0 / 60.0:
		return Vector2(0, 1)
	if t < 2.0 / 60.0:
		return Vector2(1, 0)
	return Vector2.ZERO


## Gap in px between a shout word and the number it sits on.
const SHOUT_GAP_PX: float = 3.0
## How far (px) and how fresh (s) a number may be to anchor a shout.
const SHOUT_ANCHOR_PX: float = 40.0
const SHOUT_ANCHOR_S: float = 0.1


## The newest plain text effect in [param fx] (a damage number) within
## [constant SHOUT_ANCHOR_PX] of [param pos] and younger than
## [constant SHOUT_ANCHOR_S] s, or {} for none. Pure, for tests.
static func shout_anchor(fx: Array, pos: Vector2) -> Dictionary:
	for i: int in range(fx.size() - 1, -1, -1):
		var e: Dictionary = fx[i]
		if int(e.get("k", -1)) != KIND_TEXT or bool(e.get("ol", false)):
			continue
		if float(e.get("t", 0.0)) > SHOUT_ANCHOR_S:
			continue
		if (e["p"] as Vector2).distance_to(pos) <= SHOUT_ANCHOR_PX:
			return e
	return {}


## A rising damage number at [param pos] (the bottom centre): Candle
## normally, Spark at 2x for crits, Pewter for fumbles, Ember red with a
## minus sign for damage to the player (see [method number_colour]). It rises
## balance.combat.fx number_rise_px over number_s (crits crit_number_*),
## holds for number_hold_s and fades.
func number(pos: Vector2, amount: int, crit: bool = false, fumble: bool = false, to_player: bool = false) -> void:
	var colour: Color = number_colour(crit, fumble, to_player, UiThemeBuilder.live_colourblind())
	var sc: int = number_scale(crit, UiThemeBuilder.live_text_pct())
	var rise_s: float = _f("crit_number_s", 0.4) if crit else _f("number_s", 0.3)
	var rise: float = _f("crit_number_rise_px", 12.0) if crit else _f("number_rise_px", 8.0)
	# Damage taken carries a minus sign as well as its colour (rule 2).
	var text: String = ("-%d" % amount) if to_player else str(amount)
	_add_text(pos, text, colour, sc, rise, rise_s, rise_s + _f("number_hold_s", 0.25))


## The fill colour of a damage number (see [method number]). [param safe]
## picks the colour-blind safe semantic set.
static func number_colour(crit: bool, fumble: bool, to_player: bool, safe: bool = false) -> Color:
	if to_player:
		return UiPalette.semantic(&"damage_taken", safe)
	if crit:
		return UiPalette.SPARK
	if fumble:
		return UiPalette.semantic(&"fumble", safe)
	return UiPalette.CANDLE


## Whole-pixel scale of a [PixelNumerals] number: 1x (2x at Text size 150%),
## one step bigger for a crit.
static func number_scale(crit: bool, text_pct: int = 100) -> int:
	var base: int = 2 if text_pct >= 150 else 1
	return base + (1 if crit else 0)


## Font size of non-numeric pop-up text in UI text [param role] at the
## player's Text size.
static func text_size(role: StringName) -> int:
	return UiThemeBuilder.live_role_size(role)


## Rise in whole pixels [param t] seconds into a number that rises
## [param rise] px over [param rise_s] (quick start, gentle finish).
static func rise_at(t: float, rise: float, rise_s: float) -> float:
	var k: float = clampf(t / maxf(rise_s, 0.01), 0.0, 1.0)
	return floorf(rise * (1.0 - pow(1.0 - k, 3.0)))


## Opacity [param t] seconds into a number living [param life] s: whole
## until 60 percent of its life, then a straight fade to nothing.
static func fade_at(t: float, life: float) -> float:
	var k: float = clampf(t / maxf(life, 0.01), 0.0, 1.0)
	return 1.0 if k < 0.6 else clampf(1.0 - (k - 0.6) / 0.4, 0.0, 1.0)


## Where a new number goes so it never overlaps a live one. [param rect] is
## the new number at its spawn spot and [param rise] how far it will rise;
## [param taken] holds the space each live number will still sweep through
## (its rect now, stretched up by the rise it has left). Tries the spot,
## then [param step].x to each side (one, two, then three steps), then the
## same a [param step].y lift higher, up to [param rows] rows; returns the
## offset of the first free slot, or [constant Vector2.INF] when none is.
## Side by side, two numbers keep [param gap_x] px of air so "7" and "8"
## never read as "78".
static func free_offset(rect: Rect2, rise: float, taken: Array[Rect2], step: Vector2, rows: int = 4, gap_x: float = 0.0) -> Vector2:
	var cols: Array[int] = [0, 1, -1, 2, -2, 3, -3]
	for row: int in maxi(rows, 1):
		for c: int in cols:
			var off := Vector2(c * step.x, -row * step.y)
			if not sweep_hits(Rect2(rect.position + off, rect.size), rise, taken, gap_x):
				return off
	return Vector2.INF


## True when [param rect] rising [param rise] px, widened by [param gap_x]
## px each side, would cross any of [param taken].
static func sweep_hits(rect: Rect2, rise: float, taken: Array[Rect2], gap_x: float = 0.0) -> bool:
	var sweep := Rect2(rect.position - Vector2(gap_x, rise), rect.size + Vector2(gap_x * 2.0, rise))
	for t: Rect2 in taken:
		if sweep.intersects(t):
			return true
	return false


## Space the live text effect [param e] will still sweep through: its rect
## now, stretched up by the rise it has left.
static func text_sweep(e: Dictionary) -> Rect2:
	var size: Vector2 = e["size"]
	var t: float = float(e["t"])
	var rise: float = float(e["rise"])
	var now: float = rise_at(t, rise, float(e["rise_s"]))
	var p: Vector2 = e["p"]
	var top := Vector2(roundf(p.x - size.x * 0.5), p.y - size.y - now)
	return Rect2(top - Vector2(0, rise - now), size + Vector2(0, rise - now))


## Expanding ring (Frost Nova 112 px, Ward pop).
func ring(pos: Vector2, radius: float, colour: Color, life: float = 0.4, inner: Color = Color.TRANSPARENT) -> void:
	_add({"k": KIND_RING, "p": pos, "r": radius, "c": colour, "c2": inner, "life": life})


## The Gambler Signature's arc from [param from_pos] to [param to_pos]
## (critic rounds 1 to 10): a jagged bolt of 5 to 9 runs on clean pixel
## slopes, tapering from source to tip, drawn on the game pixel grid (Ink,
## Gold, Spark core; a Candle core on the first flash, with a spark at the
## source). No alpha: it flashes, drops to a Gold ghost, comes back full,
## then thins and breaks and is gone in [param life] s. A diamond burst
## marks where it lands, with the damage in Candle.
func arc(from_pos: Vector2, to_pos: Vector2, amount: int, life: float = 0.27) -> void:
	var kinks: int = clampi(int(from_pos.distance_to(to_pos) / 12.0), 4, 7)
	var pts: PackedVector2Array = snap_runs(arc_points(from_pos, to_pos, kinks, 5.0, rng))
	var fork: PackedVector2Array = arc_fork(pts, kinks / 2 + 1)
	_add({"k": KIND_ARC, "p": from_pos, "pts": pts, "fork": fork, "life": life})
	if amount > 0:
		_add_text(to_pos + Vector2(0, -10), str(amount), UiPalette.CANDLE, number_scale(false, UiThemeBuilder.live_text_pct()),
			_f("number_rise_px", 8.0), _f("number_s", 0.3), _f("number_s", 0.3) + _f("number_hold_s", 0.25))


## The kinked points of an arc from [param a] to [param b] (critic round
## 3): [param kinks] inner points at uneven spacing (runs differ by up to
## about 5 to 1), each pushed half to all of [param jitter] px to
## alternate sides. Whole pixels. [param gen] may be null (even spacing,
## alternating sides).
## Straight run, px, from the source before the first kink.
const ARC_CLEAR_PX: float = 10.0


static func arc_points(a: Vector2, b: Vector2, kinks: int, jitter: float, gen: RandomNumberGenerator) -> PackedVector2Array:
	var ts: Array[float] = []
	var acc: float = 0.0
	var weights: Array[float] = []
	for i: int in kinks + 1:
		var w: float = gen.randf_range(0.4, 2.0) if gen != null else 1.0
		weights.append(w)
		acc += w
	var run: float = 0.0
	# No kink within ARC_CLEAR_PX of the source, so the bolt clears the
	# struck foe before it starts to zigzag (critic round 13).
	var t0: float = clampf(ARC_CLEAR_PX / maxf(a.distance_to(b), 1.0), 0.0, 0.4)
	for i: int in kinks:
		run += weights[i]
		ts.append(t0 + (1.0 - t0) * run / acc)
	var out := PackedVector2Array([a.round()])
	var along: Vector2 = (b - a).normalized()
	var normal: Vector2 = along.orthogonal()
	var last_side: float = 0.0
	var dom: int = kinks / 2
	for i: int in kinks:
		var p: Vector2 = a.lerp(b, ts[i])
		if i == dom:
			# One dominant kink, always upward, so a single break shapes the
			# silhouette (critic rounds 11 and 12).
			p += Vector2(0, -jitter * 2.0)
		else:
			# The rest stay small, alternating sides, and never sink more
			# than 3 px below the line towards the feet (round 12).
			var mag: float = gen.randf_range(jitter * 0.8, jitter * 1.2) if gen != null else jitter
			var side: float = -last_side if last_side != 0.0 else ((1.0 if gen.randf() < 0.5 else -1.0) if gen != null else 1.0)
			last_side = side
			var off: Vector2 = normal * side * mag
			off.y = minf(off.y, 3.0)
			p += off
		out.append(p.round())
	out.append(b.round())
	return out


## An 8 px fork off the far side of point [param at] of [param pts] (the
## dominant kink), on a 2:1 slope up and towards the target, ending on a
## Spark pixel (critic rounds 11 to 13). Empty when there is no such point.
static func arc_fork(pts: PackedVector2Array, at: int) -> PackedVector2Array:
	if at <= 0 or at >= pts.size() - 1:
		return PackedVector2Array()
	var base: Vector2 = pts[at]
	var dx: float = signf(pts[pts.size() - 1].x - pts[0].x)
	if dx == 0.0:
		dx = 1.0
	# 8 px on a 2:1 slope, starting 2 px down the apex's far side (critic
	# round 13), so it leaves the bolt as a branch, not a serif.
	var far: Vector2 = (pts[at + 1] - base)
	var start: Vector2 = (base + far.normalized() * 2.0).round() if far.length() > 2.0 else base
	return PackedVector2Array([start, start + Vector2(dx * 8.0, -4.0)])


## [param pts] with every run but the last bent to a clean pixel slope
## (flat, 1:3, 1:2, 1:1, 2:1, 3:1 or upright) so its stair steps repeat
## evenly (art bible 8.2; critic round 6). The last run still ends on the
## final point. Pure, for tests.
static func snap_runs(pts: PackedVector2Array) -> PackedVector2Array:
	if pts.size() < 3:
		return pts
	var out := PackedVector2Array([pts[0].round()])
	for i: int in range(1, pts.size() - 1):
		var prev: Vector2 = out[out.size() - 1]
		var d: Vector2 = pts[i].round() - prev
		out.append(prev + snap_step(d))
	out.append(pts[pts.size() - 1].round())
	return out


## [param d] as the clean-slope whole-pixel step that ends nearest it.
static func snap_step(d: Vector2) -> Vector2:
	var ax: float = absf(d.x)
	var ay: float = absf(d.y)
	if ax < 1.0 and ay < 1.0:
		return Vector2.ZERO
	var sx: float = signf(d.x) if d.x != 0.0 else 1.0
	var sy: float = signf(d.y) if d.y != 0.0 else 1.0
	# Slopes as [across, up] whole-pixel steps.
	var slopes: Array[Vector2] = [Vector2(1, 0), Vector2(3, 1), Vector2(2, 1), Vector2(1, 1), Vector2(1, 2), Vector2(1, 3), Vector2(0, 1)]
	# The clean step whose end lands nearest the wanted point, so rounding
	# never carries the bolt down into the foes (critic round 13).
	var target := Vector2(ax, ay)
	var best := Vector2.ZERO
	var best_err: float = INF
	for sl: Vector2 in slopes:
		var n: float = maxf(1.0, roundf((ax / sl.x) if sl.x >= sl.y else (ay / sl.y)))
		var step: Vector2 = sl * n
		var err: float = step.distance_to(target)
		if err < best_err:
			best_err = err
			best = step
	return Vector2(best.x * sx, best.y * sy)


## A fading copy of a sprite frame (roll and air dash afterimages).
func ghost(tex: Texture2D, pos: Vector2, offset: Vector2, flip: bool, colour: Color, life: float = 0.18) -> void:
	if tex == null:
		return
	_add({"k": KIND_GHOST, "p": pos, "tex": tex, "o": offset, "flip": flip, "c": colour, "life": life})


## Number of live effects (tests and budgets).
func count() -> int:
	return _fx.size()


## Live text effects (numbers and words), oldest first (tests).
func texts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in _fx:
		if int(e["k"]) == KIND_TEXT:
			out.append(e)
	return out


# Queues a rising text at [param pos] (bottom centre), moved to the first
# slot where it overlaps no live text. [param sc] is the PixelNumerals scale
# (0: draw [param text] in the live font at [param role]).
func _add_text(pos: Vector2, text: String, colour: Color, sc: int, rise: float, rise_s: float, life: float, role: StringName = &"hud") -> void:
	var size: Vector2
	var fs: int = 0
	if sc > 0:
		size = Vector2(PixelNumerals.text_size(text, sc))
	else:
		fs = text_size(role)
		var font: Font = ThemeDB.fallback_font
		size = (font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs) + Vector2(1, 1)).ceil()
	var p := Vector2(roundf(pos.x), roundf(pos.y))
	var taken: Array[Rect2] = []
	for e: Dictionary in _fx:
		if int(e["k"]) == KIND_TEXT:
			taken.append(text_sweep(e))
	var rect := Rect2(Vector2(roundf(p.x - size.x * 0.5), p.y - size.y), size)
	# A row lift clears the whole sweep of the row below.
	var step := Vector2(_f("number_stagger_x_px", 8.0), maxf(_f("number_stagger_y_px", 10.0), size.y + rise + 1.0))
	var off: Vector2 = free_offset(rect, rise, taken, step, int(_f("number_rows", 4)), _f("number_gap_px", 3.0))
	if off == Vector2.INF:
		# Every slot is busy: the oldest numbers in the way give up theirs.
		off = Vector2.ZERO
		for i: int in range(_fx.size() - 1, -1, -1):
			var e: Dictionary = _fx[i]
			if int(e["k"]) != KIND_TEXT:
				continue
			var one: Array[Rect2] = [text_sweep(e)]
			if sweep_hits(rect, rise, one):
				_fx.remove_at(i)
	p += off
	_add({"k": KIND_TEXT, "p": p, "text": text, "c": colour, "sc": sc, "fs": fs, "size": size,
		"rise": rise, "rise_s": rise_s, "life": maxf(life, rise_s)})


func _add(e: Dictionary) -> void:
	e["t"] = 0.0
	_fx.append(e)


func _process(delta: float) -> void:
	if _fx.is_empty():
		return
	var i: int = _fx.size() - 1
	while i >= 0:
		var e: Dictionary = _fx[i]
		if e.has("hold"):
			i -= 1
			continue
		e["t"] = float(e["t"]) + delta
		if e["k"] == KIND_PARTICLE:
			var v: Vector2 = e["v"]
			v.y += 520.0 * delta
			v *= 0.94
			e["v"] = v
			e["p"] = (e["p"] as Vector2) + v * delta
		if float(e["t"]) >= float(e["life"]):
			_fx.remove_at(i)
		i -= 1
	queue_redraw()
	if _overlay != null:
		_overlay.queue_redraw()


func _draw() -> void:
	for e: Dictionary in _fx:
		var k: float = clampf(float(e["t"]) / float(e["life"]), 0.0, 1.0)
		var p: Vector2 = (e["p"] as Vector2).round()
		match int(e["k"]):
			KIND_SHARDS:
				_draw_shards(p, k, int(e["dir"]), e["c0"], e["c1"])
			KIND_SHEET:
				if not bool(e["overlay"]):
					_draw_sheet(self, e)
			KIND_PUFF:
				var c: Color = e["c"]
				c.a *= 1.0 - k
				draw_circle(p + Vector2(0, -4.0 * k), float(e["r"]) * (0.45 + 0.75 * k), c)
			KIND_PARTICLE:
				var pc: Color = e["c"]
				pc.a = 1.0 - k * k
				var sz: float = 2.0 if k < 0.5 else 1.0
				draw_rect(Rect2(p, Vector2(sz, sz)), pc)
			KIND_RING:
				var rc: Color = e["c"]
				rc.a *= 1.0 - k
				var rr: float = float(e["r"]) * (0.35 + 0.65 * (1.0 - pow(1.0 - k, 2.0)))
				var inner: Color = e["c2"]
				if inner.a > 0.0:
					inner.a *= (1.0 - k) * 0.5
					draw_circle(p, rr, inner)
				draw_arc(p, rr, 0.0, TAU, 48, rc, 3.0)
				draw_arc(p, rr * 0.8, 0.0, TAU, 40, rc * Color(1, 1, 1, 0.5), 1.0)
			KIND_ARC:
				_draw_arc_bolt(e, k)
			KIND_GHOST:
				var gc: Color = e["c"]
				gc.a *= 1.0 - k
				var tex: Texture2D = e["tex"]
				var size: Vector2 = tex.get_size()
				draw_set_transform(p, 0.0, Vector2(-1, 1) if bool(e["flip"]) else Vector2.ONE)
				draw_texture(tex, (e["o"] as Vector2) - size / 2.0, gc)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# The arc bolt at life fraction [param k]: frame 1 flash (Straw core), a
# dark frame, a second flash, then full, Spark only, broken (critic rounds
# 1 and 2). Each run is one Bresenham line on the game pixel grid,
# thickened vertically (Ink 1, Gold 1, core 1, Gold 1, Ink 1), so kinks
# stay clean; the thin frames keep an Ink edge under the core. On the full
# frames a small Spark cross marks the hit where the bolt lands.
func _draw_arc_bolt(e: Dictionary, k: float) -> void:
	var stage: int = arc_stage(k)
	if stage == ARC_GONE:
		return
	var pts: PackedVector2Array = e["pts"]
	if stage == ARC_OFF:
		# The dark frame keeps a 1 px ghost of the path (critic round 9),
		# so it reads as a flicker, not a dropped frame.
		# Spark on an Ink line beneath, so it holds over fur (round 12).
		for i: int in pts.size() - 1:
			for p: Vector2i in pixel_line(Vector2i(pts[i]), Vector2i(pts[i + 1])):
				draw_rect(Rect2(Vector2(p) + Vector2(0, 1), Vector2.ONE), CombatPalette.INK)
		for i: int in pts.size() - 1:
			for p: Vector2i in pixel_line(Vector2i(pts[i]), Vector2i(pts[i + 1])):
				draw_rect(Rect2(Vector2(p), Vector2.ONE), CombatPalette.SPARK)
		return
	var core: Color = CombatPalette.CANDLE if stage == ARC_FLASH else CombatPalette.SPARK
	var thin: bool = stage == ARC_THIN or stage == ARC_BROKEN
	var runs: int = pts.size() - 1
	var cells: Array = []  # [pixel, weight] along the bolt, source first
	var tip: Vector2 = pts[pts.size() - 1]
	for i: int in runs:
		# Thin frames keep a Gold row under the core over fur (round 8); the
		# flash is a pixel heavier than the full bolt. Steep runs cap at one
		# Gold edge so diagonals stay thin (round 10).
		var steep: bool = absf(pts[i + 1].y - pts[i].y) > absf(pts[i + 1].x - pts[i].x)
		var w: int = 1 if thin else mini(arc_weight(i, runs) + (1 if stage == ARC_FLASH else 0), 3)
		var line: Array[Vector2i] = pixel_line(Vector2i(pts[i]), Vector2i(pts[i + 1]))
		for j: int in line.size():
			if stage == ARC_BROKEN:
				# 3 px Gold dashes with no Ink along the path, 3 off, clear of
				# the target's head and never shorter than 2 px (round 11).
				if (j / 3) % 2 == 1 or Vector2(line[j]).distance_to(tip) < 8.0:
					continue
				if j % 3 == 0 and j + 1 >= line.size():
					continue
				cells.append([Vector2(line[j]), -1, steep])
				continue
			cells.append([Vector2(line[j]), w, steep])
	var fork: PackedVector2Array = e.get("fork", PackedVector2Array())
	if fork.size() == 2 and stage != ARC_BROKEN:
		# Weight 1 (a Gold row under the core) so it reads as a branch.
		var twig: Array[Vector2i] = pixel_line(Vector2i(fork[0]), Vector2i(fork[1]))
		for q: int in twig.size():
			cells.append([Vector2(twig[q]), 1 if q < twig.size() - 2 else 0, false])
	# Ink under everything, then Gold, then the core, so crossings stay clean.
	# Steep runs thicken sideways, flat runs up and down.
	for pass_i: int in 3:
		for c: Array in cells:
			var at: Vector2 = c[0]
			var w: int = c[1]
			var ax: Vector2 = Vector2(1, 0) if bool(c[2]) else Vector2(0, 1)
			var one: Vector2 = Vector2.ONE - ax
			if w < 0:
				if pass_i == 1:
					draw_rect(Rect2(at, Vector2.ONE), CombatPalette.GOLD)
				continue
			match pass_i:
				0:
					var up: int = 1 + (w + 1) / 2
					var down: int = 1 + w / 2
					draw_rect(Rect2(at - ax * up, one + ax * (up + down + 1)), CombatPalette.INK)
				1:
					if w >= 1:
						draw_rect(Rect2(at - ax * ((w + 1) / 2), one + ax * (w + 1)), CombatPalette.GOLD)
				2:
					draw_rect(Rect2(at, Vector2.ONE), core)
	if stage == ARC_FLASH or stage == ARC_FULL:
		_arc_burst(pts[pts.size() - 1], 3)
		if stage == ARC_FLASH:
			_arc_pop(pts[0])


## The bolt's weight on run [param i] of [param runs]: 2 (a Gold row each
## side of the core) for the first 40 percent, 1 (Gold below) to 75
## percent, then 0 (core only), so it tapers from source to tip.
static func arc_weight(i: int, runs: int) -> int:
	var f: float = float(i) / float(maxi(runs, 1))
	if f < 0.4:
		return 2
	if f < 0.75:
		return 1
	return 0


# A spark where the bolt leaves the struck foe, on the flash frame only,
# on an Ink edge (critic rounds 8 to 10).
func _arc_pop(at: Vector2) -> void:
	# A 3x3 Spark core with diagonal rays, Candle then a Gold tip (an X,
	# clear of the shot tell's plus-shaped reticle; critic round 12).
	var cells: Array = []
	for y: int in range(-1, 2):
		for x: int in range(-1, 2):
			cells.append([Vector2(x, y), CombatPalette.SPARK])
	for d: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
		cells.append([d * 2, CombatPalette.CANDLE])
		cells.append([d * 3, CombatPalette.GOLD])
	for c: Array in cells:
		draw_rect(Rect2(at + (c[0] as Vector2) - Vector2.ONE, Vector2(3, 3)), CombatPalette.INK)
	for c: Array in cells:
		draw_rect(Rect2(at + (c[0] as Vector2), Vector2.ONE), c[1])


# A chunky diamond burst on the bolt's tip (critic round 7: a thin plus
# read as the shot tell's reticle): every pixel within [param r] steps of
# [param at] (Manhattan), Ink at the rim, Gold, then a Spark heart.
func _arc_burst(at: Vector2, r: int) -> void:
	for y: int in range(-r - 1, r + 2):
		for x: int in range(-r - 1, r + 2):
			var d: int = absi(x) + absi(y)
			if d > r + 1:
				continue
			var c: Color = CombatPalette.INK
			if d <= r - 2:
				c = CombatPalette.SPARK
			elif d <= r:
				c = CombatPalette.GOLD
			draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), c)


## The whole pixels of a line from [param a] to [param b] (Bresenham).
static func pixel_line(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var dx: int = absi(b.x - a.x)
	var dy: int = -absi(b.y - a.y)
	var sx: int = 1 if a.x < b.x else -1
	var sy: int = 1 if a.y < b.y else -1
	var err: int = dx + dy
	var p: Vector2i = a
	while true:
		out.append(p)
		if p == b:
			break
		var e2: int = 2 * err
		if e2 >= dy:
			err += dy
			p.x += sx
		if e2 <= dx:
			err += dx
			p.y += sy
	return out


const ARC_FLASH: int = 0
const ARC_OFF: int = 1
const ARC_FULL: int = 2
const ARC_THIN: int = 3
const ARC_BROKEN: int = 4
const ARC_GONE: int = 5


## The arc's frame at life fraction [param k]: flash, off, full (the
## second flash), then thin, broken and gone.
static func arc_stage(k: float) -> int:
	if k < 0.15:
		return ARC_FLASH
	if k < 0.3:
		return ARC_OFF
	if k < 0.65:
		return ARC_FULL
	if k < 0.82:
		return ARC_THIN
	if k < 1.0:
		return ARC_BROKEN
	return ARC_GONE


# The overlay canvas (above the ambient tint): the crit starburst strip,
# then numbers and words on top.
func _draw_overlay() -> void:
	for e: Dictionary in _fx:
		if int(e["k"]) == KIND_SPARK:
			var f: int = crit_frame_at(float(e["t"]), _f("crit_frame_s", 0.04))
			var tex: Texture2D = HudArt.crit_frame(f, bool(e.get("nf", false)))
			if tex != null:
				var half: Vector2 = (tex.get_size() * 0.5).floor()
				_overlay.draw_texture(tex, (e["p"] as Vector2).round() - half)
	for e: Dictionary in _fx:
		if int(e["k"]) == KIND_SHEET and bool(e["overlay"]):
			_draw_sheet(_overlay, e)
	for e: Dictionary in _fx:
		if int(e["k"]) == KIND_TEXT:
			_draw_text(e)


# One frame of a painted sheet on [param canvas], whole pixels, mirrored
# about its origin when flipped.
func _draw_sheet(canvas: CanvasItem, e: Dictionary) -> void:
	var cell: Vector2 = e["cell"]
	var f: int = PaintedFx.frame_at(float(e["t"]), float(e["frame_s"]), int(e["frames"]), int(e["first"]))
	var src := Rect2(Vector2(cell.x * f, 0.0), cell)
	var origin: Vector2 = e["origin"]
	var p: Vector2 = (e["p"] as Vector2).round()
	canvas.draw_set_transform(p, 0.0, Vector2(-1, 1) if bool(e["flip"]) else Vector2.ONE)
	canvas.draw_texture_rect_region(e["tex"], Rect2(-origin, cell), src)
	canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_text(e: Dictionary) -> void:
	var t: float = float(e["t"])
	var a: float = fade_at(t, float(e["life"]))
	if a <= 0.0:
		return
	var size: Vector2 = e["size"]
	var p: Vector2 = e["p"]
	var top := Vector2(roundf(p.x - size.x * 0.5), p.y - size.y - rise_at(t, float(e["rise"]), float(e["rise_s"])))
	var fill := Color(e["c"] as Color, a)
	if bool(e.get("ol", false)) and t < 0.06:
		fill = Color(CombatPalette.STRAW, a)  # a shout word flashes Straw on its first frames
	var ink := Color(CombatPalette.INK, a)
	var text: String = String(e["text"])
	var sc: int = int(e["sc"])
	if sc > 0:
		# Fill and outline masks never overlap, so the number fades as one.
		PixelNumerals.draw(_overlay, top, text, fill, sc, ink)
		return
	var font: Font = ThemeDB.fallback_font
	var fs: int = int(e["fs"])
	var base := top + Vector2(0, font.get_ascent(fs))
	if bool(e.get("ol", false)):
		# A shout word (OVERKILL): one frame a pixel low and one a pixel
		# right as a shake, and a full 1 px Ink outline, deeper underneath.
		# Candle, not the crit pair, with open counters (critic round 7).
		var shake: Vector2 = shout_shake(t)
		base += shake
		for d: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 2), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 2), Vector2(1, 2)]:
			_overlay.draw_string(font, base + d, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
	else:
		_overlay.draw_string(font, base + Vector2(1, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
	_overlay.draw_string(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, fill)


func _draw_shards(p: Vector2, k: float, dir: int, core: Color, edge: Color) -> void:
	var reach: float = 9.0 + 15.0 * (1.0 - pow(1.0 - k, 2.0))
	var a: float = 1.0 - k
	var e := edge
	e.a = a
	var c := core
	c.a = a
	var d: float = float(dir if dir != 0 else 1)
	var angles: Array[float] = [-0.5, 0.15, 0.7, 2.6, -2.4]
	for i: int in angles.size():
		var ang: float = angles[i] if d > 0.0 else PI - angles[i]
		var v := Vector2(cos(ang), sin(ang))
		var tip: Vector2 = p + v * reach * (1.0 if i < 3 else 0.6)
		var side := Vector2(-v.y, v.x) * (3.0 * (1.0 - k) + 1.0)
		var base: Vector2 = p + v * reach * 0.25
		draw_colored_polygon(PackedVector2Array([base + side, tip, base - side]), e)
	draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), c)
