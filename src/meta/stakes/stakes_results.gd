class_name StakesResults
extends RefCounted
## House Stakes at the end of a night (design/gdd/scorecard/house-stakes.md):
## [method stamp] records the night on the profile (best stakes won, prizes)
## and returns the [code]result.stakes[/code] block; [method results_lines]
## turns that block into lines for the night-ends page
## ([ResultsExtras], recap-restart.md "Extension points").
##
## The [code]result.stakes[/code] block:
## [codeblock]
## {"points": 9, "mult": 1.45, "bonus_embers": 23, "wagers": {"champions": 1},
##  "double_hand": true, "new_best": true,
##  "prizes": [{"points": 8, "title": "High Roller", "embers": 100}], "cut": 34}
## [/codeblock]


## Debug user argument: the night-ends page's sample night (run_id 0) shows
## a sample stakes block (screenshots only).
const DEBUG_SAMPLE: String = "--stakes-sample"


## The sample block for screenshots: a bold win with a prize, or a loss at stakes.
static func sample_block(won: bool) -> Dictionary:
	return {"points": 9, "mult": 1.45, "bonus_embers": 75 if won else 16, "wagers": {"champions": 2, "boss_forms": 1, "thick_hides": 2},
		"double_hand": won, "new_best": won, "prizes": [{"points": 8, "id": "brass_plaque", "title": "High Roller", "embers": 100}] if won else [], "cut": 0}


## Records the night and returns the result block ({} when nothing was
## wagered, so old pages show nothing). [param set_flag] writes story flags
## through the caller (RunFlow emits flag_changed).
static func stamp(run: RunData, db: GameDb, profile: ProfileData, won: bool, set_flag: Callable = Callable()) -> Dictionary:
	var pts: int = Stakes.points(run)
	if run == null or pts <= 0:
		return {}
	var rec: Dictionary = StakesBoard.new(db, profile).record_night(pts, run.class_id if run.class_id != "" else "newcomer", won, set_flag)
	var prizes: Array = []
	for r: Variant in rec.get("prizes", []):
		if r is Dictionary:
			prizes.append({"points": int(r.get("points", 0)), "id": str(r.get("id", "")),
				"title": str(r.get("title", "")), "embers": int(r.get("embers", 0))})
	return {
		"points": pts, "mult": Stakes.ember_mult(run, db),
		"bonus_embers": int(run.run_stats.get(Stakes.STAT_BONUS, 0)),
		"wagers": Stakes.active(run).duplicate(),
		"double_hand": won and Stakes.hands_for_win(run, db) > 1,
		"new_best": bool(rec.get("new_best", false)),
		"prizes": prizes,
		"cut": int(run.run_stats.get(Stakes.STAT_CUT, 0)),
	}


## Lines for the night-ends page from [code]result.stakes[/code]: the stake
## and its multiplier, then a bold hand or the best prize won. [] when the
## block is missing (old results, the sample night). Pure.
static func results_lines(result: Dictionary, db: GameDb, _profile: ProfileData) -> Array:
	var s: Variant = result.get("stakes")
	if s == null and int(result.get("run_id", -1)) == 0 and OS.is_debug_build() and OS.get_cmdline_user_args().has(DEBUG_SAMPLE):
		s = sample_block(str(result.get("outcome", "")) == "victory")
	if not (s is Dictionary) or (s as Dictionary).is_empty() or db == null:
		return []
	var block: Dictionary = s
	var pts: int = int(block.get("points", 0))
	if pts <= 0:
		return []
	var out: Array = []
	var value: String = Stakes.word(db, "results_value", {"points": pts, "mult": Stakes.mult_text(float(block.get("mult", 1.0)))})
	var bonus: int = int(block.get("bonus_embers", 0))
	if bonus > 0:
		value += " (+%d)" % bonus
	out.append(ResultsExtras.line(Stakes.word(db, "results_label"), value, "ember", ResultsExtras.TONE_GOLD))
	var prizes: Array = block.get("prizes", [])
	if not prizes.is_empty() and prizes[-1] is Dictionary:
		var top: Dictionary = prizes[-1]
		var total: int = 0
		for p: Variant in prizes:
			total += int((p as Dictionary).get("embers", 0)) if p is Dictionary else 0
		out.append(ResultsExtras.line(Stakes.word(db, "prize_label"),
			Stakes.word(db, "prize_value", {"title": str(top.get("title", "")), "embers": total}), "crown", ResultsExtras.TONE_GOLD))
	elif bool(block.get("double_hand", false)):
		out.append(ResultsExtras.line(Stakes.word(db, "double_label"), Stakes.word(db, "double_value"), "star", ResultsExtras.TONE_GOOD))
	return out
