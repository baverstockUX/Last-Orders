extends RefCounted
## Schema for data/keepsakes.json (owner: lane bonds-keepsakes,
## design/gdd/scorecard/bonds-keepsakes.md). One keepsake per patron, given at
## bond step 2 and ranked up at steps 3 and 4. Each rank lists its full effect
## set: [code]effects[/code] apply once at the cellar door through the effect
## registry; [code]build[/code] are passive build effects read by
## [method Keepsakes.build_effects].


## The field schema. See [SchemaTable] and [DataValidator] for the format.
static func schema() -> Dictionary:
	return {
		"type": "keepsakes", "kind": "list", "file": "keepsakes.json", "list_key": "keepsakes",
		"fields": {
			"id": {"type": "id"},
			"patron": {"type": "id"},
			"name": {"type": "string"},
			"family": {"type": "enum", "values": ["gambler", "bruiser", "spellwright", "fumbler", "purse", "bulwark"]},
			"blurb": {"type": "string"},
			"icon": {"type": "string"},
			"ranks": {"type": "array", "min_len": 3, "max_len": 3, "of": {"type": "dict", "fields": {
				"gain": {"type": "string"},
				"cost": {"type": "string"},
				"effects": {"type": "effects"},
				"build": {"type": "effects", "optional": true},
			}}},
		},
	}


## Rules pass: one keepsake per patron.
static func check(data: Dictionary, errors: Array[DataError]) -> void:
	var entries: Dictionary = data.get("entries", {}).get("keepsakes", {})
	var seen: Dictionary = {}
	for id: String in entries:
		var patron: String = str(entries[id].get("patron", ""))
		if seen.has(patron):
			errors.append(DataError.make_error("keepsakes.json", "", id, "patron", "patron \"%s\" already has keepsake \"%s\"" % [patron, seen[patron]]))
		seen[patron] = id
