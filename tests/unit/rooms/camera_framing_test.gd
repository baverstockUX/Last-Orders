extends GdUnitTestSuite
## CameraFraming: the closer combat camera's zoom maths (base zoom, crisp
## snapping, fit, threat selection, hysteresis) and its parsing of
## balance.rooms.camera (scorecard lane room-readability).

const CFG_PATH: String = "res://data/balance/rooms.json"
const VIEW: Vector2 = Vector2(640, 360)
const DT: float = 1.0 / 60.0


static func _shipped() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH))
	return (parsed as Dictionary).get("rooms", {}).get("camera", {}) if parsed is Dictionary else {}


static func _cfg() -> CameraFraming:
	return CameraFraming.new({"zoom": 1.5, "zoom_min": 1.0, "boss_zoom": 1.0, "zoom_in_hold_s": 0.5,
		"fit_range_px": 300, "tell_fit_range_px": 520, "fit_margin_px": 40, "frame_bias": 0.5})


func test_empty_tuning_keeps_the_old_fixed_framing() -> void:
	var f := CameraFraming.new()
	assert_float(f.zoom_base).is_equal(1.0)
	assert_float(f.current).is_equal(1.0)
	assert_float(f.crisp(1.4, 2.0)).is_equal(1.0)


func test_shipped_combat_zoom_shows_the_whole_room_height_and_never_pumps() -> void:
	# Playtest 2026-12-11: the closer zoom (1.5) pulling back and pushing in
	# felt frantic. Fights, elites and bosses all rest at zoom 1 now.
	var f := CameraFraming.new(_shipped())
	assert_float(f.zoom_base).is_equal(1.0)
	assert_float(f.boss_zoom).is_equal(1.0)
	assert_float(f.zoom_min).is_equal(1.0)
	assert_bool(f.crisp_enabled).is_true()
	assert_float(f.fit_zoom(Vector2(400, 200), Rect2(0, 0, 900, 352), VIEW)).is_equal(1.0)


func test_shipped_follow_is_calm() -> void:
	var cfg: Dictionary = _shipped()
	assert_float(float(cfg["dead_zone_px"])).is_greater(0.0)
	assert_float(float(cfg["follow_speed"])).is_less_equal(4.0)
	assert_float(float(cfg["look_ahead_px"])).is_less_equal(40.0)
	assert_float(float(cfg["nearest_bias"])).is_less_equal(0.25)


func test_dead_zone_holds_the_anchor_while_the_hero_stays_in_the_band() -> void:
	assert_float(RoomCamera.dead_zone_follow(300.0, 300.0, 40.0)).is_equal(300.0)
	assert_float(RoomCamera.dead_zone_follow(300.0, 339.0, 40.0)).is_equal(300.0)
	assert_float(RoomCamera.dead_zone_follow(300.0, 261.0, 40.0)).is_equal(300.0)


func test_dead_zone_drags_the_anchor_once_the_hero_leaves_the_band() -> void:
	assert_float(RoomCamera.dead_zone_follow(300.0, 350.0, 40.0)).is_equal(310.0)
	assert_float(RoomCamera.dead_zone_follow(300.0, 200.0, 40.0)).is_equal(240.0)
	# No band: the anchor is the hero.
	assert_float(RoomCamera.dead_zone_follow(300.0, 351.0, 0.0)).is_equal(351.0)


func test_dead_zone_reads_from_tuning_and_snap_resets_the_anchor() -> void:
	var cam := RoomCamera.new()
	cam.configure({"dead_zone_px": 40}, Rect2(0, 0, 960, 352), 8)
	assert_float(cam.dead_zone_px).is_equal(40.0)
	cam.configure({"dead_zone_px": -5}, Rect2(0, 0, 960, 352), 8)
	assert_float(cam.dead_zone_px).is_equal(0.0)
	cam.free()


func test_bad_values_are_clamped() -> void:
	var f := CameraFraming.new({"zoom": 9.0, "zoom_min": 5.0, "boss_zoom": 0.1, "frame_bias": 3.0, "zoom_in_speed": -1, "fit_range_px": "far"})
	assert_float(f.zoom_base).is_equal(3.0)
	assert_float(f.zoom_min).is_equal(3.0)
	assert_float(f.boss_zoom).is_equal(3.0)
	assert_float(f.frame_bias).is_equal(1.0)
	assert_float(f.zoom_in_speed).is_greater(0.0)
	assert_float(f.fit_range_px).is_equal(300.0)


func test_crisp_floor_rests_on_whole_screen_pixels() -> void:
	# 1280 x 720 window: 2 screen px per view px.
	assert_float(CameraFraming.crisp_floor(1.5, 2.0, 1.0)).is_equal(1.5)
	assert_float(CameraFraming.crisp_floor(1.35, 2.0, 1.0)).is_equal(1.0)
	# 1920 x 1080: 3 screen px per view px.
	assert_float(CameraFraming.crisp_floor(1.5, 3.0, 1.0)).is_equal_approx(4.0 / 3.0, 0.0001)
	# A browser canvas with a fractional scale.
	var z: float = CameraFraming.crisp_floor(1.5, 1.7, 1.0)
	assert_float(z * 1.7).is_equal_approx(roundf(z * 1.7), 0.0001)
	assert_float(z).is_less_equal(1.5)
	# Nothing crisp between lo and want: lo itself.
	assert_float(CameraFraming.crisp_floor(1.2, 1.0, 1.0)).is_equal(1.0)
	assert_float(CameraFraming.crisp_floor(1.2, 0.0, 1.0)).is_equal(1.2)


func test_crisp_clamps_to_the_room_range() -> void:
	var f := _cfg()
	assert_float(f.crisp(4.0, 2.0)).is_equal(1.5)
	assert_float(f.crisp(0.2, 2.0)).is_equal(1.0)
	f.crisp_enabled = false
	assert_float(f.crisp(1.3, 2.0)).is_equal(1.3)


func test_fit_zoom_keeps_the_box_in_view() -> void:
	var f := _cfg()
	var focus := Vector2(500, 200)
	# A tight box fits at the base zoom.
	assert_float(f.fit_zoom(focus, Rect2(480, 150, 40, 56), VIEW)).is_equal(1.5)
	# A threat 260 px away needs (260 + 40) * 2 = 600 px of view: zoom 640 / 600.
	var z: float = f.fit_zoom(focus, Rect2(480, 150, 280, 56), VIEW)
	assert_float(z).is_equal_approx(320.0 / 300.0, 0.001)
	assert_float((280.0 - 20.0 + 40.0) * z).is_less_equal(VIEW.x * 0.5 + 0.01)
	# Too wide for any zoom: never below zoom_min.
	assert_float(f.fit_zoom(focus, Rect2(0, 0, 2000, 56), VIEW)).is_equal(1.0)


func test_threats_framed_by_distance_and_tell() -> void:
	var f := _cfg()
	var hero := Vector2(100, 300)
	assert_bool(f.frames(hero, Vector2(390, 300), false)).is_true()
	assert_bool(f.frames(hero, Vector2(450, 300), false)).is_false()
	assert_bool(f.frames(hero, Vector2(450, 300), true)).is_true()
	assert_bool(f.frames(hero, Vector2(700, 300), true)).is_false()


func test_focus_leans_towards_the_box() -> void:
	var f := _cfg()
	var focus: Vector2 = f.framed_focus(Vector2(100, 100), Rect2(100, 100, 200, 0))
	assert_vector(focus).is_equal(Vector2(150, 100))


func test_zoom_out_is_immediate_zoom_in_waits_and_lands_exactly() -> void:
	var f := _cfg()
	f.snap(1.5)
	f.update(DT, 1.0)
	assert_float(f.target).is_equal(1.0)
	for i: int in 120:
		f.update(DT, 1.0)
	assert_float(f.current).is_equal(1.0)
	# Closer is wanted, but not yet for long enough.
	for i: int in 20:
		f.update(DT, 1.5)
	assert_float(f.target).is_equal(1.0)
	# A blip of "farther" resets the wait.
	f.update(DT, 1.0)
	for i: int in 25:
		f.update(DT, 1.5)
	assert_float(f.target).is_equal(1.0)
	for i: int in 10:
		f.update(DT, 1.5)
	assert_float(f.target).is_equal(1.5)
	for i: int in 300:
		f.update(DT, 1.5)
	assert_float(f.current).is_equal(1.5)


func test_boss_framing_rests_at_the_boss_zoom() -> void:
	var f := CameraFraming.new({"zoom": 1.5, "boss_zoom": 1.0})
	f.set_boss(true)
	assert_float(f.rest_zoom()).is_equal(1.0)
	assert_float(f.current).is_equal(1.0)
	assert_float(f.crisp(1.5, 2.0)).is_equal(1.0)
	f.set_boss(false)
	assert_float(f.current).is_equal(1.5)


func test_room_camera_multiplies_pushes_on_the_framing_zoom() -> void:
	var cam: RoomCamera = auto_free(RoomCamera.new())
	cam.configure({"zoom": 1.5}, Rect2(0, 0, 960, 352), 8)
	assert_float(cam.framing_zoom()).is_equal(1.5)
	cam.cancel_push()
	assert_float(cam.zoom.x).is_equal(1.5)


func test_reduce_motion_holds_the_zoom_still() -> void:
	var f := CameraFraming.new({"zoom": 1.5, "zoom_min": 1.0, "reduced_motion_zoom": 1.0})
	f.set_reduce_motion(true)
	assert_float(f.current).is_equal(1.0)
	for i: int in 120:
		f.update(DT, 1.5)
	assert_float(f.current).is_equal(1.0)
	assert_float(f.target).is_equal(1.0)
	f.set_reduce_motion(false)
	assert_float(f.current).is_equal(1.5)


# --- Art round 2 (lane combat): the opening frame --------------------------------

## A 40 x 6 room: a floor on row 5, the hero on (2, 4).
static func _flat_room() -> RoomLayout:
	var l := RoomLayout.new()
	l.width = 40
	l.height = 6
	for x: int in 40:
		l.cells[Vector2i(x, 5)] = RoomLayout.TILE_SOLID
	l.player_spawn = Vector2i(2, 4)
	return l


func test_entry_steps_in_from_the_wall_along_the_floor() -> void:
	var l: RoomLayout = _flat_room()
	assert_vector(Vector2(CameraFraming.entry_cell(l, l.player_spawn, 6))).is_equal(Vector2(8, 4))
	# 0 keeps the authored spawn.
	assert_vector(Vector2(CameraFraming.entry_cell(l, l.player_spawn, 0))).is_equal(Vector2(2, 4))


func test_entry_stops_at_a_gap_a_hazard_or_a_spawn_marker() -> void:
	var gap: RoomLayout = _flat_room()
	gap.cells.erase(Vector2i(6, 5))
	assert_vector(Vector2(CameraFraming.entry_cell(gap, gap.player_spawn, 6))).is_equal(Vector2(5, 4))
	var spiked: RoomLayout = _flat_room()
	spiked.hazards.append({"cells": [Vector2i(7, 4)]})
	# A cell short of the hazard's neighbourhood.
	assert_vector(Vector2(CameraFraming.entry_cell(spiked, spiked.player_spawn, 6))).is_equal(Vector2(5, 4))
	var marked: RoomLayout = _flat_room()
	marked.spawn_markers.append({"cell": Vector2i(5, 4), "group": "", "kind": RoomLayout.SPAWN_FLOOR})
	assert_vector(Vector2(CameraFraming.entry_cell(marked, marked.player_spawn, 6))).is_equal(Vector2(4, 4))


func test_entry_from_the_right_wall_steps_left() -> void:
	var l: RoomLayout = _flat_room()
	l.player_spawn = Vector2i(37, 4)
	assert_vector(Vector2(CameraFraming.entry_cell(l, l.player_spawn, 6))).is_equal(Vector2(31, 4))
