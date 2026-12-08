class_name UiThemeBuilder
extends RefCounted
## Builds the game's UI [Theme] (res://assets/ui/theme.tres) in code from the
## shared pixel-art kit ([UiKit], art bible section 7): 9-slice oak panels
## with brass corner fittings, a lighter inset panel, parchment pages with a
## torn 2 px edge (and a burnt one), rarity card frames, nailed plank buttons
## (plain, primary, danger), a hearth-amber focus ring, tabs, a header ribbon, dividers,
## scroll bars, sliders, check boxes, switches, option buttons, tooltips,
## progress bars and felt dice tables. Every frame tiles (never stretches),
## so wood grain and stitching keep their pixel size.
##
## [code]theme_baker.gd[/code] saves the result to theme.tres; the kit PNGs
## and fonts are referenced, not embedded. Fonts and sizes follow the one
## switch [code]ui.fonts.style[/code] (pixel, mixed or smooth; see
## [UiFonts]), applied by [method apply_text_scale] whenever the theme is
## built or the Text size changes. Sizes are viewport px (640x360 base);
## pixel fonts land on whole art pixels, the smooth font is rasterised at the
## screen's own resolution. HUD text uses tabular figures so counting numbers
## do not jiggle.
##
## Type variations a scene can use (set [member Control.theme_type_variation]);
## the full list, with helpers for art drawn in code, is in [UiKit]:
## - PanelContainer: [code]PanelOak[/code] (default look), [code]PanelInset[/code],
##   [code]PanelParchment[/code], [code]PanelParchmentBurnt[/code], [code]PanelNote[/code],
##   [code]PanelTag[/code], [code]PanelRibbon[/code], [code]PanelRibbonHearth[/code],
##   [code]PanelFelt[/code], [code]PanelFeltMoss[/code], [code]PanelCard<Rarity>[/code],
##   [code]PanelClear[/code] (no frame)
## - Label: [code]LabelMicro[/code], [code]LabelBody[/code],
##   [code]LabelHeading[/code] (short titles on dark wood: Jacquard 12 at
##   12 px in the pixel style), [code]LabelTitle[/code] (big titles over the
##   world: Jacquard 12 at 24 px), [code]LabelRibbon[/code] (the label on a
##   header ribbon, sized to sit between its stitch rows),
##   [code]LabelInkTitle[/code] (a short title on parchment, Jacquard 12 in
##   Char), [code]LabelNumber[/code] (a big counter: pixel figures at 2x),
##   [code]LabelCallout[/code] (a short shout over the world, such as a level
##   number or a crit: number-sized pixel figures in Straw with the world
##   drop shadow, for words that Jacquard 12 would set in capitals),
##   [code]LabelHud[/code] (text over the game world: an Ink drop shadow with
##   pixel fonts, outline and shadow with the smooth one), [code]LabelInk[/code],
##   [code]LabelInkHeading[/code] (names and longer headings on parchment, in
##   the body font), [code]LabelInkMicro[/code] (dark ink on parchment)
## - Button: [code]ButtonSmall[/code] (Micro text), [code]ButtonPrimary[/code]
##   (call to action), [code]ButtonDanger[/code], [code]Card<Rarity>[/code]
## - ProgressBar: [code]BarHealth[/code], [code]BarMana[/code], [code]BarXp[/code],
##   [code]BarXpLine[/code]
## [codeblock]
## var theme: Theme = UiThemeBuilder.build()
## ResourceSaver.save(theme, "res://assets/ui/theme.tres")
## [/codeblock]

## Smooth font sizes per text role at text size 100%, in viewport px
## (hud-and-menus.md rule 1, raised for crisp full-resolution text: Body is
## 14 CSS px on an 844x390 phone and 39 px at 1080p). Nothing is below 10.
## Pixel fonts take the whole multiple of their native size nearest to these
## (see [UiFonts]); [method role_size] gives the size in the live style.
const ROLE_SIZES: Dictionary[StringName, int] = {
	&"micro": 11, &"body": 13, &"heading": 18, &"title": 28, &"hud": 12,
	&"number": 18, &"subheading": 18,
}

## The smallest font size any role may take (hud-and-menus.md AC 1).
const MIN_FONT_SIZE: int = 10
## Outline width (viewport px) for text drawn over the game world.
const WORLD_OUTLINE: int = 3
## Extra space between wrapped lines (viewport px) for Labels and rich text.
const LINE_SPACING: int = 2

## Which role each themed type and variation uses, for text scaling.
const TYPE_ROLES: Dictionary[StringName, StringName] = {
	&"Label": &"body", &"Button": &"body", &"CheckButton": &"body", &"CheckBox": &"body",
	&"OptionButton": &"body", &"TabBar": &"body", &"TooltipLabel": &"micro",
	&"PopupMenu": &"body", &"RichTextLabel": &"body", &"LineEdit": &"body",
	&"LabelMicro": &"micro", &"LabelBody": &"body", &"LabelHeading": &"heading",
	&"LabelTitle": &"title", &"LabelHud": &"hud", &"LabelInk": &"body",
	&"LabelInkHeading": &"subheading", &"LabelInkMicro": &"micro",
	&"LabelRibbon": &"heading", &"LabelInkTitle": &"heading", &"LabelNumber": &"number",
	&"LabelCallout": &"number",
	&"ButtonSmall": &"micro", &"ButtonDanger": &"body", &"ButtonPrimary": &"body",
	&"ProgressBar": &"micro", &"TabContainer": &"body",
}


## The whole theme. [param text_scale_pct] scales every role size (100, 125,
## 150); [param style] is a [UiFonts] style (the live one when empty).
static func build(text_scale_pct: int = 100, style: StringName = &"") -> Theme:
	var t := Theme.new()
	t.default_font_size = scaled(ROLE_SIZES[&"body"], text_scale_pct)
	_panels(t)
	_labels(t)
	_buttons(t)
	_toggles(t)
	_slider(t)
	_scroll(t)
	_tabs(t)
	_misc(t)
	apply_text_scale(t, text_scale_pct, style)
	return t


## [param base] scaled by [param pct] percent, rounded to a whole pixel size.
static func scaled(base: int, pct: int) -> int:
	return maxi(roundi(base * pct / 100.0), base)


## The font size of text [param role] (&"micro", &"body", &"heading",
## &"title", &"hud", &"number", &"subheading") at text size [param pct] in
## font [param style] (the live [UiFonts] style when empty). Screens that
## build labels in code should use this instead of a literal, so they follow
## the Text size setting, the font switch and the project's minimum.
## [codeblock]
## label.add_theme_font_size_override(&"font_size", UiThemeBuilder.role_size(&"heading"))
## [/codeblock]
static func role_size(role: StringName, pct: int = 100, style: StringName = &"") -> int:
	var s: StringName = style if style != &"" else UiFonts.live_style()
	return maxi(UiFonts.size_for(role, s, pct), MIN_FONT_SIZE)


## The player's effective settings from the Profile autoload, read by path
## so the builder keeps no hard dependency on it; empty when no profile is
## loaded (unit tests), which every [AccessibilityApplier] reader treats as
## the defaults.
static func live_settings() -> Dictionary:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return {}
	var profile: Node = tree.root.get_node_or_null(^"Profile")
	if profile == null or not (&"data" in profile):
		return {}
	var data: Object = profile.get(&"data") as Object
	if data == null or not data.has_method(&"effective_settings"):
		return {}
	return data.call(&"effective_settings") as Dictionary


## The player's Text size setting in percent (100 without a profile).
static func live_text_pct() -> int:
	return AccessibilityApplier.text_scale_pct(live_settings())


## True when the player chose the colour-blind safe palette.
static func live_colourblind() -> bool:
	return AccessibilityApplier.colourblind(live_settings())


## [method role_size] at the player's current Text size setting. Use it for
## text built or drawn in code outside a themed Control tree (world labels,
## [method CanvasItem.draw_string]).
static func live_role_size(role: StringName) -> int:
	return role_size(role, live_text_pct())


## Styles [param label] as text over the game world: [param role] size at the
## current Text size, [param colour], an Ink outline and a soft drop shadow,
## the same treatment as the [code]LabelHud[/code] variation. For labels that
## do not sit under the themed UI tree (Node2D parents break theme lookup).
## [codeblock]
## UiThemeBuilder.style_world_label(name_label, &"micro", UiPalette.BONE)
## [/codeblock]
static func style_world_label(label: Label, role: StringName, colour: Color) -> void:
	var style: StringName = UiFonts.live_style()
	label.add_theme_font_size_override(&"font_size", live_role_size(role))
	label.add_theme_color_override(&"font_color", colour)
	label.add_theme_color_override(&"font_outline_color", UiPalette.INK)
	if UiFonts.is_pixel(role, style):
		# Pixel fonts: a crisp 1 game px Ink drop shadow (see UiFonts).
		label.add_theme_font_override(&"font", UiFonts.font_for(role, style))
		label.add_theme_constant_override(&"outline_size", 0)
		label.add_theme_color_override(&"font_shadow_color", UiPalette.INK)
		label.add_theme_constant_override(&"shadow_offset_x", 1)
		label.add_theme_constant_override(&"shadow_offset_y", 1)
		label.add_theme_constant_override(&"shadow_outline_size", 0)
		return
	label.add_theme_constant_override(&"outline_size", WORLD_OUTLINE)
	label.add_theme_color_override(&"font_shadow_color", Color(UiPalette.INK, 0.6))
	label.add_theme_constant_override(&"shadow_offset_x", 0)
	label.add_theme_constant_override(&"shadow_offset_y", 1)
	label.add_theme_constant_override(&"shadow_outline_size", WORLD_OUTLINE)


## Draws [param text] as outlined world text on [param canvas] (inside its
## [method CanvasItem._draw]): an Ink outline under [param colour] ([constant
## WORLD_OUTLINE] px with the smooth font; with a pixel font, a true 1 game
## px outline drawn as eight Ink copies one pixel off, so it stays on the
## art grid). [param font] defaults to the live style's HUD font.
## [param baseline] is the left end of the baseline (or of [param width]
## when [param align] centres). [param font_size] usually comes from
## [method live_role_size]. Ink fades with [param colour]'s alpha.
## [codeblock]
## UiThemeBuilder.draw_world_text(self, Vector2(-40, -20), "FOLD", UiThemeBuilder.live_role_size(&"micro"), UiPalette.CANDLE, 80.0, HORIZONTAL_ALIGNMENT_CENTER)
## [/codeblock]
static func draw_world_text(canvas: CanvasItem, baseline: Vector2, text: String, font_size: int, colour: Color,
		width: float = -1.0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, font: Font = null) -> void:
	var f: Font = font if font != null else UiFonts.font_for(&"hud")
	var ink := Color(UiPalette.INK, colour.a)
	var at := baseline.round()
	if f is FontFile and (f as FontFile).fixed_size > 0:
		for d: Vector2 in [Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0),
				Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1)]:
			canvas.draw_string(f, at + d, text, align, width, font_size, ink)
		canvas.draw_string(f, at, text, align, width, font_size, colour)
		return
	canvas.draw_string_outline(f, baseline, text, align, width, font_size, WORLD_OUTLINE, ink)
	canvas.draw_string(f, baseline, text, align, width, font_size, colour)


## Width in px of [param text] at [param font_size] in [param font] (the
## live style's HUD font when null, the font [method draw_world_text] uses).
static func text_width(text: String, font_size: int, font: Font = null) -> float:
	var f: Font = font if font != null else UiFonts.font_for(&"hud")
	return f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


## Tabular-figure variation of the default font: every digit has the same
## advance, so counters (gold, HP) keep their width while they change.
static func numeric_font() -> FontVariation:
	var f := FontVariation.new()
	var ts: TextServer = TextServerManager.get_primary_interface()
	f.opentype_features = {ts.name_to_tag("tnum"): 1}
	return f


## Sets every themed type's font and font size on [param t] for text size
## [param pct] in font [param style] (the live [UiFonts] style when empty).
## Called when the theme is built and by [AccessibilityApplier] when the
## Text size setting changes.
static func apply_text_scale(t: Theme, pct: int, style: StringName = &"") -> void:
	var s: StringName = style if style != &"" else UiFonts.live_style()
	UiFonts.apply(t, s, pct)
	var ribbon_margins: Vector4 = ribbon_content(s, pct)
	for v: StringName in [&"PanelRibbon", &"PanelRibbonHearth"]:
		if t.has_stylebox(&"panel", v):
			var box: StyleBox = t.get_stylebox(&"panel", v)
			box.content_margin_left = ribbon_margins.x
			box.content_margin_top = ribbon_margins.y
			box.content_margin_right = ribbon_margins.z
			box.content_margin_bottom = ribbon_margins.w


## Rows from the ribbon art's top edge to its upper stitch row, and from its
## bottom edge to its lower stitch row (ui_ribbon_*_96x40.png, rows 6 and
## 29). Both sit in the 9-slice's fixed margins, so a taller ribbon keeps
## them the same distance from its edges.
const RIBBON_STITCH_TOP: int = 6
const RIBBON_STITCH_BOTTOM: int = 10
## Clear rows kept between a stitch row and the nearest ink of the label.
const RIBBON_CLEARANCE: int = 2
## Room for the brass rods and swallowtails either side of the label.
const RIBBON_SIDE: int = 24


## Content margins (left, top, right, bottom) of the header ribbons for a
## one-line heading in [param style] at Text size [param pct]: the bottom
## margin keeps descenders [constant RIBBON_CLEARANCE] rows above the lower
## stitch, and the top margin centres the capitals between the stitches,
## so the stitching never runs through the words at any size or style
## (art bible 7; critic r2 fix). A pixel heading at 1x makes the ribbon
## exactly its 40 px art height.
static func ribbon_content(style: StringName, pct: int = 100) -> Vector4:
	var size: int = role_size(&"heading", pct, style)
	var f: Font = UiFonts.font_for(&"heading", style)
	var ascent: float = f.get_ascent(size)
	var descent: float = f.get_descent(size)
	var cap: float = UiFonts.cap_px(&"heading", style, pct)
	var desc_ink: float = UiFonts.descender_px(&"heading", style, pct)
	# Label box of height ascent + descent. Lower stitch row: P - 1 - STITCH_BOTTOM.
	var bottom: int = ceili(RIBBON_STITCH_BOTTOM + 1 + RIBBON_CLEARANCE + desc_ink - descent)
	var gap_below: float = descent + bottom - RIBBON_STITCH_BOTTOM - 1
	var top: int = ceili(RIBBON_STITCH_TOP + 1 + gap_below - (ascent - cap))
	top = maxi(top, ceili(RIBBON_STITCH_TOP + 1 + RIBBON_CLEARANCE - (ascent - cap)))
	return Vector4(RIBBON_SIDE, maxi(top, 0), RIBBON_SIDE, maxi(bottom, 0))


# ------------------------------------------------------------------ panels

## Content margins (left, top, right, bottom) per panel look, viewport px.
## Oak keeps the margins the screens were laid out with.
const PANEL_CONTENT: Dictionary[StringName, Vector4] = {
	&"oak": Vector4(8, 7, 8, 7), &"inset": Vector4(6, 5, 6, 5), &"parchment": Vector4(9, 8, 9, 8),
	&"note": Vector4(6, 4, 6, 4), &"tag": Vector4(5, 2, 5, 2), &"ribbon": Vector4(24, 8, 24, 11),
	&"felt": Vector4(10, 10, 10, 10), &"card": Vector4(12, 12, 12, 12),
}


static func _panels(t: Theme) -> void:
	var oak: StyleBoxTexture = UiKit.nine(&"panel-oak_normal", PANEL_CONTENT[&"oak"])
	t.set_stylebox(&"panel", &"PanelContainer", oak)
	t.set_stylebox(&"panel", &"Panel", oak)
	var looks: Dictionary[StringName, StyleBox] = {
		&"PanelOak": oak,
		&"PanelInset": UiKit.nine(&"panel-inset_normal", PANEL_CONTENT[&"inset"]),
		&"PanelParchment": UiKit.nine(&"panel-parchment_normal", PANEL_CONTENT[&"parchment"]),
		&"PanelParchmentBurnt": UiKit.nine(&"panel-parchment_burnt", PANEL_CONTENT[&"parchment"]),
		&"PanelNote": UiKit.nine(&"panel-parchment_small", PANEL_CONTENT[&"note"]),
		&"PanelTag": UiKit.nine(&"panel-tag_normal", PANEL_CONTENT[&"tag"]),
		&"PanelRibbon": UiKit.nine(&"ribbon_normal", PANEL_CONTENT[&"ribbon"]),
		&"PanelRibbonHearth": UiKit.nine(&"ribbon_hearth", PANEL_CONTENT[&"ribbon"]),
		&"PanelFelt": UiKit.nine(&"felt_velvet", PANEL_CONTENT[&"felt"]),
		&"PanelFeltMoss": UiKit.nine(&"felt_moss", PANEL_CONTENT[&"felt"]),
		&"PanelClear": StyleBoxEmpty.new(),
	}
	for r: StringName in UiKit.RARITIES:
		looks[UiKit.card_panel_type(r)] = UiKit.nine(StringName("card-%s_normal" % r), PANEL_CONTENT[&"card"])
	looks[&"PanelCardDisabled"] = UiKit.nine(&"card-disabled_normal", PANEL_CONTENT[&"card"])
	for v: StringName in looks:
		t.set_type_variation(v, &"PanelContainer")
		t.set_stylebox(&"panel", v, looks[v])
	t.set_stylebox(&"panel", &"TabContainer", oak)
	t.set_stylebox(&"tabbar_background", &"TabContainer", StyleBoxEmpty.new())


# ------------------------------------------------------------------ labels

static func _labels(t: Theme) -> void:
	t.set_color(&"font_color", &"Label", UiPalette.CANDLE)
	t.set_color(&"font_outline_color", &"Label", UiPalette.INK)
	t.set_color(&"font_shadow_color", &"Label", Color(UiPalette.INK, 0.0))
	t.set_constant(&"outline_size", &"Label", 0)
	t.set_constant(&"line_spacing", &"Label", LINE_SPACING)
	t.set_color(&"default_color", &"RichTextLabel", UiPalette.CANDLE)
	t.set_color(&"font_outline_color", &"RichTextLabel", UiPalette.INK)
	t.set_constant(&"line_separation", &"RichTextLabel", LINE_SPACING)
	t.set_stylebox(&"normal", &"RichTextLabel", StyleBoxEmpty.new())
	t.set_stylebox(&"focus", &"RichTextLabel", StyleBoxEmpty.new())
	for v: StringName in [&"LabelMicro", &"LabelBody", &"LabelHeading", &"LabelTitle", &"LabelHud",
			&"LabelInk", &"LabelInkHeading", &"LabelInkMicro", &"LabelRibbon", &"LabelInkTitle", &"LabelNumber",
			&"LabelCallout"]:
		t.set_type_variation(v, &"Label")
	t.set_color(&"font_color", &"LabelHeading", UiPalette.STRAW)
	t.set_color(&"font_color", &"LabelRibbon", UiPalette.STRAW)
	t.set_color(&"font_color", &"LabelNumber", UiPalette.STRAW)
	t.set_color(&"font_color", &"LabelCallout", UiPalette.STRAW)
	t.set_color(&"font_color", &"LabelInkTitle", UiPalette.CHAR)
	t.set_color(&"font_color", &"LabelTitle", UiPalette.HEARTH_5)
	# Titles, callouts and HUD text sit over the game world: an Ink outline
	# plus a soft drop shadow keeps them readable over bright lights and busy
	# tiles ([UiFonts] swaps this for a 1 px Ink drop shadow in pixel fonts).
	for v: StringName in [&"LabelTitle", &"LabelHud", &"LabelCallout"]:
		t.set_constant(&"outline_size", v, WORLD_OUTLINE + (1 if v == &"LabelTitle" else 0))
		t.set_color(&"font_outline_color", v, UiPalette.INK)
		t.set_color(&"font_shadow_color", v, Color(UiPalette.INK, 0.6))
		t.set_constant(&"shadow_offset_x", v, 0)
		t.set_constant(&"shadow_offset_y", v, 1)
		t.set_constant(&"shadow_outline_size", v, WORLD_OUTLINE)
	t.set_color(&"font_color", &"LabelMicro", UiPalette.BONE)
	# Dark ink for text on parchment (art bible 7: Soot N2 on parchment).
	t.set_color(&"font_color", &"LabelInk", UiPalette.SOOT)
	t.set_color(&"font_color", &"LabelInkHeading", UiPalette.CHAR)
	t.set_color(&"font_color", &"LabelInkMicro", UiPalette.DARK_OAK)


# ----------------------------------------------------------------- buttons

## Button content margins (left, top, right, bottom) at rest. A hovered
## or focused button lifts 1 px (face and text) and a pressed one sinks
## 1 px: [ButtonFeel] writes both into the hover and pressed boxes, and
## flattens them under Reduce motion.
const BUTTON_CONTENT := Vector4(8, 3, 8, 4)
const SMALL_CONTENT := Vector4(6, 2, 6, 3)
## The pressed margins the lift produces (kept for layout code and tests).
const BUTTON_CONTENT_PRESSED := Vector4(8, 4, 8, 3)
const SMALL_CONTENT_PRESSED := Vector4(6, 3, 6, 2)

## Font colours per button style: normal, hover, pressed, focus, disabled.
## Each passes WCAG AA (4.5:1) on its own face (ui_kit_test.gd checks).
const BUTTON_TEXT: Dictionary[StringName, Array] = {
	# Hover and focus letters stay Candle: Spark means a crit or a natural
	# 20 (art bible 7), and Straw on the lent Oak hover face is 4.4:1, under
	# AA. The Candle ring, the brighter face and the lift carry focus.  # [lane:screens]
	&"btn": [UiPalette.CANDLE, UiPalette.CANDLE, UiPalette.STRAW, UiPalette.CANDLE, UiPalette.PEWTER],  # [lane:screens]
	&"btn-primary": [UiPalette.CHAR, UiPalette.INK, UiPalette.CANDLE, UiPalette.INK, UiPalette.PEWTER],
	&"btn-danger": [UiPalette.CANDLE, UiPalette.CANDLE, UiPalette.STRAW, UiPalette.CANDLE, UiPalette.PEWTER],  # [lane:screens]
	&"card": [UiPalette.SOOT, UiPalette.INK, UiPalette.INK, UiPalette.INK, UiPalette.DUSK],
}


static func _button_set(t: Theme, type_name: StringName, style: StringName, content: Vector4, _pressed_content: Vector4) -> void:
	var normal: StyleBoxTexture = UiKit.nine(StringName(style + "_normal"), content)
	var hover: StyleBoxTexture = UiKit.nine(StringName(style + "_hover"), content)
	var pressed: StyleBoxTexture = UiKit.nine(StringName(style + "_pressed"), content)
	# Hover (and focus, which borrows the hover face) lifts 1 px, press
	# sinks 1 px: see ButtonFeel.
	ButtonFeel.mark(hover, ButtonFeel.ROLE_HOVER, content)
	ButtonFeel.mark(pressed, ButtonFeel.ROLE_PRESSED, content)
	var disabled: StyleBoxTexture = UiKit.nine(&"btn_disabled", content)
	t.set_stylebox(&"normal", type_name, normal)
	t.set_stylebox(&"hover", type_name, hover)
	t.set_stylebox(&"pressed", type_name, pressed)
	t.set_stylebox(&"hover_pressed", type_name, pressed)
	t.set_stylebox(&"disabled", type_name, disabled)
	_button_text(t, type_name, style)


static func _button_text(t: Theme, type_name: StringName, style: StringName) -> void:
	var c: Array = BUTTON_TEXT[style]
	t.set_color(&"font_color", type_name, c[0])
	t.set_color(&"font_hover_color", type_name, c[1])
	t.set_color(&"font_pressed_color", type_name, c[2])
	t.set_color(&"font_hover_pressed_color", type_name, c[1])
	t.set_color(&"font_focus_color", type_name, c[3])
	t.set_color(&"font_disabled_color", type_name, c[4])


static func _buttons(t: Theme) -> void:
	var focus: StyleBoxTexture = UiKit.focus_ring()
	# The button family's ring rides up with the lifted face (ButtonFeel).
	var button_focus: StyleBoxTexture = UiKit.focus_ring()
	ButtonFeel.mark(button_focus, ButtonFeel.ROLE_RING, Vector4.ZERO)
	for type_name: StringName in [&"Button", &"OptionButton", &"CheckButton", &"CheckBox"]:
		_button_set(t, type_name, &"btn", BUTTON_CONTENT, BUTTON_CONTENT_PRESSED)
		t.set_stylebox(&"focus", type_name, button_focus)
		t.set_color(&"font_outline_color", type_name, UiPalette.INK)
		t.set_constant(&"outline_size", type_name, 0)
		t.set_constant(&"h_separation", type_name, 4)
	t.set_type_variation(&"ButtonSmall", &"Button")
	_button_set(t, &"ButtonSmall", &"btn", SMALL_CONTENT, SMALL_CONTENT_PRESSED)
	t.set_type_variation(&"ButtonPrimary", &"Button")
	_button_set(t, &"ButtonPrimary", &"btn-primary", BUTTON_CONTENT, BUTTON_CONTENT_PRESSED)
	t.set_type_variation(&"ButtonDanger", &"Button")
	_button_set(t, &"ButtonDanger", &"btn-danger", BUTTON_CONTENT, BUTTON_CONTENT_PRESSED)
	# A whole card as a button: lit frame on hover and press, grey when disabled.
	for r: StringName in UiKit.RARITIES:
		var type_name: StringName = UiKit.card_type(r)
		t.set_type_variation(type_name, &"Button")
		var normal: StyleBoxTexture = UiKit.nine(StringName("card-%s_normal" % r), PANEL_CONTENT[&"card"])
		var lit: StyleBoxTexture = UiKit.nine(StringName("card-%s_lit" % r), PANEL_CONTENT[&"card"])
		t.set_stylebox(&"normal", type_name, normal)
		t.set_stylebox(&"hover", type_name, lit)
		t.set_stylebox(&"pressed", type_name, lit)
		t.set_stylebox(&"hover_pressed", type_name, lit)
		t.set_stylebox(&"disabled", type_name, UiKit.nine(&"card-disabled_normal", PANEL_CONTENT[&"card"]))
		# Cards do not lift with the theme, so their ring stays centred.
		t.set_stylebox(&"focus", type_name, focus)
		_button_text(t, type_name, &"card")
	# Drop-down lists of option buttons.
	t.set_stylebox(&"panel", &"PopupMenu", UiKit.nine(&"panel-oak_normal", Vector4(8, 8, 8, 8)))
	t.set_stylebox(&"hover", &"PopupMenu", UiKit.nine(&"menu-hover_normal", Vector4(4, 2, 4, 2)))
	var sep: StyleBoxTexture = UiKit.nine(&"divider_h", Vector4(0, 3, 0, 4))
	t.set_stylebox(&"separator", &"PopupMenu", sep)
	t.set_stylebox(&"labeled_separator_left", &"PopupMenu", sep)
	t.set_stylebox(&"labeled_separator_right", &"PopupMenu", sep)
	t.set_color(&"font_color", &"PopupMenu", UiPalette.CANDLE)
	t.set_color(&"font_hover_color", &"PopupMenu", UiPalette.CANDLE)  # [lane:screens]
	t.set_color(&"font_disabled_color", &"PopupMenu", UiPalette.PEWTER)
	t.set_color(&"font_separator_color", &"PopupMenu", UiPalette.STRAW)
	t.set_constant(&"v_separation", &"PopupMenu", 4)
	t.set_icon(&"arrow", &"OptionButton", UiKit.texture(&"arrow_down"))
	t.set_constant(&"arrow_margin", &"OptionButton", 6)
	t.set_constant(&"modulate_arrow", &"OptionButton", 0)
	# Text fields (none in the game yet; themed so one never looks default).
	t.set_stylebox(&"normal", &"LineEdit", UiKit.nine(&"panel-inset_normal", Vector4(6, 4, 6, 4)))
	t.set_stylebox(&"read_only", &"LineEdit", UiKit.nine(&"panel-inset_normal", Vector4(6, 4, 6, 4)))
	t.set_stylebox(&"focus", &"LineEdit", focus)
	t.set_color(&"font_color", &"LineEdit", UiPalette.CANDLE)
	t.set_color(&"font_placeholder_color", &"LineEdit", UiPalette.PEWTER)
	t.set_color(&"caret_color", &"LineEdit", UiPalette.SPARK)
	t.set_color(&"selection_color", &"LineEdit", UiPalette.DARK_OAK)


static func _toggles(t: Theme) -> void:
	var on: Texture2D = UiKit.texture(&"check_on")
	var off: Texture2D = UiKit.texture(&"check_off")
	var on_d: Texture2D = UiKit.texture(&"check_on-disabled")
	var off_d: Texture2D = UiKit.texture(&"check_off-disabled")
	for type_name: StringName in [&"CheckBox", &"PopupMenu"]:
		t.set_icon(&"checked", type_name, on)
		t.set_icon(&"unchecked", type_name, off)
		t.set_icon(&"checked_disabled", type_name, on_d)
		t.set_icon(&"unchecked_disabled", type_name, off_d)
		t.set_icon(&"radio_checked", type_name, UiKit.texture(&"radio_on"))
		t.set_icon(&"radio_unchecked", type_name, UiKit.texture(&"radio_off"))
		t.set_icon(&"radio_checked_disabled", type_name, UiKit.texture(&"radio_on-disabled"))
		t.set_icon(&"radio_unchecked_disabled", type_name, UiKit.texture(&"radio_off-disabled"))
	for suffix: String in ["", "_mirrored"]:
		t.set_icon(StringName("checked" + suffix), &"CheckButton", UiKit.texture(&"switch_on"))
		t.set_icon(StringName("unchecked" + suffix), &"CheckButton", UiKit.texture(&"switch_off"))
		t.set_icon(StringName("checked_disabled" + suffix), &"CheckButton", UiKit.texture(&"switch_on-disabled"))
		t.set_icon(StringName("unchecked_disabled" + suffix), &"CheckButton", UiKit.texture(&"switch_off-disabled"))


static func _slider(t: Theme) -> void:
	var track: StyleBoxTexture = UiKit.nine(&"slider-track_normal", Vector4(0, 4, 0, 4))
	var fill: StyleBoxTexture = UiKit.nine(&"slider-fill_normal", Vector4(0, 4, 0, 4))
	t.set_stylebox(&"slider", &"HSlider", track)
	t.set_stylebox(&"grabber_area", &"HSlider", fill)
	t.set_stylebox(&"grabber_area_highlight", &"HSlider", fill)
	t.set_icon(&"grabber", &"HSlider", UiKit.texture(&"knob_normal"))
	t.set_icon(&"grabber_highlight", &"HSlider", UiKit.texture(&"knob_hover"))
	t.set_icon(&"grabber_disabled", &"HSlider", UiKit.texture(&"knob_disabled"))
	t.set_icon(&"tick", &"HSlider", _tick_texture())
	t.set_stylebox(&"focus", &"HSlider", UiKit.focus_ring())
	t.set_constant(&"center_grabber", &"HSlider", 0)
	t.set_constant(&"grabber_offset", &"HSlider", 0)


static func _scroll(t: Theme) -> void:
	for axis: String in ["v", "h"]:
		var type_name: StringName = &"VScrollBar" if axis == "v" else &"HScrollBar"
		t.set_stylebox(&"scroll", type_name, UiKit.nine(StringName("scroll-track_" + axis), Vector4(3, 3, 3, 3)))
		t.set_stylebox(&"scroll_focus", type_name, UiKit.nine(StringName("scroll-track_" + axis), Vector4(3, 3, 3, 3)))
		# The grabber never gets shorter than its two brass bands (4 + 4 px).
		var grab := Vector4(0, 4, 0, 4) if axis == "v" else Vector4(4, 0, 4, 0)
		t.set_stylebox(&"grabber", type_name, UiKit.nine(StringName("scroll-grabber_%s-normal" % axis), grab))
		t.set_stylebox(&"grabber_highlight", type_name, UiKit.nine(StringName("scroll-grabber_%s-hover" % axis), grab))
		t.set_stylebox(&"grabber_pressed", type_name, UiKit.nine(StringName("scroll-grabber_%s-pressed" % axis), grab))
	t.set_stylebox(&"panel", &"ScrollContainer", StyleBoxEmpty.new())
	t.set_stylebox(&"focus", &"ScrollContainer", StyleBoxEmpty.new())


static func _tabs(t: Theme) -> void:
	var content := Vector4(8, 3, 8, 3)
	for type_name: StringName in [&"TabBar", &"TabContainer"]:
		t.set_stylebox(&"tab_selected", type_name, UiKit.nine(&"tab_selected", content))
		t.set_stylebox(&"tab_hovered", type_name, UiKit.nine(&"tab_hover", content))
		t.set_stylebox(&"tab_unselected", type_name, UiKit.nine(&"tab_normal", content))
		t.set_stylebox(&"tab_disabled", type_name, UiKit.nine(&"tab_disabled", content))
		t.set_stylebox(&"tab_focus", type_name, UiKit.focus_ring())
		t.set_color(&"font_selected_color", type_name, UiPalette.SPARK)
		t.set_color(&"font_unselected_color", type_name, UiPalette.BONE)
		t.set_color(&"font_hovered_color", type_name, UiPalette.CANDLE)
		t.set_color(&"font_disabled_color", type_name, UiPalette.PEWTER)
		t.set_constant(&"h_separation", type_name, 2)


static func _misc(t: Theme) -> void:
	# Tooltips are small parchment notes in dark ink.
	t.set_stylebox(&"panel", &"TooltipPanel", UiKit.nine(&"panel-parchment_small", PANEL_CONTENT[&"note"]))
	t.set_color(&"font_color", &"TooltipLabel", UiPalette.SOOT)
	t.set_color(&"font_outline_color", &"TooltipLabel", UiPalette.STRAW)
	t.set_constant(&"outline_size", &"TooltipLabel", 0)
	# Dividers: a carved groove with brass finials.
	t.set_stylebox(&"separator", &"HSeparator", UiKit.nine(&"divider_h", Vector4(0, 3, 0, 4)))
	t.set_constant(&"separation", &"HSeparator", 9)
	t.set_stylebox(&"separator", &"VSeparator", UiKit.nine(&"divider_v", Vector4(3, 0, 4, 0)))
	t.set_constant(&"separation", &"VSeparator", 9)
	# Bars: oak rails with brass end caps; the default ProgressBar is the XP look.
	for kind: StringName in [&"xp", &"hp", &"mana"]:
		var type_name: StringName = &"ProgressBar" if kind == &"xp" else UiKit.bar_type(kind)
		var fill: StyleBoxTexture = UiKit.nine(StringName("bar-fill_" + kind), Vector4(4, 0, 4, 0))
		t.set_stylebox(&"background", type_name, UiKit.nine(StringName("bar-frame_" + kind), Vector4(4, 2, 4, 2)))
		t.set_stylebox(&"fill", type_name, fill)
		if type_name != &"ProgressBar":
			t.set_type_variation(type_name, &"ProgressBar")
	t.set_type_variation(&"BarXp", &"ProgressBar")
	# The slim XP bar (art bible 7): a 2 px Honey line in an Ink sleeve.
	t.set_type_variation(&"BarXpLine", &"ProgressBar")
	t.set_stylebox(&"background", &"BarXpLine", UiKit.nine(&"bar-frame_xp-line", Vector4(2, 1, 2, 1)))
	t.set_stylebox(&"fill", &"BarXpLine", UiKit.nine(&"bar-fill_xp-line", Vector4(2, 0, 2, 0)))
	t.set_color(&"font_color", &"ProgressBar", UiPalette.CANDLE)
	t.set_color(&"font_outline_color", &"ProgressBar", UiPalette.INK)
	t.set_constant(&"outline_size", &"ProgressBar", WORLD_OUTLINE)


## The small oak tag (16x16, margins 4) as an [Image]: a Soot face so
## coloured tag text (Lichen, Flame, Frost) passes WCAG AA.
static func tag_image() -> Image:
	return UiKit.texture(&"panel-tag_normal").get_image()


static func _tick_texture() -> ImageTexture:
	var img: Image = Image.create_empty(1, 3, false, Image.FORMAT_RGBA8)
	img.fill(UiPalette.HONEY)
	return ImageTexture.create_from_image(img)
