class_name GentleOffer
extends RefCounted
## When Mara offers Gentle Nights (design/gdd/scorecard/gentle-nights.md
## rule 3). A small state machine on the profile's assist record:
##
## | State | Event | Next |
## |---|---|---|
## | counting (offer "") | death at or before offer.max_act, no help on | streak + 1 |
## | counting | death later, a win, or a night with help on | streak 0 |
## | counting | abandon | unchanged |
## | counting, streak >= offer.deaths_in_a_row, no help on | [method due] true | card shows |
## | card | [method answer] yes | "accepted" (final) |
## | card | [method answer] no ("Not now") | "declined" (final, remembered) |
##
## The offer shows once: any answer ends it for good.
## [codeblock]
## if GentleOffer.due(Profile.data.assist, cfg, Assist.current().is_on()):
##     show_card()
## [/codeblock]


## Updates the streak in [param rec] for a night that ended with
## [param outcome] in act [param act]; [param help_on] is whether any
## Gentle Nights help was on.
static func record(rec: Dictionary, cfg: Dictionary, outcome: String, act: int, help_on: bool) -> void:
	var c: Dictionary = Assist.config(cfg)["offer"]
	var streak: int = int(rec.get(GentleNights.DEATH_STREAK, 0))
	if help_on:
		streak = 0
	elif outcome == GentleNights.OUTCOME_DEATH:
		streak = streak + 1 if act <= int(c.get("max_act", 1)) else 0
	elif outcome == GentleNights.OUTCOME_VICTORY:
		streak = 0
	rec[GentleNights.DEATH_STREAK] = streak


## True when the offer should show now.
static func due(rec: Dictionary, cfg: Dictionary, help_on: bool) -> bool:
	if help_on or str(rec.get(GentleNights.OFFER, "")) != "":
		return false
	var c: Dictionary = Assist.config(cfg)["offer"]
	var need: int = int(c.get("deaths_in_a_row", 3))
	return need > 0 and int(rec.get(GentleNights.DEATH_STREAK, 0)) >= need


## Records the player's answer. Either answer is final.
static func answer(rec: Dictionary, accepted: bool) -> void:
	rec[GentleNights.OFFER] = GentleNights.OFFER_ACCEPTED if accepted else GentleNights.OFFER_DECLINED
	rec[GentleNights.DEATH_STREAK] = 0
