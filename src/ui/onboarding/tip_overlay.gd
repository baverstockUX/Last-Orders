class_name TipOverlay
extends CanvasLayer
## First-night tips (hud-and-menus.md rule 16; owner request 2026-12-06:
## "hand hold the player ... the first couple of rounds"). A persistent
## overlay that [UiShell] adds to the SceneRouter shell. It watches for the
## first time the player meets each thing (a scene, a tavern service, a
## level-up choice, a new spell, a return after falling) and shows a short
## card explaining it, once. [OnboardingModel] decides what is due; the words
## are balance.onboarding (data/balance/onboarding.json).
##
## The card pauses the game while it is up. Got it (confirm, cancel, pause,
## the corner close button, a tap outside, the back gesture) closes it; Turn
## off tips switches the Tips setting off. Input names in the text follow
## the device in use, as on the How to Play screen.
##
## In fights, until a newly learnt spell is first cast, a small plate under
## the HUD names the cast button (playtest: "I've just learnt fireball but no
## real prompt to use it").
##
## Other systems report moments the overlay cannot see from scene changes:
## [codeblock]
## TipOverlay.notify("panel:fortune")      # a tavern service opened
## TipOverlay.notify("choice:perk")        # the level-up panel opened
## TipOverlay.notify("node:elite")         # a fight room of that kind began
## [/codeblock]

## Above menus (20), toasts (95) and key hints (96); below the fader (100).
const LAYER: int = 97
## Scenes where a fight runs (node:<type> triggers, the spell reminder).
const FIGHT_SCENES: Array[StringName] = [&"combat_room", &"boss_room"]
## Seconds between checks for a newly learnt spell.
const SPELL_POLL_S: float = 0.5

static var _instance: TipOverlay

var model: OnboardingModel

var _cfg: Dictionary = {}
var _words: HowToPlayModel
var _queue: Array[Dictionary] = []
var _card: Control
var _ok: Button
var _off: Button
var _was_paused: bool = false
var _waiting: bool = false
var _poll: float = 0.0
var _last_spell: String = ""
var _reminder: PanelContainer
var _reminder_text: RichTextLabel


## Reports [param trigger] (see onboarding.json) to the overlay, if one is
## installed. [param vars] fill named tokens such as {spell}.
static func notify(trigger: String, vars: Dictionary = {}, suffix: String = "") -> void:
	if _instance != null and is_instance_valid(_instance):
		_instance.fire(trigger, vars, suffix)


func _ready() -> void:
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_instance = self
	_cfg = GameData.db.balance("onboarding") if GameData.db != null and GameData.db.balance_sections().has("onboarding") else {}
	model = OnboardingModel.new(_cfg, Profile.data.onboarding)
	var htp: Dictionary = GameData.db.balance("how_to_play") if GameData.db != null and GameData.db.balance_sections().has("how_to_play") else {}
	_words = HowToPlayModel.new(htp)
	SceneRouter.scene_changed.connect(_on_scene_changed)
	Bus.settings_changed.connect(_on_settings_changed)
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: _refresh_reminder())
	if OS.is_debug_build():
		# Evidence: -- --tips-demo-spell=<id> puts a spell in the slot 1 s in.
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with("--tips-demo-spell="):
				get_tree().create_timer(1.0, true).timeout.connect(func() -> void:
					RunState.data.spell_id = arg.trim_prefix("--tips-demo-spell="))


func _exit_tree() -> void:
	if _instance == self:
		_instance = null


## The installed overlay, or null (the autoplay bot and tests look here).
static func current() -> TipOverlay:
	return _instance if _instance != null and is_instance_valid(_instance) else null


## True while a tip card is up (and the game is paused under it).
func is_showing() -> bool:
	return _card != null


## The showing card's "Got it" button, or null when no card is up. Pressing
## it closes the card as a player's confirm does.
func ok_button() -> Button:
	return _ok if _card != null else null


## The key of the showing tip ("" when no card is up).
func showing_key() -> String:
	return str(_card.get_meta(&"key", "")) if _card != null else ""


## Queues every due tip for [param trigger] (when tips are on).
func fire(trigger: String, vars: Dictionary = {}, suffix: String = "") -> void:
	if not _tips_on():
		return
	for tip: Dictionary in model.due(trigger, suffix):
		if _queued(str(tip["key"])):
			continue
		tip["vars"] = vars
		_queue.append(tip)
	_pump()


func _tips_on() -> bool:
	# Evidence: -- --no-tips keeps tip cards off debug-route screenshots.
	if OS.is_debug_build() and OS.get_cmdline_user_args().has("--no-tips"):
		return false
	var settings: Dictionary = Profile.data.effective_settings()
	return model.active(bool(settings.get("tips", true)), int(Profile.data.get_flag("runs_started", 0)))


func _queued(key: String) -> bool:
	for t: Dictionary in _queue:
		if str(t["key"]) == key:
			return true
	return _card != null and str(_card.get_meta(&"key", "")) == key


# ------------------------------------------------------------------ triggers

func _on_scene_changed(id: StringName) -> void:
	_last_spell = RunState.data.spell_id
	_refresh_reminder()
	if id == &"tavern":
		if str(Profile.data.get_flag("last_run.result", "")) == "death":
			fire("tavern:after_death")
		fire("scene:tavern")
		GentleOfferCard.maybe_offer(self)  # [lane:gentle-nights]
		return
	fire("scene:" + String(id))


func _process(delta: float) -> void:
	# The first cast clears the spell reminder (touch buttons press the
	# action directly, so this reads the action, not input events).
	if _reminder != null and _reminder.visible and Input.is_action_just_pressed(&"cast"):
		model.mark_cast(RunState.data.spell_id)
		SaveService.request_save(&"settings")
		_reminder.visible = false
	_poll -= delta
	if _poll > 0.0:
		return
	_poll = SPELL_POLL_S
	if SceneRouter.is_transitioning():
		return
	var spell: String = RunState.data.spell_id
	if spell == _last_spell:
		return
	_last_spell = spell
	if spell.is_empty():
		return
	var rec: Dictionary = GameData.db.spell(spell)
	fire("spell:learned", model.spell_vars(rec), spell)
	_refresh_reminder()


func _on_settings_changed(key: StringName) -> void:
	if key != &"tips":
		return
	if bool(Profile.data.effective_settings().get("tips", true)):
		# Switched back on: every tip plays again.
		model.replay()
		SaveService.request_save(&"settings")
	else:
		_queue.clear()


# ---------------------------------------------------------------------- card

func _pump() -> void:
	if _card != null or _waiting or _queue.is_empty():
		return
	var tip: Dictionary = _queue[0]
	var delay: float = float(tip.get("delay_s", 0.0))
	_waiting = true
	if delay > 0.0:
		# Real time, so an intro or a fade finishes first.
		await get_tree().create_timer(delay, true).timeout
	while SceneRouter.is_transitioning():
		await get_tree().process_frame
	_waiting = false
	if _queue.is_empty() or _card != null:
		return
	_show(_queue.pop_front())


func _show(tip: Dictionary) -> void:
	model.mark_seen(str(tip["key"]))
	SaveService.request_save(&"settings")
	_was_paused = get_tree().paused
	get_tree().paused = true
	if SceneRouter.input_service != null:
		SceneRouter.input_service.release_all()
	AudioDirector.play_sfx(&"ui_open")
	_card = _build_card(tip)
	_card.set_meta(&"key", str(tip["key"]))
	add_child(_card)
	_ok.grab_focus()


func _build_card(tip: Dictionary) -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.theme = load(UiShell.THEME_PATH) as Theme
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, float(_cfg.get("dim_alpha", 0.55)))
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(centre)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	panel.custom_minimum_size = Vector2(float(_cfg.get("card_width_px", 360)), 0)
	centre.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	panel.add_child(box)
	var tag := Label.new()
	tag.theme_type_variation = &"LabelMicro"
	tag.add_theme_color_override(&"font_color", UiPalette.HONEY)
	tag.text = tr("Tip")
	box.add_child(tag)
	var vars: Dictionary = tip.get("vars", {})
	var title := Label.new()
	title.theme_type_variation = &"LabelHeading"
	title.text = OnboardingModel.fill(tr(str(tip.get("title", ""))), vars)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(title)
	var body := RichTextLabel.new()
	body.bbcode_enabled = true
	body.fit_content = true
	body.scroll_active = false
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(panel.custom_minimum_size.x - 24.0, 0)
	body.text = _rich(OnboardingModel.fill(tr(str(tip.get("text", ""))), vars))
	box.add_child(body)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override(&"separation", 6)
	box.add_child(foot)
	_off = Button.new()
	_off.theme_type_variation = &"ButtonSmall"
	_off.text = tr("Turn off tips")
	_off.accessibility_name = _off.text
	_off.custom_minimum_size.y = _button_h()
	_off.pressed.connect(_turn_off)
	foot.add_child(_off)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gap)
	_ok = Button.new()
	_ok.text = tr("Got it")
	_ok.accessibility_name = _ok.text
	_ok.custom_minimum_size = Vector2(90, _button_h())
	_ok.pressed.connect(_dismiss)
	foot.add_child(_ok)
	UiFocus.chain([_off, _ok], false)
	var closer: ModalCloser = ModalCloser.attach(root, panel, _dismiss)
	closer.handle_cancel = false
	return root


# Text with input tokens named for the device in use, coloured like keys.
func _rich(text: String) -> String:
	var wrap: String = "[color=#%s]%%s[/color]" % UiPalette.STRAW.to_html(false)
	return _words.expand(text.replace("[", "[lb]"), _scheme(), KeyHintModel.key_for_action, wrap)


func _scheme() -> StringName:
	return SceneRouter.input_service.scheme if SceneRouter.input_service != null else HowToPlayModel.SCHEME_KEYBOARD


func _button_h() -> int:
	if _scheme() != HowToPlayModel.SCHEME_TOUCH:
		return 22
	var ui: Dictionary = GameData.db.balance("ui") if GameData.db != null else {}
	return maxi(22, UiFormat.touch_target(float(get_window().size.y) / 360.0, float(ui.get("touch_min_target_css", 44))))


func _input(event: InputEvent) -> void:
	if _card == null:
		return
	# The card owns the keyboard and the pad while it is up.
	if not (event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion or event is InputEventAction):
		return
	if event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"pause"):
		_dismiss()
	elif event.is_action_pressed(&"ui_accept"):
		var f: Control = get_viewport().gui_get_focus_owner()
		if f == _off:
			_turn_off()
		else:
			_dismiss()
	elif event.is_action_pressed(&"ui_left", true) or event.is_action_pressed(&"ui_right", true):
		(_ok if get_viewport().gui_get_focus_owner() == _off else _off).grab_focus()
	get_viewport().set_input_as_handled()


func _dismiss() -> void:
	if _card == null:
		return
	AudioDirector.play_sfx(&"ui_back")
	_card.queue_free()
	_card = null
	_ok = null
	_off = null
	get_tree().paused = _was_paused
	if SceneRouter.input_service != null:
		SceneRouter.input_service.release_all()
	_pump()


func _turn_off() -> void:
	_queue.clear()
	Profile.data.set_setting("tips", false)
	Bus.settings_changed.emit(&"tips")
	SaveService.request_save(&"settings")
	Bus.toast_requested.emit(tr("Tips off. Turn them back on in Settings, Gameplay."))
	_dismiss()


# -------------------------------------------------------------- spell nudge

func _refresh_reminder() -> void:
	var on: bool = FIGHT_SCENES.has(SceneRouter.current_id()) and model.wants_spell_reminder(RunState.data.spell_id)
	if not on:
		if _reminder != null:
			_reminder.visible = false
		return
	if _reminder == null:
		_reminder = PanelContainer.new()
		_reminder.theme = load(UiShell.THEME_PATH) as Theme
		_reminder.theme_type_variation = &"PanelTag"
		_reminder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var r: Variant = _cfg.get("spell_reminder", {})
		var pos: Variant = (r as Dictionary).get("position_px", [8, 56]) if r is Dictionary else [8, 56]
		_reminder.position = Vector2(float(pos[0]), float(pos[1]))
		_reminder_text = RichTextLabel.new()
		_reminder_text.bbcode_enabled = true
		_reminder_text.fit_content = true
		_reminder_text.scroll_active = false
		_reminder_text.autowrap_mode = TextServer.AUTOWRAP_OFF
		_reminder_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_reminder.add_child(_reminder_text)
		add_child(_reminder)
	var rec: Dictionary = GameData.db.spell(RunState.data.spell_id)
	_reminder_text.text = _rich(OnboardingModel.fill(model.spell_reminder_text(), model.spell_vars(rec)))
	_reminder.reset_size()
	_reminder.visible = true
