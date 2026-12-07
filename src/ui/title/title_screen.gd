extends Control
## Composition root of the title screen (hud-and-menus.md rule 11). Reads
## Profile, RunState and GameData only.
##
## The tavern at night (assets/art/backgrounds/title/far.png) with pixel-art
## rain in three depths, splashes, eave drips, mist and rare distant
## lightning ([RainLayer]), chimney smoke that rises, swells and leans with
## the rain's wind ([SmokeLayer]), windows, lamps and their wet-road
## reflections flickering like firelight with someone now and then walking
## past downstairs ([TitleLightsLayer]), the Last Orders logo in a tavern
## sign face (New Rocker) in the empty sky with a candle glow behind it, and
## an oak menu: New night (to the tavern; refused in debug builds while data
## has errors), Continue the night (only with a saved run; shows where it
## stopped), How to Play (the rules for new players, [HowToPlayScreen]),
## Settings, Quit (hidden on the web). Keyboard, gamepad, mouse
## and touch all work; focus starts on Continue when there is a run, else
## New night. Reduce motion and Reduce flashing apply live to the rain, the
## smoke and the lights.

const ART_PATH: String = "res://assets/art/backgrounds/title/far.png"
const SETTINGS_SCENE: String = "res://src/ui/menus/settings_screen.tscn"

@onready var _art: TextureRect = %Art
@onready var _smoke: SmokeLayer = %Smoke
@onready var _lights: TitleLightsLayer = %Lights
@onready var _rain: RainLayer = %Rain
@onready var _logo: Label = %Logo
@onready var _logo_glow: Sprite2D = %LogoGlow
@onready var _menu_panel: PanelContainer = %MenuPanel
@onready var _new_night: Button = %NewNight
@onready var _continue: Button = %Continue
@onready var _continue_where: Label = %ContinueWhere
@onready var _how_to_play: Button = %HowToPlay
@onready var _settings: Button = %Settings
@onready var _quit: Button = %Quit
@onready var _data_errors: Label = %DataErrors
@onready var _overlay: CanvasLayer = %Overlay

var _ui: Dictionary = {}
## "Begin a new story as ..." (veterans-and-classes.md rule 8): shown while a
## finished story's class waits and the class choice has not opened.
var _new_story: Button
var _logo_flicker: FireFlicker
var _logo_glow_alpha: Vector2 = Vector2(0.55, 0.5)


func _ready() -> void:
	UiShell.install(SceneRouter)
	# A run saved as ended but never concluded (closed during the results
	# screen) is banked now, exactly once (foundation-api.md 6.5).
	RunState.flow.credit_if_ended()
	_ui = GameData.db.balance("ui") if GameData.db != null else {}
	var title_cfg: Variant = _ui.get("title", {})
	var cfg: Dictionary = title_cfg if title_cfg is Dictionary else {}
	var settings: Dictionary = Profile.data.effective_settings() if Profile.data != null else {}
	var rng: RandomNumberGenerator = Rng.streams.cosmetic() if Rng.streams != null else null
	_rain.configure(cfg, reduced_motion(settings), flashes_allowed(settings), rng)
	_rain.sky_art = _art
	_rain.lightning_struck.connect(_on_lightning)
	Bus.settings_changed.connect(_on_settings_changed)
	if ResourceLoader.exists(ART_PATH):
		_art.texture = load(ART_PATH)
	var smoke_cfg: Variant = cfg.get("smoke", {})
	_smoke.rain = _rain
	_smoke.configure(smoke_cfg if smoke_cfg is Dictionary else {}, reduced_motion(settings), rng, _art.texture)
	var lights_cfg: Variant = cfg.get("lights", {})
	_lights.configure(lights_cfg if lights_cfg is Dictionary else {}, reduced_motion(settings), not flashes_allowed(settings), rng, _art.texture)
	_build_logo_glow(cfg, reduced_motion(settings))
	_build_new_story()
	_new_night.pressed.connect(_on_new_night)
	_continue.pressed.connect(_on_continue)
	_how_to_play.pressed.connect(_on_how_to_play)
	_settings.pressed.connect(_on_settings)
	_quit.pressed.connect(_on_quit)
	for b: Button in _buttons():
		b.focus_entered.connect(func() -> void: AudioDirector.play_sfx(&"ui_move"))
	_continue.visible = RunState.has_run()
	_continue_where.visible = _continue.visible
	if _continue.visible:
		_continue_where.text = UiFormat.act_row(RunState.data.act, RunState.data.row)
	_quit.visible = not OS.has_feature("web")
	var errors: int = GameData.error_count()
	_data_errors.visible = OS.is_debug_build() and errors > 0
	_data_errors.text = tr("Data errors: %d (F9)") % errors
	SceneRouter.input_service.mouse_motion_switches = true
	_apply_touch_sizes()
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: _apply_touch_sizes())
	UiFocus.chain(_buttons())
	(_continue if _continue.visible else _new_night).grab_focus()
	_add_pad_hint()
	_intro()
	AudioDirector.play_music(&"music_title")
	_debug_open_how_to_play()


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
	hint.offset_right = _menu_panel.offset_left - 6.0
	hint.offset_bottom = _menu_panel.offset_bottom
	hint.offset_left = hint.offset_right
	hint.offset_top = hint.offset_bottom - 14.0
	add_child(hint)
	var refresh: Callable = func() -> void:
		if is_instance_valid(hint):
			hint.visible = forced or not InputService.pad_seen(SceneRouter.input_service.scheme, Input.get_connected_joypads().size())
	Input.joy_connection_changed.connect(func(_d: int, _c: bool) -> void: refresh.call())
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: refresh.call())
	refresh.call()


func _process(delta: float) -> void:
	# The candle behind the sign: a slow, soft flicker.
	_logo_glow.modulate.a = clampf(_logo_glow_alpha.x + _logo_glow_alpha.y * (_logo_flicker.step(delta) - 1.0), 0.0, 1.0)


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
	var delay_s: float = Rng.streams.cosmetic().randf_range(1.2, 2.6) if Rng.streams != null else 1.8
	get_tree().create_timer(delay_s).timeout.connect(func() -> void: AudioDirector.play_sfx(&"thunder"))


func _intro() -> void:
	# Shrink the oak panel to its buttons and pin it to the bottom right.
	_menu_panel.reset_size()
	var vp: Vector2 = get_viewport_rect().size
	_menu_panel.position = (vp - _menu_panel.get_combined_minimum_size() - Vector2(14, 14)).floor()
	_logo.modulate.a = 0.0
	_menu_panel.modulate.a = 0.0
	var x: float = _menu_panel.position.x
	_menu_panel.position.x = x + 24
	var t: Tween = create_tween()
	t.tween_property(_logo, "modulate:a", 1.0, 0.6).set_delay(0.1)
	t.parallel().tween_property(_menu_panel, "modulate:a", 1.0, 0.3).set_delay(0.35)
	t.parallel().tween_property(_menu_panel, "position:x", x, 0.3).set_delay(0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _apply_touch_sizes() -> void:
	var h: int = 20
	if SceneRouter.input_service.scheme == InputService.SCHEME_TOUCH:
		h = maxi(20, UiFormat.touch_target(float(get_window().size.y) / 360.0, float(_ui.get("touch_min_target_css", 44))))
	for b: Button in _buttons():
		b.custom_minimum_size.y = h


# The menu's buttons in focus order.
func _buttons() -> Array[Button]:
	var out: Array[Button] = [_continue, _new_night]
	if _new_story != null:
		out.append(_new_story)
	out.append_array([_how_to_play, _settings, _quit])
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
	var menu: Node = _new_night.get_parent()
	menu.add_child(_new_story)
	menu.move_child(_new_story, _new_night.get_index() + 1)


func _on_new_story() -> void:
	_menu_panel.visible = false
	var h: int = int(_new_story.custom_minimum_size.y)
	var began: bool = await NewStoryFlow.ask(_overlay, GameData.db, Profile.data, h)
	if not began:
		_menu_panel.visible = true
		_new_story.grab_focus()


func _on_new_night() -> void:
	if OS.is_debug_build() and GameData.error_count() > 0:
		Bus.toast_requested.emit(tr("Fix the data errors before starting a night (F9 shows them)."))
		return
	AudioDirector.play_sfx(&"ui_confirm")
	SceneRouter.go(&"tavern")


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
