class_name AssistFixture
extends RefCounted
## Fixtures for the Gentle Nights tests: a balance.assist section matching
## data/balance/assist.json's shape, and helpers for settings.

const STEADY_PER_FALL: int = 2
const STEADY_CAP: int = 20
const OFFER_DEATHS: int = 3


## The balance.assist section.
static func cfg() -> Dictionary:
	return {
		"options": {
			"assist_damage_pct": [[100, "100%"], [80, "80%"], [60, "60%"], [40, "40%"]],
			"assist_tell_pct": [[100, "Normal"], [125, "+25%"], [150, "+50%"]],
			"assist_luck": [[0, "None"], [1, "+1"], [2, "+2"]],
		},
		"preset": {"assist_damage_pct": 60, "assist_tell_pct": 125, "assist_luck": 1, "assist_steadying": true},
		"steadying": {"per_fall_pct": STEADY_PER_FALL, "cap_pct": STEADY_CAP},
		"offer": {"deaths_in_a_row": OFFER_DEATHS, "max_act": 1, "delay_s": 0.1, "card_width_px": 380},
		"text": {"results_label": "Gentle Night", "results_value": "Counted in full", "feat_mark": "Earned on a Gentle Night"},
	}


## The data file dictionary for GameDb.load_from_dicts.
static func file() -> Dictionary:
	return DataFactory.balance_file("assist", cfg())


## A profile whose settings defaults are the neutral assist values.
static func profile(settings: Dictionary = {}) -> ProfileData:
	var p := ProfileData.new()
	p.setting_defaults = Assist.neutral(cfg())
	for k: String in settings.keys():
		p.set_setting(k, settings[k])
	return p
