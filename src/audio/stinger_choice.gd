class_name StingerChoice
extends RefCounted
## Which short musical stinger a finished run gets (pure rule, unit
## tested): a won run plays "stinger_victory" (a tavern-folk flourish), a
## death plays "stinger_defeat" (a falling lute phrase ending on a bell),
## and a run the player abandoned plays nothing. The run results screen and
## the ending ask here and hand the cue to [method AudioDirector.play_stinger],
## which ducks the music under it.
## [codeblock]
## AudioDirector.play_stinger(StingerChoice.for_outcome(str(result.get("outcome", "death"))))
## [/codeblock]

const VICTORY: StringName = &"stinger_victory"
const DEFEAT: StringName = &"stinger_defeat"

## Outcomes as RunState.data.last_result records them.
const OUTCOME_VICTORY: String = "victory"
const OUTCOME_DEATH: String = "death"


## The stinger cue for a run that ended in [param outcome] ("victory",
## "death" or "abandon"); [code]&""[/code] for no stinger.
static func for_outcome(outcome: String) -> StringName:
	match outcome:
		OUTCOME_VICTORY:
			return VICTORY
		OUTCOME_DEATH:
			return DEFEAT
	return &""


## How long the music stays ducked under a stinger, from
## [code]balance.audio.stinger[/code] ([param cfg]): duck_s, or 0 (no
## duck) when the section says duck is off.
static func duck_seconds(cfg: Dictionary) -> float:
	var v: Variant = cfg.get("duck_s", 3.2)
	return maxf(0.0, float(v)) if (v is float or v is int) else 3.2
