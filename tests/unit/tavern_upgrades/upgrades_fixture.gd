class_name UpgradesFixture
extends RefCounted
## A small "Fix up the place" section for the unit tests: three tiers,
## a job with a "requires", pieces on every layer, two trophy mounts.


## The balance section.
static func config() -> Dictionary:
	return {
		"tiers": [
			{"id": 1, "name": "Patching up", "open_after": 0},
			{"id": 2, "name": "Making it a home", "open_after": 2},
		],
		"upgrades": [
			{"id": "window", "name": "Window", "tier": 1, "embers": 30, "focus": [60, 100],
				"before": [{"sprite": "cracked", "at": [10, 20]}], "after": [{"sprite": "mended", "at": [10, 20]}]},
			{"id": "rug", "name": "Rug", "tier": 1, "embers": 60, "focus": [400, 290],
				"after": [{"sprite": "rug", "at": [350, 280], "layer": "front"}]},
			{"id": "beam", "name": "Beam", "tier": 2, "embers": 75,
				"before": [{"sprite": "broken", "at": [1000, 10], "kind": "drip"}, {"sprite": "bucket", "at": [1000, 280], "layer": "mid"}],
				"after": [{"sprite": "mended", "at": [1000, 10], "layer": "nonsense"}]},
			{"id": "bunting", "name": "Bunting", "tier": 2, "embers": 100,
				"requires": {"flag": "hands_won", "op": ">=", "value": 1}, "locked_hint": "Win a Hand.",
				"after": [{"sprite": "flags", "at": [0, 18], "layer": "mid"}]},
			{"id": "window", "name": "Duplicate", "tier": 1, "embers": 999},
			"junk",
		],
		"sprites": {"cracked": "a.png", "mended": "b.png", "rug": "c.png"},
		"trophies": {
			"order": ["warden", "king", "ghost", "warden"],
			"mounts": {
				"warden": {"name": "Keys", "at": [325, 30], "file": "w.png", "veteran_file": "wv.png", "line": "Mara: \"Keys.\""},
				"king": {"name": "Crown", "at": [399, 30], "file": "k.png", "veteran_file": "kv.png", "line": "Mara: \"Tin.\""},
			},
			"veteran_line": "Mara: \"Gilt.\"",
		},
		"text": {"state_short": "{n} Embers short", "state_tier_locked": "{n} more jobs first", "trophy_caption": "{name} goes up."},
		"ui": {"pop_s": 0.2, "sfx_tap": "tap"},
		"scene": {"drip": {"every_s": 1.5}},
	}


## A list over [method config], the stored [param store] and flag values.
static func list(store: Dictionary = {}, flags: Dictionary = {}) -> TavernUpgrades:
	return TavernUpgrades.new(config(), store, func(f: String) -> Variant: return flags.get(f, 0))


## Trophies over [method config] with [param felled] (foe id to count).
static func trophies(store: Dictionary, felled: Dictionary) -> TavernTrophies:
	return TavernTrophies.new(config()["trophies"], store, {"warden": ["iron_warden", "rat_warden"], "king": []},
		func(foe: String) -> int: return int(felled.get(foe, 0)))
