class_name TavernPanel
extends Control
## Base for the tavern's service panels (forge, Fortune Roll, Ledger,
## background, Pip): a dimmed backdrop, an oak or parchment frame that swings
## in like a hanging sign (art bible 7, UI motion) and the shared title
## ribbon ([ScreenTitle]) hung across its top rail. The keys are named by the
## key hint strip along the bottom of the screen, never inside the panel.
## A shared [ModalCloser] closes it: the corner close button, a tap outside
## the frame, cancel (Esc, gamepad B) and the phone's back gesture. A panel
## mid-action sets [code]close_rules.busy[/code] (the close button greys out);
## a panel that must be answered sets [code]close_rules.closable[/code] false.
## Subclasses fill [member body] in [method _build].
##
## Usage:
## [codeblock]
## var panel := ForgePanel.new()
## overlay.add_child(panel)
## panel.closed.connect(_on_panel_closed)
## panel.popup()
## [/codeblock]

## The panel was dismissed.
signal closed

const P = preload("res://src/meta/tavern/tavern_palette.gd")
const THEME_PATH: String = "res://assets/ui/theme.tres"

var title: String = ""
var frame_size: Vector2 = Vector2(520, 270)
var parchment: bool = false
## Kept for callers and bots: the panel's keys in words ("Confirm: forge
## Cancel: step back"). Not drawn: the key hint strip already shows them.
var footer: String = "Cancel: leave"
## When true the frame shrinks to its content's height (never grows past
## [member frame_size]) and stays centred.  # [lane:screens]
var fit_height: bool = false
var body: VBoxContainer
## The title ribbon hung on the frame's top rail.
var title_ribbon: PanelContainer
## When and how the panel may close (shared with its [ModalCloser]).
var close_rules: CloseRules = CloseRules.new()
var _frame: PanelContainer
var _closer: ModalCloser
var _themed: bool = false
var _closing: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_themed = ResourceLoader.exists(THEME_PATH)
	if _themed:
		theme = load(THEME_PATH) as Theme
	var dim := ColorRect.new()
	dim.color = Color(P.N1, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_frame = PanelContainer.new()
	_frame.theme_type_variation = &"PanelParchment" if parchment else &"PanelOak"
	if not _themed:
		_frame.add_theme_stylebox_override("panel", _style(parchment))
	_frame.size = frame_size
	_frame.position = ((Vector2(640, 360) - frame_size) / 2.0).round()
	add_child(_frame)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 4)
	_frame.add_child(outer)
	# The title rides on the kit ribbon across the frame's top rail; the
	# frame's content starts below the ribbon's lower half.
	title_ribbon = ScreenTitle.ribbon(title)
	var drop := Control.new()
	drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(drop)
	body = VBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 4)
	outer.add_child(body)
	_build()
	ScreenTitle.hang(self, title_ribbon, Rect2(_frame.position, frame_size))
	var top_pad: float = _frame.get_theme_stylebox(&"panel").get_margin(SIDE_TOP)
	drop.custom_minimum_size = Vector2(0, maxf(0.0, ScreenTitle.inner_drop(title_ribbon.size) - top_pad - 4.0))
	if fit_height:  # [lane:screens] no half-empty frames
		_fit_frame_height(outer)
	_closer = ModalCloser.attach(self, _frame, dismiss, close_rules)


# [lane:screens] Shrinks the frame to [param column]'s height and re-centres
# it (and its title ribbon) on screen.
func _fit_frame_height(column: Control) -> void:
	var sb: StyleBox = _frame.get_theme_stylebox(&"panel")
	var need: float = ceilf(column.get_combined_minimum_size().y + sb.get_margin(SIDE_TOP) + sb.get_margin(SIDE_BOTTOM))
	if need >= frame_size.y:
		return
	frame_size.y = need
	_frame.size = frame_size
	_frame.position = ((Vector2(640, 360) - frame_size) / 2.0).round()
	title_ribbon.position = ScreenTitle.hang_position(Rect2(_frame.position, frame_size), title_ribbon.size)


## [lane:screens] How much of [member body]'s top-right corner the close X
## covers, as a width: a child in the body's top row ends this far from the
## body's right edge, plus a 2 px gap, so the X never touches it (art bible
## 7, close X rule; screens round 4: the stakes info box). Read from
## [code]ui.close_button[/code] (disc_px, corner_inset_px).
func close_clearance() -> float:
	var cfg: Variant = {}
	if GameData != null and GameData.db != null and GameData.db.is_loaded():
		cfg = GameData.db.balance_value("ui", "close_button", {})
	var d: Dictionary = cfg if cfg is Dictionary else {}
	var reach: float = float(d.get("disc_px", 24)) + float(d.get("corner_inset_px", 8)) + 2.0
	var margin: float = 0.0
	if _frame != null:
		margin = _frame.get_theme_stylebox(&"panel").get_margin(SIDE_RIGHT)
	return maxf(0.0, reach - margin)


## Shows the panel with the swing-in motion and focuses the first control.
func popup() -> void:
	var rest: Vector2 = _frame.position
	var ribbon_rest: Vector2 = title_ribbon.position
	_frame.position = rest + Vector2(0, -10)
	title_ribbon.position = ribbon_rest + Vector2(0, -10)
	var tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_frame, "position", rest, 0.14)
	tw.parallel().tween_property(title_ribbon, "position", ribbon_rest, 0.14)
	_focus_first.call_deferred()


## Closes the panel through its close rules, as the close button, a tap
## outside, cancel and back do; returns true when it closed.
func request_close() -> bool:
	return _closer.request_close(CloseRules.Source.BUTTON) if _closer != null else false


## Closes the panel at once (emits [signal closed] once). Buttons that end
## the panel's business ("Done") call this; players' close attempts go
## through [method request_close].
func dismiss() -> void:
	if _closing:
		return
	_closing = true
	closed.emit()
	queue_free()


## Override: fill [member body].
func _build() -> void:
	pass


## The footer text ("Confirm: forge    Cancel: step back from the anvil")
## as [PromptBar] items: "Confirm:" is ui_accept, "Cancel:" is ui_cancel.
static func footer_prompts(text: String) -> Array:
	var out: Array = []
	for part: String in text.split("    ", false):
		var t: String = part.strip_edges()
		if t.begins_with("Confirm:"):
			out.append([&"ui_accept", t.trim_prefix("Confirm:").strip_edges()])
		elif t.begins_with("Cancel:"):
			out.append([&"ui_cancel", t.trim_prefix("Cancel:").strip_edges()])
	return out


## Override: the control that takes focus on open.
func _first_focus() -> Control:
	return _find_focusable(body)


func _focus_first() -> void:
	var c: Control = _first_focus()
	if c != null:
		c.grab_focus()


static func _find_focusable(n: Node) -> Control:
	for c: Node in n.get_children():
		if c is BaseButton and not (c as BaseButton).disabled and (c as Control).visible:
			return c
		var deeper: Control = _find_focusable(c)
		if deeper != null:
			return deeper
	return null


## A Label in a palette colour. [param size] picks the text role (the
## theme variation sets the real size, so the font switch and the Text size
## setting reach it): 11 or less Micro, up to 14 Body, up to 20 Heading,
## larger Title.
static func label(text: String, size: int = 12, colour: Color = P.N8) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = label_variation(size)
	l.add_theme_color_override("font_color", colour)
	return l


## The Label variation for a text of nominal [param size] (see [method label]).
static func label_variation(size: int) -> StringName:
	if size <= 11:
		return &"LabelMicro"
	if size <= 14:
		return &"LabelBody"
	if size <= 20:
		return &"LabelHeading"
	return &"LabelTitle"


## A wrapped Label of fixed width.
static func para(text: String, width: float, size: int = 12, colour: Color = P.N8) -> Label:
	var l := label(text, size, colour)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(width, 0)
	return l


## A button with an accessible name; a nominal [param size] of 11 or less
## takes the small button (Micro text).
static func button(text: String, size: int = 12) -> Button:
	var b := Button.new()
	b.text = text
	if size <= 11:
		b.theme_type_variation = &"ButtonSmall"
	b.tooltip_text = text
	return b


## The Ember amount text with its icon character.
static func embers_text(n: int) -> String:
	return "%s Embers" % _thousands(n)


static func _thousands(n: int) -> String:
	var s: String = str(absi(n))
	var out: String = ""
	while s.length() > 3:
		out = "," + s.right(3) + out
		s = s.left(s.length() - 3)
	return ("-" if n < 0 else "") + s + out


static func _style(paper: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = P.W6 if paper else P.N2
	s.border_color = P.W4 if paper else P.W2
	s.set_border_width_all(2)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 8
	s.content_margin_bottom = 6
	return s
