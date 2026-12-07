class_name SettingsApplier
extends RefCounted
## Applies profile settings to the engine: window mode, pixel scaling, audio
## volumes and input rebinds (save-and-settings.md Settings, ADR-0001 scaling).
##
## Targets are injected so this stays testable; boot and the settings screen
## pass the real window, the AudioDirector autoload and the InputService.
## Accessibility multipliers (shake, hit-stop, text size) are read on use by
## their owners through [method ProfileData.get_setting], not applied here.
##
## Usage:
## [codeblock]
## var applier := SettingsApplier.new(get_window(), AudioDirector, SceneRouter.input_service)
## applier.apply_all(Profile.data.effective_settings())
## [/codeblock]

var _window: Window
var _audio: Node
var _input: InputService


## Any target may be null and is then skipped.
func _init(window: Window, audio: Node, input: InputService) -> void:
	_window = window
	_audio = audio
	_input = input


## Applies every known key in [param settings].
func apply_all(settings: Dictionary) -> void:
	apply_display(settings)
	if _audio != null and _audio.has_method("apply_settings"):
		_audio.call("apply_settings", settings)
	if _input != null and settings.has("bindings"):
		_input.apply_overrides(settings["bindings"])


## Display mode (desktop only) and scaling. "pixel_perfect" true forces
## integer scaling, false forces fractional, absent keeps the project default
## (integer on desktop, fractional on web, ADR-0001).
func apply_display(settings: Dictionary) -> void:
	if _window == null:
		return
	if settings.get("pixel_perfect") is bool:
		_window.content_scale_stretch = (Window.CONTENT_SCALE_STRETCH_INTEGER if settings["pixel_perfect"]
			else Window.CONTENT_SCALE_STRETCH_FRACTIONAL)
	if OS.has_feature("web") or OS.has_feature("mobile") or DisplayServer.get_name() == "headless":
		return
	_set_fullscreen(str(settings.get("display_mode", "windowed")) == "fullscreen")


## Applies the Fullscreen setting straight after the player changed it. On
## the web build the browser only allows fullscreen in answer to a press,
## so it is never applied at boot ([method apply_display] skips web), only
## here, from the settings row or the title menu's Full screen button.
func apply_fullscreen_now(on: bool) -> void:
	if _window == null or DisplayServer.get_name() == "headless":
		return
	_set_fullscreen(on)


## True when the window (or, on web, the page) is fullscreen right now. The
## browser can leave fullscreen on its own (Esc), so web reads the real state.
static func is_fullscreen(window: Window) -> bool:
	if window == null:
		return false
	return window.mode == Window.MODE_FULLSCREEN or window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN


func _set_fullscreen(on: bool) -> void:
	var want: Window.Mode = Window.MODE_FULLSCREEN if on else Window.MODE_WINDOWED
	if _window.mode == want:
		return
	if not on and _window.mode == Window.MODE_MAXIMIZED:
		return
	_window.mode = want
