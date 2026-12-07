class_name SpellBadge
extends Control
## The held spell's readiness beside the mana bar (hud-and-menus.md rule 3,
## Mana): the spell's 12 px [HudGlyphs] glyph, lit while the hero's mana
## covers the spell's cost and dimmed to the neutral ramp while it does not
## (shape and brightness, never colour alone). When mana reaches the cost
## the glyph glints once: a solid Candle frame, then a small sparkle at its
## corner ([member glint] runs 1 to 0; [Hud] leaves it at 0 with Reduce
## flashing). Spells have no cooldown in data (spells.json cooldown_s is 0),
## so readiness is mana only.
## [codeblock]
## var badge := SpellBadge.new()
## badge.glyph = &"flame"
## badge.castable = SpellBadge.is_ready(mana, cost)
## [/codeblock]

## The glyph shown (a key of [constant HudGlyphs.GLYPHS]).
var glyph: StringName = &"spark":
	set(v):
		if v != glyph:
			glyph = v
			queue_redraw()
## True while the spell can be cast.
var castable: bool = false:
	set(v):
		if v != castable:
			castable = v
			queue_redraw()
## The ready glint, 1 (just became ready) down to 0 (none).
var glint: float = 0.0:
	set(v):
		var before: int = glint_frame(glint)
		glint = clampf(v, 0.0, 1.0)
		if glint_frame(glint) != before:
			queue_redraw()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	custom_minimum_size = Vector2(HudGlyphs.SIZE, HudGlyphs.SIZE)
	size = custom_minimum_size


## True when [param mana] covers a spell costing [param cost] (a negative
## cost means no spell is held: never ready).
static func is_ready(mana: float, cost: float) -> bool:
	return cost >= 0.0 and mana >= cost


## True when the spell has just become castable: the moment for the one-off
## glint and its cue.
static func became_ready(was: bool, now: bool) -> bool:
	return now and not was


## The glint's drawing step for [param value] (1 to 0): 2 the solid Candle
## shape, 1 the corner sparkle, 0 nothing.
static func glint_frame(value: float) -> int:
	if value > 0.5:
		return 2
	return 1 if value > 0.0 else 0


## The glyph for [param spell_id] from the config's "glyphs" map
## (balance.ui.hud.spell), its "default" for any other spell.
static func glyph_for(spell_id: String, cfg: Dictionary) -> StringName:
	var glyphs: Variant = cfg.get("glyphs", {})
	if glyphs is Dictionary:
		var map: Dictionary = glyphs
		return StringName(str(map.get(spell_id, map.get("default", "spark"))))
	return &"spark"


func _draw() -> void:
	var frame: int = glint_frame(glint) if castable else 0
	var look: int = HudGlyphs.DIM
	if castable:
		look = HudGlyphs.SOLID if frame == 2 else HudGlyphs.LIT
	draw_texture(HudGlyphs.texture(glyph, look), Vector2.ZERO)
	if frame == 1:
		# A four-point sparkle on the top-right corner, whole pixels.
		var at := Vector2(HudGlyphs.SIZE - 3, 2)
		draw_rect(Rect2(at.x - 2, at.y, 5, 1), UiPalette.CANDLE)
		draw_rect(Rect2(at.x, at.y - 2, 1, 5), UiPalette.CANDLE)
