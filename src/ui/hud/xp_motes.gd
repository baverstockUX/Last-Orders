class_name XpMotes
extends RefCounted
## The XP motes of a kill (hud-and-menus.md rule 3, Level and XP): a few
## small motes fan out of the enemy and fly to the level badge, and the ring
## fills a share as each lands. Cosmetic: the XP itself is granted at once by
## RunFlow. Pure and deterministic (no randomness: the fan is laid out by
## index), so the counts and caps are unit-tested without a scene tree;
## [Hud] ticks it and draws [method positions].
##
## Config is balance.ui.hud.xp_motes (data/balance/ui.json): xp_per_mote,
## min_per_kill, max_per_kill, max_live, spawn_per_frame, burst_px, burst_s,
## spread_deg, fly_s, stagger_s.
## [codeblock]
## var motes := XpMotes.new(ui["hud"]["xp_motes"])
## motes.add_kill(Vector2(300, 200), 12)      # 3 motes at 4 XP each
## var landed: int = motes.tick(delta, badge_centre)
## [/codeblock]

## The config block.
var cfg: Dictionary = {}

# Motes in flight: {"from": Vector2, "burst": Vector2, "t": float, "delay": float}.
var _live: Array[Dictionary] = []
# Motes waiting for a free spawn slot (same shape).
var _queue: Array[Dictionary] = []


func _init(p_cfg: Dictionary = {}) -> void:
	cfg = p_cfg


## How many motes a kill worth [param xp] sends: one per xp_per_mote, at
## least min_per_kill and at most max_per_kill; none for no XP.
static func count_for(xp: int, p_cfg: Dictionary) -> int:
	if xp <= 0:
		return 0
	var per: float = maxf(float(p_cfg.get("xp_per_mote", 4)), 1.0)
	var lo: int = maxi(int(p_cfg.get("min_per_kill", 1)), 0)
	var hi: int = maxi(int(p_cfg.get("max_per_kill", 5)), lo)
	return clampi(ceili(xp / per), lo, hi)


## Queues the motes of a kill worth [param xp] at [param from] and returns
## how many were taken: never more than max_live in flight and waiting
## together (the rest are dropped, and their share of the ring lands at once).
func add_kill(from: Vector2, xp: int) -> int:
	var want: int = count_for(xp, cfg)
	var room: int = maxi(int(cfg.get("max_live", 20)) - pending(), 0)
	var n: int = mini(want, room)
	var spread: float = deg_to_rad(float(cfg.get("spread_deg", 32)))
	var reach: float = float(cfg.get("burst_px", 20))
	for i: int in n:
		var angle: float = -PI / 2.0 + spread * (i - (n - 1) / 2.0)
		_queue.append({
			"from": from,
			"burst": (Vector2.RIGHT.rotated(angle) * reach).round(),
			"t": 0.0,
			"delay": float(cfg.get("stagger_s", 0.05)) * i,
		})
	return n


## Advances the motes by [param dt] seconds towards [param target] and
## returns how many landed. At most spawn_per_frame queued motes start per
## call, so a crowd of kills never starts a pile of motes in one frame.
func tick(dt: float, _target: Vector2 = Vector2.ZERO) -> int:
	for i: int in mini(maxi(int(cfg.get("spawn_per_frame", 2)), 1), _queue.size()):
		_live.append(_queue.pop_front())
	var landed: int = 0
	var keep: Array[Dictionary] = []
	var whole: float = _burst_s() + _fly_s()
	for m: Dictionary in _live:
		m["t"] = float(m["t"]) + dt
		if float(m["t"]) - float(m["delay"]) >= whole:
			landed += 1
		else:
			keep.append(m)
	_live = keep
	return landed


## Motes in flight or waiting to start.
func pending() -> int:
	return _live.size() + _queue.size()


## Motes in flight now.
func live_count() -> int:
	return _live.size()


## Drops every mote (the room closes, Reduce motion switches on).
func clear() -> void:
	_live.clear()
	_queue.clear()


## Where each mote in flight is, on whole pixels, flying to [param target]:
## it fans out along its burst (eased out), waits out its stagger, then
## closes on the target (eased in).
func positions(target: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for m: Dictionary in _live:
		out.append(position_of(m["from"], m["burst"], float(m["t"]), float(m["delay"]), target, _burst_s(), _fly_s()))
	return out


## One mote's place [param t] seconds after it started (see [method positions]).
static func position_of(from: Vector2, burst: Vector2, t: float, delay: float, target: Vector2, burst_s: float, fly_s: float) -> Vector2:
	var k: float = clampf(t / maxf(burst_s, 0.001), 0.0, 1.0)
	var out_at: Vector2 = from + burst * (1.0 - (1.0 - k) * (1.0 - k))
	var f: float = clampf((t - delay - burst_s) / maxf(fly_s, 0.001), 0.0, 1.0)
	return out_at.lerp(target, f * f).round()


func _burst_s() -> float:
	return maxf(float(cfg.get("burst_s", 0.18)), 0.0)


func _fly_s() -> float:
	return maxf(float(cfg.get("fly_s", 0.45)), 0.01)
