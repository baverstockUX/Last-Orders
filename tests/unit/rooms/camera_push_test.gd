extends GdUnitTestSuite
## CameraPush (the zoom-and-lean weight) and RoomCamera's push API.

const DT: float = 1.0 / 60.0
const ZOOM: float = 1.08
const IN_S: float = 0.1
const HOLD_S: float = 0.2
const OUT_S: float = 0.4


func test_weight_eases_in_holds_and_eases_out_to_rest() -> void:
	var p := CameraPush.new()
	p.start(ZOOM, IN_S, HOLD_S, OUT_S)
	var last: float = 0.0
	for i: int in 6:
		var k: float = p.advance(DT)
		assert_float(k).is_greater_equal(last)
		last = k
	assert_float(p.advance(DT)).is_equal(1.0)
	assert_float(p.zoom()).is_equal_approx(ZOOM, 0.00001)
	p.advance(HOLD_S)
	assert_int(p.phase).is_equal(CameraPush.Phase.OUT)
	p.advance(OUT_S * 0.5)
	assert_float(p.weight()).is_between(0.35, 0.6)
	p.advance(OUT_S)
	assert_bool(p.is_active()).is_false()
	assert_float(p.zoom()).is_equal(1.0)


func test_negative_hold_waits_for_release() -> void:
	var p := CameraPush.new()
	p.start(ZOOM, IN_S, -1.0, OUT_S)
	p.advance(10.0)
	assert_float(p.weight()).is_equal(1.0)
	p.release()
	p.advance(OUT_S + DT)
	assert_bool(p.is_active()).is_false()


func test_release_mid_way_in_eases_back_from_where_it_was() -> void:
	var p := CameraPush.new()
	p.start(ZOOM, IN_S, -1.0, OUT_S)
	var k: float = p.advance(IN_S * 0.5)
	p.release()
	assert_float(p.advance(0.0)).is_equal_approx(k, 0.00001)
	assert_float(p.advance(OUT_S * 0.5)).is_less(k)


func test_zero_lengths_jump_without_dividing_by_zero() -> void:
	var p := CameraPush.new()
	p.start(ZOOM, 0.0, -1.0, 0.0)
	assert_float(p.advance(DT)).is_equal(1.0)
	p.release()
	assert_float(p.advance(DT)).is_equal(0.0)
	assert_bool(p.is_active()).is_false()


func test_idle_push_stays_at_rest() -> void:
	var p := CameraPush.new()
	assert_float(p.advance(DT)).is_equal(0.0)
	assert_float(p.zoom()).is_equal(1.0)
	p.release()
	assert_bool(p.is_active()).is_false()


func test_easing_ends_are_exact() -> void:
	assert_float(CameraPush.ease_out(0.0)).is_equal(0.0)
	assert_float(CameraPush.ease_out(1.0)).is_equal(1.0)
	assert_float(CameraPush.ease_in_out(0.0)).is_equal(0.0)
	assert_float(CameraPush.ease_in_out(1.0)).is_equal(1.0)
	assert_float(CameraPush.ease_in_out(0.5)).is_equal_approx(0.5, 0.00001)


func test_pushed_focus_leans_by_weight_and_lean() -> void:
	var follow := Vector2(100, 200)
	var point := Vector2(300, 100)
	assert_vector(RoomCamera.pushed_focus(follow, point, 0.0, 1.0)).is_equal(follow)
	assert_vector(RoomCamera.pushed_focus(follow, point, 1.0, 1.0)).is_equal(point)
	assert_vector(RoomCamera.pushed_focus(follow, point, 1.0, 0.5)).is_equal(Vector2(200, 150))
	assert_vector(RoomCamera.pushed_focus(follow, point, 2.0, 0.0)).is_equal(follow)


func test_room_camera_zooms_in_on_a_push_and_returns_to_one() -> void:
	var target: Node2D = auto_free(Node2D.new())
	add_child(target)
	target.global_position = Vector2(320, 300)
	var cam: RoomCamera = auto_free(RoomCamera.new())
	add_child(cam)
	cam.configure({}, Rect2(0, 0, 960, 352), 8)
	cam.target = target
	cam.snap_to_target()
	cam.push_at(Vector2(400, 280), ZOOM, IN_S, -1.0, OUT_S, 1.0)
	for i: int in 30:
		cam._physics_process(DT)
	assert_float(cam.zoom.x).is_equal_approx(ZOOM, 0.00001)
	assert_float(cam.push_weight()).is_equal(1.0)
	assert_vector(cam.global_position).is_equal(Vector2(400, 280))
	cam.release_push()
	for i: int in 60:
		cam._physics_process(DT)
	assert_float(cam.zoom.x).is_equal(1.0)
	assert_float(cam.push_weight()).is_equal(0.0)


func test_room_camera_push_node_follows_the_node() -> void:
	var target: Node2D = auto_free(Node2D.new())
	add_child(target)
	var hero: Node2D = auto_free(Node2D.new())
	add_child(hero)
	hero.global_position = Vector2(200, 300)
	var cam: RoomCamera = auto_free(RoomCamera.new())
	add_child(cam)
	cam.configure({}, Rect2(0, 0, 960, 352), 8)
	cam.target = target
	cam.push_node(hero, Vector2(0, -20), ZOOM, 0.0, -1.0, OUT_S)
	cam._physics_process(DT)
	hero.global_position = Vector2(260, 300)
	cam._physics_process(DT)
	assert_vector(cam.global_position).is_equal(Vector2(260, 280))
	cam.cancel_push()
	assert_float(cam.zoom.x).is_equal(1.0)


func test_zoom_punch_never_stacks_with_a_staged_push() -> void:
	assert_bool(RoomCamera.can_punch(false, false)).is_true()
	assert_bool(RoomCamera.can_punch(true, false)).is_false()
	assert_bool(RoomCamera.can_punch(true, true)).is_true()
	var cam: RoomCamera = auto_free(RoomCamera.new())
	cam.push_at(Vector2.ZERO, ZOOM, IN_S, HOLD_S, OUT_S)
	assert_bool(cam.punch(1.04, 0.03, 0.09)).is_false()
	cam.cancel_push()
	assert_bool(cam.punch(1.04, 0.03, 0.09)).is_true()
	assert_bool(cam.punch(1.04, 0.03, 0.09)).is_true()
	# A staged moment takes over a running punch.
	cam.push_at(Vector2.ZERO, ZOOM, IN_S, HOLD_S, OUT_S)
	assert_bool(cam.punch(1.04, 0.03, 0.09)).is_false()
