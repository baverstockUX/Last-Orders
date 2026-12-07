extends GdUnitTestSuite
## The map figure follows the run's class (veterans-and-classes.md rule 8):
## the Hedge Witch walks the map as herself, with her lantern on the crook,
## and a class without a figure of its own wears the Newcomer's. Her frames
## meet the same bar as his (closed Ink outline, almost no speckle).

const INK := Color("#0E0A12")
## The crook's wood: Tan W4 where the lantern lights it, Oak W3 below.
const WOOD: Array[Color] = [Color("#B07444"), Color("#85502F")]
const WITCH: String = "hedge_witch"
const SPECKLE_MAX: float = 0.03


func _frame_image(entity: String, anim: StringName, frame: int) -> Image:
	var sf: SpriteFrames = MapArt.hero_frames(entity)
	var t := sf.get_frame_texture(anim, frame) as AtlasTexture
	return t.atlas.get_image().get_region(Rect2i(t.region))


func _same(a: Color, b: Color) -> bool:
	return a.to_rgba32() == b.to_rgba32()


func _atlas_path(entity: String) -> String:
	return ((MapArt.hero_frames(entity).get_frame_texture(&"idle", 0) as AtlasTexture).atlas as Texture2D).resource_path


func test_the_witch_wears_her_own_figure() -> void:
	assert_str(String(MapArt.hero_figure(WITCH))).is_equal(WITCH)
	assert_str(_atlas_path(WITCH)).contains("char_hedge-witch-map_idle")
	assert_str(_atlas_path(WITCH)).is_not_equal(_atlas_path("newcomer"))
	assert_bool(_frame_image(WITCH, &"idle", 0).get_data() == _frame_image("newcomer", &"idle", 0).get_data()).is_false()


func test_a_class_without_a_figure_wears_the_newcomers() -> void:
	for entity: String in ["", "newcomer", "no_such_class"]:
		assert_str(String(MapArt.hero_figure(entity))).is_equal(String(MapArt.HERO_DEFAULT))
		assert_str(_atlas_path(entity)).contains("char_newcomer-map_idle")
	assert_vector(Vector2(MapArt.hero_hand(&"idle", 0, "no_such_class"))).is_equal(Vector2(MapArt.HERO_HANDS[&"idle"][0]))


func test_every_figure_has_the_same_animations_and_one_anchor_per_frame() -> void:
	var base: SpriteFrames = MapArt.hero_frames()
	for id: StringName in MapArt.HERO_FIGURES:
		var sf: SpriteFrames = MapArt.hero_frames(String(id))
		var hands: Dictionary = MapArt.HERO_FIGURES[id]["hands"]
		for anim: StringName in base.get_animation_names():
			assert_bool(sf.has_animation(anim)).is_true()
			assert_int(sf.get_frame_count(anim)).is_equal(base.get_frame_count(anim))
			assert_float(sf.get_animation_speed(anim)).is_equal(base.get_animation_speed(anim))
			assert_int((hands[anim] as Array).size()).is_equal(sf.get_frame_count(anim))
			for i: int in sf.get_frame_count(anim):
				assert_vector((sf.get_frame_texture(anim, i) as AtlasTexture).region.size).is_equal(Vector2(MapArt.HERO_CELL))


func test_every_class_in_the_data_resolves_to_a_figure() -> void:
	var db: GameDb = VeteranTestData.db()
	var classes := PlayerClasses.new(db, null)
	for c: Dictionary in classes.all():
		var entity: String = PlayerClasses.sprite_entity(db, str(c.get("id", "")))
		assert_bool(MapArt.HERO_FIGURES.has(MapArt.hero_figure(entity))).is_true()
	assert_str(String(MapArt.hero_figure(PlayerClasses.sprite_entity(db, WITCH)))).is_equal(WITCH)


func test_the_witchs_lantern_hangs_from_the_tip_of_her_crook() -> void:
	for anim: StringName in MapArt.WITCH_ANIMS:
		for i: int in (MapArt.WITCH_HANDS[anim] as Array).size():
			var img: Image = _frame_image(WITCH, anim, i)
			var tip: Vector2i = MapArt.hero_hand(anim, i, WITCH)
			var cell: Vector2i = tip + MapArt.HERO_ANCHOR + Vector2i(0, 1)
			var c: Color = img.get_pixelv(cell)
			assert_bool(_same(c, WOOD[0]) or _same(c, WOOD[1])).override_failure_message("%s %d: crook tip %s is %s" % [anim, i, cell, c.to_html()]).is_true()
			# The bail's pixel under the tip is the outline or open air.
			var below: Color = img.get_pixelv(cell + Vector2i(0, 1))
			assert_bool(below.a == 0.0 or _same(below, INK)).is_true()
			# The lantern hangs clear in front of the shaft, above her hand.
			assert_int(tip.x).is_greater(MapArt.hero_hand(anim, i).x)
			assert_int(tip.y).is_less(MapArt.hero_hand(anim, i).y)


func test_the_witchs_outline_is_closed_and_her_frames_are_clean() -> void:
	for anim: StringName in MapArt.WITCH_ANIMS:
		var singles: int = 0
		var opaque: int = 0
		for i: int in MapArt.WITCH_ANIMS[anim][1]:
			var img: Image = _frame_image(WITCH, anim, i)
			var open: int = 0
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a == 0.0:
						continue
					opaque += 1
					var alone: bool = true
					for dy: int in [-1, 0, 1]:
						for dx: int in [-1, 0, 1]:
							var q := Vector2i(x + dx, y + dy)
							if (dx or dy) and q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and _same(img.get_pixelv(q), c):
								alone = false
					if alone:
						singles += 1
					if _same(c, INK):
						continue
					for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var n := Vector2i(x, y) + d
						if n.x < 0 or n.y < 0 or n.x >= img.get_width() or n.y >= img.get_height() or img.get_pixelv(n).a == 0.0:
							open += 1
							break
			assert_int(open).override_failure_message("%s %d has %d edge pixels that are not Ink" % [anim, i, open]).is_equal(0)
		assert_float(float(singles) / float(maxi(opaque, 1))).override_failure_message("%s: %d singles of %d" % [anim, singles, opaque]).is_less(SPECKLE_MAX)
