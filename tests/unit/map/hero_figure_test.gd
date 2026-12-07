extends GdUnitTestSuite
## The hero's map figure (round 3): every frame is closed by an Ink outline
## (art bible 4.5 and 8.2), carries almost no single-pixel speckle (5.4), and
## each frame's hand anchor ([constant MapArt.HERO_HANDS]) sits on the hand,
## so the lantern the view hangs from it never floats.

const INK := Color("#0E0A12")
## Skin colours the hand is drawn in: Tan W4 and Oak W3.
const SKIN: Array[Color] = [Color("#B07444"), Color("#85502F")]


func _frame_image(anim: StringName, frame: int) -> Image:
	var sf: SpriteFrames = MapArt.hero_frames()
	var t := sf.get_frame_texture(anim, frame) as AtlasTexture
	return t.atlas.get_image().get_region(Rect2i(t.region))


func _same(a: Color, b: Color) -> bool:
	return a.to_rgba32() == b.to_rgba32()


func test_every_frame_has_a_hand_anchor() -> void:
	var sf: SpriteFrames = MapArt.hero_frames()
	for anim: StringName in MapArt.HERO_ANIMS:
		var hands: Array = MapArt.HERO_HANDS[anim]
		assert_int(hands.size()).is_equal(sf.get_frame_count(anim))


func test_hand_anchor_sits_on_the_hand() -> void:
	for anim: StringName in MapArt.HERO_ANIMS:
		for i: int in (MapArt.HERO_HANDS[anim] as Array).size():
			var img: Image = _frame_image(anim, i)
			var hand: Vector2i = MapArt.hero_hand(anim, i)
			# Feet offset to cell pixel: the anchor row sits one above the origin.
			var cell: Vector2i = hand + MapArt.HERO_ANCHOR + Vector2i(0, 1)
			var c: Color = img.get_pixelv(cell)
			var on_skin: bool = _same(c, SKIN[0]) or _same(c, SKIN[1])
			assert_bool(on_skin).override_failure_message("%s %d: hand pixel %s is %s" % [anim, i, cell, c.to_html()]).is_true()
			# The bail's pixel below the hand is the outline or open air.
			var below: Color = img.get_pixelv(cell + Vector2i(0, 1))
			assert_bool(below.a == 0.0 or _same(below, INK)).is_true()


func test_outline_is_closed_on_every_frame() -> void:
	for anim: StringName in MapArt.HERO_ANIMS:
		for i: int in MapArt.HERO_ANIMS[anim][1]:
			var img: Image = _frame_image(anim, i)
			var open: int = 0
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a == 0.0 or _same(c, INK):
						continue
					for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
						var q := Vector2i(x, y) + d
						if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or img.get_pixelv(q).a == 0.0:
							open += 1
							break
			assert_int(open).override_failure_message("%s %d has %d edge pixels that are not Ink" % [anim, i, open]).is_equal(0)


func test_speckle_stays_under_three_percent() -> void:
	for anim: StringName in MapArt.HERO_ANIMS:
		var singles: int = 0
		var opaque: int = 0
		for i: int in MapArt.HERO_ANIMS[anim][1]:
			var img: Image = _frame_image(anim, i)
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a == 0.0:
						continue
					opaque += 1
					var alone: bool = true
					for dy: int in [-1, 0, 1]:
						for dx: int in [-1, 0, 1]:
							if (dx or dy) and x + dx >= 0 and y + dy >= 0 and x + dx < img.get_width() and y + dy < img.get_height():
								if _same(img.get_pixel(x + dx, y + dy), c):
									alone = false
					if alone:
						singles += 1
		assert_float(float(singles) / float(maxi(opaque, 1))).override_failure_message("%s: %d singles of %d" % [anim, singles, opaque]).is_less(0.03)


func test_lantern_hangs_under_the_hand_on_a_bail() -> void:
	var hand := Vector2i(6, -15)
	var parts: Array = MapArt.lantern_rects(hand, 0)
	var bail: Rect2i = parts[0][0]
	assert_vector(Vector2(bail.position)).is_equal(Vector2(hand + Vector2i(0, 1)))
	assert_vector(Vector2(bail.size)).is_equal(Vector2(1, 1))
	var case_rect: Rect2i = parts[1][0]
	# The case is 5 px wide, centred under the hand, its cap just under the bail.
	assert_int(case_rect.size.x).is_equal(5)
	assert_int(case_rect.position.x + 2).is_equal(hand.x)
	assert_int(case_rect.position.y).is_equal(bail.end.y)
	# The swing is clamped to a whole pixel either way and never moves the bail.
	var swung: Array = MapArt.lantern_rects(hand, 5)
	assert_int((swung[1][0] as Rect2i).position.x).is_equal(case_rect.position.x + 1)
	assert_vector(Vector2((swung[0][0] as Rect2i).position)).is_equal(Vector2(bail.position))


func test_unknown_animation_uses_the_idle_hand() -> void:
	assert_vector(Vector2(MapArt.hero_hand(&"nope", 0))).is_equal(Vector2(MapArt.HERO_HANDS[&"idle"][0]))
	assert_vector(Vector2(MapArt.hero_hand(&"run", 99))).is_equal(Vector2(MapArt.HERO_HANDS[&"run"][7]))
