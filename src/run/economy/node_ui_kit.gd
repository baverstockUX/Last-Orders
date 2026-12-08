class_name NodeUiKit
extends RefCounted
## Shared look and plumbing for the event, merchant, hearth and treasure
## scenes: art-bible palette (section 4.1), oak and parchment panels
## (section 7), the status strip, roll presentation through the roll panel
## contract with a built-in fallback, and debug-only demo runs and screenshots.
##
## Usage (inside a composition root):
## [codeblock]
## NodeUiKit.apply_theme(self)
## var final: RollResult = await NodeUiKit.present_roll(self, roll, run.luck, reroll_callable)
## [/codeblock]

const ROLL_PANEL_PATH: String = "res://src/ui/roll_panel/roll_panel.tscn"
const THEME_PATH: String = "res://assets/ui/theme.tres"

const INK := Color("#0E0A12")
const SOOT := Color("#1C1622")
const UMBRA := Color("#2E2536")
const DUSK := Color("#463B4F")
const ASH := Color("#6A5E6E")
const PEWTER := Color("#988C94")
const BONE := Color("#CBBFB8")
const CANDLE := Color("#F4EDE1")
const CHAR := Color("#3A1F1A")
const DARK_OAK := Color("#5C3324")
const OAK := Color("#85502F")
const TAN := Color("#B07444")
const HONEY := Color("#D9A066")
const STRAW := Color("#F2CF8C")
const WINE := Color("#4A1420")
const BLOOD := Color("#7A1F2B")
const EMBER_RED := Color("#B3322F")
const FLAME := Color("#E0602F")
const GOLD := Color("#F7A13B")
const SPARK := Color("#FFE27A")
const DEEP := Color("#142033")
const SLATE := Color("#1F3550")
const STEEL := Color("#2F5470")
const DAMP := Color("#4C7F94")
const FROST := Color("#7FB3B8")
const ICE := Color("#C2E3DC")
const MOSS_DARK := Color("#25381F")
const MOSS := Color("#4F6B2E")
const LICHEN := Color("#94B04A")
const ARCANE_DEEP := Color("#3D2459")
const ARCANE := Color("#6B3F8C")
const ARCANE_LIGHT := Color("#A574C9")
## Hearthlight ramp (art bible 4.2), allowed on Hearth nodes and UI.
const HEARTH: Array[Color] = [Color("#2A140F"), Color("#5E2A12"), Color("#A84A18"), Color("#E07B23"), Color("#FFB54D"), Color("#FFE8B0")]
## Act ramps: Cellar Mould, Drowned Teal, Velvet.
const ACT_RAMPS: Array = [
	[Color("#1B1A10"), Color("#36341C"), Color("#5C5A2A"), Color("#8A8638"), Color("#B8B254"), Color("#DCD98E")],
	[Color("#08181C"), Color("#0F3036"), Color("#175058"), Color("#23787A"), Color("#4FA9A0"), Color("#A6E0CC")],
	[Color("#1A0B1E"), Color("#3A1238"), Color("#631C55"), Color("#8E2C6E"), Color("#C04F8A"), Color("#F08CB4")],
]
## Stat colours (art bible 4.3): Might, Finesse, Wits, Charm. The one table
## in [UiPalette], so the node screens agree with every other screen.
const STAT_COLOURS: Dictionary[StringName, Color] = UiPalette.STAT_COLOURS


## The accent ramp of [param act] (1 to 3).
static func act_ramp(act: int) -> Array:
	return ACT_RAMPS[clampi(act, 1, ACT_RAMPS.size()) - 1]


## Applies the UI theme (assets/ui/theme.tres when present, else a built-in oak theme).
static func apply_theme(root: Control) -> void:
	if ResourceLoader.exists(THEME_PATH):
		var t: Resource = load(THEME_PATH)
		if t is Theme:
			root.theme = t
			return
	root.theme = fallback_theme()


## A minimal oak theme for when the shared theme is not available.
static func fallback_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = UiThemeBuilder.live_role_size(&"body")
	t.set_stylebox(&"normal", &"Button", oak_box(DARK_OAK, HONEY))
	t.set_stylebox(&"hover", &"Button", oak_box(OAK, CANDLE))
	t.set_stylebox(&"pressed", &"Button", oak_box(CHAR, HONEY))
	t.set_stylebox(&"focus", &"Button", outline_box(CANDLE))  # [lane:screens]
	t.set_stylebox(&"disabled", &"Button", oak_box(UMBRA, DUSK))
	t.set_color(&"font_color", &"Button", CANDLE)
	t.set_color(&"font_hover_color", &"Button", CANDLE)  # [lane:screens]
	t.set_color(&"font_focus_color", &"Button", CANDLE)  # [lane:screens]
	t.set_color(&"font_disabled_color", &"Button", ASH)
	t.set_color(&"font_color", &"Label", CANDLE)
	return t


## Oak panel: Ink outline, oak border, [param fill], honey top-left highlight.
static func oak_box(fill: Color, highlight: Color = HONEY) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = INK
	b.set_border_width_all(1)
	b.border_width_top = 2
	b.shadow_color = Color(highlight, 0.0)
	b.content_margin_left = 8
	b.content_margin_right = 8
	b.content_margin_top = 4
	b.content_margin_bottom = 4
	b.corner_detail = 1
	b.set_corner_radius_all(2)
	b.anti_aliasing = false
	return b


## Parchment panel (Straw fill, Honey and Tan edges) for event text.
static func parchment_box() -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = STRAW
	b.border_color = TAN
	b.set_border_width_all(2)
	b.set_content_margin_all(10)
	b.anti_aliasing = false
	return b


## A one-pixel outline box used for focus.
static func outline_box(colour: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.draw_center = false
	b.border_color = colour
	b.set_border_width_all(1)
	b.anti_aliasing = false
	return b


## A dark framed panel for cards and plates.
static func frame_box(fill: Color = SOOT, border: Color = DARK_OAK) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = fill
	b.border_color = border
	b.set_border_width_all(2)
	b.set_content_margin_all(6)
	b.shadow_color = Color(INK, 0.6)
	b.shadow_size = 3
	b.shadow_offset = Vector2(0, 2)
	b.anti_aliasing = false
	return b


## The status strip's frame: a dark plate like [method frame_box] with slim
## vertical margins, so one line of Micro text fits its 20 px row.
static func strip_box() -> StyleBoxFlat:
	var b: StyleBoxFlat = frame_box(SOOT, DARK_OAK)
	b.content_margin_top = 1
	b.content_margin_bottom = 1
	return b


## How far the kit oak frame's rim (outer Ink, oak, inner Ink: 7 px) reaches
## outside the view it frames, game px.
const FRAME_OUTSET: int = 7


## The kit oak frame (art bible 7: oak rim, brass corner brackets; no
## centre) placed around a scene view at [param view_rect], so the view's
## edge meets the frame's inner line. Ignores the mouse.
## [codeblock]
## add_child(NodeUiKit.kit_frame(Rect2(15, 30, 610, 170)))
## [/codeblock]
static func kit_frame(view_rect: Rect2) -> PanelContainer:
	var sb: StyleBoxTexture = UiKit.nine(&"panel-oak_normal")
	sb.draw_center = false
	var p := PanelContainer.new()
	p.add_theme_stylebox_override(&"panel", sb)
	p.position = view_rect.position - Vector2(FRAME_OUTSET, FRAME_OUTSET)
	p.size = view_rect.size + Vector2(FRAME_OUTSET, FRAME_OUTSET) * 2.0
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## The status strip on the kit inset panel (a recessed Umbra plate), slim
## enough for one line of Micro text in a 20 px row. Keep it to the left
## half of the screen: the key hint strip sits at the bottom right.
static func kit_strip() -> PanelContainer:
	var p := PanelContainer.new()
	p.theme_type_variation = &"PanelInset"
	p.add_theme_stylebox_override(&"panel", UiKit.nine(&"panel-inset_normal", Vector4(7, 1, 7, 1)))
	return p


## A dark kit inset slot holding [param tex] at 1x, centred: the icon gets
## [param pad] px of dark field on every side, so dark icons never sink
## into brown or parchment cards, and the slot is never smaller than
## [param min_side] (one slot size per row of cards, whatever the icon).
## A null texture leaves an empty slot.
static func icon_slot(tex: Texture2D, pad: int = 4, min_side: int = 0) -> PanelContainer:
	var slot := PanelContainer.new()
	slot.add_theme_stylebox_override(&"panel", UiKit.nine(&"panel-inset_normal"))
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var edge: int = 24 if tex == null else maxi(int(tex.get_width()), int(tex.get_height()))
	var side: int = maxi(edge + pad * 2, min_side)
	slot.custom_minimum_size = Vector2(side, side)
	var icon := TextureRect.new()
	icon.texture = tex
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon)
	return slot


## The 24 px icon for a shop or treasure entry of [param kind] and
## [param id] ([method IconLibrary.entry_texture]), falling back to the
## kind's glyph, then to a coin.
static func entry_icon(kind: String, id: String) -> Texture2D:
	var tex: Texture2D = IconLibrary.entry_texture(StringName(kind), id)
	if tex == null:
		tex = IconLibrary.texture_or_fallback(StringName(kind), id)
	if tex == null:
		tex = PixelIcon.make_texture(&"coin")
	return tex


## Label variation per text role (UiThemeBuilder.TYPE_ROLES).
const ROLE_VARIATIONS: Dictionary[StringName, StringName] = {
	&"micro": &"LabelMicro", &"body": &"LabelBody", &"heading": &"LabelHeading",
	&"title": &"LabelTitle", &"hud": &"LabelHud", &"number": &"LabelNumber",
}


## A Label in text role [param role] (&"micro", &"body", &"heading",
## &"title", see [method UiThemeBuilder.role_size]) at the player's Text size.
## [param colour] is nudged along its palette ramp until it passes WCAG AA on
## [param on] (the colour behind the label: Soot for the dark panels and
## backdrops, Straw for parchment). [param outline] adds the world-text Ink
## outline and shadow, for labels drawn straight over scene art.
## [codeblock]
## var title: Label = NodeUiKit.label("Treasure", NodeUiKit.STRAW, &"heading", true)
## [/codeblock]
static func label(text: String, colour: Color = CANDLE, role: StringName = &"body", outline: bool = false, on: Color = SOOT) -> Label:
	var l := Label.new()
	l.text = text
	if outline:
		UiThemeBuilder.style_world_label(l, role, UiPalette.readable_on(colour, on))
	else:
		# Size and font come from the theme variation (decision 1), so the
		# font switch and the Text size setting reach this label.
		l.theme_type_variation = role_variation(role)
		l.add_theme_color_override(&"font_color", UiPalette.readable_on(colour, on))
	return l


## The Label theme variation for text role [param role] (&"micro",
## &"body", &"heading", &"title", &"hud" or &"number"); body for any other.
static func role_variation(role: StringName) -> StringName:
	return ROLE_VARIATIONS.get(role, &"LabelBody")


## [param colour] made readable on [param on] (WCAG AA body text), for
## colours set on labels after they are built.
static func text_colour(colour: Color, on: Color = SOOT) -> Color:
	return UiPalette.readable_on(colour, on)


## A Panel-backed container with [param style].
static func panel(style: StyleBox) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override(&"panel", style)
	return p


## Status strip text: HP, gold and Luck pips.
static func status_text(run: RunData, luck_cap: int) -> String:
	return "HP %d/%d     Gold %s     Luck %d of %d" % [run.hp, run.max_hp, gold_text(run.gold), run.luck, luck_cap]


## Gold for display ("9,999+" above the cap).
static func gold_text(gold: int) -> String:
	if gold > 9999:
		return "9,999+"
	var s: String = str(gold)
	return s.substr(0, s.length() - 3) + "," + s.substr(s.length() - 3) if gold >= 1000 else s


## Colour for a reward line: heals and gains Lichen, losses Ember red, else Candle.
static func line_colour(line: String) -> Color:
	if line.begins_with("-") or line.begins_with("Lost") or line.begins_with("Belt full"):
		return EMBER_RED
	if line.begins_with("+") or line.begins_with("Healed") or line.begins_with("Relic") or line.begins_with("New"):
		return LICHEN
	return CANDLE


## Shows [param result] in the shared roll panel (or the built-in fallback)
## and returns the final result once the player closes it. [param reroll]
## must return a new RollResult when Luck is spent.
static func present_roll(host: Node, result: RollResult, luck_available: int, reroll: Callable) -> RollResult:
	var panel: Node = null
	if ResourceLoader.exists(ROLL_PANEL_PATH):
		var packed: Resource = load(ROLL_PANEL_PATH)
		if packed is PackedScene:
			panel = (packed as PackedScene).instantiate()
	if panel == null or not panel.has_method(&"present") or not panel.has_signal(&"closed"):
		if panel != null:
			panel.free()
		panel = EventRollPanel.new()
	host.add_child(panel)
	Bus.roll_presented.emit(result)
	panel.call(&"present", result, luck_available, reroll)
	var final: Variant = await panel.closed
	if is_instance_valid(panel):
		panel.queue_free()
	return final as RollResult if final is RollResult else result


## Debug only: builds a demo run when the scene is launched alone with
## [code]--route=<id>[/code]. Returns true when it did (the caller must then
## skip saves). Optional user args: --act=N, --gold=N, --luck=N, --hp=N.
static func ensure_demo_run(db: GameDb) -> bool:
	if not OS.is_debug_build():
		ensure_streams()
		return false
	var args: Dictionary = user_args()
	if RunState.has_run() and not args.has("demo"):
		ensure_streams()
		return false
	var run := RunData.new()
	run.run_id = 1
	run.run_seed = int(args.get("seed", "20261205"))
	run.status = RunData.STATUS_ACTIVE
	run.act = clampi(int(args.get("act", "1")), 1, 3)
	run.row = 3
	run.node_id = "demo_a%d" % run.act
	run.max_hp = 120
	run.hp = int(args.get("hp", "84"))
	run.gold = int(args.get("gold", "140"))
	run.luck = int(args.get("luck", "1"))
	run.weapon_id = "shortsword"
	run.spell_id = "firebolt"
	run.tale_id = str(args.get("tale", ""))
	run.stat_mods = {"might": 1, "finesse": 1, "wits": 0, "charm": 2}
	var relics: Array = db.pool(&"relics")
	for r: Dictionary in relics:
		if str(r.get("id", "")) in str(args.get("relics", "")).split(","):
			run.relics.append({"id": str(r["id"]), "state": {}})
	Rng.streams.begin_run(run.run_seed)
	RunState.begin(run)
	return true


## Starts the run's RNG streams when nothing has yet (a node scene opened
## straight from a saved run): restores the saved snapshot, else seeds them
## from the run seed.
static func ensure_streams() -> void:
	if Rng.streams.is_running() or not RunState.has_run():
		return
	var run: RunData = RunState.data
	if run.rng.is_empty() or not Rng.streams.set_state(run.rng):
		Rng.streams.begin_run(run.run_seed)


## The effective stat provider: RunFlow.stat, or the run's own stat_mods in a
## demo (RunFlow may not be built yet).
static func stat_provider(run: RunData, demo: bool) -> Callable:
	if demo:
		return func(stat: StringName) -> int: return int(run.stat_mods.get(String(stat), 0))
	return RunState.flow.stat


## The point of a flight at [param k] (0 to 1) from [param from] to
## [param to] along an arc [param arc] px high, in [param steps] whole-pixel
## steps (art bible: stepped motion on the pixel grid). Used by the icons
## that fly to a status strip on the Merchant and Event screens; the shared
## card kit in src/ui/common/cards could take this over later.
static func arc_point(from: Vector2, to: Vector2, arc: float, steps: int, k: float) -> Vector2:
	var n: float = float(maxi(steps, 1))
	var q: float = clampf(floorf(k * n) / n, 0.0, 1.0)
	var mid: Vector2 = (from + to) * 0.5 + Vector2(0.0, -arc)
	return from.lerp(mid, q).lerp(mid.lerp(to, q), q).round()


## Debug only: applies evidence settings from the user args before a node
## scene builds: [code]--text=125|150[/code] (Text size) and
## [code]--reduce-motion[/code]. Shots run with a throwaway XDG_DATA_HOME, so
## nothing here reaches a real profile.
static func apply_debug_settings() -> void:
	if not OS.is_debug_build() or Profile.data == null:
		return
	var args: Dictionary = user_args()
	if args.has("text"):
		Profile.data.set_setting("text_scale_pct", int(args["text"]))
	if args.has("reduce-motion"):
		Profile.data.set_setting("reduce_motion", true)
	if (args.has("text") or args.has("reduce-motion")) and ResourceLoader.exists(THEME_PATH):
		AccessibilityApplier.new(load(THEME_PATH) as Theme).apply(Profile.data.effective_settings())


## True when motion should be reduced (the player's setting or the system's).
static func motion_reduced() -> bool:
	var settings: Dictionary = Profile.data.effective_settings() if Profile.data != null else {}
	return AccessibilityApplier.motion_reduced(settings)


## User args after "--" as {"key": "value"} ("--shot=x.png" -> {"shot": "x.png"}).
static func user_args() -> Dictionary:
	var out: Dictionary = {}
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv: PackedStringArray = a.trim_prefix("--").split("=", true, 1)
			out[kv[0]] = kv[1] if kv.size() > 1 else "true"
	return out


## Debug only: with --shot=<path> [--seconds=N], saves a PNG of the viewport
## after N seconds and quits. Returns true when a shot is scheduled.
static func schedule_shot(host: Node) -> bool:
	var args: Dictionary = user_args()
	if not OS.is_debug_build() or not args.has("shot"):
		return false
	var path: String = str(args["shot"])
	var timer: SceneTreeTimer = host.get_tree().create_timer(float(args.get("seconds", "2.0")), true, false, true)
	timer.timeout.connect(func() -> void:
		var img: Image = host.get_viewport().get_texture().get_image()
		var abs_path: String = path if path.is_absolute_path() else ProjectSettings.globalize_path("res://" + path)
		DirAccess.make_dir_recursive_absolute(abs_path.get_base_dir())
		img.save_png(abs_path)
		print("Screenshot saved: ", abs_path)
		host.get_tree().quit())
	return true
