class_name DiceTray
extends RefCounted
## The dice tray (design/gdd/scorecard/dice-tray.md; d20-resolution.md R14):
## the next attack d20 is drawn early from the run's [code]attack[/code]
## stream and waits face up, so the player decides what to spend it on (a
## light jab, a heavy, a damaging spell, or a swing at the air to burn it).
## [D20] takes the front die as the first die of every attack roll while a
## tray is bound ([method D20.use_tray]); advantage, the crit range, fumble
## pity at use time and relic rerolls still apply when the die is used.
##
## The queue lives in the run's pity store ([member RunData.pity], key
## [constant STORE_KEY]), so it is saved with the run and a reload never
## rerolls it. A save without the key simply fills a fresh tray.
##
## Pity at fill time (R5): a die drawn straight after a fumble face is
## redrawn until it is not a fumble face, so the tray never shows a 1 that
## pity would take away. With no advantage the naturals come out in exactly
## the order an untrayed [D20] would roll them: same stream, same draws.
##
## Push your luck: [method spend_luck] spends
## [code]balance.d20.tray.luck_cost[/code] Luck to redraw the front die.
## [codeblock]
## var tray := DiceTray.new(streams, db.balance("d20"), run.pity)
## d20.use_tray(tray)
## tray.dice()          # [17]
## tray.spend_luck(run)  # true, front die redrawn, changed(&"luck")
## [/codeblock]

## Emitted after the queue changes: [constant REASON_FILL] (first fill),
## [constant REASON_USED] (the front die was used and a new one drawn),
## [constant REASON_LUCK] (a Luck reroll).
signal changed(reason: StringName)

## Key of the queue in the run's pity store.
const STORE_KEY: String = "tray"
## Key of the Luck spent on tray rerolls in [member RunData.run_stats].
const STAT_LUCK: String = "tray_luck_spent"
const REASON_FILL: StringName = &"fill"
const REASON_USED: StringName = &"used"
const REASON_LUCK: StringName = &"luck"
## The stream every attack die comes from (d20-resolution.md R12).
const STREAM: StringName = &"attack"

## Highest natural that counts as a fumble face for fill-time pity
## (the Loaded Die makes it 2). The player keeps it in step with its mods.
var fumble_max: int = 1

var _streams: RngStreams
var _d20_cfg: Dictionary
var _store: Dictionary


## [param d20_cfg] is the [code]balance.d20[/code] section; [param store]
## the run's pity dictionary (written in place).
func _init(streams: RngStreams, d20_cfg: Dictionary, store: Dictionary) -> void:
	_streams = streams
	_d20_cfg = d20_cfg
	_store = store
	fumble_max = int(d20_cfg.get("fumble_natural", 1))


## The [code]tray[/code] section of [param d20_cfg] ({} when absent).
static func tray_cfg(d20_cfg: Dictionary) -> Dictionary:
	var t: Variant = d20_cfg.get("tray", {})
	return t if t is Dictionary else {}


## True when [param d20_cfg] switches the tray on (absent: off, the old rule).
static func is_enabled(d20_cfg: Dictionary) -> bool:
	return bool(tray_cfg(d20_cfg).get("enabled", false))


## Dice shown at once: [code]dice[/code] clamped to 1 to [code]max_dice[/code] (at most 2).
static func size_of(d20_cfg: Dictionary) -> int:
	var t: Dictionary = tray_cfg(d20_cfg)
	return clampi(int(t.get("dice", 1)), 1, clampi(int(t.get("max_dice", 2)), 1, 2))


## Luck a reroll costs (at least 1).
static func luck_cost_of(d20_cfg: Dictionary) -> int:
	return maxi(1, int(tray_cfg(d20_cfg).get("luck_cost", 1)))


## True when the data switches the tray on and the streams can draw.
func is_active() -> bool:
	return is_enabled(_d20_cfg) and _streams != null and _streams.is_running()


## Dice shown at once (see [method size_of]).
func size() -> int:
	return size_of(_d20_cfg)


## Luck one reroll costs.
func luck_cost() -> int:
	return luck_cost_of(_d20_cfg)


## The waiting naturals, front first (filled on first ask). Empty when inactive.
func dice() -> Array[int]:
	var out: Array[int] = []
	if not is_active():
		return out
	_ensure()
	for v: Variant in _queue():
		out.append(int(v))
	return out


## The front natural, or 0 when the tray is inactive.
func front() -> int:
	var d: Array[int] = dice()
	return d[0] if not d.is_empty() else 0


## Uses the front die: returns it and draws the next one (pity against the
## die that is now last). 0 when the tray is inactive (roll normally).
func take() -> int:
	if not is_active():
		return 0
	_ensure()
	var q: Array = _queue()
	var a: int = int(q.pop_front())
	_fill(a)
	changed.emit(REASON_USED)
	return a


## True when [param run] holds enough Luck for a reroll and the tray is up.
func can_spend_luck(run: RunData) -> bool:
	return run != null and is_active() and run.luck >= luck_cost()


## Push your luck: spends [method luck_cost] Luck from [param run] and
## redraws the front die. False (nothing spent) when it cannot.
func spend_luck(run: RunData) -> bool:
	if not can_spend_luck(run):
		return false
	run.luck -= luck_cost()
	run.run_stats[STAT_LUCK] = int(run.run_stats.get(STAT_LUCK, 0)) + luck_cost()
	reroll_front()
	return true


## Redraws the front die from the attack stream (no cost). Pity: a fumble
## face is redrawn when the last attack, or the die behind it, was one.
func reroll_front() -> int:
	if not is_active():
		return 0
	_ensure()
	var q: Array = _queue()
	var last: int = int(_store.get(D20.PITY_KEY, 0))
	var behind: int = int(q[1]) if q.size() > 1 else 0
	var n: int = _streams.range_int(STREAM, 1, 20)
	while is_fumble_face(n) and (is_fumble_face(last) or is_fumble_face(behind)):
		n = _streams.range_int(STREAM, 1, 20)
	q[0] = n
	changed.emit(REASON_LUCK)
	return n


## Replaces the queue (debug benches and tests). Values are clamped to 1 to 20.
func set_dice(values: Array) -> void:
	var q: Array = []
	for v: Variant in values:
		q.append(clampi(int(v), 1, 20))
	_store[STORE_KEY] = q
	changed.emit(REASON_FILL)


## True when [param natural] is a fumble face (1 to [member fumble_max]).
func is_fumble_face(natural: int) -> bool:
	return natural >= 1 and natural <= fumble_max


# The stored queue, cleaned (ints 1 to 20, at most size()).
func _queue() -> Array:
	var raw: Variant = _store.get(STORE_KEY, [])
	var q: Array = []
	if raw is Array:
		for v: Variant in raw:
			if (v is int or v is float) and int(v) >= 1 and int(v) <= 20:
				q.append(int(v))
	while q.size() > size():
		q.pop_back()
	_store[STORE_KEY] = q
	return q


func _ensure() -> void:
	var q: Array = _queue()
	if q.size() >= size():
		return
	var prev: int = int(q.back()) if not q.is_empty() else int(_store.get(D20.PITY_KEY, 0))
	_fill(prev)
	changed.emit(REASON_FILL)


# Tops the queue up to size(); each new die is pity-checked against the one before.
func _fill(prev: int) -> void:
	var q: Array = _store[STORE_KEY]
	var before: int = int(q.back()) if not q.is_empty() else prev
	while q.size() < size():
		var n: int = _streams.range_int(STREAM, 1, 20)
		while is_fumble_face(before) and is_fumble_face(n):
			n = _streams.range_int(STREAM, 1, 20)
		q.append(n)
		before = n
