extends RefCounted
## Schema for data/classes.json (game-data.md rule 2, owner:
## veterans-and-classes.md rule 8). The sprite path is a plain string, not a
## res_path: a class whose art has not landed falls back to the default
## class's sheet at run time ([method PlayerClasses.sprite_entity]).


## The field schema. See [SchemaTable] and [DataValidator] for the format.
static func schema() -> Dictionary:
	return {
		"type": "classes", "kind": "list", "file": "classes.json", "list_key": "classes",
		"fields": {
			"id": {"type": "id"},
			"name": {"type": "string"},
			"default": {"type": "bool"},
			"unlock": {"type": "enum", "values": ["start", "final_hand"]},
			"blurb": {"type": "string"},
			"kit": {"type": "string"},
			"max_hp": {"type": "int", "min": 1},
			"weapon_id": {"type": "ref", "to": "weapons", "optional": true},
			"weapon_tier": {"type": "int", "min": 0, "optional": true},
			"spell_id": {"type": "ref", "to": "spells", "optional": true},
			"stat_changes": {"type": "map", "value": {"type": "int"}},
			"stat_floor": {"type": "int", "min": 0},
			"effects": {"type": "effects"},
			"sprite": {"type": "string"},
			"icon": {"type": "string", "optional": true},
			"portrait": {"type": "string", "optional": true},
		},
	}


## Rules pass: exactly one default class, and stat_changes name real stats.
static func check(data: Dictionary, errors: Array[DataError]) -> void:
	var classes: Dictionary = data.get("entries", {}).get("classes", {})
	if classes.is_empty():
		return
	var defaults: int = 0
	for id: String in classes:
		var c: Dictionary = classes[id]
		if bool(c.get("default", false)):
			defaults += 1
		for stat: Variant in (c.get("stat_changes", {}) as Dictionary):
			if not NarrativeEffects.STATS.has(str(stat)):
				errors.append(DataError.make_error("classes.json", "", id, "stat_changes",
					"unknown stat %s (expected one of %s)" % [stat, ", ".join(NarrativeEffects.STATS)]))
	if defaults != 1:
		errors.append(DataError.make_error("classes.json", "", "", "default",
			"exactly one class must be the default (found %d)" % defaults))
