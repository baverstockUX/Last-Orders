class_name EventArt
extends RefCounted
## Paths, size and ambience rules for the painted event plates
## (res://assets/art/events/ui_event-<name>_256x192.png, 256 x 192 game
## pixels, drawn on the master palette plus the act's accent ramp, art
## bible 4 and 6; file names follow bible 8.4, see [method file_name]).
##
## Light points (flames in each plate, for the runtime flicker) live in
## data/balance/ui.json at ui.events.plate_lights, keyed by event id, as the
## plate build scripts (assets/art/events/_wip/build_events.py and
## r3_plates.py) measured them.
## [codeblock]
## if EventArt.has_art(event_id):
##     rect.texture = load(EventArt.path(event_id))
## var kind: StringName = EventArt.ambience_kind(run.act, event)
## var flames: Array[Vector3] = EventArt.lights_from(cfg.get("plate_lights", {}), event_id)
## [/codeblock]

const DIR: String = "res://assets/art/events/"
## Native plate size in game pixels; the screen shows it at 1x.
const PLATE_SIZE := Vector2i(256, 192)
## The Tale whose events carry fire into the cellars (art bible 1, Principle 3).
const EMBER_TALE: String = "ember_wedding"


## Plates whose file name says more than their event id: the two Smith's
## Mark plates are easily swapped otherwise (round 2 critic A).
const FILE_NAMES: Dictionary = {
	"smiths_mark": "tale-smiths-mark-pillar",
	"a3_smiths_mark": "a3-smiths-mark-chain",
}


## The plate's file name for [param event_id], by art bible 8.4
## (category_name_size, lowercase, hyphens inside a field):
## ui_event-<event id with hyphens>_256x192.png, or the [constant FILE_NAMES]
## entry in place of the id. The build script
## (assets/art/events/_wip/plate_names.py) names the files the same way.
static func file_name(event_id: String) -> String:
	var stem: String = str(FILE_NAMES.get(event_id, event_id.replace("_", "-")))
	return "ui_event-%s_%dx%d.png" % [stem, PLATE_SIZE.x, PLATE_SIZE.y]


## The plate file for [param event_id].
static func path(event_id: String) -> String:
	return DIR + file_name(event_id)


## True when a painted plate exists for [param event_id].
static func has_art(event_id: String) -> bool:
	return not event_id.is_empty() and ResourceLoader.exists(path(event_id))


## The ambience over a plate: &"ember" for the Ember Wedding's events, else
## by act: &"dust" (1), &"drip" (2), &"gilt" (3).
static func ambience_kind(act: int, event: Dictionary) -> StringName:
	if EventCatalogue.tale_only(event) == EMBER_TALE:
		return &"ember"
	match clampi(act, 1, 3):
		2:
			return &"drip"
		3:
			return &"gilt"
	return &"dust"


## Flame points of [param event_id] in [param table] (ui.events.plate_lights:
## event id to a list of [x, y, radius] in plate pixels). Points outside the
## plate are dropped.
static func lights_from(table: Dictionary, event_id: String) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var list: Variant = table.get(event_id, [])
	if not (list is Array):
		return out
	for p: Variant in list:
		if p is Array and (p as Array).size() >= 3:
			var v := Vector3(float(p[0]), float(p[1]), float(p[2]))
			if v.x >= 0.0 and v.y >= 0.0 and v.x < PLATE_SIZE.x and v.y < PLATE_SIZE.y:
				out.append(v)
	return out

