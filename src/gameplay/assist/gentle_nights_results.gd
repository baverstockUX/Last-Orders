class_name GentleNightsResults
extends RefCounted
## The night-ends page line for a Gentle Night (ResultsExtras hook,
## design/gdd/scorecard/recap-restart.md "Extension points"). Pure.
## [codeblock]
## out.append_array(GentleNightsResults.results_lines(result, db, profile))
## [/codeblock]


## One warm line ("Gentle Night", "Counted in full") when the night was a
## Gentle Night, else [].
static func results_lines(result: Dictionary, db: GameDb, _profile: ProfileData) -> Array:
	if not bool(result.get(GentleNights.RESULT_KEY, false)):
		return []
	var text: Dictionary = Assist.config(GentleNights.cfg_of(db))["text"]
	return [ResultsExtras.line(str(text.get("results_label", "Gentle Night")),
		str(text.get("results_value", "Counted in full")), "heart", ResultsExtras.TONE_GOOD)]
