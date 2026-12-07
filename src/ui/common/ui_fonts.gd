class_name UiFonts
extends RefCounted
## The UI's one font switch, [code]ui.fonts.style[/code] in
## data/balance/ui.json (art bible section 7, typography table):
## [br]- [code]"pixel"[/code]: the bible's table. Body text, rules
##   text and numbers in the pixel body font (Pixelify Sans Grid, the bible's
##   named fallback for monogram, rebuilt on a whole-pixel grid by
##   assets/art/ui/_source/prep_pixel_fonts.py); short titles in Jacquard 12
##   at 12 px or 24 px.
## [br]- [code]"jersey"[/code] (default): the pixel style with a chunkier, taller
##   pixel face: wherever the pixel style sets Pixelify Sans Grid at 1x, 2x
##   or 3x, Jersey 10, 15 or 20 Grid (cap height 10, 15, 20 px; two pixel
##   stems; by the designer of Jacquard 12). Headings (tip card titles,
##   ribbons, small banners) are Jersey too; only the large [code]title[/code]
##   role (always 2x, cap 24 px) stays in Jacquard 12 ([constant JERSEY_HEADINGS]).
## [br]- [code]"mixed"[/code]: Jacquard 12 titles and pixel numbers (HUD text
##   and counters), with the smooth font for body text.
## [br]- [code]"smooth"[/code]: exactly the look before the switch existed:
##   Godot's default font at the old role sizes.
##
## [UiThemeBuilder] calls [method apply] whenever the theme is built or its
## Text size changes, so every Label, Button, RichTextLabel and theme
## variation under the shared theme follows the switch. Screens never set a
## font: they pick a theme type variation. Text drawn in code takes its font
## from [method font_for] and its size from [method UiThemeBuilder.role_size].
##
## [b]Crisp pixel text.[/b] A pixel font only renders crisp at whole multiples
## of its native size (the size at which one font pixel is one game pixel on
## the 640 x 360 grid): 11 for the body font (cap height 7 px), 21 for
## Jacquard 12 (cap height 12 px). Both fonts import with antialiasing,
## hinting and subpixel positioning off, and are given a fixed size with
## integer-only scaling, so any size a screen asks for lands on the nearest
## whole multiple and every glyph pixel is a whole art pixel (3 x 3 screen
## pixels in the 1920 x 1080 window).
##
## [b]Text size rule (125% and 150%).[/b] For a role set in a pixel font, the
## size is the whole multiple of the font's native size whose cap height is
## nearest to the cap height the smooth font would have for that role at the
## same Text size (ties step up); Jacquard 12 never goes past 2x (24 px).
## So at 100% body, micro and HUD text are 1x and titles 1x or 2x; at 125%
## body and HUD text step to 2x while micro text and headings stay 1x; at
## 150% everything is 2x (big numbers 3x).
## [codeblock]
## UiFonts.apply(theme, UiFonts.live_style(), 125)
## var f: Font = UiFonts.font_for(&"heading")       # Jacquard 12 in pixel style
## var px: int = UiFonts.size_for(&"body", &"pixel", 150)  # 22
## [/codeblock]

const PIXEL: StringName = &"pixel"
const JERSEY_STYLE: StringName = &"jersey"
const MIXED: StringName = &"mixed"
const SMOOTH: StringName = &"smooth"
## Every style, in the order a comparison sheet shows them.
const STYLES: Array[StringName] = [PIXEL, JERSEY_STYLE, MIXED, SMOOTH]
## The style when ui.json does not name one (Christian's pick, 2026-12-07:
## the bible's pixel look, in the more readable Jersey 10 for everyday text).
const DEFAULT_STYLE: StringName = JERSEY_STYLE

## Font families a role can use.
const BODY: StringName = &"body_font"
const TITLE: StringName = &"title_font"
const JERSEY: StringName = &"jersey_font"
const JERSEY15: StringName = &"jersey15_font"
const JERSEY20: StringName = &"jersey20_font"
## The Jersey face that stands in for Pixelify Sans Grid at each whole
## multiple (1x, 2x, 3x and up): the same design drawn on a finer grid, so
## the jersey style keeps one look at every size.
const JERSEY_BY_MULTIPLE: Array[StringName] = [JERSEY, JERSEY15, JERSEY20]
const SMOOTH_FAMILY: StringName = &"smooth_font"

const BODY_PATH: String = "res://assets/art/ui/fonts/pixelify_sans/PixelifySans-Grid.ttf"
const TITLE_PATH: String = "res://assets/art/ui/fonts/jacquard12/Jacquard12-Regular.ttf"
const JERSEY_PATH: String = "res://assets/art/ui/fonts/jersey10/Jersey10-Grid.ttf"
const JERSEY15_PATH: String = "res://assets/art/ui/fonts/jersey10/Jersey15-Grid.ttf"
const JERSEY20_PATH: String = "res://assets/art/ui/fonts/jersey10/Jersey20-Grid.ttf"

## Native size (one font pixel = one game pixel) and cap height in game px.
const NATIVE: Dictionary[StringName, int] = {BODY: 11, TITLE: 21, JERSEY: 19, JERSEY15: 27, JERSEY20: 34}
const CAP_PX: Dictionary[StringName, int] = {BODY: 7, TITLE: 12, JERSEY: 10, JERSEY15: 15, JERSEY20: 20}
## Largest multiple per family (bible: Jacquard 12 at 12 px or 24 px only).
const MAX_MULTIPLE: Dictionary[StringName, int] = {BODY: 4, TITLE: 2, JERSEY: 1, JERSEY15: 1, JERSEY20: 1}
## Cap height of the smooth default font (Open Sans) as a share of its size.
const SMOOTH_CAP_RATIO: float = 0.714
## How far descenders (p, g, y) reach below the baseline: game px per
## multiple for the pixel fonts, a share of the size for the smooth font.
const DESC_PX: Dictionary[StringName, int] = {BODY: 2, TITLE: 3, JERSEY: 2, JERSEY15: 4, JERSEY20: 5}
const SMOOTH_DESC_RATIO: float = 0.24

## The family each text role uses, per style. Roles are those of
## [constant UiThemeBuilder.ROLE_SIZES]: [code]number[/code] is big counters,
## [code]subheading[/code] names and headings that may run past four words
## (card names, ledger entries), which stay in the readable body font.
const FAMILIES: Dictionary = {
	PIXEL: {&"micro": BODY, &"body": BODY, &"hud": BODY, &"number": BODY, &"subheading": BODY, &"heading": TITLE, &"title": TITLE},
	# Jersey 10 at Text size 100% ([method family] picks Jersey 15 or 20
	# wherever the pixel style would set Pixelify at 2x or 3x).
	JERSEY_STYLE: {&"micro": JERSEY, &"body": JERSEY, &"hud": JERSEY, &"number": JERSEY15, &"subheading": JERSEY15, &"heading": JERSEY15, &"title": TITLE},
	MIXED: {&"micro": SMOOTH_FAMILY, &"body": SMOOTH_FAMILY, &"hud": BODY, &"number": BODY, &"subheading": SMOOTH_FAMILY, &"heading": TITLE, &"title": TITLE},
	SMOOTH: {&"micro": SMOOTH_FAMILY, &"body": SMOOTH_FAMILY, &"hud": SMOOTH_FAMILY, &"number": SMOOTH_FAMILY, &"subheading": SMOOTH_FAMILY, &"heading": SMOOTH_FAMILY, &"title": SMOOTH_FAMILY},
}

## The typography rule (polish round 4, ui.json "fonts" _comment): in the
## jersey style these roles are set in Jersey, not Jacquard 12. Blackletter
## at 1x (cap 12 px) is hard to read in a tip card title, a small banner or
## a ribbon, so it is kept for the [code]title[/code] role alone, which is
## always 2x (cap 24 px): screen titles and names at title size.
const JERSEY_HEADINGS: Array[StringName] = [&"heading"]

## Debug-only command line override for comparison shots: --font-style=mixed
const ARG_PREFIX: String = "--font-style="

static var _fonts: Dictionary = {}
static var _smooth: Font = null
static var _override: StringName = &""
static var _override_read: bool = false


## The style named by [param cfg] (ui.json's "fonts" section), or
## [constant DEFAULT_STYLE] when it is missing or unknown.
static func style_from(cfg: Dictionary) -> StringName:
	var s := StringName(str(cfg.get("style", DEFAULT_STYLE)))
	return s if STYLES.has(s) else DEFAULT_STYLE


## The style in use: a debug build's [code]--font-style=[/code] argument,
## else ui.json's [code]ui.fonts.style[/code], else the default.
static func live_style() -> StringName:
	if not _override_read:
		_override_read = true
		if OS.is_debug_build():
			for arg: String in OS.get_cmdline_user_args():
				if arg.begins_with(ARG_PREFIX):
					var s := StringName(arg.trim_prefix(ARG_PREFIX))
					if STYLES.has(s):
						_override = s
	return _override if _override != &"" else _config_style()


static func _config_style() -> StringName:
	var db: Object = _game_db()
	if db == null:
		return DEFAULT_STYLE
	var cfg: Variant = db.call(&"balance_value", "ui", "fonts", {})
	return style_from(cfg as Dictionary if cfg is Dictionary else {})


## The family ([constant BODY], [constant TITLE], [constant JERSEY] or
## [constant SMOOTH_FAMILY]) of text [param role] in [param style] at Text
## size [param pct] (the player's when -1). Unknown roles read as body text.
## Only the jersey style depends on the Text size: it picks the Jersey face
## by the multiple the pixel style would use (see [constant JERSEY_BY_MULTIPLE]).
static func family(role: StringName, style: StringName, pct: int = -1) -> StringName:
	var table: Dictionary = FAMILIES.get(style, FAMILIES[DEFAULT_STYLE])
	if style == JERSEY_STYLE:
		# Wherever the pixel style sets Pixelify Sans Grid at k x, the jersey
		# style sets the Jersey face drawn for that size (cap 10, 15, 20 px
		# against Pixelify's 7, 14, 21); headings follow the same ladder and
		# only the 2x title role stays in Jacquard 12.
		var pf: StringName = FAMILIES[PIXEL].get(role, FAMILIES[PIXEL][&"body"])
		if pf != BODY and not JERSEY_HEADINGS.has(role):
			return pf
		var at: int = pct if pct > 0 else UiThemeBuilder.live_text_pct()
		var k: int = multiple(BODY, smooth_size(role, at))
		return JERSEY_BY_MULTIPLE[clampi(k, 1, JERSEY_BY_MULTIPLE.size()) - 1]
	return table.get(role, table[&"body"])


## True when [param role] is set in a pixel font in [param style].
static func is_pixel(role: StringName, style: StringName, pct: int = -1) -> bool:
	return family(role, style, pct) != SMOOTH_FAMILY


## The font for text [param role] in [param style] (the live style when
## empty). Smooth roles get Godot's own default font.
static func font_for(role: StringName, style: StringName = &"", pct: int = -1) -> Font:
	var s: StringName = style if style != &"" else live_style()
	return family_font(family(role, s, pct))


## The font of [param fam]: the configured pixel body font, Jacquard 12, or
## the smooth default font.
static func family_font(fam: StringName) -> Font:
	match fam:
		BODY:
			return _pixel_font(BODY, BODY_PATH)
		TITLE:
			return _pixel_font(TITLE, TITLE_PATH)
		JERSEY:
			return _pixel_font(JERSEY, JERSEY_PATH)
		JERSEY15:
			return _pixel_font(JERSEY15, JERSEY15_PATH)
		JERSEY20:
			return _pixel_font(JERSEY20, JERSEY20_PATH)
	return smooth_font()


## Godot's own default font (the "smooth" look), as it was before this class
## replaced the engine fallback.
static func smooth_font() -> Font:
	if _smooth == null:
		_smooth = ThemeDB.fallback_font
	return _smooth


## The font size of [param role] (see [constant UiThemeBuilder.ROLE_SIZES]
## plus [code]number[/code]) in [param style] at Text size [param pct]. Smooth
## roles keep the old sizes; pixel roles follow the class's Text size rule.
static func size_for(role: StringName, style: StringName, pct: int = 100) -> int:
	var smooth_px: int = smooth_size(role, pct)
	var fam: StringName = family(role, style, pct)
	if fam == SMOOTH_FAMILY:
		return smooth_px
	return NATIVE[fam] * multiple(fam, smooth_px)


## The old (smooth) size of [param role] at Text size [param pct].
static func smooth_size(role: StringName, pct: int = 100) -> int:
	var base: int = int(UiThemeBuilder.ROLE_SIZES.get(role, UiThemeBuilder.ROLE_SIZES[&"body"]))
	return maxi(UiThemeBuilder.scaled(base, pct), UiThemeBuilder.MIN_FONT_SIZE)


## The whole multiple of [param fam]'s native size whose cap height is
## nearest to that of the smooth font at [param smooth_px] (ties step up),
## between 1 and the family's maximum.
static func multiple(fam: StringName, smooth_px: int) -> int:
	var target: float = float(smooth_px) * SMOOTH_CAP_RATIO
	var cap: float = float(CAP_PX.get(fam, 7))
	var best: int = 1
	var best_d: float = INF
	for k: int in range(1, int(MAX_MULTIPLE.get(fam, 4)) + 1):
		var d: float = absf(cap * k - target)
		if d <= best_d + 0.0001:
			best = k
			best_d = d
	return best


## The cap height, in viewport px, of text [param role] in [param style] at
## Text size [param pct]: whole art pixels for a pixel font.
static func cap_px(role: StringName, style: StringName, pct: int = 100) -> float:
	var fam: StringName = family(role, style, pct)
	var px: int = size_for(role, style, pct)
	if fam == SMOOTH_FAMILY:
		return px * SMOOTH_CAP_RATIO
	return float(CAP_PX[fam] * floori(float(px) / NATIVE[fam]))


## How far, in viewport px, the descenders of text [param role] in
## [param style] reach below the baseline at Text size [param pct].
static func descender_px(role: StringName, style: StringName, pct: int = 100) -> float:
	var fam: StringName = family(role, style, pct)
	var px: int = size_for(role, style, pct)
	if fam == SMOOTH_FAMILY:
		return px * SMOOTH_DESC_RATIO
	return float(DESC_PX[fam] * floori(float(px) / NATIVE[fam]))


## True when [param font] is one of the pixel fonts (a fixed native size,
## drawn only at whole multiples of it).
static func is_pixel_font(font: Font) -> bool:
	var ff := font as FontFile
	return ff != null and ff.fixed_size > 0


## The crisp size nearest to [param px] for [param font]: for a pixel font
## the nearest whole multiple of its native size (1x at least), so text
## drawn in code lands on whole art pixels; any other font keeps [param px].
static func crisp_size(font: Font, px: int) -> int:
	if not is_pixel_font(font):
		return px
	var native: int = (font as FontFile).fixed_size
	return native * maxi(1, roundi(float(px) / native))


## The cap height of [param font] drawn at [param px], in viewport px:
## whole art pixels for a pixel font.
static func font_cap(font: Font, px: int) -> float:
	if not is_pixel_font(font):
		return px * SMOOTH_CAP_RATIO
	var native: int = (font as FontFile).fixed_size
	var fam: StringName = BODY
	for k: StringName in NATIVE:
		if NATIVE[k] == native:
			fam = k
	return float(CAP_PX[fam] * floori(float(crisp_size(font, px)) / native))


## Sets fonts and sizes for every themed type on [param t] for
## [param style] at Text size [param pct], and points the engine's fallback
## font (used by text drawn in code and by Controls outside the theme) at
## the style's body font.
static func apply(t: Theme, style: StringName, pct: int) -> void:
	var body: Font = font_for(&"body", style, pct)
	var pixel_body: bool = is_pixel(&"body", style, pct)
	t.default_font = body if pixel_body else null
	t.default_font_size = size_for(&"body", style, pct)
	for type_name: StringName in UiThemeBuilder.TYPE_ROLES:
		var role: StringName = UiThemeBuilder.TYPE_ROLES[type_name]
		t.set_font_size(&"font_size", type_name, size_for(role, style, pct))
		if is_pixel(role, style, pct):
			t.set_font(&"font", type_name, font_for(role, style, pct))
		elif t.has_font(&"font", type_name):
			t.clear_font(&"font", type_name)
	# The smooth HUD keeps its tabular figures.
	if not is_pixel(&"hud", style):
		t.set_font(&"font", &"LabelHud", UiThemeBuilder.numeric_font())
	if not is_pixel(&"number", style):
		t.set_font(&"font", &"LabelNumber", UiThemeBuilder.numeric_font())
	t.set_font_size(&"title_font_size", &"Window", size_for(&"heading", style, pct))
	for item: StringName in [&"normal_font", &"bold_font", &"italics_font", &"bold_italics_font", &"mono_font"]:
		if pixel_body:
			t.set_font(item, &"RichTextLabel", body)
		elif t.has_font(item, &"RichTextLabel"):
			t.clear_font(item, &"RichTextLabel")
	for item: StringName in [&"normal_font_size", &"bold_font_size", &"italics_font_size", &"bold_italics_font_size", &"mono_font_size"]:
		t.set_font_size(item, &"RichTextLabel", size_for(&"body", style, pct))
	_apply_world_text(t, style)
	install_fallback(style, pct)


## Points [code]ThemeDB.fallback_font[/code] at [param style]'s body font
## (the smooth default font in the mixed and smooth styles).
## Only while a game scene is running: unit tests (no current scene) keep
## the engine's own fallback, so their text metrics never depend on which
## test happened to build a theme first.
static func install_fallback(style: StringName, pct: int = -1) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.current_scene == null:
		return
	var smooth: Font = smooth_font()
	ThemeDB.fallback_font = font_for(&"body", style, pct) if is_pixel(&"body", style, pct) else smooth


## Text over the game world or on bright art: the smooth style keeps its
## Ink outline and soft shadow; a pixel font gets a crisp 1 game px Ink drop
## shadow instead (an engine outline on a fixed-size pixel font is drawn one
## font pixel off, so it is not used).
static func _apply_world_text(t: Theme, style: StringName) -> void:
	var outlined: Dictionary[StringName, StringName] = {
		&"LabelTitle": &"title", &"LabelHud": &"hud", &"ProgressBar": &"micro", &"LabelCallout": &"number",
	}
	for type_name: StringName in outlined:
		var role: StringName = outlined[type_name]
		if is_pixel(role, style):
			t.set_constant(&"outline_size", type_name, 0)
			t.set_color(&"font_shadow_color", type_name, UiPalette.INK)
			t.set_constant(&"shadow_offset_x", type_name, 1)
			t.set_constant(&"shadow_offset_y", type_name, 1)
			t.set_constant(&"shadow_outline_size", type_name, 0)
			continue
		var w: int = UiThemeBuilder.WORLD_OUTLINE + (1 if type_name == &"LabelTitle" else 0)
		t.set_constant(&"outline_size", type_name, w)
		t.set_color(&"font_outline_color", type_name, UiPalette.INK)
		t.set_color(&"font_shadow_color", type_name, Color(UiPalette.INK, 0.6 if w > 0 else 0.0))
		t.set_constant(&"shadow_offset_x", type_name, 0)
		t.set_constant(&"shadow_offset_y", type_name, 1)
		t.set_constant(&"shadow_outline_size", type_name, UiThemeBuilder.WORLD_OUTLINE if w > 0 else 0)


static func _pixel_font(fam: StringName, path: String) -> Font:
	if _fonts.has(fam):
		return _fonts[fam]
	var f: FontFile = load(path) as FontFile if ResourceLoader.exists(path) else null
	if f == null:
		push_error("UiFonts: missing font %s" % path)
		return smooth_font()
	f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	f.hinting = TextServer.HINTING_NONE
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	f.generate_mipmaps = false
	f.multichannel_signed_distance_field = false
	f.fixed_size = NATIVE[fam]
	f.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY
	# No explicit fallback font: a font's line metrics are the largest of its
	# fallback chain, so a smooth fallback would stretch every pixel line to
	# the smooth font's height. Both fonts cover every character the game's
	# text uses (ASCII plus a few symbols); anything rarer comes from the
	# system's fonts on desktop.
	f.fallbacks = []
	_fonts[fam] = f
	return f


static func _game_db() -> Object:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	var gd: Node = tree.root.get_node_or_null(^"GameData")
	if gd == null or not (&"db" in gd):
		return null
	var db: Object = gd.get(&"db") as Object
	if db == null or not db.has_method(&"balance_value"):
		return null
	if db.has_method(&"is_loaded") and not bool(db.call(&"is_loaded")):
		return null
	return db
