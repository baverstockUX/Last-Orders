extends Node2D
## Draws water cells (Act 2 channels, rooms-and-floors.md: 2 tiles deep and
## wadeable) as a translucent teal body with a moving glint line, and exposes
## an Area2D per channel in group [code]water_zone[/code] with metadata
## [code]speed_mult[/code] so the player controller can slow wading.

const SURFACE_SPEED: float = 1.5

var _rects: Array[Rect2] = []
var _speed_mult: float = 1.0
var _time: float = 0.0
## Art round 8 ([lane:combat]): the glints draw on their own unshaded child
## in Ice C6, so no candle or hero light lifts them to pure white.
var _glints: Node2D = null


## Collects the water runs of [param layout] and builds their zones;
## [param speed_mult] is balance.rooms.water_speed_mult.
func setup(layout: RoomLayout, speed_mult: float) -> void:
	_speed_mult = speed_mult
	z_index = 2
	for y: int in layout.height:
		var start: int = -1
		for x: int in layout.width + 1:
			var wet: bool = x < layout.width and layout.is_water(Vector2i(x, y)) and not layout.is_water(Vector2i(x, y - 1))
			if wet and start < 0:
				start = x
			elif not wet and start >= 0:
				var depth: int = 0
				while layout.is_water(Vector2i(start, y + depth)):
					depth += 1
				_add_run(Rect2(start * RoomLayout.TILE_PX, y * RoomLayout.TILE_PX + 4, (x - start) * RoomLayout.TILE_PX, depth * RoomLayout.TILE_PX - 4))
				start = -1
	set_process(not _rects.is_empty())
	if not _rects.is_empty() and _glints == null:
		_glints = Node2D.new()
		_glints.name = "Glints"
		_glints.material = RoomLighting.unshaded_material()
		_glints.draw.connect(_draw_glints)
		add_child(_glints)


func _add_run(r: Rect2) -> void:
	_rects.append(r)
	var zone := Area2D.new()
	zone.add_to_group(&"water_zone")
	zone.set_meta(&"speed_mult", _speed_mult)
	zone.collision_layer = PhysicsLayers.CAMERA_ZONE
	zone.collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = r.size
	shape.shape = box
	shape.position = r.get_center()
	zone.add_child(shape)
	add_child(zone)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()
	if _glints != null:
		_glints.queue_redraw()


func _draw() -> void:
	for r: Rect2 in _rects:
		draw_rect(r, Color(RoomPalette.ramp("T", 3), 0.55))
		draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color(RoomPalette.ramp("T", 5), 0.8))
		if _glints == null:
			_draw_glints_on(self, r)


func _draw_glints() -> void:
	for r: Rect2 in _rects:
		_draw_glints_on(_glints, r)


## The moving glints along the top of water run [param r], on [param ci]:
## whole pixels of Ice C6 (art bible 4.1; never brighter).
func _draw_glints_on(ci: CanvasItem, r: Rect2) -> void:
	var n: int = int(r.size.x / 12.0)
	for i: int in n:
		var x: float = roundf(r.position.x + fposmod(i * 12.0 + _time * SURFACE_SPEED * 8.0, r.size.x - 4.0))
		ci.draw_rect(Rect2(x, r.position.y, 3, 1), RoomPalette.ICE)
