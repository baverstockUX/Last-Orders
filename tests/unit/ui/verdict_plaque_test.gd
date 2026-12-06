extends GdUnitTestSuite
## VerdictPlaque and the roll panel's tags (polish round 3; art bible 4.3
## and 7): SUCCESS and FAILURE share one plaque shape in their semantic
## colours, and a stat modifier shows the stat's icon and its colour.


func test_plaque_faces_are_the_semantic_colours() -> void:
	assert_str(VerdictPlaque.face_colour(true).to_html(false)).is_equal(UiPalette.LICHEN.to_html(false))
	assert_str(VerdictPlaque.face_colour(false).to_html(false)).is_equal(UiPalette.EMBER_RED.to_html(false))
	assert_str(VerdictPlaque.face_colour(true, true).to_html(false)).is_equal(UiPalette.FROST.to_html(false))
	assert_str(VerdictPlaque.face_colour(false, true).to_html(false)).is_equal(UiPalette.FLAME.to_html(false))


func test_failure_reads_candle_on_ember_red() -> void:
	assert_str(VerdictPlaque.text_colour(UiPalette.EMBER_RED).to_html(false)).is_equal(UiPalette.CANDLE.to_html(false))


func test_success_reads_soot_on_lichen() -> void:
	assert_str(VerdictPlaque.text_colour(UiPalette.LICHEN).to_html(false)).is_equal(UiPalette.SOOT.to_html(false))


func test_verdict_text_passes_aa_on_every_plaque() -> void:
	for safe: bool in [false, true]:
		for success: bool in [false, true]:
			var face: Color = VerdictPlaque.face_colour(success, safe)
			assert_float(UiPalette.contrast_ratio(VerdictPlaque.text_colour(face), face)).is_greater_equal(4.5)


func test_ramp_step_walks_the_face_ramp_and_stops_at_its_ends() -> void:
	assert_str(VerdictPlaque.ramp_step(UiPalette.EMBER_RED, 1).to_html(false)).is_equal(UiPalette.FLAME.to_html(false))
	assert_str(VerdictPlaque.ramp_step(UiPalette.EMBER_RED, -1).to_html(false)).is_equal(UiPalette.BLOOD.to_html(false))
	assert_str(VerdictPlaque.ramp_step(UiPalette.LICHEN, 1).to_html(false)).is_equal(UiPalette.LICHEN.to_html(false))


func test_plaque_image_is_palette_pixel_art_with_chamfered_ink_outline() -> void:
	var img: Image = VerdictPlaque.image(UiPalette.EMBER_RED)
	var last: int = VerdictPlaque.SIZE - 1
	for c: Vector2i in [Vector2i(0, 0), Vector2i(last, 0), Vector2i(0, last), Vector2i(last, last)]:
		assert_float(img.get_pixelv(c).a).is_equal(0.0)
	assert_str(img.get_pixel(5, 0).to_html(false)).is_equal(UiPalette.INK.to_html(false))
	assert_str(img.get_pixel(0, 5).to_html(false)).is_equal(UiPalette.INK.to_html(false))
	assert_str(img.get_pixel(5, 1).to_html(false)).is_equal(UiPalette.FLAME.to_html(false))
	assert_str(img.get_pixel(5, last - 1).to_html(false)).is_equal(UiPalette.BLOOD.to_html(false))
	assert_str(img.get_pixel(5, 5).to_html(false)).is_equal(UiPalette.EMBER_RED.to_html(false))
	for y: int in VerdictPlaque.SIZE:
		for x: int in VerdictPlaque.SIZE:
			var a: float = img.get_pixel(x, y).a
			assert_bool(a == 0.0 or a == 1.0).is_true()


func test_plaque_style_is_cached_per_face() -> void:
	var a: StyleBoxTexture = VerdictPlaque.style(UiPalette.LICHEN)
	assert_object(VerdictPlaque.style(UiPalette.LICHEN)).is_same(a)
	assert_object(VerdictPlaque.style(UiPalette.EMBER_RED)).is_not_same(a)
	assert_float(a.texture_margin_top).is_equal(float(VerdictPlaque.SLICE))


func test_stat_tag_shows_the_icon_and_the_signed_value_in_the_stat_colour() -> void:
	var parts: Dictionary = RollPanel.tag_parts({"label": "Finesse", "value": 2})
	assert_str(String(parts["stat"])).is_equal("finesse")
	assert_str(str(parts["text"])).is_equal("+2")
	assert_str((parts["colour"] as Color).to_html(false)).is_equal(UiPalette.FROST.to_html(false))
	assert_object(StatIcons.texture(parts["stat"])).is_not_null()


func test_every_stat_tag_colour_passes_aa_on_the_tag() -> void:
	for label: String in ["Might", "Finesse", "Wits", "Charm"]:
		var parts: Dictionary = RollPanel.tag_parts({"label": label, "value": -1})
		assert_float(UiPalette.contrast_ratio(parts["colour"], UiPalette.SOOT)).is_greater_equal(4.5)
		assert_str(str(parts["text"])).is_equal("-1")


func test_non_stat_tag_keeps_its_name() -> void:
	var parts: Dictionary = RollPanel.tag_parts({"label": "Old Hand", "value": 1})
	assert_str(String(parts["stat"])).is_equal("")
	assert_str(str(parts["text"])).is_equal("+1 Old Hand")
	assert_str((parts["colour"] as Color).to_html(false)).is_equal(UiPalette.CANDLE.to_html(false))


func test_felt_is_velvet_only_for_the_fortune_roll() -> void:
	assert_str(String(RollPanel.felt_type(&"fortune"))).is_equal("PanelFelt")
	for kind: StringName in [&"check", &"save", &"attack"]:
		assert_str(String(RollPanel.felt_type(kind))).is_equal("PanelFeltMoss")
