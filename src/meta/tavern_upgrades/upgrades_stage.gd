class_name UpgradesStage
extends Node2D
## The tavern's side of "Fix up the place" (design/gdd/tavern-upgrades.md):
## owns the shared models, the three dressing layers ([UpgradesDressing]:
## back behind the old props, mid over them, front over the patrons) and
## plays the two staged moments. A purchase: the camera glides to the
## piece, Embers fly from the HUD purse to it, a dust puff and hammer taps,
## the piece pops in, and someone says something about it. A trophy: on the
## first visit after a boss falls, the camera turns to the hearth and each
## new trophy drops onto its nail with a caption. Under Reduce motion the
## camera cuts, no motes fly and the pieces simply appear.
##
## The tavern view adds it once, reads [member camera_x] in its camera
## follow and calls [method frame] every frame.

## Mara's aside, a trophy caption: the view routes them to its HUD.
signal bark(text: String, seconds: float)
signal caption(text: String, seconds: float)

const LAYER_Z: Dictionary = {"back": -4, "mid": -3, "front": 2}

var list: TavernUpgrades
var trophies: TavernTrophies
## Where the camera is held (room px, its centre x); negative: follow the hero.
var camera_x: float = -1.0
## Reduce motion (set by the view, and again when the setting changes).
var reduced: bool = false:
	set(v):
		reduced = v
		for d: UpgradesDressing in layers.values():
			d.reduced = v
## Layer name to its [UpgradesDressing].
var layers: Dictionary = {}
## True while a moment plays.
var busy: bool = false
var _room_w: float = 1280.0
var _overlay: CanvasLayer
var _motes: FeatsMotes


## A stage over [param p_list] and [param p_trophies]; [param rng] is the
## cosmetic stream, [param room_w] the room width (camera clamp).
static func build(p_list: TavernUpgrades, p_trophies: TavernTrophies, rng: RandomNumberGenerator, room_w: float) -> UpgradesStage:
	var s := UpgradesStage.new()
	s.name = "UpgradesStage"
	s.list = p_list
	s.trophies = p_trophies
	s._room_w = room_w
	for layer: String in TavernUpgrades.LAYERS:
		var d := UpgradesDressing.new()
		d.name = "Upgrades_" + layer
		d.setup(p_list, p_trophies, layer, rng)
		d.z_index = int(LAYER_Z[layer])
		d.z_as_relative = false
		d.sfx.connect(s._play)
		s.add_child(d)
		s.layers[layer] = d
	s._overlay = CanvasLayer.new()
	s._overlay.layer = 11
	s.add_child(s._overlay)
	s._motes = FeatsMotes.new()
	s._motes.gap_s = p_list.ui_num("mote_gap_s", 0.05)
	s._motes.fly_s = p_list.ui_num("mote_fly_s", 0.42)
	s._motes.arc_px = p_list.ui_num("mote_arc_px", 28.0)
	s._overlay.add_child(s._motes)
	return s


## Per frame: tells the layers what part of the room is on screen.
func frame(screen: Rect2) -> void:
	for d: UpgradesDressing in layers.values():
		d.view_rect = screen


## The camera centre x that shows [param focus] (room px), clamped to the room.
static func camera_for(focus: Vector2, room_w: float) -> float:
	return clampf(focus.x, 320.0, maxf(room_w - 320.0, 320.0))


## Where [param focus] (room px) lands on screen once the camera holds at
## [param cam_x] (viewport px, 640 x 360).
static func screen_of(focus: Vector2, cam_x: float) -> Vector2:
	return Vector2(focus.x - cam_x + 320.0, focus.y)


## Plays the purchase of [param id] (already bought in the model): Embers
## fly from [param purse] (viewport px) to the piece. Awaitable.
func play_buy(id: String, purse: Vector2) -> void:
	busy = true
	for d: UpgradesDressing in layers.values():
		d.hold(id)
	var focus: Vector2 = list.focus(id)
	camera_x = camera_for(focus, _room_w)
	if not reduced:
		await _wait(list.ui_num("camera_glide_s", 0.35))
		var n: int = FeatsMotes.count_for(list.price(id), int(list.ui_num("motes_per_embers", 15.0)), int(list.ui_num("motes_min", 4.0)), int(list.ui_num("motes_max", 12.0)))
		_motes.launch(purse, screen_of(focus, camera_x), n, func(i: int, count: int) -> void:
			_play(list.ui_str("sfx_mote", "xp_mote") if i < count - 1 else list.ui_str("sfx_paid", "coins")))
		await _wait(_motes.fly_s + _motes.gap_s * float(n))
		var taps: int = int(list.ui_num("hammer_taps", 3.0))
		for k: int in taps:
			_play(list.ui_str("sfx_tap", "upgrade_hammer_tap"))
			(layers["front"] as UpgradesDressing).puff(focus + Vector2(float((k % 2) * 8 - 4), 0))
			await _wait(list.ui_num("hammer_gap_s", 0.13))
	else:
		_play(list.ui_str("sfx_paid", "coins"))
		_play(list.ui_str("sfx_tap", "upgrade_hammer_tap"))
	_play(list.ui_str("sfx_puff", "upgrade_puff"))
	(layers["front"] as UpgradesDressing).puff(focus)
	for d: UpgradesDressing in layers.values():
		d.pop(id)
	var line: String = str(list.def(id).get("bark", ""))
	if not line.is_empty():
		bark.emit(line, list.ui_num("bark_s", 3.0))
	await _wait(list.ui_num("hold_s", 0.9))
	camera_x = -1.0
	busy = false


## Marks the trophies waiting for their ceremony hidden, so the room does
## not show them before [method play_trophies]. Returns the marks waiting.
func hide_unseen() -> Array[String]:
	var marks: Array[String] = trophies.unseen()
	# An old save with many bosses already down: the first few get their
	# ceremony, the rest are simply up on the wall.
	var cap: int = int(list.ui_num("trophy_ceremony_max", 3.0))
	while marks.size() > maxi(cap, 0):
		trophies.mark_seen(marks.pop_back())
	for mark: String in marks:
		var boss: String = trophies.boss_of(mark)
		# A plain trophy already up stays up while its Veteran dress waits.
		if not trophies.hung().has(boss):
			(layers["back"] as UpgradesDressing).hide_trophy(boss)
	return marks


## The trophy ceremony for every mark in [param marks] (from
## [method hide_unseen]), one after another. Marks each seen as it goes up;
## the caller saves. Awaitable.
func play_trophies(marks: Array[String]) -> void:
	if marks.is_empty():
		return
	busy = true
	var back: UpgradesDressing = layers["back"]
	await _wait(list.ui_num("trophy_delay_s", 1.2))
	for mark: String in marks:
		var boss: String = trophies.boss_of(mark)
		var vet: bool = trophies.is_veteran_mark(mark)
		var spoken: String = trophies.line(mark)
		trophies.mark_seen(mark)
		var at: Vector2 = trophies.at(boss)
		camera_x = camera_for(at, _room_w)
		if not reduced:
			await _wait(list.ui_num("camera_glide_s", 0.35))
		back.drop_trophy(boss)
		_play(list.ui_str("sfx_trophy", "upgrade_trophy"))
		(layers["front"] as UpgradesDressing).puff(at + Vector2(12, 4))
		var key: String = "trophy_caption_veteran" if vet else "trophy_caption"
		caption.emit(list.text(key, "{name}", {"name": trophies.trophy_name(boss)}), list.ui_num("trophy_caption_s", 3.5))
		if not spoken.is_empty():
			bark.emit(spoken, list.ui_num("bark_s", 3.0))
		await _wait(list.ui_num("trophy_hold_s", 1.6))
		await _wait(list.ui_num("trophy_gap_s", 0.5))
	camera_x = -1.0
	busy = false


## Redraws every layer and its lights (after a debug grant or a reload).
func refresh() -> void:
	for d: UpgradesDressing in layers.values():
		d.rebuild_lights()
		d.queue_redraw()


func _wait(seconds: float) -> void:
	if seconds > 0.0 and is_inside_tree():
		await get_tree().create_timer(seconds).timeout


func _play(cue: String) -> void:
	if not cue.is_empty() and is_inside_tree():
		AudioDirector.play_sfx(StringName(cue))
