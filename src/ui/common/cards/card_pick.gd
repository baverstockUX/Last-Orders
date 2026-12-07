class_name CardPick
extends RefCounted
## The state machine of a row of cards being chosen from (pure logic, unit
## tested; [CardPicker] and [LevelUpPanel] drive it): every card is idle or
## focused until one is picked; then the picked card pulses, the others
## burn away, the picked card flies to its home and lands, and the row is
## done. A second confirm skips straight to the end. With Reduce motion the
## sequence is one short fade.
## [codeblock]
## var pick := CardPick.new(motion, cards.size())
## pick.focus(1)
## pick.pick(1)                      # false if a pick is already under way
## for phase in pick.advance(delta): # the phases entered this frame
##     if phase == CardPick.Phase.BURN: play(&"card_burn")
## if pick.is_done(): chosen.emit()
## [/codeblock]

## What one card is doing.
enum State { IDLE, FOCUSED, PICKED, BURNING, FLYING, DONE }
## What the row is doing. FADE replaces PULSE to LAND under Reduce motion.
enum Phase { CHOOSING, PULSE, BURN, FLY, LAND, FADE, DONE }

var _motion: CardMotion
var _count: int = 0
var _focused: int = -1
var _chosen: int = -1
var _phase: Phase = Phase.CHOOSING
var _t: float = 0.0
var _flies: bool = true
var _skipped: bool = false


## A row of [param count] cards timed by [param motion]. [param flies] is
## false when the picked card has no home to fly to (it stays put while the
## others burn).
func _init(motion: CardMotion, count: int, flies: bool = true) -> void:
	_motion = motion if motion != null else CardMotion.new()
	_count = maxi(count, 0)
	_flies = flies


## Marks card [param index] as the focused one (-1: none). Ignored once a
## card is picked. Returns true when the focus moved.
func focus(index: int) -> bool:
	if _phase != Phase.CHOOSING or index == _focused or index >= _count:
		return false
	_focused = maxi(index, -1)
	return true


## Picks card [param index] and starts the sequence. False when a pick is
## already under way or the index is out of range.
func pick(index: int) -> bool:
	if _phase != Phase.CHOOSING or index < 0 or index >= _count:
		return false
	_chosen = index
	_t = 0.0
	_phase = Phase.FADE if _motion.reduced else Phase.PULSE
	# A phase of no length is passed over at once.
	while _phase != Phase.DONE and _length(_phase) <= 0.0:
		_phase = _next(_phase)
	return true


## Advances the sequence by [param delta] seconds. Returns the phases
## entered during this step, in order (for cues); empty while choosing.
func advance(delta: float) -> Array[Phase]:
	var entered: Array[Phase] = []
	if _phase == Phase.CHOOSING or _phase == Phase.DONE:
		return entered
	_t += maxf(delta, 0.0)
	while _phase != Phase.DONE and _t >= _length(_phase):
		_t -= _length(_phase)
		_phase = _next(_phase)
		entered.append(_phase)
	if _phase == Phase.DONE:
		_t = 0.0
	return entered


## Jumps to the end of a pick under way (confirm pressed again). Returns
## true when it skipped something.
func skip() -> bool:
	if _phase == Phase.CHOOSING or _phase == Phase.DONE:
		return false
	_phase = Phase.DONE
	_t = 0.0
	_skipped = true
	return true


## True once [method skip] cut the sequence short.
func was_skipped() -> bool:
	return _skipped


## The row's phase.
func phase() -> Phase:
	return _phase


## Progress 0..1 through the current phase (1 when done, 0 while choosing).
func phase_u() -> float:
	if _phase == Phase.DONE:
		return 1.0
	if _phase == Phase.CHOOSING:
		return 0.0
	return clampf(_t / _length(_phase), 0.0, 1.0)


## True while a pick is under way (input other than "skip" is ignored).
func is_busy() -> bool:
	return _phase != Phase.CHOOSING and _phase != Phase.DONE


## True once the sequence has ended.
func is_done() -> bool:
	return _phase == Phase.DONE


## The picked card's index, or -1.
func chosen() -> int:
	return _chosen


## The focused card's index, or -1.
func focused() -> int:
	return _focused


## Whether the picked card flies to a home.
func flies() -> bool:
	return _flies and not _motion.reduced


## What card [param index] is doing now.
func state_of(index: int) -> State:
	match _phase:
		Phase.CHOOSING:
			return State.FOCUSED if index == _focused else State.IDLE
		Phase.DONE:
			return State.DONE
		Phase.PULSE:
			return State.PICKED if index == _chosen else State.IDLE
		Phase.BURN, Phase.FADE:
			return State.PICKED if index == _chosen else State.BURNING
		_:
			return State.FLYING if index == _chosen else State.DONE


## Opacity of card [param index] under Reduce motion's fade (1 otherwise):
## the cards that were not picked fade first, the picked one last.
func fade_alpha(index: int) -> float:
	if _phase == Phase.DONE:
		return 0.0
	if _phase != Phase.FADE:
		return 1.0
	var u: float = phase_u()
	if index == _chosen:
		return 1.0 - clampf((u - 0.5) * 2.0, 0.0, 1.0)
	return 1.0 - clampf(u * 2.0, 0.0, 1.0)


func _length(p: Phase) -> float:
	match p:
		Phase.PULSE:
			return _motion.pulse_s
		Phase.BURN:
			return _motion.burn_s
		Phase.FLY:
			return _motion.fly_s if _flies else 0.0
		Phase.LAND:
			return _motion.land_s if _flies else 0.0
		Phase.FADE:
			return _motion.reduced_fade_s
	return 0.0


func _next(p: Phase) -> Phase:
	match p:
		Phase.PULSE:
			return Phase.BURN
		Phase.BURN:
			return Phase.FLY if _flies else Phase.DONE
		Phase.FLY:
			return Phase.LAND
	return Phase.DONE
