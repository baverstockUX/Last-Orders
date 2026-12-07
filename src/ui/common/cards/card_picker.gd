class_name CardPicker
extends Control
## Plays the pick flourish for a row of cards (the shared behaviour of
## level-up, Training and Spoils cards; merchant stock and event rewards
## can adopt it): the picked card pulses, the others burn away, then the
## picked card shrinks and flies along an arc to its home in the HUD and
## lands with a pulse. Under about 0.9 s (balance.ui.cards); confirm
## pressed again skips to the end; with Reduce motion the cards fade
## instead. It drives a [CardPick] state machine and draws through a
## [CardFx]; add it above the cards (it fills its parent and ignores the
## mouse).
## [codeblock]
## var picker := CardPicker.new()
## overlay.add_child(picker)             # after the cards, so it draws on top
## picker.finished.connect(func(i: int) -> void: apply_choice(i))
## picker.play(cards, 1, hud.level_ring_centre(), icon, UiPalette.rarity("rare"))
## [/codeblock]
## Cues: [code]card_pick[/code] at the press, [code]card_burn[/code] when
## the others catch, [code]pickup[/code] on landing.

## The sequence ended (or was skipped) for the card at [param index].
signal finished(index: int)

## No home: the picked card stays where it is while the others burn.
const NO_HOME := Vector2(-1.0e9, -1.0e9)

## Timings; set before [method play] (default: [method CardMotion.live]).
var motion: CardMotion
## How far a card's drawn frame sits inside its rect, game px (kit card
## frames keep a transparent rim for the focus ring): the burn and the
## flight start from the frame, not the rim.
var card_inset_px: int = 0
## Replaces the audio call (tests). Takes the cue id.
var play_cue: Callable = Callable()

var _fx: CardFx
var _pick: CardPick
var _cards: Array[Control] = []
var _hold: Dictionary = {}


func _init() -> void:
	name = &"CardPicker"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx = CardFx.new()
	add_child(_fx)
	set_process(false)


## Starts the flourish: card [param index] of [param cards] was picked and
## flies to [param home] (canvas coordinates; [constant NO_HOME] keeps it in
## place) as a token showing [param icon] in a frame of [param colour].
## False when a pick is already under way.
func play(cards: Array[Control], index: int, home: Vector2 = NO_HOME, icon: Texture2D = null, colour: Color = UiPalette.HONEY) -> bool:
	if is_busy() or index < 0 or index >= cards.size():
		return false
	if motion == null:
		motion = CardMotion.live()
	_cards = cards.duplicate()
	_pick = CardPick.new(motion, cards.size(), home != NO_HOME)
	_pick.pick(index)
	_fx.motion = motion
	_fx.reset()
	_fx.steady = AccessibilityApplier.reduce_flashing(UiThemeBuilder.live_settings())
	_fx.home = home
	_fx.token_icon = icon
	_fx.token_colour = colour
	_fx.token_from = cards[index].get_global_rect().grow(-float(card_inset_px))
	_fx.pulse_rect = _fx.token_from
	var burning: Array[Rect2] = []
	for i: int in cards.size():
		if i != index and is_instance_valid(cards[i]) and cards[i].visible:
			burning.append(cards[i].get_global_rect().grow(-float(card_inset_px)))
	_fx.burns = burning
	_cue(&"card_pick")
	set_process(true)
	_apply()
	if _pick.is_done():
		_finish()
	return true


## True while the flourish plays.
func is_busy() -> bool:
	return _pick != null and _pick.is_busy()


## Ends the flourish now (confirm pressed again). True when it skipped.
func skip() -> bool:
	if _pick == null or not _pick.skip():
		return false
	_finish()
	return true


## The state machine of the pick under way (null before the first pick).
func pick_state() -> CardPick:
	return _pick


## Debug (evidence shots): freezes the flourish at [param u] (0..1) of
## [param phase] once it gets there.
func hold_at(phase: CardPick.Phase, u: float) -> void:
	_hold = {"phase": phase, "u": u}


func _process(delta: float) -> void:
	if _pick == null or not _pick.is_busy():
		set_process(false)
		return
	# A freeze (evidence shots) is reached in small steps, so it lands on
	# the frame asked for however long this frame was.
	var left: float = delta
	while left > 0.0 and not _held():
		var step: float = left if _hold.is_empty() else minf(left, 0.005)
		left -= step
		for p: CardPick.Phase in _pick.advance(step):
			match p:
				CardPick.Phase.BURN:
					_cue(&"card_burn")
				CardPick.Phase.LAND:
					_cue(&"pickup")
		if not _pick.is_busy():
			break
	_apply()
	if _pick.is_done():
		_finish()


func _held() -> bool:
	return not _hold.is_empty() and _pick.phase() == int(_hold["phase"]) and _pick.phase_u() >= float(_hold["u"])


func _input(event: InputEvent) -> void:
	if not is_busy() or not _hold.is_empty():
		return
	var again: bool = event.is_action_pressed(&"ui_accept")
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		again = true
	var touch := event as InputEventScreenTouch
	if touch != null and touch.pressed:
		again = true
	if again:
		get_viewport().set_input_as_handled()
		skip()


# Shows the cards and the overlay for the machine's current state.
func _apply() -> void:
	var u: float = _pick.phase_u()
	var phase: CardPick.Phase = _pick.phase()
	_fx.pulse_u = -1.0
	_fx.burn_u = -1.0
	_fx.fly_u = -1.0
	_fx.land_u = -1.0
	match phase:
		CardPick.Phase.PULSE:
			_fx.pulse_u = u
		CardPick.Phase.BURN:
			_fx.burn_u = u
			_fx.pulse_u = 1.0
		CardPick.Phase.FLY:
			_fx.fly_u = u
		CardPick.Phase.LAND:
			_fx.land_u = u
	for i: int in _cards.size():
		var c: Control = _cards[i]
		if not is_instance_valid(c):
			continue
		match _pick.state_of(i):
			CardPick.State.BURNING:
				if phase == CardPick.Phase.FADE:
					c.modulate.a = _pick.fade_alpha(i)
				else:
					c.modulate.a = 0.0 if CardFx.covered(u) else 1.0
			CardPick.State.PICKED:
				c.modulate.a = _pick.fade_alpha(i)
			CardPick.State.FLYING, CardPick.State.DONE:
				# A card with no home stays on show until the row is done.
				c.modulate.a = 1.0 if (i == _pick.chosen() and not _pick.flies() and not _pick.is_done() and phase != CardPick.Phase.FADE) else 0.0
	_fx.queue_redraw()


func _finish() -> void:
	set_process(false)
	_fx.reset()
	for c: Control in _cards:
		if is_instance_valid(c):
			c.modulate.a = 0.0
	finished.emit(_pick.chosen())


func _cue(id: StringName) -> void:
	if play_cue.is_valid():
		play_cue.call(id)
	else:
		AudioDirector.play_sfx(id)
