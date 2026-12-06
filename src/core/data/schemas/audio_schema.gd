extends RefCounted
## Schema for data/audio.json (proposed in architecture section 4 row 20; owner: audio).
## Envelope: {"schema_version": 1, "cues": [...]}.


## The field schema. See [SchemaTable] and [DataValidator] for the format.
static func schema() -> Dictionary:
	return {
		"type": "audio", "kind": "list", "file": "audio.json", "list_key": "cues",
		"fields": {
			"id": {"type": "id"},
			"stream": {"type": "res_path"},
			"bus": {"type": "enum", "values": ["Master", "Music", "SFX", "Ambience"]},
			"volume_db": {"type": "number", "optional": true},
			"loop": {"type": "bool", "optional": true},
			# One-shot effects: more files to pick from per play, a random
			# pitch spread (0.05 = +/-5%) and a minimum gap between plays.
			"variants": {"type": "array", "of": {"type": "res_path"}, "optional": true},
			"pitch": {"type": "number", "min": 0.25, "max": 4.0, "optional": true},
			"pitch_jitter": {"type": "number", "min": 0.0, "max": 0.5, "optional": true},
			"min_interval_s": {"type": "number", "min": 0.0, "optional": true},
		},
	}
