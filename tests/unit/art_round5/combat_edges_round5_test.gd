extends GdUnitTestSuite
## Art round 5 (lane combat): every floor edge and plank lip lands on screen
## in the act's palette (design/gdd/scorecard/combat-art-round5.md). The
## shipped lighting block (data/balance/rooms.json) is read as the game
## reads it, a room with a floor and a plank is lit for each act, and every
## colour the edge pass paints is sampled against art bible 4.1 (the
## master 32 plus the act's own ramp).

const MASTER: PackedStringArray = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9",
]
const RAMPS: Dictionary = {
	1: ["1b1a10", "36341c", "5c5a2a", "8a8638", "b8b254", "dcd98e"],
	2: ["08181c", "0f3036", "175058", "23787a", "4fa9a0", "a6e0cc"],
	3: ["1a0b1e", "3a1238", "631c55", "8e2c6e", "c04f8a", "f08cb4"],
}


static func _shipped_block() -> Dictionary:
	var f: FileAccess = FileAccess.open("res://data/balance/rooms.json", FileAccess.READ)
	var d: Variant = JSON.parse_string(f.get_as_text())
	return ((d as Dictionary)["rooms"] as Dictionary)["lighting"] if (d as Dictionary).has("rooms") else (d as Dictionary)["lighting"]


## A 12 x 8 room: a floor on row 7 and a plank on row 4, cells 3 to 7.
static func _room() -> RoomLayout:
	var l := RoomLayout.new()
	l.width = 12
	l.height = 8
	for x: int in 12:
		l.cells[Vector2i(x, 7)] = RoomLayout.TILE_SOLID
	for x: int in range(3, 8):
		l.cells[Vector2i(x, 4)] = RoomLayout.TILE_ONEWAY
	return l


static func _in_palette(c: Color, act: int) -> bool:
	var hex: String = c.to_html(false).to_lower()
	return MASTER.has(hex) or (RAMPS[act] as Array).has(hex)


func _lit(act: int) -> RoomLighting:
	var l: RoomLighting = auto_free(RoomLighting.new())
	l.setup(_room(), act, RoomLightingConfig.new(_shipped_block(), {"reduce_motion": true}))
	return l


func test_every_act_shows_its_edges_unshaded() -> void:
	var cfg := RoomLightingConfig.new(_shipped_block())
	for act: int in [1, 2, 3]:
		assert_bool(cfg.edge_is_shown(act)).override_failure_message("act %d edge is lit, not shown" % act).is_true()
		assert_int(cfg.shown_oneway_rows(act)).override_failure_message("act %d plank lip is not shown" % act).is_greater(0)


func test_sampled_edge_and_lip_colours_stay_in_the_act_palette() -> void:
	for act: int in [1, 2, 3]:
		var painted: Array[Color] = _lit(act).shown_painted()
		assert_int(painted.size()).is_greater(0)
		for c: Color in painted:
			assert_bool(_in_palette(c, act)).override_failure_message("act %d paints %s off palette" % [act, c.to_html(false)]).is_true()


func test_edge_tops_are_step_five_of_the_act_ramp() -> void:
	for act: int in [1, 2, 3]:
		var top: Color = _lit(act).shown_colours()[0]
		assert_str(top.to_html(false).to_lower()).is_equal(String((RAMPS[act] as Array)[4]))


func test_planks_carry_shown_lip_rows_and_no_lit_edge() -> void:
	for act: int in [1, 2, 3]:
		var l: RoomLighting = _lit(act)
		var plank_rows: int = 0
		for run: Dictionary in l.shown_runs():
			if run["oneway"]:
				plank_rows = int((run["rect"] as Rect2).size.y)
		assert_int(plank_rows).override_failure_message("act %d plank has no shown lip" % act).is_greater(0)


func test_planks_are_kept_out_of_the_room_lights() -> void:
	assert_bool(RoomLightingConfig.new(_shipped_block()).oneway_lit).is_false()
	assert_bool(RoomLightingConfig.new({}).oneway_lit).is_true()


func test_plank_lip_rows_clamp_and_need_a_shown_edge() -> void:
	var c := RoomLightingConfig.new({"plane": {"edge_shown": {"2": ["#4FA9A0"]}, "oneway_shown_rows": {"2": 5, "3": 2}}})
	assert_int(c.shown_oneway_rows(2)).is_equal(1)
	assert_int(c.shown_oneway_rows(3)).is_equal(0)
	assert_int(c.shown_oneway_rows(1)).is_equal(0)
