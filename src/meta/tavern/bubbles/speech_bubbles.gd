class_name SpeechBubbles
extends Node2D
## The tavern regulars' speech bubbles (polish B 7.2): short ambient barks
## and reactions over their heads, and the little "..." bubble on whoever
## the dialogue box is speaking for. [BubbleBarks] decides who says what and
## when (from the tavern's cosmetic stream), [BubbleLayout] where every
## bubble sits; this node owns the [SpeechBubble]s and applies both.
##
## The bubbles live on their own camera-following [CanvasLayer], like the
## name tags, so the room's night CanvasModulate never greys the paper.
## They never take input. A bark is only said by a regular who is on
## screen, in earshot of the Newcomer and not hidden, and only while the
## Newcomer is free to walk: a conversation or a panel fades them out.
##
## Usage (the tavern composition root):
## [codeblock]
## var bubbles := SpeechBubbles.new()
## bubbles.setup(db.balance("barks"), cosmetic_rng)
## add_child(bubbles)
## bubbles.add_speaker("mara", mara_view)
## bubbles.blip.connect(func(id: String) -> void: AudioDirector.play_sfx(DialogueBlips.cue_for(id, hands)))
## # every frame, after the name tags and prompts are placed:
## bubbles.update(delta, view_rect, hero.position.x, walking, anchors, obstacles, state)
## [/codeblock]

## A bark's text passed a blip mark: play [param speaker_id]'s blip.
signal blip(speaker_id: String)
## [param speaker_id] started saying [param text].
signal said(speaker_id: String, text: String)

## Canvas layer of the bubbles: with the names and prompts, under the HUD.
const LAYER: int = 1

## Layout and timing ([method BubbleLayout.config]).
var cfg: Dictionary = BubbleLayout.config({})
## Reduce motion (the tavern sets it from the settings).
var reduced: bool = false
## False stops the schedule (screenshots stage their own lines).
var ambient: bool = true

var _picker: BubbleBarks = BubbleBarks.new()
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _layer: CanvasLayer
## Mirrors this node's world placement on [member _layer].
var _root: Node2D
## id -> PatronView
var _speakers: Dictionary = {}
## Speaker ids in the order they were added (a stable order for the rng).
var _order: Array[String] = []
## id -> SpeechBubble, in the order they appeared (earlier ones keep their place).
var _bubbles: Dictionary = {}
var _talking: String = ""
var _dots: SpeechBubble = null
var _wait_s: float = -1.0


func _init() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = LAYER
	_layer.follow_viewport_enabled = true
	add_child(_layer)
	_root = Node2D.new()
	_layer.add_child(_root)


func _process(_delta: float) -> void:
	_layer.visible = is_visible_in_tree()
	_root.transform = get_global_transform()


## Reads [param barks] ([code]balance.barks[/code]: bubble, schedule and
## lines) and takes [param rng], the stream every draw comes from.
func setup(barks: Dictionary, rng: RandomNumberGenerator) -> void:
	cfg = BubbleLayout.config(barks.get("bubble", {}))
	_picker = BubbleBarks.new(barks)
	if rng != null:
		_rng = rng
	_wait_s = -1.0


## Lets [param patron] speak under [param id] (their station id).
func add_speaker(id: String, patron: PatronView) -> void:
	if patron == null or id.is_empty():
		return
	_speakers[id] = patron
	if not _order.has(id):
		_order.append(id)


## The bark rules in use (for tests and staging).
func picker() -> BubbleBarks:
	return _picker


## Puts [param text] in a bubble over [param id] now, replacing what they
## were saying. False when they cannot speak (unknown, or nothing to say).
func say(id: String, text: String) -> bool:
	if not _speakers.has(id) or text.is_empty():
		return false
	drop(id)
	var b := SpeechBubble.new()
	b.name = "Bubble_%s" % id
	b.cfg = cfg
	b.reduced = reduced
	b.say(text)
	b.blip.connect(func() -> void: blip.emit(id))
	_root.add_child(b)
	_bubbles[id] = b
	said.emit(id, text)
	return true


## Says [param id]'s next bark for [param state] ([BubbleBarks]). False when
## they have none.
func bark(id: String, state: Dictionary) -> bool:
	return say(id, _picker.pick(id, state, _rng))


## Shows the "..." bubble over [param id] while the dialogue box speaks for
## them ("" takes it away). Ambient bubbles give way.
func set_talking(id: String) -> void:
	if id == _talking:
		return
	_talking = id
	if _dots != null:
		_dots.dismiss()
		_dots = null
	if id.is_empty() or not _speakers.has(id):
		return
	for other: String in _bubbles:
		(_bubbles[other] as SpeechBubble).dismiss()
	_dots = SpeechBubble.new()
	_dots.name = "Dots_%s" % id
	_dots.cfg = cfg
	_dots.reduced = reduced
	_dots.dots = true
	_dots.restyle()
	_root.add_child(_dots)


## Who wears the "..." bubble ("" for nobody).
func talking() -> String:
	return _talking


## Sets whether the dots hop (true while the dialogue box is typing).
func set_dots_moving(moving: bool) -> void:
	if _dots != null:
		_dots.dots_moving = moving


## Removes [param id]'s bubble at once.
func drop(id: String) -> void:
	if not _bubbles.has(id):
		return
	var b: SpeechBubble = _bubbles[id]
	_bubbles.erase(id)
	if is_instance_valid(b):
		b.queue_free()


## Fades every ambient bubble out.
func hush() -> void:
	for id: String in _bubbles:
		(_bubbles[id] as SpeechBubble).dismiss()


## The ids with an ambient bubble up, in the order they appeared.
func active() -> Array[String]:
	var out: Array[String] = []
	for id: String in _bubbles:
		out.append(id)
	return out


## [param id]'s ambient bubble (null when they have none).
func bubble(id: String) -> SpeechBubble:
	return _bubbles.get(id) as SpeechBubble


## The "..." bubble (null when nobody is talking).
func dots_bubble() -> SpeechBubble:
	return _dots


## Measures every bubble again (Text size or font style changed).
func restyle() -> void:
	for id: String in _bubbles:
		(_bubbles[id] as SpeechBubble).restyle()
	if _dots != null:
		_dots.restyle()


## One frame. [param view] is the part of the room on screen;
## [param hero_x] where the Newcomer stands; [param walking] true while
## they are free to walk (barks only start then, and stop when it ends).
## [param anchors] maps a speaker id to the point over their head a tail
## aims at; [param obstacles] maps an id to boxes that belong to that
## speaker's neighbours or prompts ("" for boxes everyone avoids): a
## speaker's bubble stays off every box but those listed under their own
## id. [param state] is what the barks react to ([BubbleBarks]). All in the
## patrons' parent coordinates.
##
## [param ceilings] are HUD boxes at the top of the screen, in the same
## coordinates: no bubble rises into one ([method BubbleLayout.arrange]).
func update(delta: float, view: Rect2, hero_x: float, walking: bool, anchors: Dictionary, obstacles: Dictionary, state: Dictionary,
		ceilings: Array[Rect2] = []) -> void:
	if not walking:
		hush()
	elif ambient:
		_schedule(delta, view, hero_x, state)
	var ids: Array[String] = []
	var items: Array[Dictionary] = []
	var cap: float = view.size.x - 2.0 * float(cfg["margin_px"])
	for id: String in _bubbles.keys():
		var b: SpeechBubble = _bubbles[id]
		var p: PatronView = _speakers.get(id)
		if b.is_done() or not is_instance_valid(p) or not p.is_visible_in_tree() or not anchors.has(id):
			drop(id)
			continue
		if not is_equal_approx(b.cap_width, cap):
			b.cap_width = cap
			b.restyle()
		b.reduced = reduced
		# A speaker who has left the screen stops mid-line.
		if not on_screen((anchors[id] as Vector2).x, view, _picker.knob("edge_inset_px")):
			b.dismiss()
		ids.append(id)
		items.append({"anchor": anchors[id], "size": b.box_size()})
	if _dots != null and anchors.has(_talking):
		_dots.reduced = reduced
		ids.append("")
		items.append({"anchor": anchors[_talking], "size": _dots.box_size()})
	# One arrangement for everything that is up. Each bubble avoids the
	# boxes that are not its own speaker's.
	var placed: Array[Dictionary] = BubbleLayout.arrange(items, view, _others(ids, obstacles), cfg, ceilings)
	for i: int in ids.size():
		var b: SpeechBubble = _dots if ids[i].is_empty() else _bubbles[ids[i]]
		b.place(placed[i]["rect"], placed[i]["tail"], delta)
	_sweep()


## True when a speaker at [param x] is on the part of the room in
## [param view], at least [param inset] px in from its sides.
static func on_screen(x: float, view: Rect2, inset: float) -> bool:
	return x >= view.position.x + inset and x <= view.end.x - inset


# Boxes no bubble that is up may cover: everything listed under "" and
# under an id that is not speaking. A speaker's own name gives way to their
# bubble's tail, so it is not an obstacle while they speak.
func _others(ids: Array[String], obstacles: Dictionary) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for key: String in obstacles:
		if not key.is_empty() and (ids.has(key) or (key == _talking and _dots != null)):
			continue
		for r: Rect2 in obstacles[key]:
			out.append(r)
	return out


func _schedule(delta: float, view: Rect2, hero_x: float, state: Dictionary) -> void:
	if _wait_s < 0.0:
		_wait_s = _picker.first_delay(_rng)
	_wait_s -= delta
	if _wait_s > 0.0 or not _talking.is_empty():
		return
	_wait_s = _picker.next_delay(_rng)
	var inset: float = _picker.knob("edge_inset_px")
	var near: Array[String] = []
	for id: String in _order:
		var p: PatronView = _speakers.get(id)
		if not is_instance_valid(p) or not p.is_visible_in_tree() or _bubbles.has(id):
			continue
		if not on_screen(p.position.x, view, inset):
			continue
		if absf(p.position.x - hero_x) > _picker.knob("hear_px"):
			continue
		near.append(id)
	var who: String = _picker.choose_speaker(near, _rng)
	if not who.is_empty():
		bark(who, state)


# Keeps a dismissed "..." bubble fading where it stands, then frees it.
func _sweep() -> void:
	var owned: Array = _bubbles.values()
	for c: Node in _root.get_children():
		var b := c as SpeechBubble
		if b == null or b == _dots or owned.has(b) or b.is_queued_for_deletion():
			continue
		if b.is_done():
			b.queue_free()
		else:
			b.place(b.rect(), b.tail_tip(), get_process_delta_time())
