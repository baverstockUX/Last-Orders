class_name UiPalette
extends RefCounted
## The art bible master palette (art-bible.md section 4.1) and the UI's
## semantic colours (section 4.3), with a colour-blind safe alternate set.
##
## Views read colours from here, never from literals. Semantic lookups go
## through [method semantic] so the colour-blind palette swap
## (save-and-settings.md "Colour-blind safe palette") changes them in one place.
## [codeblock]
## label.add_theme_color_override("font_color", UiPalette.semantic(&"crit", cb))
## [/codeblock]

# Neutrals
const INK := Color("#0E0A12")
const SOOT := Color("#1C1622")
const UMBRA := Color("#2E2536")
const DUSK := Color("#463B4F")
const ASH := Color("#6A5E6E")
const PEWTER := Color("#988C94")
const BONE := Color("#CBBFB8")
const CANDLE := Color("#F4EDE1")
# Oak and skin
const CHAR := Color("#3A1F1A")
const DARK_OAK := Color("#5C3324")
const OAK := Color("#85502F")
const TAN := Color("#B07444")
const HONEY := Color("#D9A066")
const STRAW := Color("#F2CF8C")
# Ember
const WINE := Color("#4A1420")
const BLOOD := Color("#7A1F2B")
const EMBER_RED := Color("#B3322F")
const FLAME := Color("#E0602F")
const GOLD := Color("#F7A13B")
const SPARK := Color("#FFE27A")
# Stone and night
const DEEP := Color("#142033")
const SLATE := Color("#1F3550")
const STEEL := Color("#2F5470")
const DAMP := Color("#4C7F94")
const FROST := Color("#7FB3B8")
const ICE := Color("#C2E3DC")
# Moss
const MOSS_DARK := Color("#25381F")
const MOSS := Color("#4F6B2E")
const LICHEN := Color("#94B04A")
# Arcane
const ARCANE_DEEP := Color("#3D2459")
const ARCANE := Color("#6B3F8C")
const ARCANE_LIGHT := Color("#A574C9")
# Hearthlight accent ramp (allowed in UI). H1 and H2 are kit shadows and the
# Hearthlight ribbon's cloth; [member ramps] starts the family at H3.
const HEARTH_1 := Color("#2A140F")
const HEARTH_2 := Color("#5E2A12")
const HEARTH_3 := Color("#A84A18")
const HEARTH_4 := Color("#E07B23")
const HEARTH_5 := Color("#FFB54D")
const HEARTH_6 := Color("#FFE8B0")

## Default semantic colours (art bible 4.3).
const SEMANTIC: Dictionary[StringName, Color] = {
	&"crit": GOLD,
	&"crit_hi": SPARK,
	&"fumble": PEWTER,
	&"success": LICHEN,
	&"failure": EMBER_RED,
	&"hp": BLOOD,
	&"hp_back": WINE,
	&"hp_chip": STRAW,
	&"mana": DAMP,
	&"mana_back": DEEP,
	&"xp": HONEY,
	&"hostile": EMBER_RED,
	&"rarity_common": PEWTER,
	&"rarity_uncommon": FROST,
	&"rarity_rare": GOLD,
	&"rarity_boss": SPARK,
	&"text": CANDLE,
	&"text_dim": BONE,
	&"damage_taken": EMBER_RED,
}

## Colour-blind safe overrides: blue and orange families stay apart under
## deuteranopia, protanopia and tritanopia; shapes and words still back
## every pair (hud-and-menus.md rule 2).
const SEMANTIC_SAFE: Dictionary[StringName, Color] = {
	&"crit": SPARK,
	&"fumble": ASH,
	&"success": FROST,
	&"failure": FLAME,
	&"hp": FLAME,
	&"hp_back": CHAR,
	&"mana": ICE,
	&"hostile": FLAME,
	&"rarity_uncommon": ICE,
	&"damage_taken": FLAME,
}


## The colour for semantic [param key]; [param safe] picks the colour-blind
## safe set where it overrides. Unknown keys return Candle.
static func semantic(key: StringName, safe: bool = false) -> Color:
	if safe and SEMANTIC_SAFE.has(key):
		return SEMANTIC_SAFE[key]
	return SEMANTIC.get(key, CANDLE)


## Frame colour for a relic rarity id ("common", "uncommon", "rare", "boss").
static func rarity(rarity_id: String, safe: bool = false) -> Color:
	return semantic(StringName("rarity_" + rarity_id), safe)


# ------------------------------------------------------------ stat colours

## One key colour per stat (art bible 4.3 "Stats", hud-and-menus.md rule 16):
## Might Flame F4, Finesse Frost C5, Wits Arcane light A3 (A2 stays the
## icon's shading), Charm Honey W5. A stat colour is only ever drawn on
## [constant STAT_GROUND] or inside an Ink outline, never straight on
## parchment, so every one reads on oak, parchment and Soot alike (each
## clears WCAG AA body text on Soot). None is a reserved colour: Gold, Spark
## and Candle stay crits and the d20, Ember red damage and failure, Lichen
## success. The same colours in the colour-blind safe palette: the stat icon
## and its name always go with the colour.
const STAT_COLOURS: Dictionary[StringName, Color] = {
	&"might": FLAME, &"finesse": FROST, &"wits": ARCANE_LIGHT, &"charm": HONEY,
}
## The plate every stat colour sits on (a stat chip's face).
const STAT_GROUND := SOOT


## The key colour of [param stat_id] (&"might", &"finesse", &"wits",
## &"charm"); Bone for anything else (a neutral mark).
static func stat(stat_id: StringName) -> Color:
	return STAT_COLOURS.get(stat_id, BONE)


# ------------------------------------------------------------ text contrast

## WCAG 2.1 AA minimum contrast for body text.
const AA_BODY: float = 4.5
## WCAG 2.1 AA minimum contrast for large text (18 px and up, or 14 px bold).
const AA_LARGE: float = 3.0

## Palette families from dark to light. [method readable_on] walks along a
## colour's own family, so a fix keeps the hue the designer chose.
static var ramps: Array[PackedColorArray] = [
	PackedColorArray([INK, SOOT, UMBRA, DUSK, ASH, PEWTER, BONE, CANDLE]),
	PackedColorArray([CHAR, DARK_OAK, OAK, TAN, HONEY, STRAW]),
	PackedColorArray([WINE, BLOOD, EMBER_RED, FLAME, GOLD, SPARK]),
	PackedColorArray([HEARTH_3, HEARTH_4, HEARTH_5, HEARTH_6]),
	PackedColorArray([DEEP, SLATE, STEEL, DAMP, FROST, ICE]),
	PackedColorArray([MOSS_DARK, MOSS, LICHEN]),
	PackedColorArray([ARCANE_DEEP, ARCANE, ARCANE_LIGHT]),
]


## WCAG relative luminance of [param c] (alpha ignored).
static func luminance(c: Color) -> float:
	var ch: Array[float] = [c.r, c.g, c.b]
	for i: int in 3:
		ch[i] = ch[i] / 12.92 if ch[i] <= 0.03928 else pow((ch[i] + 0.055) / 1.055, 2.4)
	return 0.2126 * ch[0] + 0.7152 * ch[1] + 0.0722 * ch[2]


## WCAG contrast ratio between [param a] and [param b], 1.0 to 21.0.
static func contrast_ratio(a: Color, b: Color) -> float:
	var la: float = luminance(a)
	var lb: float = luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## A palette colour for text in [param fg]'s family that reaches
## [param min_ratio] against [param bg]: [param fg] itself when it already
## passes, else the nearest lighter (dark background) or darker (light
## background) step of its ramp, else Candle or Ink, whichever contrasts more.
## [codeblock]
## UiPalette.readable_on(UiPalette.EMBER_RED, UiPalette.SOOT)  # FLAME
## [/codeblock]
static func readable_on(fg: Color, bg: Color, min_ratio: float = AA_BODY) -> Color:
	if contrast_ratio(fg, bg) >= min_ratio:
		return fg
	var lighter: bool = luminance(bg) < 0.18
	for ramp: PackedColorArray in ramps:
		var i: int = ramp.find(fg)
		if i < 0:
			continue
		var step: int = 1 if lighter else -1
		var j: int = i + step
		while j >= 0 and j < ramp.size():
			if contrast_ratio(ramp[j], bg) >= min_ratio:
				return ramp[j]
			j += step
		break
	return CANDLE if contrast_ratio(CANDLE, bg) >= contrast_ratio(INK, bg) else INK


## Red meanings whose text walk stops at Flame F4 on a dark panel: the next
## rungs, Gold and Spark, mean a crit (art bible 4.3 amendment).  # [lane:screens]
const RED_TEXT_KEYS: Array[StringName] = [&"hostile", &"failure", &"damage_taken"]  # [lane:screens]


## [method semantic] for text drawn on [param bg]: the same meaning, nudged
## along its ramp until it passes WCAG AA for body text. Hostile, failure and
## damage text never walks past Flame F4 into the crit colours: on Umbra, where
## F4 is 4.1:1, that text must be large (AA large, 3:1).
static func semantic_text(key: StringName, bg: Color, safe: bool = false) -> Color:
	var c: Color = readable_on(semantic(key, safe), bg)
	if key in RED_TEXT_KEYS and luminance(bg) < 0.18 and c in [GOLD, SPARK, CANDLE]:  # [lane:screens]
		return FLAME  # [lane:screens]
	return c


## The one text colour for Embers amounts (art bible 4.1 and 7): Flame F4,
## the colour of the ember icon. Gold means coin and crit, Candle the player's
## own effects, so neither carries Embers.  # [lane:screens]
const EMBERS_TEXT := FLAME  # [lane:screens]


## [constant EMBERS_TEXT] for an Embers amount drawn on [param bg]. Flame
## whenever it passes AA ([constant AA_LARGE] for [param large] text, Jersey 15
## or bigger; [constant AA_BODY] otherwise): Flame on Umbra is 4.1:1 (large
## only), on Soot 5.0:1. Where Flame fails, the walk never lands on Gold or
## Spark (crits): Candle instead on a dark ground.  # [lane:screens]
static func embers_text(bg: Color, large: bool = true) -> Color:  # [lane:screens]
	var need: float = AA_LARGE if large else AA_BODY
	if contrast_ratio(EMBERS_TEXT, bg) >= need:
		return EMBERS_TEXT
	var c: Color = readable_on(EMBERS_TEXT, bg, need)
	return CANDLE if c in [GOLD, SPARK] else c
