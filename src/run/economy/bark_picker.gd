class_name BarkPicker
extends RefCounted
## Picks one-line barks for a speaker from pools of lines keyed by occasion
## (data: balance.economy.merchant.barks, stored like the tavern's bark
## arrays in balance.meta), never saying the same line of a pool twice
## running. The random source is injected (ADR-0004); barks are looks only,
## so screens pass the cosmetic stream and no outcome stream ever shifts.
## [codeblock]
## var barks := BarkPicker.new(db.balance_value("economy", "merchant.barks", {}), Rng.streams.cosmetic())
## speech.text = barks.pick("enter")
## [/codeblock]

var _pools: Dictionary = {}
var _rng: RandomNumberGenerator
## Occasion to the index said last.
var _last: Dictionary = {}


func _init(pools: Variant, rng: RandomNumberGenerator) -> void:
	_pools = pools if pools is Dictionary else {}
	_rng = rng


## The lines of [param occasion] (empty when the data has none).
func lines(occasion: String) -> PackedStringArray:
	var out: PackedStringArray = []
	var raw: Variant = _pools.get(occasion, [])
	if raw is Array:
		for l: Variant in raw:
			if l is String and not (l as String).strip_edges().is_empty():
				out.append(l)
	return out


## A line for [param occasion], never the one picked for it last time when
## the pool has two or more; "" when the pool is empty.
func pick(occasion: String) -> String:
	var pool: PackedStringArray = lines(occasion)
	if pool.is_empty():
		return ""
	var i: int = next_index(pool.size(), int(_last.get(occasion, -1)), _rng)
	_last[occasion] = i
	return pool[i]


## An index into a pool of [param count] lines that differs from
## [param last] (when [param count] is 2 or more), drawn evenly from the
## others with [param rng] (0 without one).
static func next_index(count: int, last: int, rng: RandomNumberGenerator) -> int:
	if count <= 1:
		return 0
	if rng == null:
		return (last + 1) % count
	if last < 0 or last >= count:
		return rng.randi_range(0, count - 1)
	var r: int = rng.randi_range(0, count - 2)
	return r + 1 if r >= last else r
