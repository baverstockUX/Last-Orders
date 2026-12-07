class_name UiShell
extends RefCounted
## Installs the UI's persistent overlays on the SceneRouter shell, once:
## [ToastLayer], [Fader], [BackRouter] (the phone's back gesture as Esc),
## [KeyHintBar] (keyboard hints along the bottom), [FocusPulse] (the breathing
## focus ring), [ButtonFeel] (hover lift and press sink), [TipOverlay] (first-night tips) and, in debug builds, [UiShot] when
## [code]--shot=[/code] is on the command line. Safe to call from every
## screen's composition root (title, HUD, menus); only the first call adds
## anything. The first call also applies the Text size setting to the shared
## theme. Boot should call it right after loading the save so boot toasts show.
## [codeblock]
## UiShell.install(SceneRouter)
## [/codeblock]

const TOAST_NAME: StringName = &"UiToastLayer"
const FADER_NAME: StringName = &"UiFader"
const SHOT_NAME: StringName = &"UiShot"
const BACK_NAME: StringName = &"UiBackRouter"
const KEY_HINTS_NAME: StringName = &"UiKeyHints"
const PULSE_NAME: StringName = &"UiFocusPulse"
const FEEL_NAME: StringName = &"UiButtonFeel"
const TIPS_NAME: StringName = &"UiTips"
const THEME_PATH: String = "res://assets/ui/theme.tres"


## Adds the overlays to [param router] (the SceneRouter autoload) if missing.
static func install(router: Node) -> void:
	if router == null:
		return
	if not router.has_node(NodePath(TOAST_NAME)):
		# First install: size the shared theme's text to the Text size setting.
		AccessibilityApplier.new(load(THEME_PATH) as Theme).apply(Profile.data.effective_settings())
		var toasts := ToastLayer.new()
		toasts.name = TOAST_NAME
		router.add_child(toasts)
	if not router.has_node(NodePath(FADER_NAME)):
		var fader := Fader.new()
		fader.name = FADER_NAME
		router.add_child(fader)
	if not router.has_node(NodePath(BACK_NAME)):
		var back := BackRouter.new()
		back.name = BACK_NAME
		router.add_child(back)
	if not router.has_node(NodePath(KEY_HINTS_NAME)):
		var hints := KeyHintBar.new()
		hints.name = KEY_HINTS_NAME
		router.add_child(hints)
	if not router.has_node(NodePath(PULSE_NAME)):
		var pulse := FocusPulse.new(load(THEME_PATH) as Theme)
		pulse.name = PULSE_NAME
		if GameData.db != null and GameData.db.is_loaded():
			pulse.configure(GameData.db.balance_value("ui", "ui_kit", {}))
		router.add_child(pulse)
	if not router.has_node(NodePath(FEEL_NAME)):
		var feel := ButtonFeel.new(load(THEME_PATH) as Theme)
		feel.name = FEEL_NAME
		if GameData.db != null and GameData.db.is_loaded():
			feel.configure(GameData.db.balance_value("ui", "buttons", {}))
		router.add_child(feel)
	if not router.has_node(NodePath(TIPS_NAME)):
		var tips := TipOverlay.new()
		tips.name = TIPS_NAME
		router.add_child(tips)
	if OS.is_debug_build() and not router.has_node(NodePath(SHOT_NAME)):
		var shot := UiShot.new()
		shot.name = SHOT_NAME
		if shot.configure(OS.get_cmdline_user_args()):
			router.add_child(shot)
		else:
			shot.free()
