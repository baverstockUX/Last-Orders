extends GdUnitTestSuite
## OakCard: the neutral oak card for choices that carry no rarity (polish
## round 3, decision 7): its art keeps to the kit's rules and the helper
## hands rarity cards back to the kit.

const PIECES: Array[String] = [OakCard.NORMAL_PATH, OakCard.LIT_PATH]


func _image(path: String) -> Image:
	var tex: Texture2D = load(path) as Texture2D
	assert_object(tex).is_not_null()
	return tex.get_image()


func test_oak_card_art_is_56_px_with_binary_alpha() -> void:
	for path: String in PIECES:
		var img: Image = _image(path)
		assert_int(img.get_width()).is_equal(56)
		assert_int(img.get_height()).is_equal(56)
		for y: int in img.get_height():
			for x: int in img.get_width():
				var a: float = img.get_pixel(x, y).a
				assert_bool(a == 0.0 or a == 1.0).override_failure_message("%s alpha %f at %d,%d" % [path, a, x, y]).is_true()


func test_oak_card_corners_are_chamfered_and_the_face_is_straw() -> void:
	for path: String in PIECES:
		var img: Image = _image(path)
		assert_float(img.get_pixel(0, 0).a).is_equal(0.0)
		assert_float(img.get_pixel(55, 55).a).is_equal(0.0)
		assert_str(img.get_pixel(28, 28).to_html(false)).is_equal(UiPalette.STRAW.to_html(false))


func test_both_cards_share_the_ink_outline_inside_a_clear_inset() -> void:
	for path: String in PIECES:
		var img: Image = _image(path)
		assert_str(img.get_pixel(28, 2).to_html(false)).is_equal(UiPalette.INK.to_html(false))
		assert_str(img.get_pixel(2, 28).to_html(false)).is_equal(UiPalette.INK.to_html(false))


func test_lit_card_wears_a_candle_outline_the_normal_card_does_not() -> void:
	var lit: Image = _image(OakCard.LIT_PATH)
	var normal: Image = _image(OakCard.NORMAL_PATH)
	assert_str(lit.get_pixel(28, 1).to_html(false)).is_equal(UiPalette.CANDLE.to_html(false))
	assert_float(normal.get_pixel(28, 1).a).is_equal(0.0)


func test_oak_rarity_is_recognised_and_others_are_not() -> void:
	assert_bool(OakCard.is_oak("oak")).is_true()
	assert_bool(OakCard.is_oak("common")).is_false()
	assert_bool(OakCard.is_oak("")).is_false()


func test_style_is_a_tiled_nine_slice_of_the_oak_art() -> void:
	var sb: StyleBox = OakCard.style()
	assert_object(sb).is_instanceof(StyleBoxTexture)
	var t := sb as StyleBoxTexture
	assert_float(t.texture_margin_left).is_equal(float(OakCard.SLICE))
	assert_float(t.texture_margin_bottom).is_equal(float(OakCard.SLICE))
	assert_object(OakCard.style(true)).is_not_same(sb)
	assert_object(OakCard.style()).is_same(sb)


func test_frame_hands_rarity_cards_back_to_the_kit() -> void:
	assert_object(OakCard.frame("oak")).is_same(OakCard.style())
	var rare: StyleBox = OakCard.frame("rare")
	assert_object(rare).is_not_same(OakCard.style())
	assert_object(rare).is_not_null()


func test_dress_sets_every_button_state() -> void:
	var b: Button = auto_free(Button.new())
	OakCard.dress(b, false)
	assert_object(b.get_theme_stylebox(&"normal")).is_same(OakCard.style(false))
	assert_object(b.get_theme_stylebox(&"hover")).is_same(OakCard.style(true))
	assert_object(b.get_theme_stylebox(&"pressed")).is_same(OakCard.style(true))
