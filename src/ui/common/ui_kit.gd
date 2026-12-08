class_name UiKit
extends RefCounted
## The shared UI kit (art bible section 7): pixel-art frames on the 640x360
## grid, sliced into [StyleBoxTexture] 9-slices, and the theme type names
## every screen uses. [UiThemeBuilder] wires the kit into the shared theme
## (res://assets/ui/theme.tres); screens pick it up by type, by variation
## ([member Control.theme_type_variation]) or, for art drawn in code, through
## the helpers here.
##
## The art lives in res://assets/art/ui/frames/ (9-slices) and
## res://assets/art/ui/widgets/ (fixed glyphs), painted by
## assets/art/ui/_source/paint_ui_kit.py, which also prints [constant SLICES].
##
## Theme variations (set [member Control.theme_type_variation]):
## [br]- PanelContainer: [code]PanelOak[/code] (the default), [code]PanelInset[/code]
##   (the lighter nested panel), [code]PanelParchment[/code], [code]PanelParchmentBurnt[/code]
##   (charred rim, for the run results), [code]PanelNote[/code] (small parchment),
##   [code]PanelTag[/code], [code]PanelRibbon[/code] (Blood header banner, Spoils
##   and boss rewards), [code]PanelRibbonHearth[/code] (Hearthlight banner, Level
##   up), [code]PanelFelt[/code] and [code]PanelFeltMoss[/code] (dice tables),
##   [code]PanelCard<Rarity>[/code], [code]PanelClear[/code]
## [br]- Button: [code]ButtonPrimary[/code], [code]ButtonDanger[/code],
##   [code]ButtonSmall[/code], [code]Card<Rarity>[/code] (a whole card as a button)
## [br]- Label: [code]LabelInk[/code], [code]LabelInkHeading[/code],
##   [code]LabelInkMicro[/code] (dark ink on parchment) besides the role labels
## [br]- ProgressBar: [code]BarHealth[/code], [code]BarMana[/code], [code]BarXp[/code],
##   [code]BarXpLine[/code] (the slim 2 px Honey line)
## [br]- A shared rule with a centre knot: [method divider].
## [br]Rarity is one of [constant RARITIES]: Common, Uncommon, Rare, Boss,
## Boon, Curse.
## [codeblock]
## card.theme_type_variation = UiKit.card_type("rare")        # &"CardRare"
## UiKit.use_ink(parchment_panel)                              # labels inside turn to ink
## draw_style_box(UiKit.card_style("curse", has_focus()), Rect2(Vector2.ZERO, size))
## [/codeblock]

const ART_DIR: String = "res://assets/art/ui/"
const THEME_PATH: String = "res://assets/ui/theme.tres"

## Kit piece -> [file under ART_DIR, left, top, right, bottom texture margins].
## Mirrors SLICES in assets/art/ui/_source/paint_ui_kit.py.
const SLICES: Dictionary[StringName, Array] = {
	&"panel-oak_normal": ["frames/ui_panel-oak_normal_64x64.png", 12, 12, 12, 12],
	&"panel-inset_normal": ["frames/ui_panel-inset_normal_32x32.png", 6, 6, 6, 6],
	&"panel-parchment_normal": ["frames/ui_panel-parchment_normal_96x96.png", 12, 12, 12, 12],
	&"panel-parchment_burnt": ["frames/ui_panel-parchment_burnt_96x96.png", 12, 12, 12, 12],
	&"panel-parchment_small": ["frames/ui_panel-parchment_small_24x24.png", 6, 6, 6, 6],
	&"panel-tag_normal": ["frames/ui_panel-tag_normal_16x16.png", 4, 4, 4, 4],
	&"card-common_normal": ["frames/ui_card-common_normal_56x56.png", 16, 16, 16, 16],
	&"card-common_lit": ["frames/ui_card-common_lit_56x56.png", 16, 16, 16, 16],
	&"card-uncommon_normal": ["frames/ui_card-uncommon_normal_56x56.png", 16, 16, 16, 16],
	&"card-uncommon_lit": ["frames/ui_card-uncommon_lit_56x56.png", 16, 16, 16, 16],
	&"card-rare_normal": ["frames/ui_card-rare_normal_56x56.png", 16, 16, 16, 16],
	&"card-rare_lit": ["frames/ui_card-rare_lit_56x56.png", 16, 16, 16, 16],
	&"card-boss_normal": ["frames/ui_card-boss_normal_56x56.png", 16, 16, 16, 16],
	&"card-boss_lit": ["frames/ui_card-boss_lit_56x56.png", 16, 16, 16, 16],
	&"card-boon_normal": ["frames/ui_card-boon_normal_56x56.png", 16, 16, 16, 16],
	&"card-boon_lit": ["frames/ui_card-boon_lit_56x56.png", 16, 16, 16, 16],
	&"card-curse_normal": ["frames/ui_card-curse_normal_56x56.png", 16, 16, 16, 16],
	&"card-curse_lit": ["frames/ui_card-curse_lit_56x56.png", 16, 16, 16, 16],
	&"card-disabled_normal": ["frames/ui_card-disabled_normal_56x56.png", 16, 16, 16, 16],
	&"btn_normal": ["frames/ui_btn_normal_96x24.png", 6, 6, 6, 6],
	&"btn_hover": ["frames/ui_btn_hover_96x24.png", 6, 6, 6, 6],
	&"btn_pressed": ["frames/ui_btn_pressed_96x24.png", 6, 6, 6, 6],
	&"btn_disabled": ["frames/ui_btn_disabled_96x24.png", 6, 6, 6, 6],
	&"btn-primary_normal": ["frames/ui_btn-primary_normal_96x24.png", 6, 6, 6, 6],
	&"btn-primary_hover": ["frames/ui_btn-primary_hover_96x24.png", 6, 6, 6, 6],
	&"btn-primary_pressed": ["frames/ui_btn-primary_pressed_96x24.png", 6, 6, 6, 6],
	&"btn-danger_normal": ["frames/ui_btn-danger_normal_96x24.png", 6, 6, 6, 6],
	&"btn-danger_hover": ["frames/ui_btn-danger_hover_96x24.png", 6, 6, 6, 6],
	&"btn-danger_pressed": ["frames/ui_btn-danger_pressed_96x24.png", 6, 6, 6, 6],
	&"focus-ring_normal": ["frames/ui_focus-ring_normal_24x24.png", 6, 6, 6, 6],
	&"tab_selected": ["frames/ui_tab_selected_24x24.png", 6, 6, 6, 6],
	&"tab_normal": ["frames/ui_tab_normal_24x24.png", 6, 6, 6, 6],
	&"tab_hover": ["frames/ui_tab_hover_24x24.png", 6, 6, 6, 6],
	&"tab_disabled": ["frames/ui_tab_disabled_24x24.png", 6, 6, 6, 6],
	&"ribbon_normal": ["frames/ui_ribbon_normal_96x40.png", 20, 8, 20, 18],
	&"ribbon_hearth": ["frames/ui_ribbon_hearth_96x40.png", 20, 8, 20, 18],
	&"keycap_normal": ["frames/ui_keycap_normal_12x12.png", 4, 4, 4, 4],
	&"divider_h": ["frames/ui_divider_h_48x7.png", 10, 0, 10, 0],
	&"divider_v": ["frames/ui_divider_v_7x48.png", 0, 10, 0, 10],
	&"scroll-track_v": ["frames/ui_scroll-track_v_6x16.png", 2, 3, 2, 3],
	&"scroll-track_h": ["frames/ui_scroll-track_h_16x6.png", 3, 2, 3, 2],
	&"scroll-grabber_v-normal": ["frames/ui_scroll-grabber_v-normal_6x16.png", 2, 4, 2, 4],
	&"scroll-grabber_v-hover": ["frames/ui_scroll-grabber_v-hover_6x16.png", 2, 4, 2, 4],
	&"scroll-grabber_v-pressed": ["frames/ui_scroll-grabber_v-pressed_6x16.png", 2, 4, 2, 4],
	&"scroll-grabber_h-normal": ["frames/ui_scroll-grabber_h-normal_16x6.png", 4, 2, 4, 2],
	&"scroll-grabber_h-hover": ["frames/ui_scroll-grabber_h-hover_16x6.png", 4, 2, 4, 2],
	&"scroll-grabber_h-pressed": ["frames/ui_scroll-grabber_h-pressed_16x6.png", 4, 2, 4, 2],
	&"slider-track_normal": ["frames/ui_slider-track_normal_16x8.png", 3, 3, 3, 3],
	&"slider-fill_normal": ["frames/ui_slider-fill_normal_16x8.png", 3, 3, 3, 3],
	&"menu-hover_normal": ["frames/ui_menu-hover_normal_12x12.png", 4, 4, 4, 4],
	&"bar-frame_hp": ["frames/ui_bar-frame_hp_24x10.png", 4, 2, 4, 2],
	&"bar-fill_hp": ["frames/ui_bar-fill_hp_24x10.png", 4, 2, 4, 2],
	&"bar-frame_mana": ["frames/ui_bar-frame_mana_24x10.png", 4, 2, 4, 2],
	&"bar-fill_mana": ["frames/ui_bar-fill_mana_24x10.png", 4, 2, 4, 2],
	&"bar-frame_xp": ["frames/ui_bar-frame_xp_24x10.png", 4, 2, 4, 2],
	&"bar-fill_xp": ["frames/ui_bar-fill_xp_24x10.png", 4, 2, 4, 2],
	&"bar-frame_xp-line": ["frames/ui_bar-frame_xp-line_24x4.png", 2, 1, 2, 1],
	&"bar-fill_xp-line": ["frames/ui_bar-fill_xp-line_24x4.png", 2, 1, 2, 1],
	&"felt_velvet": ["frames/ui_felt_velvet_64x64.png", 12, 12, 12, 12],
	&"felt_moss": ["frames/ui_felt_moss_64x64.png", 12, 12, 12, 12],
	&"knob_normal": ["widgets/ui_knob_normal_13x13.png", 0, 0, 0, 0],
	&"knob_hover": ["widgets/ui_knob_hover_13x13.png", 0, 0, 0, 0],
	&"knob_disabled": ["widgets/ui_knob_disabled_13x13.png", 0, 0, 0, 0],
	&"check_off": ["widgets/ui_check_off_14x14.png", 0, 0, 0, 0],
	&"check_on": ["widgets/ui_check_on_14x14.png", 0, 0, 0, 0],
	&"check_off-disabled": ["widgets/ui_check_off-disabled_14x14.png", 0, 0, 0, 0],
	&"check_on-disabled": ["widgets/ui_check_on-disabled_14x14.png", 0, 0, 0, 0],
	&"radio_off": ["widgets/ui_radio_off_14x14.png", 0, 0, 0, 0],
	&"radio_on": ["widgets/ui_radio_on_14x14.png", 0, 0, 0, 0],
	&"radio_off-disabled": ["widgets/ui_radio_off-disabled_14x14.png", 0, 0, 0, 0],
	&"radio_on-disabled": ["widgets/ui_radio_on-disabled_14x14.png", 0, 0, 0, 0],
	&"switch_off": ["widgets/ui_switch_off_24x12.png", 0, 0, 0, 0],
	&"switch_on": ["widgets/ui_switch_on_24x12.png", 0, 0, 0, 0],
	&"switch_off-disabled": ["widgets/ui_switch_off-disabled_24x12.png", 0, 0, 0, 0],
	&"switch_on-disabled": ["widgets/ui_switch_on-disabled_24x12.png", 0, 0, 0, 0],
	&"arrow_down": ["widgets/ui_arrow_down_9x6.png", 0, 0, 0, 0],
	&"divider-knot": ["widgets/ui_divider-knot_15x7.png", 0, 0, 0, 0],
}

## Old piece names that still work ([method texture] and [method margins]
## resolve them): the tab states were renamed to match the buttons'.
const ALIASES: Dictionary[StringName, StringName] = {
	&"tab_unselected": &"tab_normal", &"tab_hovered": &"tab_hover",
}

## Card and relic rarities with a frame (art bible 7 and 4.3; every colour
## is backed by a shape: square iron, notched steel, gilded with a gem,
## horned, leafy with a plus, thorned with a cross).
const RARITIES: Array[StringName] = [&"common", &"uncommon", &"rare", &"boss", &"boon", &"curse"]

## Progress bar kinds and their ProgressBar variations. [code]xp_line[/code]
## is art bible 7's slim XP bar: a 2 px Honey line in an Ink sleeve.
const BARS: Dictionary[StringName, StringName] = {
	&"hp": &"BarHealth", &"mana": &"BarMana", &"xp": &"BarXp", &"xp_line": &"BarXpLine",
}

## Header ribbons by mood: Blood for Spoils and boss rewards, Hearthlight
## for Level up and other good news (red keeps meaning harm).
const RIBBONS: Dictionary[StringName, StringName] = {&"blood": &"PanelRibbon", &"hearth": &"PanelRibbonHearth"}

## How far the focus ring is drawn outside a control (viewport px).
const FOCUS_EXPAND: int = 2

## Surfaces text sits on, by kit piece: the colour to pass to
## [method UiPalette.readable_on] for text drawn over that piece.
const SURFACES: Dictionary[StringName, Color] = {
	&"oak": UiPalette.SOOT, &"inset": UiPalette.UMBRA, &"parchment": UiPalette.STRAW,
	&"tag": UiPalette.SOOT, &"card": UiPalette.STRAW, &"card_disabled": UiPalette.BONE,
	&"button": UiPalette.DARK_OAK, &"button_hover": UiPalette.OAK,
	&"button_primary": UiPalette.HEARTH_4, &"button_danger": UiPalette.BLOOD,
	&"ribbon": UiPalette.BLOOD, &"ribbon_hearth": UiPalette.HEARTH_2, &"parchment_burnt": UiPalette.STRAW,
	&"felt": Color("#3A1238"), &"felt_moss": UiPalette.MOSS_DARK,
}

static var _textures: Dictionary = {}
static var _ink: Theme


## The texture of kit piece [param piece] (a key of [constant SLICES]).
## A missing file logs an error and returns a 1x1 Ink texture, so a bad
## name never crashes a screen.
static func texture(piece: StringName) -> Texture2D:
	piece = ALIASES.get(piece, piece)
	if _textures.has(piece):
		return _textures[piece]
	var row: Array = SLICES.get(piece, [])
	var tex: Texture2D = null
	if not row.is_empty() and ResourceLoader.exists(ART_DIR + str(row[0])):
		tex = load(ART_DIR + str(row[0])) as Texture2D
	if tex == null:
		push_error("UiKit: missing kit piece '%s'" % piece)
		var img := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		img.fill(UiPalette.INK)
		tex = ImageTexture.create_from_image(img)
	_textures[piece] = tex
	return tex


## Texture margins (left, top, right, bottom) of [param piece].
static func margins(piece: StringName) -> Vector4i:
	var row: Array = SLICES.get(ALIASES.get(piece, piece), ["", 0, 0, 0, 0])
	return Vector4i(int(row[1]), int(row[2]), int(row[3]), int(row[4]))


## A 9-slice of [param piece] with content margins [param content] (left,
## top, right, bottom, viewport px). Edges and centre tile (never stretch),
## so wood grain and stitching keep their pixel size at any panel size.
static func nine(piece: StringName, content: Vector4 = Vector4.ZERO) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = texture(piece)
	var m: Vector4i = margins(piece)
	sb.texture_margin_left = m.x
	sb.texture_margin_top = m.y
	sb.texture_margin_right = m.z
	sb.texture_margin_bottom = m.w
	sb.content_margin_left = content.x
	sb.content_margin_top = content.y
	sb.content_margin_right = content.z
	sb.content_margin_bottom = content.w
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return sb


## The parchment 9-slice with its corner mug stain taken out (the top-right
## corner is the top-left one mirrored), for small notes where a lone ring
## reads as a stray mark (screens round 3: Mara's note on the results page).
## [param content] as in [method nine].  # [lane:screens]
static func plain_parchment(content: Vector4) -> StyleBoxTexture:
	var sb: StyleBoxTexture = nine(&"panel-parchment_normal", content)
	if not _textures.has(&"panel-parchment_plain"):
		var plain: Texture2D = sb.texture
		var img: Image = sb.texture.get_image() if sb.texture != null else null
		if img != null and not img.is_empty():
			img = img.duplicate() as Image
			if img.is_compressed():
				img.decompress()
			var c: int = margins(&"panel-parchment_normal").x
			var corner: Image = img.get_region(Rect2i(0, 0, c, c))
			corner.flip_x()
			img.blit_rect(corner, Rect2i(0, 0, c, c), Vector2i(img.get_width() - c, 0))
			plain = ImageTexture.create_from_image(img)
		_textures[&"panel-parchment_plain"] = plain
	sb.texture = _textures[&"panel-parchment_plain"]
	return sb


## The shared focus ring: a Candle line over Hearth 3 between two Ink lines, drawn
## [constant FOCUS_EXPAND] px outside the control so it reads on dark wood,
## parchment and bright scene art alike. [FocusPulse] breathes it.
static func focus_ring() -> StyleBoxTexture:
	var sb: StyleBoxTexture = nine(&"focus-ring_normal")
	sb.draw_center = false
	sb.expand_margin_left = FOCUS_EXPAND
	sb.expand_margin_top = FOCUS_EXPAND
	sb.expand_margin_right = FOCUS_EXPAND
	sb.expand_margin_bottom = FOCUS_EXPAND
	return sb


## The Button variation for a card of [param rarity] ("rare" -> &"CardRare").
## Unknown rarities fall back to Common.
static func card_type(rarity: String) -> StringName:
	return StringName("Card" + _rarity(rarity).capitalize())


## The PanelContainer variation for a card of [param rarity] ("boon" -> &"PanelCardBoon").
static func card_panel_type(rarity: String) -> StringName:
	return StringName("PanelCard" + _rarity(rarity).capitalize())


## The card frame of [param rarity] from the shared theme, lit (hovered or
## focused) or [param disabled] (greyed, Bone face), for cards drawn in code:
## [code]draw_style_box(UiKit.card_style(rarity, has_focus()), rect)[/code].
static func card_style(rarity: String, lit: bool = false, disabled: bool = false) -> StyleBox:
	var t: Theme = shared_theme()
	var type_name: StringName = card_type(rarity)
	if disabled:
		return t.get_stylebox(&"disabled", type_name)
	return t.get_stylebox(&"hover" if lit else &"normal", type_name)


## The ProgressBar variation for bar [param kind] (&"hp", &"mana", &"xp",
## &"xp_line").
static func bar_type(kind: StringName) -> StringName:
	return BARS.get(kind, &"BarXp")


## The PanelContainer variation for a header ribbon of [param mood]
## (&"blood" or &"hearth"); anything else gets the Blood ribbon.
static func ribbon_type(mood: StringName) -> StringName:
	return RIBBONS.get(mood, &"PanelRibbon")


## A horizontal rule from the kit at least [param min_width] px wide: the
## carved groove with brass finials ([code]divider_h[/code]) and, when
## [param ornament] is true, the brass knot ([code]divider-knot[/code]) at its
## centre, snapped to whole pixels. Use it wherever a page needs a divider,
## so every page shares one rule.
## [codeblock]
## page_column.add_child(UiKit.divider())
## [/codeblock]
static func divider(ornament: bool = true, min_width: float = 48.0) -> Control:
	var rule := Control.new()
	rule.name = &"KitDivider"
	rule.custom_minimum_size = Vector2(min_width, 7)
	rule.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var groove: StyleBoxTexture = nine(&"divider_h")
	var knot: Texture2D = texture(&"divider-knot") if ornament else null
	rule.draw.connect(func() -> void:
		rule.draw_style_box(groove, Rect2(Vector2.ZERO, Vector2(rule.size.x, 7)))
		if knot != null:
			var at := Vector2(floorf((rule.size.x - knot.get_width()) * 0.5), 0.0)
			rule.draw_texture(knot, at))
	return rule


## The colour behind text on kit [param surface] (a key of [constant SURFACES]);
## pass it to [method UiPalette.readable_on].
static func surface(surface_name: StringName) -> Color:
	return SURFACES.get(surface_name, UiPalette.SOOT)


## A small theme that turns text dark: Soot ink for labels and rich text,
## Char for headings, Dark oak for micro text. Set it on a parchment panel
## (see [method use_ink]); sizes still come from the shared theme above it,
## so the Text size setting keeps working.
static func ink_theme() -> Theme:
	if _ink != null:
		return _ink
	var t := Theme.new()
	t.set_color(&"font_color", &"Label", UiPalette.SOOT)
	t.set_color(&"font_outline_color", &"Label", UiPalette.STRAW)
	t.set_color(&"font_shadow_color", &"Label", Color(UiPalette.INK, 0.0))
	t.set_constant(&"outline_size", &"Label", 0)
	t.set_constant(&"shadow_outline_size", &"Label", 0)
	t.set_color(&"font_color", &"LabelHeading", UiPalette.CHAR)
	t.set_color(&"font_color", &"LabelTitle", UiPalette.CHAR)
	t.set_color(&"font_color", &"LabelMicro", UiPalette.DARK_OAK)
	# Text that carries an Ink drop shadow over the world drops it on paper.
	for v: StringName in [&"LabelTitle", &"LabelHud", &"LabelCallout", &"LabelNumber"]:
		t.set_color(&"font_shadow_color", v, Color(UiPalette.INK, 0.0))
		t.set_constant(&"outline_size", v, 0)
		t.set_constant(&"shadow_outline_size", v, 0)
	t.set_color(&"font_color", &"LabelCallout", UiPalette.CHAR)
	t.set_color(&"font_color", &"LabelNumber", UiPalette.CHAR)
	# A header ribbon pinned to a page is dyed cloth, not paper: its label
	# keeps the shared theme's Straw.
	t.set_color(&"font_color", &"LabelRibbon", UiPalette.STRAW)
	t.set_color(&"default_color", &"RichTextLabel", UiPalette.SOOT)
	_ink = t
	return t


## Makes every label under [param control] (usually a [code]PanelParchment[/code]
## panel) read in dark ink, by giving it [method ink_theme].
static func use_ink(control: Control) -> void:
	control.theme = ink_theme()


## The shared UI theme (res://assets/ui/theme.tres).
static func shared_theme() -> Theme:
	return load(THEME_PATH) as Theme


static func _rarity(rarity: String) -> String:
	var r: String = rarity.to_lower()
	return r if RARITIES.has(StringName(r)) else "common"
