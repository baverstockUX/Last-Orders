class_name TavernNews
extends RefCounted
## What waits in the tavern after a night (design/gdd/scorecard/recap-restart.md,
## "Which button has focus"). The night-ends page makes "Back to the
## tavern" its default button only when there is something new to see
## there; otherwise "Straight back down" has focus.
##
## Pure: works on copies of the profile and the run with the night already
## recorded on them (as the tavern's arrival would), so asking never changes
## anything. Reasons, in order:
## [br]"legacy": a class reveal or the Veteran Nights card is due, or a new
## story is offered.
## [br]"story": a patron in [code]news.speakers[/code] has an unseen line at
## [code]news.min_line_priority[/code] or above whose conditions pass.
## [br]"pinned": a patron's pinned Tale is waiting to be drawn.
## [br]"forge": the Embers in hand buy a forge item.
## [codeblock]
## var waits: Array[String] = TavernNews.what_waits(db, Profile.data, RunState.data, GameData.effects, db.balance("recap"))
## var tavern_first: bool = not waits.is_empty()
## [/codeblock]

const LEGACY: String = "legacy"
const STORY: String = "story"
const PINNED: String = "pinned"
const FORGE: String = "forge"


## The reasons the tavern is worth a visit after [param run] (see the class
## notes). [param cfg] is [code]balance.recap[/code].
static func what_waits(db: GameDb, profile: ProfileData, run: RunData, effects: EffectRegistry, cfg: Dictionary) -> Array[String]:
	var out: Array[String] = []
	if db == null or profile == null:
		return out
	var news: Dictionary = cfg.get("news", {}) if cfg.get("news") is Dictionary else {}
	var copy := ProfileData.new()
	copy.from_dict(profile.to_dict())
	var flags := FlagStore.new(copy, db)
	if run != null and run.run_id > 0 and run.status == RunData.STATUS_ENDED:
		var run_copy := RunData.new()
		run_copy.from_dict(run.to_dict())
		run_copy.status = run.status
		var result: Dictionary = run.last_result
		var info: Dictionary = {"flow_recorded": true, "tale_completed": bool(result.get("tale_completed", false)),
			"tale_first": bool(result.get("first_tale_completion", false))}
		StoryRecorder.new(db, flags, copy, effects).record_run_end(run_copy, str(result.get("outcome", "death")), str(run.run_stats.get("killed_by", "")), info)
	var legacy := Legacy.new(db, copy, flags)
	legacy.record_story_end()
	if bool(news.get("legacy_cards", true)) and (legacy.pending_reveal() != "" or legacy.veteran_reveal_due() or legacy.new_story_offered()):
		out.append(LEGACY)
	if _story_waits(db, copy, flags, news):
		out.append(STORY)
	if bool(news.get("pinned_tales", true)):
		var drawn: Array = copy.unlocked(StoryRecorder.DRAWN)
		for t: Dictionary in TaleCatalogue.new(db).unlocked(flags):
			if TaleCatalogue.new(db).is_pinned(t, drawn):
				out.append(PINNED)
				break
	if bool(news.get("forge", true)) and Forge.new(db, copy, flags).cheapest_affordable() != "":
		out.append(FORGE)
	return out


static func _story_waits(db: GameDb, profile: ProfileData, flags: FlagStore, news: Dictionary) -> bool:
	var min_priority: int = int(news.get("min_line_priority", 4))
	var speakers: Array = news.get("speakers", []) if news.get("speakers") is Array else []
	var selector := LineSelector.new(db, flags, profile.dialogue_history, RandomNumberGenerator.new())
	for s: Variant in speakers:
		var id: String = str(s)
		if not db.has_entry(&"dialogue", id):
			continue
		for line: Dictionary in selector.eligible(id):
			if int(line.get("priority", 1)) >= min_priority and not selector.is_seen(id, str(line.get("id", ""))):
				return true
	return false
