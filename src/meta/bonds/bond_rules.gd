class_name BondRules
extends RefCounted
## Pure bond formulas (design/gdd/scorecard/bonds-keepsakes.md, Formulas).
## No state: [BondBook] keeps the numbers on the profile.
## [codeblock]
## BondRules.step_for(19, [5, 18, 40, 75])          # 2
## BondRules.rank_for(3, [2, 3, 4])                 # 2
## BondRules.night_gain({"night": 1, "death": 1}, "death")  # 2
## [/codeblock]

## The highest bond step.
const MAX_STEP: int = 4


## Number of [param thresholds] that [param points] has reached (0 to 4).
static func step_for(points: int, thresholds: Array) -> int:
	var step: int = 0
	for t: Variant in thresholds:
		if points >= int(t):
			step += 1
	return mini(step, MAX_STEP)


## Points needed to stand exactly on [param step] (0 for step 0).
static func points_for_step(step: int, thresholds: Array) -> int:
	if step <= 0 or thresholds.is_empty():
		return 0
	return int(thresholds[mini(step, thresholds.size()) - 1])


## Progress towards the next step, 0.0 to 1.0 (1.0 at the last step).
static func progress(points: int, thresholds: Array) -> float:
	var step: int = step_for(points, thresholds)
	if step >= thresholds.size():
		return 1.0
	var lo: int = points_for_step(step, thresholds)
	var hi: int = int(thresholds[step])
	if hi <= lo:
		return 1.0
	return clampf(float(points - lo) / float(hi - lo), 0.0, 1.0)


## Keepsake rank for a bond [param step]: the number of [param rank_steps]
## reached, at least 1 (an owned keepsake never drops below rank 1, for
## example after a new story) and at most 3.
static func rank_for(step: int, rank_steps: Array) -> int:
	var rank: int = 0
	for s: Variant in rank_steps:
		if step >= int(s):
			rank += 1
	return clampi(rank, 1, maxi(1, rank_steps.size()))


## Points every present patron gains when a night ends with [param outcome]
## ("death", "abandon", "victory"): [code]night[/code] plus
## [code]death[/code] for a death or [code]win[/code] for a victory. An
## abandoned night earns only [code]night[/code], so walking out is never a
## faster road to trust than playing on.
static func night_gain(points_cfg: Dictionary, outcome: String) -> int:
	var gain: int = int(points_cfg.get("night", 1))
	match outcome:
		"death":
			gain += int(points_cfg.get("death", 1))
		"victory":
			gain += int(points_cfg.get("win", 2))
	return maxi(0, gain)
