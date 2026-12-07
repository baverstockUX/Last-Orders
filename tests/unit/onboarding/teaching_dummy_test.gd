extends GdUnitTestSuite
## The straw man's sprite wiring (art bible 4.2 palette lock, 8.2 alpha,
## 8.3 strips) and frame timing, and the chalk tick's stroke order.

const DIR: String = "res://assets/art/sprites/training_dummy/"
const PALETTE_PATH: String = "res://assets/art/palettes/"
const ANIMS: Array[String] = ["idle", "hit", "heavy"]
## The master 32 (art bible 4.1).
const MASTER: PackedStringArray = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9",
]
## Its one accent ramp (art bible 4.2): Hearthlight, the candle rim along
## the helmet, shoulders and crossbar.
const HEARTH: PackedStringArray = ["2a140f", "5e2a12", "a84a18", "e07b23", "ffb54d", "ffe8b0"]
const FRAME_MS: Array = [40, 60, 100]


func _sheet() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "sprite.json"))
	return parsed if parsed is Dictionary else {}


func test_every_strip_exists_at_the_cell_size() -> void:
	var sheet: Dictionary = _sheet()
	var cell: Array = sheet.get("cell", [])
	assert_array(cell).is_equal([64.0, 64.0])
	assert_array(sheet.get("anchor", [])).is_equal([32.0, 63.0])
	for anim: String in ANIMS:
		var spec: Dictionary = sheet["anims"][anim]
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(DIR + str(spec["file"])))
		assert_object(img).is_not_null()
		assert_int(img.get_width()).is_equal(int(cell[0]) * int(spec["frames"]))
		assert_int(img.get_height()).is_equal(int(cell[1]))
		assert_int((spec["frame_ms"] as Array).size()).is_equal(int(spec["frames"]))
		assert_str(str(spec["file"])).is_equal("prop_training-dummy_%s_strip%02d.png" % [anim, int(spec["frames"])])


func test_strips_keep_the_palette_lock_and_hard_alpha() -> void:
	var sheet: Dictionary = _sheet()
	for anim: String in ANIMS:
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(DIR + str(sheet["anims"][anim]["file"])))
		img.convert(Image.FORMAT_RGBA8)
		var bad: Dictionary = {}
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a8 == 0:
					continue
				if c.a8 != 255 or not (MASTER.has(c.to_html(false)) or HEARTH.has(c.to_html(false))):
					bad[c.to_html(true)] = true
		assert_array(bad.keys()).override_failure_message("%s: off-palette %s" % [anim, str(bad.keys())]).is_empty()


func test_the_feet_stand_on_the_anchor_row_in_every_frame() -> void:
	var sheet: Dictionary = _sheet()
	for anim: String in ANIMS:
		var spec: Dictionary = sheet["anims"][anim]
		var img: Image = Image.load_from_file(ProjectSettings.globalize_path(DIR + str(spec["file"])))
		img.convert(Image.FORMAT_RGBA8)
		for f: int in int(spec["frames"]):
			# The keg never slides: the same floor pixels in every frame.
			assert_int(img.get_pixel(f * 64 + 32, 63).a8).is_equal(255)
			assert_int(img.get_pixel(f * 64 + 32, 62).a8).is_equal(255)


func test_frame_at_walks_the_strip_and_ends() -> void:
	assert_int(TeachingDummy.frame_at(FRAME_MS, 0.0, false)).is_equal(0)
	assert_int(TeachingDummy.frame_at(FRAME_MS, 39.0, false)).is_equal(0)
	assert_int(TeachingDummy.frame_at(FRAME_MS, 41.0, false)).is_equal(1)
	assert_int(TeachingDummy.frame_at(FRAME_MS, 199.0, false)).is_equal(2)
	assert_int(TeachingDummy.frame_at(FRAME_MS, 200.0, false)).is_equal(-1)
	assert_int(TeachingDummy.frame_at(FRAME_MS, 241.0, true)).is_equal(1)
	assert_int(TeachingDummy.frame_at([], 10.0, false)).is_equal(-1)


func test_the_dummy_takes_hits_and_never_dies() -> void:
	var dummy: TeachingDummy = auto_free(TeachingDummy.new())
	dummy.configure({"max_hp": 30, "hurtbox_px": [22, 44]})
	add_child(dummy)
	var hits: Array = []
	dummy.struck.connect(func(_info: HitInfo, damage: int) -> void: hits.append(damage))
	var info := HitInfo.new()
	info.damage = 25
	info.team = &"player"
	info.move_id = &"heavy"
	info.knockback = Vector2(100, 0)
	assert_bool(dummy.hurtbox.receive(info)).is_true()
	assert_bool(dummy.hurtbox.receive(info)).is_true()
	assert_int(hits.size()).is_equal(2)
	assert_bool(dummy.health.is_dead()).is_false()
	assert_bool(dummy.is_dead()).is_false()
	assert_that(dummy.current_anim()).is_equal(TeachingDummy.ANIM_HEAVY)


func test_the_chalk_tick_is_drawn_stroke_by_stroke() -> void:
	assert_array(ChalkPrompt.tick_pixels(0.0)).is_empty()
	var half: Array[Vector2i] = ChalkPrompt.tick_pixels(0.5)
	var whole: Array[Vector2i] = ChalkPrompt.tick_pixels(1.0)
	assert_int(half.size()).is_less(whole.size())
	assert_that(whole[0]).is_equal(half[0])
	# It starts inside the box and ends above its top right corner.
	assert_int(whole[-1].y).is_less(0)


func test_the_chalk_dpad_is_an_outlined_cross_with_the_pressed_arm_filled() -> void:
	var down: Array[Vector2i] = ChalkPrompt.dpad_pixels(19, "down")
	var none: Array[Vector2i] = ChalkPrompt.dpad_pixels(19, "")
	# Larger than the 14 px pad icon it replaces, and the pressed arm adds chalk.
	assert_int(down.size()).is_greater(none.size())
	for p: Vector2i in down:
		assert_bool(p.x >= 0 and p.y >= 0 and p.x < 19 and p.y < 19).is_true()
	# The filled pixels all sit in the bottom arm.
	for p: Vector2i in down:
		if not none.has(p):
			assert_int(p.y).is_greater(12)
	# The centre of the cross is left open (an outline, not a blob).
	assert_bool(none.has(Vector2i(9, 9))).is_false()


func test_the_target_has_a_two_by_two_candle_centre() -> void:
	var sheet: Dictionary = _sheet()
	var img: Image = Image.load_from_file(ProjectSettings.globalize_path(DIR + str(sheet["anims"]["idle"]["file"])))
	img.convert(Image.FORMAT_RGBA8)
	var candle: Array[Vector2i] = []
	for y: int in range(30, 44):
		for x: int in range(20, 44):
			if img.get_pixel(x, y).to_html(false) == "f4ede1":
				candle.append(Vector2i(x, y))
	assert_int(candle.size()).is_equal(4)
	var lo: Vector2i = candle[0]
	for p: Vector2i in candle:
		assert_bool(p.x - lo.x <= 1 and p.y - lo.y <= 1 and p.x >= lo.x).is_true()
