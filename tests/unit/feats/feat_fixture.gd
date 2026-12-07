class_name FeatFixture
extends RefCounted
## A small balance.feats section for the feats tests: one feat of each
## type, a hidden one and a tier price list.

const PRICE_SMALL: int = 10
const PRICE_BIG: int = 40
const PRICE_OWN: int = 7
const KILL_TARGET: int = 50
const BOSSES: Array = ["warden", "king"]


## The balance.feats section.
static func config() -> Dictionary:
	return {
		"tier_embers": {"1": PRICE_SMALL, "3": PRICE_BIG},
		"tiers": [{"id": 1, "name": "Small beer"}, {"id": 3, "name": "Top shelf"}],
		"text": {"tally": "{done} of {total}", "toast": "{title}!", "hidden_title": "Secret", "hidden_hint": "Hush",
			"service": "Tab", "service_claimable": "Tab ({n})", "empty_note": "empty", "all_done_note": "all",
			"claimable_note": "{n} waiting", "open_note": "open"},
		"ui": {"strike_s": 0.2, "sfx_stamp": "stamp"},
		"list": [
			{"id": "clean", "title": "Clean", "hint": "No hits.", "tier": 1, "type": "once",
				"params": {"event": "room_cleared", "when": [{"key": "kind", "op": "in", "value": ["fight", "elite"]}, {"key": "hits_taken", "op": "==", "value": 0}]}},
			{"id": "still", "title": "Still", "hint": "No dashes.", "tier": 1, "type": "once",
				"params": {"event": "room_cleared", "when": [{"key": "dashes", "op": "==", "value": 0}]}},
			{"id": "kills", "title": "Kills", "hint": "Fifty.", "tier": 1, "type": "count", "embers": PRICE_OWN,
				"params": {"event": "run_ended", "add": "kills", "target": KILL_TARGET}},
			{"id": "wins", "title": "Wins", "hint": "Two wins.", "tier": 3, "type": "count",
				"params": {"event": "run_ended", "when": [{"key": "outcome", "op": "==", "value": "victory"}], "target": 2}},
			{"id": "bosses", "title": "Bosses", "hint": "Both.", "tier": 3, "type": "distinct", "hidden": true,
				"params": {"event": "boss_killed", "key": "enemy_id", "of": BOSSES}},
			{"id": "nat20", "title": "Twenty", "hint": "A natural 20.", "tier": 1, "type": "once",
				"params": {"event": "node_completed", "when": [{"key": "nat20_checks", "op": ">=", "value": 1}]}},
			{"id": "round", "title": "Round", "hint": "Buy it all.", "tier": 3, "type": "once",
				"params": {"event": "node_completed", "when": [{"key": "kind", "op": "==", "value": "merchant"}, {"key": "merchant_items", "op": ">=", "value": 2}, {"key": "merchant_unsold", "op": "==", "value": 0}]}},
		],
	}


## A book over [method config] and a fresh record.
static func book(state: Dictionary = {}) -> FeatBook:
	return FeatBook.new(config(), state)


## A GameDb holding only balance.feats.
static func db() -> GameDb:
	var d := GameDb.new()
	d.load_from_dicts({"balance/feats.json": {"schema_version": 1, "feats": config()}})
	return d


## An active run standing in a node of [param kind].
static func run(kind: String = "fight") -> RunData:
	var r := RunData.new()
	r.run_id = 1
	r.status = RunData.STATUS_ACTIVE
	r.phase = RunData.PHASE_NODE_ENTERED
	r.max_hp = 100
	r.hp = 100
	r.node_state = {"kind": kind}
	r.run_stats = {"kills": 0, "nodes": 1}
	return r
