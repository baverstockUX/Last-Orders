class_name MapArt
extends RefCounted
## The hand-made pixel art of the cellar cutaway (assets/art/map/, built by
## assets/art/map/_src/gen_map_art.py): chamber props per act and look, the
## boss lair and the Final Hand, animated flames, chalk marks and lanterns,
## the 16 px legend icons, the 12 px reward pips, the act sign and the side
## card's chamber vignettes, and the hero's 1x map figure. Sheet layouts live here as pure functions (unit
## tested); the draw helpers place art on whole game pixels only.
##
## Usage (inside a draw callback):
## [codeblock]
## MapArt.draw_prop(self, &"merchant", Vector2(120, 240), 2, MapArt.Look.LIT)
## MapArt.draw_icon(self, &"hearth", Vector2(40, 40))
## MapArt.draw_flame(self, MapArt.CAMPFIRE, Vector2(80, 200), time_s)
## [/codeblock]

## Which picture of a chamber to show: the encounter waiting, the room done,
## or the room out of reach (Ash ramp).
enum Look { LIT, SPENT, GHOST }

## Ordinary chamber kinds, in sheet column order.
const PROP_KINDS: Array[StringName] = [&"fight", &"elite", &"event", &"merchant", &"hearth", &"treasure"]
## Legend icon order on the icon sheet.
const ICON_KINDS: Array[StringName] = [&"fight", &"elite", &"event", &"merchant", &"hearth", &"treasure", &"boss", &"final", &"unknown", &"start"]
## Reward pip order on the reward sheet.
const REWARD_KINDS: Array[StringName] = [&"xp", &"gold", &"embers", &"relic", &"rest", &"check", &"wares", &"loot"]
## Vignette order on the vignette sheets.
const VIGNETTE_KINDS: Array[StringName] = [&"fight", &"elite", &"event", &"merchant", &"hearth", &"treasure", &"boss", &"final", &"unknown"]
## Mark order on the marks sheet (12 x 12 cells), with each mark's size.
const MARKS: Dictionary = {
	&"lantern_lit": Vector2i(7, 9), &"lantern_dark": Vector2i(7, 9), &"candle_stub": Vector2i(5, 7),
	&"chalk_tally": Vector2i(9, 8), &"chalk_question": Vector2i(8, 11), &"arrow": Vector2i(9, 6),
	&"corner": Vector2i(5, 5), &"quill": Vector2i(9, 10),
}
const MARK_ORDER: Array[StringName] = [&"lantern_lit", &"lantern_dark", &"candle_stub", &"chalk_tally", &"chalk_question", &"arrow", &"corner", &"quill"]
const MARK_CELL: int = 12

## Cell sizes (game px).
const PROP_SIZE := Vector2i(44, 36)
const LAIR_SIZE := Vector2i(128, 76)
const FINAL_SIZE := Vector2i(64, 60)
const ICON_SIZE := Vector2i(16, 16)
const REWARD_SIZE := Vector2i(12, 12)
const VIGNETTE_SIZE := Vector2i(148, 76)
## Sign and title card sizes, and the free board area for text on each.
const SIGN_SIZE := Vector2i(232, 54)
const SIGN_TEXT := Rect2i(42, 16, 148, 24)
const CARD_SIZE := Vector2i(328, 78)
const CARD_TEXT := Rect2i(42, 24, 244, 40)

## Flame strips: [texture index, frame size, frame count].
const CAMPFIRE: int = 0
const BRAZIER: int = 1
const CANDLE: int = 2
const FLAME_FRAMES: Array[Vector3i] = [Vector3i(12, 16, 8), Vector3i(8, 12, 6), Vector3i(3, 4, 6)]
## Where the hearth's flame stands on its prop (x from the prop's left, y from its top).
const HEARTH_FIRE := Vector2i(20, 32)
## Brazier bowls on the lair prop (flame foot, from the prop's top-left).
const LAIR_BRAZIERS: Array[Vector2i] = [Vector2i(21, 54), Vector2i(109, 54)]

const _CHAMBERS: Array[Texture2D] = [
	preload("res://assets/art/map/prop_map-chambers_act1_264x108.png"),
	preload("res://assets/art/map/prop_map-chambers_act2_264x108.png"),
	preload("res://assets/art/map/prop_map-chambers_act3_264x108.png"),
]
const _LAIRS: Array[Texture2D] = [
	preload("res://assets/art/map/prop_map-lair_act1_384x76.png"),
	preload("res://assets/art/map/prop_map-lair_act2_384x76.png"),
	preload("res://assets/art/map/prop_map-lair_act3_384x76.png"),
]
const _FINAL: Texture2D = preload("res://assets/art/map/prop_map-final-hand_act3_192x60.png")
const _SIGNS: Array[Texture2D] = [
	preload("res://assets/art/map/ui_map-act-sign_act1_232x54.png"),
	preload("res://assets/art/map/ui_map-act-sign_act2_232x54.png"),
	preload("res://assets/art/map/ui_map-act-sign_act3_232x54.png"),
]
const _CARDS: Array[Texture2D] = [
	preload("res://assets/art/map/ui_map-act-card_act1_328x78.png"),
	preload("res://assets/art/map/ui_map-act-card_act2_328x78.png"),
	preload("res://assets/art/map/ui_map-act-card_act3_328x78.png"),
]
const _VIGNETTES: Array[Texture2D] = [
	preload("res://assets/art/map/ui_map-vignettes_act1_1332x76.png"),
	preload("res://assets/art/map/ui_map-vignettes_act2_1332x76.png"),
	preload("res://assets/art/map/ui_map-vignettes_act3_1332x76.png"),
]
const _FLAMES: Array[Texture2D] = [
	preload("res://assets/art/map/vfx_map-campfire_strip08.png"),
	preload("res://assets/art/map/vfx_map-brazier_strip06.png"),
	preload("res://assets/art/map/vfx_map-candle_strip06.png"),
]
const _MARKS: Texture2D = preload("res://assets/art/map/prop_map-marks_96x12.png")
## The hero's 1x map figure (hand-placed by assets/art/map/_src/hero.py
## after the Newcomer's design): 32 x 36 cells, feet at the anchor. Every
## class figure shares the cell and the anchor ([constant HERO_FIGURES]).
const HERO_CELL := Vector2i(32, 36)
const HERO_ANCHOR := Vector2i(16, 35)
## Map figure animations: name -> [strip, frames, fps, loop] (art bible
## 5.5: idle 150 ms frames with breathing and scarf drift, run 80 ms).
const HERO_ANIMS: Dictionary = {
	&"idle": [preload("res://assets/art/map/char_newcomer-map_idle_strip04.png"), 4, 1000.0 / 150.0, true],
	&"run": [preload("res://assets/art/map/char_newcomer-map_run_strip08.png"), 8, 12.5, true],
	&"fall": [preload("res://assets/art/map/char_newcomer-map_fall_strip02.png"), 2, 12.5, true],
}
## The leading hand of each map figure frame (facing right), as an offset in
## game px from the feet (the node's origin): the lantern's bail hangs from
## it. Kept in step with assets/art/map/_src/hero.py (HANDS).
const HERO_HANDS: Dictionary = {
	&"idle": [Vector2i(6, -15), Vector2i(6, -15), Vector2i(6, -14), Vector2i(6, -14)],
	&"run": [Vector2i(7, -16), Vector2i(7, -15), Vector2i(7, -16), Vector2i(7, -17), Vector2i(7, -16), Vector2i(7, -15), Vector2i(7, -16), Vector2i(7, -17)],
	&"fall": [Vector2i(6, -14), Vector2i(6, -14)],
}
## The Hedge Witch's map figure (assets/art/map/_src/witch.py): the same
## cell, anchor, animations and timings as the Newcomer's.
const WITCH_ANIMS: Dictionary = {
	&"idle": [preload("res://assets/art/map/char_hedge-witch-map_idle_strip04.png"), 4, 1000.0 / 150.0, true],
	&"run": [preload("res://assets/art/map/char_hedge-witch-map_run_strip08.png"), 8, 12.5, true],
	&"fall": [preload("res://assets/art/map/char_hedge-witch-map_fall_strip02.png"), 2, 12.5, true],
}
## Where her lantern hangs: the tip of the crook on each frame (facing
## right, from the feet). Kept in step with witch.py (HANDS).
const WITCH_HANDS: Dictionary = {
	&"idle": [Vector2i(11, -30), Vector2i(11, -30), Vector2i(11, -30), Vector2i(11, -30)],
	&"run": [Vector2i(12, -30), Vector2i(12, -29), Vector2i(12, -30), Vector2i(12, -31), Vector2i(12, -30), Vector2i(12, -29), Vector2i(12, -30), Vector2i(12, -31)],
	&"fall": [Vector2i(11, -30), Vector2i(11, -30)],
}
## The map figure every class without its own wears.
const HERO_DEFAULT: StringName = &"newcomer"
## Map figures by the class's sprite entity ([method PlayerClasses.sprite_entity]):
## "anims" as [constant HERO_ANIMS], "hands" as [constant HERO_HANDS].
const HERO_FIGURES: Dictionary = {
	&"newcomer": {"anims": HERO_ANIMS, "hands": HERO_HANDS},
	&"hedge_witch": {"anims": WITCH_ANIMS, "hands": WITCH_HANDS},
}
const _ICONS: Texture2D = preload("res://assets/art/map/icon_map-chambers_160x16.png")
const _REWARDS: Texture2D = preload("res://assets/art/map/icon_map-rewards_96x12.png")


# --- Pure layout ----------------------------------------------------------------

## Size of the prop of [param type] (ordinary chambers, the lair, the Final Hand).
static func prop_size(type: StringName) -> Vector2i:
	match type:
		&"boss":
			return LAIR_SIZE
		&"final":
			return FINAL_SIZE
	return PROP_SIZE


## Region of [param type] in [param look] on its sheet; an empty rect for an
## unknown type.
static func prop_region(type: StringName, look: Look) -> Rect2i:
	var row: int = int(look)
	match type:
		&"boss":
			return Rect2i(LAIR_SIZE.x * row, 0, LAIR_SIZE.x, LAIR_SIZE.y)
		&"final":
			return Rect2i(FINAL_SIZE.x * row, 0, FINAL_SIZE.x, FINAL_SIZE.y)
	var col: int = PROP_KINDS.find(type)
	if col < 0:
		return Rect2i()
	return Rect2i(col * PROP_SIZE.x, row * PROP_SIZE.y, PROP_SIZE.x, PROP_SIZE.y)


## Top-left of a prop of [param size] standing bottom-centre on [param base].
static func prop_origin(base: Vector2, size: Vector2i) -> Vector2:
	return (base - Vector2(floorf(size.x * 0.5), size.y)).round()


## Region of the legend icon of [param kind] (unknown kinds use "unknown").
static func icon_region(kind: StringName) -> Rect2i:
	var i: int = ICON_KINDS.find(kind)
	if i < 0:
		i = ICON_KINDS.find(&"unknown")
	return Rect2i(i * ICON_SIZE.x, 0, ICON_SIZE.x, ICON_SIZE.y)


## Region of the reward pip [param kind] (unknown kinds use "loot").
static func reward_region(kind: StringName) -> Rect2i:
	var i: int = REWARD_KINDS.find(kind)
	if i < 0:
		i = REWARD_KINDS.find(&"loot")
	return Rect2i(i * REWARD_SIZE.x, 0, REWARD_SIZE.x, REWARD_SIZE.y)


## Region of the card vignette of [param kind] (unknown kinds use "unknown").
static func vignette_region(kind: StringName) -> Rect2i:
	var i: int = VIGNETTE_KINDS.find(kind)
	if i < 0:
		i = VIGNETTE_KINDS.find(&"unknown")
	return Rect2i(i * VIGNETTE_SIZE.x, 0, VIGNETTE_SIZE.x, VIGNETTE_SIZE.y)


## Region of the mark [param name]; an empty rect for an unknown mark.
static func mark_region(name: StringName) -> Rect2i:
	var i: int = MARK_ORDER.find(name)
	if i < 0:
		return Rect2i()
	var s: Vector2i = MARKS[name]
	return Rect2i(i * MARK_CELL, 0, s.x, s.y)


## The frame of flame strip [param kind] at [param time_s] for [param fps].
static func flame_frame(kind: int, time_s: float, fps: float) -> int:
	var n: int = FLAME_FRAMES[clampi(kind, 0, FLAME_FRAMES.size() - 1)].z
	return posmod(floori(time_s * fps), n)


## Index of [param act] into the per-act sheets.
static func act_index(act: int) -> int:
	return clampi(act, 1, 3) - 1


# --- Textures -------------------------------------------------------------------

## The lair sheet of [param act] (three [constant LAIR_SIZE] cells, one per [enum Look]).
static func lair_sheet(act: int) -> Texture2D:
	return _LAIRS[act_index(act)]


## The vignette sheet of [param act] (the card uses an AtlasTexture on it).
static func vignette_sheet(act: int) -> Texture2D:
	return _VIGNETTES[act_index(act)]


## An AtlasTexture of the card vignette of [param kind] in [param act]. The
## Final Hand is only ever in Act 3, so its vignette always comes from there.
static func vignette_texture(kind: StringName, act: int) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = vignette_sheet(3 if kind == &"final" else act)
	t.region = Rect2(vignette_region(kind))
	return t


## An AtlasTexture of the legend icon of [param kind].
static func icon_texture(kind: StringName) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = _ICONS
	t.region = Rect2(icon_region(kind))
	return t


## An AtlasTexture of the reward pip [param kind].
static func reward_texture(kind: StringName) -> AtlasTexture:
	var t := AtlasTexture.new()
	t.atlas = _REWARDS
	t.region = Rect2(reward_region(kind))
	return t


## The act sign of [param act] (over the cutaway) or its title card when [param card].
static func sign_texture(act: int, card: bool = false) -> Texture2D:
	return _CARDS[act_index(act)] if card else _SIGNS[act_index(act)]


## Region of frame [param frame] in a map figure strip.
static func hero_region(frame: int) -> Rect2i:
	return Rect2i(frame * HERO_CELL.x, 0, HERO_CELL.x, HERO_CELL.y)


## Offset for an AnimatedSprite2D (centered = false) showing the map figure,
## so the feet stand on the row above the node's origin, like every prop.
static func hero_offset() -> Vector2:
	return -Vector2(HERO_ANCHOR) - Vector2(0, 1)


## The map figure worn by the class whose sprite entity is [param entity]
## ("hedge_witch"): its own when [constant HERO_FIGURES] has one, else
## [constant HERO_DEFAULT].
static func hero_figure(entity: String) -> StringName:
	var id := StringName(entity)
	return id if HERO_FIGURES.has(id) else HERO_DEFAULT


## The hero's map figure animations ("idle", "run", "fall") at 1x, for the
## class whose sprite entity is [param entity] (see [method hero_figure]).
static func hero_frames(entity: String = "") -> SpriteFrames:
	var anims: Dictionary = HERO_FIGURES[hero_figure(entity)]["anims"]
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	for anim: StringName in anims:
		var spec: Array = anims[anim]
		sf.add_animation(anim)
		sf.set_animation_speed(anim, float(spec[2]))
		sf.set_animation_loop(anim, bool(spec[3]))
		for i: int in int(spec[1]):
			var t := AtlasTexture.new()
			t.atlas = spec[0] as Texture2D
			t.region = Rect2(hero_region(i))
			sf.add_frame(anim, t)
	return sf


## The lantern anchor of [param anim] frame [param frame] (facing right)
## on the figure of [param entity]: the Newcomer's leading hand, the tip of
## the Witch's crook. The idle's first anchor for an unknown animation or
## frame.
static func hero_hand(anim: StringName, frame: int, entity: String = "") -> Vector2i:
	var table: Dictionary = HERO_FIGURES[hero_figure(entity)]["hands"]
	var hands: Array = table.get(anim, table[&"idle"])
	if hands.is_empty():
		return table[&"idle"][0]
	return hands[clampi(frame, 0, hands.size() - 1)]


## The hero's lantern as [Rect2i, Color] pairs (facing right, offsets from
## the feet like [method hero_hand]): a 1 px Ash bail under [param hand], an
## Ash cap and base, Spark glass round a Candle flame, all in an Ink case,
## 5 px wide, its centre [param swing] px off the hand.
static func lantern_rects(hand: Vector2i, swing: int = 0) -> Array:
	var x: int = hand.x + clampi(swing, -1, 1) - 2
	var y: int = hand.y + 2
	return [
		[Rect2i(hand.x, hand.y + 1, 1, 1), RunPalette.N5],
		[Rect2i(x, y, 5, 6), RunPalette.N1],
		[Rect2i(x + 1, y + 6, 3, 1), RunPalette.N1],
		[Rect2i(x + 1, y, 3, 1), RunPalette.N5],
		[Rect2i(x + 1, y + 2, 3, 2), RunPalette.F6],
		[Rect2i(x + 2, y + 2, 1, 1), RunPalette.N8],
		[Rect2i(x + 1, y + 4, 3, 1), RunPalette.F5],
		[Rect2i(x + 1, y + 5, 3, 1), RunPalette.N5],
	]


# --- Drawing ----------------------------------------------------------------------

## Draws the prop of [param type] standing on [param base] (bottom centre).
static func draw_prop(ci: CanvasItem, type: StringName, base: Vector2, act: int, look: Look, modulate: Color = Color.WHITE) -> void:
	var region: Rect2i = prop_region(type, look)
	if region.size == Vector2i.ZERO:
		return
	var tex: Texture2D = _prop_sheet(type, act)
	ci.draw_texture_rect_region(tex, Rect2(prop_origin(base, region.size), Vector2(region.size)), Rect2(region), modulate)


## Draws the legend icon of [param kind] centred on [param centre].
static func draw_icon(ci: CanvasItem, kind: StringName, centre: Vector2, modulate: Color = Color.WHITE) -> void:
	var r: Rect2i = icon_region(kind)
	ci.draw_texture_rect_region(_ICONS, Rect2((centre - Vector2(r.size) * 0.5).round(), Vector2(r.size)), Rect2(r), modulate)


## Draws the mark [param name] with its top-left at [param pos]; [param flip_h]
## and [param flip_v] mirror it (cursor corners).
static func draw_mark(ci: CanvasItem, name: StringName, pos: Vector2, modulate: Color = Color.WHITE, flip_h: bool = false, flip_v: bool = false) -> void:
	var r: Rect2i = mark_region(name)
	if r.size == Vector2i.ZERO:
		return
	var size := Vector2(r.size)
	var dest := Rect2(pos.round(), size)
	if flip_h:
		dest.position.x += size.x
		dest.size.x = -size.x
	if flip_v:
		dest.position.y += size.y
		dest.size.y = -size.y
	ci.draw_texture_rect_region(_MARKS, dest, Rect2(r), modulate)


## Draws flame strip [param kind] with its foot centred on [param foot].
static func draw_flame(ci: CanvasItem, kind: int, foot: Vector2, time_s: float, fps: float = 10.0) -> void:
	var f: Vector3i = FLAME_FRAMES[clampi(kind, 0, FLAME_FRAMES.size() - 1)]
	var frame: int = flame_frame(kind, time_s, fps)
	var pos: Vector2 = (foot - Vector2(floorf(f.x * 0.5), f.y)).round()
	ci.draw_texture_rect_region(_FLAMES[kind], Rect2(pos, Vector2(f.x, f.y)), Rect2(frame * f.x, 0, f.x, f.y))


static func _prop_sheet(type: StringName, act: int) -> Texture2D:
	match type:
		&"boss":
			return _LAIRS[act_index(act)]
		&"final":
			return _FINAL
	return _CHAMBERS[act_index(act)]
