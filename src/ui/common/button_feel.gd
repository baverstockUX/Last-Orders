class_name ButtonFeel
extends Node
## Hover and press feedback for every plank button, through the shared
## theme (polish round 4): a hovered or focused button lifts 1 px and wears
## the brighter hover face, a pressed one sinks 1 px. Focus counts as hover,
## so a pad or keyboard player sees the same lift a mouse player does, with
## the breathing focus ring ([FocusPulse]) riding up with the face.
##
## The lift lives in the theme's own style boxes ([UiThemeBuilder] marks the
## hover, pressed and focus boxes of the button family, [method marked]
## finds them), so no screen does anything to get it. This node only does
## the two things a theme can not: it lends the focused button its hover
## face, and it flattens the lift under Reduce motion (the setting or the
## system preference), where the brighter face alone marks the button.
## [UiShell] installs one on the SceneRouter.
## [codeblock]
## var feel := ButtonFeel.new(theme)
## feel.configure(db.balance_value("ui", "buttons", {}))
## router.add_child(feel)
## [/codeblock]

## Style box metadata: which part a marked box plays (&"hover", &"pressed"
## or &"ring") and its resting top and bottom content margins.
const META_ROLE: StringName = &"feel_role"
const META_REST: StringName = &"feel_rest"
const ROLE_HOVER: StringName = &"hover"
const ROLE_PRESSED: StringName = &"pressed"
const ROLE_RING: StringName = &"ring"
## Button meta: this node lent the button its hover face.
const META_LENT: StringName = &"feel_lent"
## The themed types whose boxes carry the feel.
const TYPES: Array[StringName] = [&"Button", &"ButtonSmall", &"ButtonPrimary", &"ButtonDanger",
	&"OptionButton", &"CheckButton", &"CheckBox"]
const STATES: Array[StringName] = [&"hover", &"pressed", &"hover_pressed", &"focus"]

## Pixels a hovered or focused button rises (balance ui.buttons.hover_lift_px).
var hover_lift_px: int = 1
## Pixels a pressed button sinks (balance ui.buttons.press_sink_px).
var press_sink_px: int = 1
## False keeps focus from lifting a button (balance ui.buttons.focus_lifts).
var focus_lifts: bool = true
## Seconds between reads of the Reduce motion setting.
var settings_poll_s: float = 0.5
## The theme whose buttons this node tends (the shared theme by default).
var theme: Theme

var _boxes: Array[StyleBoxTexture] = []
var _reduced: bool = false
var _applied: bool = false
var _poll_t: float = 0.0
var _lent: Button


func _init(p_theme: Theme = null) -> void:
	theme = p_theme
	process_mode = Node.PROCESS_MODE_ALWAYS


## Reads tuning from the balance block [param cfg] (ui.buttons:
## "hover_lift_px", "press_sink_px", "focus_lifts"); missing keys keep the
## defaults. Lifts are whole pixels between 0 and 3.
func configure(cfg: Variant) -> void:
	if not (cfg is Dictionary):
		return
	var d: Dictionary = cfg
	hover_lift_px = clampi(int(d.get("hover_lift_px", hover_lift_px)), 0, 3)
	press_sink_px = clampi(int(d.get("press_sink_px", press_sink_px)), 0, 3)
	focus_lifts = bool(d.get("focus_lifts", focus_lifts))
	_applied = false


func _ready() -> void:
	if theme == null:
		theme = UiKit.shared_theme()
	_boxes = marked(theme)
	_reduced = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	_apply()
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


func _process(delta: float) -> void:
	_poll_t -= delta
	if _poll_t > 0.0:
		return
	_poll_t = settings_poll_s
	var reduced: bool = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	if reduced != _reduced or not _applied:
		_reduced = reduced
		_apply()
	# A button freed or hidden while it held focus keeps nothing lent.
	if _lent != null and (not is_instance_valid(_lent) or not _lent.has_focus()):
		_take_back()


## Marks [param box] as playing [param role] in the button feel and writes
## the lift into it: [param lift_px] up for a hover box or a focus ring,
## [param sink_px] down for a pressed box. [param rest] is the box's resting
## content margins (left, top, right, bottom). [UiThemeBuilder] calls it
## for every button box it builds.
static func mark(box: StyleBoxTexture, role: StringName, rest: Vector4, lift_px: int = 1, sink_px: int = 1) -> void:
	box.set_meta(META_ROLE, role)
	box.set_meta(META_REST, Vector2(rest.y, rest.w))
	write(box, shift_for(role, lift_px, sink_px, false))


## How far a box of [param role] moves up (negative: down), in whole
## pixels: nothing at all when [param reduced].
static func shift_for(role: StringName, lift_px: int, sink_px: int, reduced: bool) -> int:
	if reduced:
		return 0
	match role:
		ROLE_HOVER, ROLE_RING:
			return lift_px
		ROLE_PRESSED:
			return -sink_px
	return 0


## Moves [param box] (a marked box) [param up_px] pixels up from its
## resting place: the face through its expand margins, the text through its
## content margins, so the button's size never changes. Signals are blocked
## (a changed style box would re-theme every control that uses the theme).
static func write(box: StyleBoxTexture, up_px: int) -> void:
	var rest: Vector2 = box.get_meta(META_REST, Vector2(box.content_margin_top, box.content_margin_bottom))
	var ring: bool = box.get_meta(META_ROLE, &"") == ROLE_RING
	var base: float = float(UiKit.FOCUS_EXPAND) if ring else 0.0
	box.set_block_signals(true)
	box.expand_margin_top = base + up_px
	box.expand_margin_bottom = base - up_px
	if not ring:
		box.content_margin_top = rest.x - up_px
		box.content_margin_bottom = rest.y + up_px
	box.set_block_signals(false)


## The distinct marked boxes of the button family in [param t].
static func marked(t: Theme) -> Array[StyleBoxTexture]:
	var out: Array[StyleBoxTexture] = []
	if t == null:
		return out
	for type_name: StringName in TYPES:
		for state: StringName in STATES:
			if not t.has_stylebox(state, type_name):
				continue
			var sb: StyleBoxTexture = t.get_stylebox(state, type_name) as StyleBoxTexture
			if sb != null and sb.has_meta(META_ROLE) and not out.has(sb):
				out.append(sb)
	return out


## True when [param button] takes the lent hover face on focus: an enabled
## plain button whose own hover box is one of the marked ones (cards and
## screens with their own faces are left alone).
static func lends_to(button: Control) -> bool:
	var b: Button = button as Button
	if b == null or b.disabled or b.has_theme_stylebox_override(&"normal"):
		return false
	var hover: StyleBox = b.get_theme_stylebox(&"hover")
	return hover != null and hover.get_meta(META_ROLE, &"") == ROLE_HOVER


func _apply() -> void:
	_applied = true
	for sb: StyleBoxTexture in _boxes:
		write(sb, shift_for(sb.get_meta(META_ROLE, &""), hover_lift_px, press_sink_px, _reduced))
	var focus_owner: Control = get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	if focus_owner != null:
		focus_owner.queue_redraw()


func _on_focus_changed(control: Control) -> void:
	_take_back()
	if not focus_lifts or not lends_to(control):
		_centre_ring(control)
		return
	var b: Button = control as Button
	b.add_theme_stylebox_override(&"normal", b.get_theme_stylebox(&"hover"))
	b.set_meta(META_LENT, true)
	_lent = b
	if not b.focus_exited.is_connected(_on_lent_focus_exited):
		b.focus_exited.connect(_on_lent_focus_exited.bind(b), CONNECT_ONE_SHOT)


# A button that keeps its own face does not lift, so it takes the plain
# ring (the one sliders and tabs wear) in place of the lifted one.
func _centre_ring(control: Control) -> void:
	var b: Button = control as Button
	if b == null or b.has_theme_stylebox_override(&"focus") or theme == null:
		return
	var ring: StyleBox = b.get_theme_stylebox(&"focus")
	if ring != null and ring.get_meta(META_ROLE, &"") == ROLE_RING and theme.has_stylebox(&"focus", &"LineEdit"):
		b.add_theme_stylebox_override(&"focus", theme.get_stylebox(&"focus", &"LineEdit"))


func _on_lent_focus_exited(b: Button) -> void:
	if b == _lent:
		_take_back()


func _take_back() -> void:
	if _lent != null and is_instance_valid(_lent) and _lent.has_meta(META_LENT):
		_lent.remove_theme_stylebox_override(&"normal")
		_lent.remove_meta(META_LENT)
	_lent = null
