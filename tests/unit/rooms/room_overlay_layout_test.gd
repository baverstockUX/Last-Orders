extends GdUnitTestSuite
## RoomOverlay text placement and style (rooms-and-floors.md UI Requirements,
## hud-and-menus.md rule 1): the status line sits at the screen centre and
## the wave banner at top centre whatever size the overlay had in _ready,
## and both use outlined world text at the UI role sizes.


func _overlay(start_size: Vector2) -> RoomOverlay:
	var host: Control = auto_free(Control.new())
	host.size = start_size
	add_child(host)
	var o := RoomOverlay.new()
	host.add_child(o)
	host.size = Vector2(640, 360)
	o.size = Vector2(640, 360)
	return o


func test_status_and_banner_are_centred_whatever_size_they_were_built_at() -> void:
	# The room builds its overlay before the layer has a size, or at another
	# size: both must end up centred on the final 640 x 360 screen.
	for start: Vector2 in [Vector2.ZERO, Vector2(320, 180)]:
		var o: RoomOverlay = _overlay(start)
		await get_tree().process_frame
		var status: Label = o._status
		var banner: Label = o._banner
		assert_float(status.get_rect().get_center().x).is_equal_approx(320.0, 0.5)
		assert_float(status.get_rect().get_center().y).is_equal_approx(180.0, 0.5)
		assert_float(banner.get_rect().get_center().x).is_equal_approx(320.0, 0.5)
		assert_float(banner.get_rect().get_center().y).is_equal_approx(38.0, 1.5)


func test_overlay_text_is_outlined_world_text_at_role_sizes() -> void:
	var o: RoomOverlay = _overlay(Vector2.ZERO)
	await get_tree().process_frame
	var status: Label = o._status
	var banner: Label = o._banner
	assert_int(banner.get_theme_font_size(&"font_size")).is_equal(UiThemeBuilder.live_role_size(&"heading"))
	assert_int(status.get_theme_font_size(&"font_size")).is_equal(UiThemeBuilder.live_role_size(&"body"))
	if UiFonts.is_pixel(&"body", UiFonts.live_style()):
		# Pixel fonts take a 1 game px Ink drop shadow instead of an outline.
		assert_int(status.get_theme_constant(&"outline_size")).is_equal(0)
		assert_int(status.get_theme_constant(&"shadow_offset_x")).is_equal(1)
		assert_int(status.get_theme_constant(&"shadow_offset_y")).is_equal(1)
	else:
		assert_int(status.get_theme_constant(&"outline_size")).is_equal(UiThemeBuilder.WORLD_OUTLINE)


# Art round 2 (lane combat): the off-screen tell plate stays inside the view
# and clear of the HUD corners.
func test_tell_plate_keeps_clear_of_the_hud_corners() -> void:
	var view := Vector2(640, 360)
	var half: float = 9.0
	# Top-left corner (tray and bars): pushed below the HUD box.
	var p: Vector2 = RoomOverlay.plate_point(Vector2(20, 20), view, half)
	assert_float(p.y).is_greater_equal(RoomOverlay.HUD_LEFT.y + RoomOverlay.HUD_CLEAR_PX)
	# Top-right corner (Luck and gold).
	var q: Vector2 = RoomOverlay.plate_point(Vector2(630, 10), view, half)
	assert_float(q.y).is_greater_equal(RoomOverlay.HUD_RIGHT.y + RoomOverlay.HUD_CLEAR_PX)
	assert_float(q.x).is_less_equal(view.x - half)
	# A plate on the right edge mid-height is left where it is.
	assert_vector(RoomOverlay.plate_point(Vector2(625, 180), view, half)).is_equal(Vector2(625, 180))
	assert_float(RoomOverlay.plate_point(Vector2(639, 180), view, half).x).is_equal(629.0)
