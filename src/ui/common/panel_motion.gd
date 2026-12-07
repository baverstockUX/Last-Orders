class_name PanelMotion
extends Node
## The one entrance and exit for every modal panel (polish round 4): the
## panel swings open from its top rail over [code]ui.panel_swing_s[/code]
## with a small overshoot, like a hanging sign, and closes with a quick
## reverse ([code]ui.panels.close_s[/code]) before it is hidden or freed.
## Under Reduce motion both are a short fade. Heights land on whole pixels.
##
## A closing panel never holds the game up. [method close] hands input back
## at once (the panel's controls stop taking the mouse and focus, its
## [ModalCloser]s step aside, its own input handlers stop), and only the
## picture lingers. The motion runs on real time, so it finishes while the
## tree is paused or time is slowed, and the callback also runs if the panel
## leaves the tree first. The screen does its own bookkeeping (signals,
## unpausing, focus) before it calls [method close].
## [codeblock]
## PanelMotion.open(panel, dim)                 # at the end of _ready
## closed.emit()
## PanelMotion.close(panel, queue_free, self, dim)   # instead of queue_free()
## [/codeblock]

## Emitted when a close has finished (after the callback ran).
signal close_finished

const NODE_NAME: StringName = &"PanelMotion"

## The state machine this node drives.
var model: PanelMotionModel = PanelMotionModel.new()

var _panel: Control
var _dim: CanvasItem
var _dim_alpha: float = 1.0
var _blocked: Control
var _on_closed: Callable
var _last_usec: int = 0
var _retired: Array[ModalCloser] = []


## Swings [param panel] open and dims [param dim] in (a backdrop, optional).
## Safe to call again on a panel that is closing: the close is finished
## first, then the panel opens afresh. Returns the driver.
static func open(panel: Control, dim: CanvasItem = null) -> PanelMotion:
	var m: PanelMotion = _driver(panel)
	m._finish_close()
	m._release()
	m._dim = dim
	m._configure()
	m.model.open()
	m._start()
	return m


## Closes [param panel] with the quick reverse, then calls [param done]
## (usually the screen's [code]queue_free[/code], or a function that hides
## it). [param block] is the screen's root: everything under it stops taking
## input at once. [param dim] is the backdrop to clear. Returns false (and
## does not call [param done] again) when the panel is already closing.
static func close(panel: Control, done: Callable = Callable(), block: Control = null, dim: CanvasItem = null) -> bool:
	var m: PanelMotion = _driver(panel)
	if m.model.phase == PanelMotionModel.Phase.CLOSING:
		return false
	if m.model.phase == PanelMotionModel.Phase.CLOSED:
		# Never opened with motion: close from fully open.
		m._configure()
		m.model.phase = PanelMotionModel.Phase.OPEN
	if dim != null:
		m._dim = dim
	m._on_closed = done
	m._block(block if block != null else panel)
	m.model.reduced = _reduced()
	m.model.close()
	m._start()
	return true


## Holds [param panel]'s swing still at [param share_of_open] of the way
## open (0 to 1), for evidence captures of the motion itself. Debug tools
## only; a later [method open] or [method close] moves it again.
static func hold_at(panel: Control, share_of_open: float) -> void:
	var m: PanelMotion = _driver(panel)
	m._configure()
	m.model.open()
	m.model.advance(clampf(share_of_open, 0.0, 1.0) * m.model.open_s)
	m.set_process(false)
	m._write()


## True while [param panel] is playing its close.
static func is_closing(panel: Control) -> bool:
	var m: PanelMotion = panel.get_node_or_null(NodePath(NODE_NAME)) as PanelMotion if panel != null else null
	return m != null and m.model.phase == PanelMotionModel.Phase.CLOSING


func _init() -> void:
	name = NODE_NAME
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	# Real time, not the tree's: a paused or slowed game still closes panels.
	var now: int = Time.get_ticks_usec()
	var dt: float = float(now - _last_usec) / 1000000.0
	_last_usec = now
	var closed_now: bool = model.advance(dt)
	_write()
	if closed_now:
		_after_close()
	elif not model.is_moving():
		set_process(false)


func _exit_tree() -> void:
	# The panel left the tree mid-close (a scene change): the close still
	# completes, so whatever it restores is restored.
	if model.finish():
		_after_close()


static func _driver(panel: Control) -> PanelMotion:
	var m: PanelMotion = panel.get_node_or_null(NodePath(NODE_NAME)) as PanelMotion
	if m == null:
		m = PanelMotion.new()
		m._panel = panel
		panel.add_child(m)
	return m


static func _reduced() -> bool:
	return AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())


func _configure() -> void:
	var ui: Dictionary = {}
	if GameData != null and GameData.db != null and GameData.db.balance_sections().has("ui"):
		ui = GameData.db.balance("ui")
	model.configure(ui.get("panels", {}), float(ui.get("panel_swing_s", model.open_s)))
	model.reduced = _reduced()
	if _dim != null and is_instance_valid(_dim):
		_dim_alpha = 1.0


func _start() -> void:
	_last_usec = Time.get_ticks_usec()
	set_process(true)
	_write()
	if model.advance(0.0):
		_after_close()


# Writes the model to the panel: height on whole pixels from the top rail,
# opacity under Reduce motion, the backdrop's strength.
func _write() -> void:
	if _panel == null or not is_instance_valid(_panel):
		return
	_panel.pivot_offset = Vector2(roundf(_panel.size.x / 2.0), 0.0)
	_panel.scale = Vector2(1.0, PanelMotionModel.snap(model.share(), _panel.size.y))
	_panel.modulate.a = model.alpha() if model.reduced else 1.0
	if _dim != null and is_instance_valid(_dim):
		_dim.modulate.a = _dim_alpha * model.dim()


func _block(host: Control) -> void:
	_blocked = host
	var owner_now: Control = host.get_viewport().gui_get_focus_owner() if host.is_inside_tree() else null
	if owner_now != null and (owner_now == host or host.is_ancestor_of(owner_now)):
		owner_now.release_focus()
	host.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	host.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	host.set_process_input(false)
	host.set_process_unhandled_input(false)
	host.set_process_unhandled_key_input(false)
	host.set_process_shortcut_input(false)
	_retired.clear()
	_retire_closers(host)


func _retire_closers(n: Node) -> void:
	for c: Node in n.get_children(true):
		if c is ModalCloser:
			(c as ModalCloser).retired = true
			_retired.append(c as ModalCloser)
		_retire_closers(c)


# Gives a blocked screen its input back (a panel reopened after a close).
func _release() -> void:
	if _blocked != null and is_instance_valid(_blocked):
		_blocked.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
		_blocked.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
		_blocked.set_process_input(true)
		_blocked.set_process_unhandled_input(true)
		_blocked.set_process_unhandled_key_input(true)
		_blocked.set_process_shortcut_input(true)
	_blocked = null
	for c: ModalCloser in _retired:
		if is_instance_valid(c):
			c.retired = false
	_retired.clear()


func _finish_close() -> void:
	if model.finish():
		_after_close()


func _after_close() -> void:
	set_process(false)
	var cb: Callable = _on_closed
	_on_closed = Callable()
	if cb.is_valid():
		cb.call()
	close_finished.emit()
