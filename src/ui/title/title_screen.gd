extends Control
## Composition root of the title screen (hud-and-menus.md rule 11). Reads
## Profile, RunState and GameData only.
##
## The tavern at night with pixel-art rain in three depths, splashes, eave
## drips, mist and rare distant lightning ([RainLayer]), chimney smoke
## ([SmokeLayer]), windows and lamps flickering like firelight with someone
## now and then walking past downstairs ([TitleLightsLayer]), and under it
## all the cellar. Which painting shows is balance.ui.title.background:
## [br]- "threat" (assets/art/title/threat.png): cosy above, wrong below.
##   The cellar's arch beside the outbuilding is burst open, its doors
##   thrown aside, roots out over the verge and the road, a sickly light
##   pouring up on to the wall and the puddles, and something large in the
##   dark with its hands on the road. [TitleBreachLayer] animates the
##   painting's own pixels: the light breathes and swells, eyes blink and
##   open, the roots lift, and on the big beat's lightning the thing is
##   lit hard, risen in the arch, for the length of the flash.
## [br]- "calm" (assets/art/backgrounds/title/far.png): the earlier
##   picture with the cellar drawn over it ([TitleUnderglowLayer],
##   [TitleCellarLayer]).
## [br][TitleThreat] sets the rhythm for both. The first of it shows while
## the painting still plays alone. On a thud the lantern and the inn sign
## swing, the windows gutter in a wave from the cellar end, the chimney
## coughs, the logo's glow gutters (its letters stay gold), and whoever is
## at a window stops to listen.
##
## The opening ([TitleSequence]): the painting alone, then lightning strikes
## the Last Orders logo in (a stepped fade under Reduce flashing), the
## tagline types out and "Press any button" pulses. That first press (key,
## pad, click or touch) is also the browser's unlock for sound and
## fullscreen; it starts the music and drops the menu in. Any press skips
## the opening; back from a night the title opens on the menu.
##
## The menu ([TitleMenu], hanging signs on the right): Continue the night
## (only with a saved run; its card shows the class, where it stopped and
## its health), New night (to the tavern; refused in debug builds while data
## has errors), "Begin a new story as ..." while offered, How to Play,
## Settings, Credits ([CreditsScreen]) and Quit (hidden on the web).
## Keyboard, gamepad, mouse and touch all work; focus starts on Continue
## when there is a run, else New night. After a while with no input the menu
## fades and the painting plays alone until any input ([TitleIdle]). Reduce
## motion and Reduce flashing apply live.
##
## Debug builds: [code]--title-state=<painting|reveal|reveal-live|prompt|menu|idle>[/code]
## holds the opening there (reveal-live plays it for --title-shot frames), [code]--title-credits[/code] opens Credits,
## [code]--title-fake-run[/code] shows the Continue card and
## [code]--reduce-motion[/code] / [code]--reduce-flashing[/code] turn those
## settings on, [code]--text=125|150[/code] sets the Text size for the
## shot (evidence runs use a throwaway profile) and
## [code]--title-background=<threat|calm>[/code] picks the painting.

const ART_PATH: String = "res://assets/art/backgrounds/title/far.png"
const SETTINGS_SCENE: String = "res://src/ui/menus/settings_screen.tscn"

@onready var _art: TextureRect = %Art
@onready var _smoke: SmokeLayer = %Smoke
@onready var _lights: TitleLightsLayer = %Lights
@onready var _rain: RainLayer = %Rain
@onready var _logo: Label = %Logo
@onready var _logo_glow: Sprite2D = %LogoGlow
@onready var _cellar: TitleCellarLayer = %Cellar
@onready var _underglow: TitleUnderglowLayer = %Underglow
@onready var _tagline: Label = %Tagline
@onready var _prompt: Label = %Prompt
@onready var _version: Label = %Version
@onready var _menu_panel: TitleMenu = %MenuPanel
@onready var _new_night: Button = %NewNight
@onready var _continue: Button = %Continue
@onready var _how_to_play: Button = %HowToPlay
@onready var _settings: Button = %Settings
@onready var _credits: Button = %Credits
@onready var _quit: Button = %Quit
@onready var _data_errors: Label = %DataErrors
@onready var _overlay: CanvasLayer = %Overlay

var _ui: Dictionary = {}
## "Begin a new story as ..." (veterans-and-classes.md rule 8): shown while a
## finished story's class waits and the class choice has not opened.
var _new_story: Button
## Prologue: replays the opening story (opening-story.md rule 2).
var _prologue: Button
var _logo_flicker: FireFlicker
var _logo_glow_alpha: Vector2 = Vector2(0.55, 0.5)
var _cfg: Dictionary = {}
var _prompt_dim: Color = UiPalette.HONEY
var _prompt_colour: Color = Color.TRANSPARENT
var _seq: TitleSequence
var _idle: TitleIdle
var _pad_hint: Label
var _focus_before_idle: Control
var _debug_state: String = ""
var _debug_background: String = ""
var _fake_run: bool = false
## True once the opening has played in this session: the next visit to the
## title (back from a night) opens on the menu.
static var opening_seen: bool = false


func _ready() -> void:
	UiShell.install(SceneRouter)
	# A run saved as ended but never concluded (closed during the results
	# screen) is banked now, exactly once (foundation-api.md 6.5).
	RunState.flow.credit_if_ended()
	_ui = GameData.db.balance("ui") if GameData.db != null else {}
	var title_cfg: Variant = _ui.get("title", {})
	var cfg: Dictionary = title_cfg if title_cfg is Dictionary else {}
	_cfg = cfg
	_read_debug_args()
	var settings: Dictionary = Profile.data.effective_settings() if Profile.data != null else {}
	var rng: RandomNumberGenerator = Rng.streams.cosmetic() if Rng.streams != null else null
	_rain.configure(cfg, reduced_motion(settings), flashes_allowed(settings), rng)
	_rain.sky_art = _art
	_rain.lightning_struck.connect(_on_lightning)
	Bus.settings_changed.connect(_on_settings_changed)
	var background: Dictionary = TitleScreenBackground.pick(cfg, _debug_background)
	var painted: bool = bool(background.get("painted", false))
	_art.texture = _texture(str(background.get("art", ART_PATH)))
	if _art.texture == null:
		# A painting that is missing falls back to the calm one, whole.
		painted = false
		_art.texture = _texture(ART_PATH)
	var smoke_cfg: Variant = cfg.get("smoke", {})
	_smoke.rain = _rain
	_smoke.configure(smoke_cfg if smoke_cfg is Dictionary else {}, reduced_motion(settings), rng, _art.texture)
	var lights_cfg: Variant = cfg.get("lights", {})
	_lights.configure(lights_cfg if lights_cfg is Dictionary else {}, reduced_motion(settings), not flashes_allowed(settings), rng, _art.texture)
	if painted:
		_use_breach(background)
	_cellar.configure(_sub(cfg, "threat"), reduced_motion(settings), flashes_allowed(settings), rng, _art.texture)
	_cellar.beat_event.connect(_on_threat_event)
	_underglow.rain = _rain
	_underglow.painted = painted
	_underglow.configure(_cellar.threat, _art.texture, _sub(_sub(cfg, "threat"), "under"), _sub(_sub(cfg, "threat"), "tendrils"))
	_build_logo_glow(cfg, reduced_motion(settings))
	_menu_panel.configure(_sub(cfg, "menu"), reduced_motion(settings))
	_build_new_story()
	_build_prologue()
	_new_night.pressed.connect(_on_new_night)
	_continue.pressed.connect(_on_continue)
	_how_to_play.pressed.connect(_on_how_to_play)
	_settings.pressed.connect(_on_settings)
	_credits.pressed.connect(_on_credits)
	_quit.pressed.connect(_on_quit)
	for b: Button in _buttons():
		b.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
	var has_run: bool = RunState.has_run() or _fake_run
	var shown: Array[StringName] = TitleMenuModel.items(has_run, _new_story != null, OS.has_feature("web"))
	_continue.visible = shown.has(TitleMenuModel.CONTINUE)
	_quit.visible = shown.has(TitleMenuModel.QUIT)
	_menu_panel.set_card(_continue_card() if has_run else {})
	_version.text = TitleMenuModel.version_text(str(ProjectSettings.get_setting("application/config/version", "")),
		str(_sub(cfg, "version").get("text", "")), str(_sub(cfg, "version").get("prefix", "v")))
	_dress_version(_sub(cfg, "version"))
	_dress_prompt(_sub(cfg, "prompt"))
	var errors: int = GameData.error_count()
	_data_errors.visible = OS.is_debug_build() and errors > 0
	_data_errors.text = tr("Data errors: %d (F9)") % errors
	SceneRouter.input_service.mouse_motion_switches = true
	_apply_touch_sizes()
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: _apply_touch_sizes())
	UiFocus.chain(_buttons())
	_menu_panel.arrange()
	_add_pad_hint()
	_idle = TitleIdle.new(_sub(cfg, "idle"))
	_start_sequence(settings)
	AudioDirector.play_music(&"music_title")
	_debug_open_how_to_play()
	_debug_apply_state()


# The threat painting: [TitleBreachLayer] takes the cellar layer's place
# (same threat, events and debug arguments) and the rain in front of the
# arch takes the cellar's light.
func _use_breach(background: Dictionary) -> void:
	var breach := TitleBreachLayer.new()
	breach.name = "Breach"
	add_child(breach)
	move_child(breach, _cellar.get_index())
	_cellar.queue_free()
	_cellar = breach
	breach.set_patches(_texture(str(background.get("light", ""))), _texture(str(background.get("creature", ""))),
		_texture(str(background.get("roots", ""))))
	_rain.set_mould_rects(TitleScreenBackground.rects(background.get("rain_rects", [])))


static func _texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


## Browsers only report a gamepad after one of its buttons is pressed on
## the page, so the web build says so beside the menu until a pad is seen
## (input-and-controls.md rule 10). Once a pad speaks, the bottom hint strip
## shows its buttons instead. Desktop sees pads as they are plugged in and
## needs no line; [code]--web-pad-hint[/code] shows it in a debug build for
## screenshots.
func _add_pad_hint() -> void:
	var forced: bool = OS.is_debug_build() and OS.get_cmdline_user_args().has("--web-pad-hint")
	if not (OS.has_feature("web") or forced):
		return
	var hint := Label.new()
	hint.name = "PadHint"
	hint.text = tr("Controller? Press any button on it.")
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# Micro text in the live font style (UiFonts): the size follows the Text
	# size setting and lands on whole pixels with a pixel font.
	hint.theme_type_variation = &"LabelMicro"
	hint.add_theme_color_override(&"font_color", UiPalette.CANDLE)
	# It sits over the wet road's bright reflections: a faint ink plate (and,
	# with the smooth font, the hint strip's ink outline) keeps it readable.
	hint.add_theme_color_override(&"font_outline_color", UiPalette.INK)
	hint.add_theme_constant_override(&"outline_size", 0 if UiFonts.is_pixel(&"micro", UiFonts.live_style()) else 2)
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(UiPalette.INK, 0.55)
	plate.set_corner_radius_all(2)
	plate.content_margin_left = 4
	plate.content_margin_right = 4
	plate.content_margin_top = 1
	plate.content_margin_bottom = 1
	hint.add_theme_stylebox_override(&"normal", plate)
	hint.modulate.a = 0.9
	hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# Sized by its text (it grows left from the menu's edge), so a larger
	# Text size or the touch text scale never cuts it short.
	hint.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	hint.clip_text = false
	add_child(hint)
	_pad_hint = hint
	_place_pad_hint()
	var refresh: Callable = func() -> void:
		if is_instance_valid(hint):
			hint.visible = forced or not InputService.pad_seen(SceneRouter.input_service.scheme, Input.get_connected_joypads().size())
	Input.joy_connection_changed.connect(func(_d: int, _c: bool) -> void: refresh.call())
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: refresh.call())
	refresh.call()


# The pad hint sits left of the lowest sign, clear of its marker lantern.
func _place_pad_hint() -> void:
	if _pad_hint == null:
		return
	var list: Rect2 = _menu_panel.list_rect()
	var vp: Vector2 = get_viewport_rect().size
	_pad_hint.offset_right = list.position.x - vp.x - 18.0
	_pad_hint.offset_bottom = list.end.y - vp.y
	_pad_hint.offset_left = _pad_hint.offset_right
	_pad_hint.offset_top = _pad_hint.offset_bottom - 14.0


func _process(delta: float) -> void:
	# Debug "reveal" holds the opening mid-strike for an evidence shot.
	if not (_debug_state == "reveal" and _seq.state == TitleSequence.State.REVEAL and _seq.elapsed() >= 0.06):
		_seq.step(delta)
	else:
		_seq.events.clear()
	if _seq.events.has(TitleSequence.EV_STRIKE):
		# The strike that cuts the logo in: lightning now, and its crack.
		_rain.strike_now()
		AudioDirector.play_sfx(&"title_logo_strike")
	_idle.step(delta, _overlay.get_child_count() > 0 or _seq.state < TitleSequence.State.PROMPT)
	_apply_sequence()
	# The candle behind the sign: a slow, soft flicker, hotter in the afterglow.
	var glow: float = _logo_glow_alpha.x + _logo_glow_alpha.y * (_logo_flicker.step(delta) - 1.0) + 0.15 * float(_seq.logo_heat())
	# The cellar's thud gutters it for a moment; the letters stay gold.
	var threat: TitleThreat = _cellar.threat
	_logo_glow.modulate.a = clampf(glow, 0.0, 1.0) * _seq.logo_alpha() * (threat.logo_gutter() if threat != null else 1.0)


## Starts the opening: at the menu when it has already played this session
## or a bot drives the game ([code]--autoplay[/code], [code]--padbot[/code]),
## else from the painting alone.
func _start_sequence(settings: Dictionary) -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var bot: bool = false
	for a: String in args:
		if a.begins_with("--autoplay") or a.begins_with("--padbot") or a.begins_with("--how-to-play="):
			bot = true
	var skip: bool = opening_seen or bot or _debug_state in ["menu", "idle"] or (_debug_state.is_empty() and _has_shot_arg(args))
	_seq = TitleSequence.new(_sub(_cfg, "sequence"), reduced_motion(settings), flashes_allowed(settings), skip, _tagline.text.length())
	_logo.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_tagline.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_menu_panel.visible = false
	if _seq.menu_visible():
		_open_menu(false)
	_apply_sequence()


# Evidence shots of other things (--shot, --title-shot) want the menu up,
# as before the opening existed; --title-state asks for a moment of it.
static func _has_shot_arg(args: PackedStringArray) -> bool:
	for a: String in args:
		if a.begins_with("--shot=") or a.begins_with("--title-shot=") or a == "--title-lightning" or a == "--title-walker" or a.begins_with("--title-threat") or a == "--web-pad-hint" or a == "--title-credits" or a == "--title-fake-run":
			return true
	return false


# The logo, tagline, prompt, menu and labels as the opening and the idle
# mode have them now.
func _apply_sequence() -> void:
	_logo.modulate.a = _seq.logo_alpha()
	_logo.visible_ratio = _seq.logo_shown()
	(_logo.material as ShaderMaterial).set_shader_parameter("heat", _seq.logo_heat())
	_tagline.visible_characters = _seq.tagline_chars()
	var ui: float = _idle.ui_alpha()
	_prompt.visible = _seq.prompt_visible()
	# The tag holds steady; its lettering pulses slowly between Candle and
	# the dim colour (steady under reduced motion).
	_prompt.modulate.a = ui
	var prompt_colour: Color = UiPalette.CANDLE if _seq.prompt_alpha() >= 1.0 else _prompt_dim
	if prompt_colour != _prompt_colour:
		_prompt_colour = prompt_colour
		_prompt.add_theme_color_override(&"font_color", prompt_colour)
	_menu_panel.modulate.a = ui
	_version.modulate.a = ui if _seq.state >= TitleSequence.State.PROMPT else 0.0
	if _pad_hint != null:
		_pad_hint.modulate.a = 0.9 * ui if _seq.menu_visible() else 0.0
	# The key hint strip belongs to the menu: hidden while the opening plays,
	# while the painting plays alone and under the credits.
	KeyHintBar.cinematic = not _seq.menu_visible() or _idle.is_idle() or not _logo.visible
	if _idle.is_idle() and _focus_before_idle == null:
		# Nothing focused: the key hint strip leaves with the menu.
		_focus_before_idle = get_viewport().gui_get_focus_owner()
		if _focus_before_idle != null:
			_focus_before_idle.release_focus()


func _exit_tree() -> void:
	KeyHintBar.cinematic = false


## Any press: wakes the title from idle, or, before the menu, opens it (and
## is used up either way). Mouse movement only wakes.
func _input(event: InputEvent) -> void:
	if _seq == null or _overlay.get_child_count() > 0:
		return
	if event is InputEventMouseMotion:
		if (event as InputEventMouseMotion).relative.length_squared() > 0.0 and _idle.poke():
			_wake()
		return
	if not TitleSequence.is_press(event):
		return
	if _idle.poke():
		_wake()
		get_viewport().set_input_as_handled()
		return
	if _seq.press():
		get_viewport().set_input_as_handled()
		_open_menu(true)


func _wake() -> void:
	if _focus_before_idle != null and is_instance_valid(_focus_before_idle) and _menu_panel.visible:
		_focus_before_idle.grab_focus()
	_focus_before_idle = null


# The menu drops in and takes focus. [param pressed]: the player's own press
# brought it (the browser will now let sound and fullscreen start).
func _open_menu(pressed: bool) -> void:
	opening_seen = true
	_menu_panel.visible = true
	_menu_panel.arrange()
	_menu_panel.open()
	_place_pad_hint()
	var first: Button = _continue if _continue.visible else _new_night
	# Silent: the first focus is not the player moving.
	first.grab_focus.call_deferred()
	if pressed:
		AudioDirector.play_sfx(&"ui_confirm")
		AudioDirector.play_music(&"music_title")
		if OS.has_feature("web") and Profile.data != null and str(Profile.data.effective_settings().get("display_mode", "windowed")) == "fullscreen":
			get_window().mode = Window.MODE_FULLSCREEN


## What the cellar did: its sounds, the strike it asks for, and the
## tavern's reaction to a thump (candles gutter, the walker stops; on the
## big beat every window gutters in a wave from the cellar end and the
## chimney coughs).
func _on_threat_event(event: StringName) -> void:
	var jolt: Dictionary = _sub(_sub(_cfg, "threat"), "jolt")
	var react: Dictionary = _sub(_sub(_cfg, "threat"), "react")
	match event:
		TitleThreat.EV_BIG:
			if _lights.lights != null:
				_lights.lights.gutter_wave(float(react.get("gutter_steps", 4.0)), float(react.get("wave_from_x", 430.0)), float(react.get("wave_px_s", 520.0)))
			if _smoke.plume != null:
				_smoke.plume.burst(int(react.get("smoke_puffs", 6)))
		TitleThreat.EV_THUD, TitleThreat.EV_SLAM:
			AudioDirector.play_sfx(&"title_hatch_thud")
			if _lights.lights != null:
				_lights.lights.pause_walk(float(jolt.get("walker_pause_s", 1.6)))
				_lights.lights.gutter(float(jolt.get("gutter_steps", 1.5)))
		TitleThreat.EV_GROWL:
			AudioDirector.play_sfx(&"title_cellar_growl")
		TitleThreat.EV_RATS:
			AudioDirector.play_sfx(&"title_rats")
		TitleThreat.EV_STRIKE:
			_rain.strike_now()


# The version: Jersey 10 at its native size in the kit's colour named by
# "colour" (Pewter) on a soft Ink plate (the pad hint's plate: Ink at
# plate_alpha, plate_pad_px either side), so it reads over the wet road
# and the cellar's light; inset_px up from the bottom of the screen and
# right_px in from its right edge, left of the sign post's stone footing
# (balance.ui.title.version).
func _dress_version(cfg: Dictionary) -> void:
	var inset: float = float(cfg.get("inset_px", 4))
	var pad: float = maxf(0.0, float(cfg.get("plate_pad_px", 3)))
	_version.add_theme_font_override(&"font", UiFonts.family_font(UiFonts.JERSEY))
	_version.add_theme_font_size_override(&"font_size", UiFonts.NATIVE[UiFonts.JERSEY])
	_version.add_theme_color_override(&"font_color", Color(str(cfg.get("colour", "#988C94"))))
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(UiPalette.INK, clampf(float(cfg.get("plate_alpha", 0.7)), 0.0, 1.0))
	plate.set_corner_radius_all(2)
	plate.content_margin_left = pad
	plate.content_margin_right = pad
	_version.add_theme_stylebox_override(&"normal", plate)
	_version.offset_right = -float(cfg.get("right_px", inset)) + pad
	# The line box ends a descender below the baseline: the digits sit inset_px up.
	_version.offset_bottom = -inset + float(cfg.get("descender_px", 2))
	_version.offset_top = _version.offset_bottom - 14.0
	# The plate is only as wide as the lettering.
	_version.offset_left = _version.offset_right - ceilf(_version.get_minimum_size().x)
	_version.visible = not _version.text.is_empty()


# "Press any button" on a small oak tag (the menu's plank, chamfered), so
# it does not float over the puddle: tag_pad_px of oak either side of the
# lettering, which pulses to dim_colour; offset_x_px and offset_y_px move
# it from the middle of the screen's foot (on the threat painting: left,
# off the roots and the thing's hand) (balance.ui.title.prompt).
func _dress_prompt(cfg: Dictionary) -> void:
	var pad := Vector2(float(cfg.get("tag_pad_x_px", 8)), float(cfg.get("tag_pad_y_px", 3)))
	_prompt_dim = Color(str(cfg.get("dim_colour", "#D9A066")))
	_prompt.anchor_left = 0.5
	_prompt.anchor_right = 0.5
	var by := Vector2(float(cfg.get("offset_x_px", 0)), float(cfg.get("offset_y_px", 0)))
	_prompt.offset_left = by.x
	_prompt.offset_right = by.x
	_prompt.offset_top += by.y
	_prompt.offset_bottom += by.y
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	var tag := Control.new()
	tag.name = "Tag"
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.show_behind_parent = true
	tag.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tag.set_anchors_preset(Control.PRESET_FULL_RECT)
	tag.draw.connect(func() -> void:
		var r := Rect2(-pad, tag.size + pad * 2.0)
		TitleMenu.draw_plank(tag, Rect2(r.position.floor(), r.size.ceil()), UiPalette.DARK_OAK, UiPalette.OAK, UiPalette.CHAR)
		# One brass stud at each end, as on the signs.
		for sx: float in [r.position.x + 3.0, r.end.x - 6.0]:
			var sy: float = floorf(r.position.y + r.size.y * 0.5) - 1.0
			tag.draw_rect(Rect2(sx, sy, 3, 3), UiPalette.INK)
			tag.draw_rect(Rect2(sx, sy, 2, 2), UiPalette.GOLD)
			tag.draw_rect(Rect2(sx, sy, 1, 1), UiPalette.SPARK))
	_prompt.add_child(tag)
	_prompt.resized.connect(tag.queue_redraw)


# The Continue card's contents from the saved run.
func _continue_card() -> Dictionary:
	var run: RunData = RunState.data
	if _fake_run and not RunState.has_run():
		return TitleMenuModel.continue_card("The Hedge Witch", 2, 4, 17, 26)
	var who: String = ""
	if GameData.db != null and Profile.data != null:
		var classes := PlayerClasses.new(GameData.db, Profile.data)
		var id: String = run.class_id if not run.class_id.is_empty() else classes.default_id()
		who = str(classes.entry(id).get("name", ""))
	return TitleMenuModel.continue_card(who, run.act, run.row, run.hp, run.max_hp)


static func _sub(d: Dictionary, key: String) -> Dictionary:
	var v: Variant = d.get(key, {})
	return v if v is Dictionary else {}


func _read_debug_args() -> void:
	if not OS.is_debug_build():
		return
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--title-state="):
			_debug_state = a.trim_prefix("--title-state=")
		elif a.begins_with("--title-background="):
			_debug_background = a.trim_prefix("--title-background=")
		elif a == "--title-fake-run":
			_fake_run = true
		elif a == "--reduce-motion" and Profile.data != null:
			Profile.data.set_setting("reduce_motion", true)
		elif a == "--reduce-flashing" and Profile.data != null:
			Profile.data.set_setting("reduce_flashing", true)
		elif a.begins_with("--text=") and Profile.data != null:
			Profile.data.set_setting("text_scale_pct", a.trim_prefix("--text=").to_int())
			AccessibilityApplier.new(load("res://assets/ui/theme.tres") as Theme).apply(Profile.data.effective_settings())


# Debug: holds the opening at the asked moment, or opens Credits.
func _debug_apply_state() -> void:
	if not OS.is_debug_build():
		return
	if OS.get_cmdline_user_args().has("--title-credits"):
		_on_credits()
		var c: CreditsScreen = _overlay.get_child(_overlay.get_child_count() - 1) as CreditsScreen
		if c != null:
			c.seek.call_deferred(0.42)
			c.set_process.call_deferred(false)
	match _debug_state:
		"painting":
			_seq.painting_s = INF
		"reveal":
			_seq.painting_s = 1.0
		"reveal-live":
			# With --title-shot: the strike lands on the first frames saved.
			_seq.painting_s = 2.1
		"prompt":
			_seq.painting_s = 0.2
		"idle":
			_idle.after_s = 1.0


func _build_logo_glow(cfg: Dictionary, reduced: bool) -> void:
	var lg: Variant = cfg.get("logo_glow", {})
	var c: Dictionary = lg if lg is Dictionary else {}
	var rate: float = float(c.get("rate_hz", 0.5)) * (float(c.get("reduced_rate_scale", 0.5)) if reduced else 1.0)
	_logo_flicker = FireFlicker.new(77, rate, float(c.get("smoothing_s", 0.35)), float(c.get("depth", 0.3)))
	_logo_glow_alpha = Vector2(float(c.get("alpha", 0.55)), float(c.get("alpha_per_level", 0.6)))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_logo_glow.texture = TitleLightsLayer.glow_texture(256)
	_logo_glow.scale = Vector2(1.5, 0.5)
	_logo_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_logo_glow.material = add


## Reduced motion: the Reduce motion setting, or the system's
## reduce-animation preference.
static func reduced_motion(settings: Dictionary) -> bool:
	return AccessibilityApplier.motion_reduced(settings)


## Reduce motion or Reduce flashing toggled in Settings: the rain, the
## smoke and the lights follow at once, behind the open settings screen.
func _on_settings_changed(key: StringName) -> void:
	if key != &"reduce_motion" and key != &"reduce_flashing":
		return
	var settings: Dictionary = Profile.data.effective_settings() if Profile.data != null else {}
	_cellar.set_flags(reduced_motion(settings), flashes_allowed(settings))
	_seq.set_flags(reduced_motion(settings), flashes_allowed(settings))
	_menu_panel.reduced = reduced_motion(settings)
	_smoke.set_reduced_motion(reduced_motion(settings))
	_lights.set_flags(reduced_motion(settings), not flashes_allowed(settings))
	var cfg: Variant = _ui.get("title", {})
	_build_logo_glow(cfg if cfg is Dictionary else {}, reduced_motion(settings))
	# Each setter rebuilds the rain, so only a real change is passed on.
	if _rain.reduced_motion != reduced_motion(settings):
		_rain.reduced_motion = reduced_motion(settings)
	if _rain.allow_flashes != flashes_allowed(settings):
		_rain.allow_flashes = flashes_allowed(settings)


## Lightning may flicker unless Reduce flashing (or a photosensitivity
## setting) is on.
static func flashes_allowed(settings: Dictionary) -> bool:
	return not (AccessibilityApplier.reduce_flashing(settings) or bool(settings.get("photosensitivity", false)))


## Distant thunder a moment after the flicker, as far-off storms sound.
func _on_lightning() -> void:
	_cellar.on_lightning()
	var delay_s: float = Rng.streams.cosmetic().randf_range(1.2, 2.6) if Rng.streams != null else 1.8
	get_tree().create_timer(delay_s).timeout.connect(func() -> void: AudioDirector.play_sfx(&"thunder"))


func _apply_touch_sizes() -> void:
	var h: int = 20
	if SceneRouter.input_service.scheme == InputService.SCHEME_TOUCH:
		h = maxi(20, UiFormat.touch_target(float(get_window().size.y) / 360.0, float(_ui.get("touch_min_target_css", 44))))
	_menu_panel.min_row_h = h
	_menu_panel.arrange()


# The menu's buttons in focus order.
func _buttons() -> Array[Button]:
	var out: Array[Button] = [_continue, _new_night]
	if _new_story != null:
		out.append(_new_story)
	out.append(_how_to_play)
	if _prologue != null:
		out.append(_prologue)
	out.append_array([_settings, _credits, _quit])
	return out


# A save that won the Final Hand before classes existed unlocks here too,
# so the offer shows without a tavern visit first.
func _build_new_story() -> void:
	if GameData.db == null or Profile.data == null:
		return
	var legacy := Legacy.new(GameData.db, Profile.data)
	if not legacy.record_story_end().is_empty():
		SaveService.request_save(&"class_unlock")
	if not legacy.new_story_offered():
		return
	_new_story = Button.new()
	_new_story.name = "NewStory"
	_new_story.text = legacy.text("new_story.offer", legacy.offered_class(), "Begin a new story")
	_new_story.accessibility_name = _new_story.text
	_new_story.pressed.connect(_on_new_story)
	_menu_panel.add_after(_new_story, _new_night)


# The Prologue item, after How to Play, for every save.
func _build_prologue() -> void:
	if GameData.db == null:
		return
	var words: Variant = GameData.db.balance("prologue").get("words", {})
	_prologue = Button.new()
	_prologue.name = "Prologue"
	_prologue.text = tr(str((words as Dictionary).get("menu_item", "Prologue")) if words is Dictionary else "Prologue")
	_prologue.accessibility_name = _prologue.text
	_prologue.pressed.connect(_on_prologue)
	_menu_panel.add_after(_prologue, _how_to_play)


# A replay: read-only, and back to the title at the end.
func _on_prologue() -> void:
	AudioDirector.play_sfx(&"ui_confirm")
	PrologueGate.replay = true
	SceneRouter.go(PrologueGate.SCENE)


func _on_new_story() -> void:
	_menu_panel.visible = false
	var h: int = maxi(20, _menu_panel.min_row_h)
	var began: bool = await NewStoryFlow.ask(_overlay, GameData.db, Profile.data, h)
	if not began:
		_menu_panel.visible = true
		_new_story.grab_focus()


func _on_new_night() -> void:
	if OS.is_debug_build() and GameData.error_count() > 0:
		Bus.toast_requested.emit(tr("Fix the data errors before starting a night (F9 shows them)."))
		return
	if RunState.has_run() and RunState.data.status == RunData.STATUS_ACTIVE:
		# A night is underway: starting another ends it first, in plain
		# words (run-restart.md rule 4), instead of the cellar door quietly
		# overwriting it.
		var words: Dictionary = _sub(GameData.db.balance("ui") if GameData.db != null else {}, "pause")
		var d := ConfirmDialog.new()
		_overlay.add_child(d)
		_menu_panel.visible = false
		d.ask(tr(str(words.get("new_night_question", "Start a new night? The night underway ({where}) ends as if you fell. You keep your Embers."))).format(
				{"where": UiFormat.act_row(maxi(RunState.data.act, 1), RunState.data.row)}),
			tr(str(words.get("new_night_yes", "New night"))), tr("Keep playing"), maxi(20, _menu_panel.min_row_h))
		var yes: bool = await d.answered
		_menu_panel.visible = true
		if not yes:
			_new_night.grab_focus()
			return
		NightRestart.end_for_new_night(RunState.flow, RunState.data)
		SaveService.request_save(&"run_end")
	AudioDirector.play_sfx(&"ui_confirm")
	SceneRouter.go(PrologueGate.first_night_scene(Profile.data, GameData.db))


func _on_continue() -> void:
	AudioDirector.play_sfx(&"ui_confirm")
	SceneRouter.go(&"run_map")


func _on_settings() -> void:
	var packed: PackedScene = load(SETTINGS_SCENE)
	var screen: Control = packed.instantiate()
	_overlay.add_child(screen)
	_menu_panel.visible = false
	screen.connect(&"closed", func() -> void:
		_menu_panel.visible = true
		_settings.grab_focus())


func _on_credits() -> void:
	AudioDirector.play_sfx(&"ui_confirm")
	var screen := CreditsScreen.new()
	_overlay.add_child(screen)
	_menu_panel.visible = false
	# The credits carry the game's name themselves.
	for n: CanvasItem in [_logo, _logo_glow, _tagline, _version]:
		n.visible = false
	screen.closed.connect(func() -> void:
		for n: CanvasItem in [_logo, _logo_glow, _tagline, _version]:
			n.visible = true
		_menu_panel.visible = true
		_credits.grab_focus())


func _on_how_to_play() -> void:
	AudioDirector.play_sfx(&"ui_confirm")
	var screen := HowToPlayScreen.new()
	_overlay.add_child(screen)
	_menu_panel.visible = false
	screen.closed.connect(func() -> void:
		_menu_panel.visible = true
		_how_to_play.grab_focus())


## Debug builds: [code]-- --how-to-play=N[/code] opens How to Play on page N
## (1-based) at start, for evidence screenshots.
func _debug_open_how_to_play() -> void:
	if not OS.is_debug_build():
		return
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--how-to-play="):
			_on_how_to_play()
			var screen: HowToPlayScreen = _overlay.get_child(_overlay.get_child_count() - 1) as HowToPlayScreen
			if screen != null and screen.model.go_to(a.trim_prefix("--how-to-play=").to_int() - 1):
				screen.show_page(screen.model.page)


func _on_quit() -> void:
	get_tree().quit()
