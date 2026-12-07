class_name ConfirmDialog
extends Control
## A modal yes or no question on an oak panel. The safe answer (No) is
## focused by default (input-and-controls.md rule 5: every screen opens with
## a focused default that is never destructive); cancel, the corner close
## button, a tap outside the panel and the back gesture answer No
## ([ModalCloser]). It swings open and closes with the shared panel motion
## ([PanelMotion]); the answer is given the moment it is chosen, the exit
## only plays out afterwards.
## [codeblock]
## var d := ConfirmDialog.new()
## add_child(d)
## d.ask("Abandon this night?", "Abandon", "Keep playing")
## var yes: bool = await d.answered
## [/codeblock]

## The player answered; the dialog frees itself afterwards.
signal answered(yes: bool)

## Margin each side of the question, viewport px: the corner close button's
## disc reaches about 18 px into the panel, past the panel's 12 px padding.
const QUESTION_SIDE_PX: int = 12
## Air under the answer buttons, viewport px, so the focus ring (which
## reaches past a button's edge) never touches the panel's bottom rail.
const FOCUS_CLEAR_PX: int = 4

## The UI kit theme.
const THEME_PATH: String = "res://assets/ui/theme.tres"

var _label: Label
var _yes: Button
var _no: Button
var _restore: Control
var _done: bool = false
var _panel: PanelContainer
var _dim: ColorRect


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	# The kit theme, so the dialog wears it on any layer (a CanvasLayer
	# overlay does not inherit a scene's theme).
	if theme == null and ResourceLoader.exists(THEME_PATH):
		theme = load(THEME_PATH) as Theme
	var dim := ColorRect.new()
	dim.color = Color(UiPalette.INK, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	_dim = dim
	var centre := CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"PanelOak"
	panel.custom_minimum_size = Vector2(300, 0)
	centre.add_child(panel)
	_panel = panel
	UiFit.keep_on_screen(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	panel.add_child(box)
	# The question keeps clear of the corner close button: an even margin
	# each side (the text stays centred) wider than the disc's reach into
	# the panel.
	var pad := MarginContainer.new()
	var side: int = QUESTION_SIDE_PX
	pad.add_theme_constant_override(&"margin_left", side)
	pad.add_theme_constant_override(&"margin_right", side)
	pad.add_theme_constant_override(&"margin_top", 2)
	box.add_child(pad)
	_label = Label.new()
	_label.theme_type_variation = &"LabelBody"
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.custom_minimum_size = Vector2(284 - side * 2, 0)
	pad.add_child(_label)
	var row_pad := MarginContainer.new()
	row_pad.add_theme_constant_override(&"margin_bottom", FOCUS_CLEAR_PX)
	box.add_child(row_pad)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 8)
	row_pad.add_child(row)
	_no = Button.new()
	_no.custom_minimum_size = Vector2(110, 20)
	_no.pressed.connect(func() -> void: _answer(false))
	row.add_child(_no)
	_yes = Button.new()
	_yes.theme_type_variation = &"ButtonDanger"
	_yes.custom_minimum_size = Vector2(110, 20)
	_yes.pressed.connect(func() -> void: _answer(true))
	row.add_child(_yes)
	UiFocus.chain([_no, _yes], false)
	# Cancel, the corner close button, a tap outside and the back gesture all
	# answer No, the safe answer.
	ModalCloser.attach(self, panel, func() -> void: _answer(false))
	PanelMotion.open(panel, dim)


## Shows [param question] with [param yes_text] and [param no_text]
## ("Keep playing" focused). [param min_h] is the touch target height.
func ask(question: String, yes_text: String, no_text: String, min_h: int = 20) -> void:
	_restore = get_viewport().gui_get_focus_owner()
	_label.text = question
	_yes.text = yes_text
	_yes.accessibility_name = yes_text
	_no.text = no_text
	_no.accessibility_name = no_text
	UiFocus.min_height([_yes, _no], min_h)
	_no.grab_focus()


func _answer(yes: bool) -> void:
	if _done:
		return
	_done = true
	AudioDirector.play_sfx(&"ui_confirm" if yes else &"ui_back")
	# Input goes back first, then the answer; the exit is only the picture.
	PanelMotion.close(_panel, queue_free, self, _dim)
	if _restore != null and is_instance_valid(_restore) and _restore.is_visible_in_tree():
		_restore.grab_focus()
	answered.emit(yes)
