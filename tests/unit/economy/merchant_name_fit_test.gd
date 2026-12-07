extends GdUnitTestSuite
## Merchant cards (polish A p3): every item name in data fits its card in
## two lines at most at Text size 100%, 125% and 150%, clear of the price
## row; the smaller steps and the ellipsis rule of [MerchantTileText].

const Merchant = preload("res://src/run/economy/merchant_screen.gd")
const TEXT_SIZES: Array[int] = [100, 125, 150]
const STYLES: Array[StringName] = [&"jersey", &"pixel", &"mixed", &"smooth"]
## Data file to its entry list key and what the shop adds to the name.
const SOURCES: Dictionary = {"relics": "", "consumables": "", "weapons": "", "spells": " scroll"}
const FIXED_NAMES: PackedStringArray = ["Luck token", "Whet your blade"]


func _names() -> PackedStringArray:
	var out: PackedStringArray = FIXED_NAMES.duplicate()
	for file: String in SOURCES:
		var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % file))
		for e: Dictionary in doc[file]:
			out.append(str(e["name"]) + str(SOURCES[file]))
	return out


func test_data_has_names_to_check() -> void:
	assert_int(_names().size()).is_greater(40)


func test_every_item_name_fits_in_two_lines_at_each_text_size() -> void:
	var names: PackedStringArray = _names()
	for style: StringName in STYLES:
		for pct: int in TEXT_SIZES:
			var steps: Array[Dictionary] = MerchantTileText.steps(pct, style)
			var box: Rect2 = Merchant.name_box(pct)
			for n: String in names:
				var fit: Dictionary = MerchantTileText.fit(n, steps, box.size.x, box.size.y)
				var where: String = "'%s' at %d%% in %s" % [n, pct, style]
				var font: Font = fit["font"]
				var lines: PackedStringArray = str(fit["text"]).split("\n")
				assert_int(lines.size()).override_failure_message(where + " takes %d lines" % lines.size()).is_less_equal(MerchantTileText.MAX_LINES)
				assert_float(MerchantTileText.widest(lines, font, int(fit["size"]))).override_failure_message(where + " is wider than its box").is_less_equal(box.size.x)
				assert_float(font.get_height(int(fit["size"])) * lines.size()).override_failure_message(where + " is taller than its box").is_less_equal(box.size.y)


func test_no_name_in_data_needs_the_ellipsis_in_the_default_style() -> void:
	for pct: int in TEXT_SIZES:
		var steps: Array[Dictionary] = MerchantTileText.steps(pct, &"jersey")
		var box: Rect2 = Merchant.name_box(pct)
		for n: String in _names():
			var fit: Dictionary = MerchantTileText.fit(n, steps, box.size.x, box.size.y)
			assert_bool(fit["truncated"]).override_failure_message("'%s' is cut at %d%%" % [n, pct]).is_false()
			assert_str(str(fit["text"]).replace("\n", " ").replace("- ", "-")).is_equal(n)


func test_name_box_ends_where_the_price_row_starts() -> void:
	for pct: int in TEXT_SIZES:
		var box: Rect2 = Merchant.name_box(pct)
		assert_float(box.end.y).is_less_equal(Merchant.price_row_y(pct))
		assert_float(box.end.x).is_less(Merchant.TILE.x)
		assert_float(box.position.x).is_greater_equal(Merchant.TILE_PAD.x + Merchant.TILE_SLOT)
		# One line of the price face fits between the row's top and the card's pad.
		var price_h: float = UiFonts.font_for(&"body", &"jersey", pct).get_height(UiThemeBuilder.role_size(&"body", pct, &"jersey"))
		assert_float(Merchant.price_row_y(pct) + price_h).is_less_equal(Merchant.TILE.y - Merchant.TILE_PAD.y + 0.5)


func test_steps_only_get_smaller() -> void:
	for style: StringName in STYLES:
		for pct: int in TEXT_SIZES:
			var steps: Array[Dictionary] = MerchantTileText.steps(pct, style)
			assert_int(steps.size()).is_greater_equal(1)
			for i: int in range(1, steps.size()):
				assert_float(float(steps[i]["cap"])).is_less(float(steps[i - 1]["cap"]))
				assert_int(int(steps[i]["size"])).is_greater_equal(UiThemeBuilder.MIN_FONT_SIZE)


func test_a_name_too_long_for_any_step_ends_in_an_ellipsis_on_line_two() -> void:
	var steps: Array[Dictionary] = MerchantTileText.steps(100, &"jersey")
	var box: Rect2 = Merchant.name_box(100)
	var fit: Dictionary = MerchantTileText.fit("The Grand Imperial Ceremonial Tankard of Everlasting Thirst", steps, box.size.x, box.size.y)
	var lines: PackedStringArray = str(fit["text"]).split("\n")
	assert_bool(fit["truncated"]).is_true()
	assert_int(lines.size()).is_equal(MerchantTileText.MAX_LINES)
	assert_bool(lines[lines.size() - 1].ends_with(MerchantTileText.ELLIPSIS)).is_true()
	assert_float(MerchantTileText.widest(lines, fit["font"], int(fit["size"]))).is_less_equal(box.size.x)
	assert_int(int(fit["step"])).is_equal(steps.size() - 1)


func test_one_unbreakable_word_is_cut_to_the_box() -> void:
	var steps: Array[Dictionary] = MerchantTileText.steps(100, &"jersey")
	var fit: Dictionary = MerchantTileText.fit("Supercalifragilisticexpialidocious", steps, 60.0, 30.0)
	assert_bool(fit["truncated"]).is_true()
	assert_float(MerchantTileText.widest(str(fit["text"]).split("\n"), fit["font"], int(fit["size"]))).is_less_equal(60.0)


func test_a_hyphen_is_a_place_to_break() -> void:
	assert_array(MerchantTileText.pieces("Wine-Stained Kerchief")).is_equal([["Wine-", " "], ["Stained", ""], ["Kerchief", " "]])
	var font: Font = UiFonts.font_for(&"micro", &"jersey", 100)
	var lines: PackedStringArray = MerchantTileText.wrap_name("Wine-Stained", font, 19, MerchantTileText.text_width("Wine-", font, 19) + 1.0)
	assert_array(Array(lines)).is_equal(["Wine-", "Stained"])


func test_short_names_keep_the_cards_own_face() -> void:
	var steps: Array[Dictionary] = MerchantTileText.steps(100, &"jersey")
	var box: Rect2 = Merchant.name_box(100)
	for n: String in ["Rapier", "Leaky Coin Purse", "Mana Tonic"]:
		assert_int(int(MerchantTileText.fit(n, steps, box.size.x, box.size.y)["step"])).is_equal(0)


func test_pack_count_is_relics_plus_filled_belt_slots() -> void:
	var run := RunData.new()
	run.relics = [{"id": "a", "state": {}}, {"id": "b", "state": {}}]
	run.consumables = ["healing_draught", null, ""]
	assert_int(Merchant.pack_count(run)).is_equal(3)


func test_info_plate_keeps_its_design_at_100_and_fits_above_the_strip_when_larger() -> void:
	var small: Dictionary = Merchant.info_plan(15.0, 15.0, 15.0, 2.0, 336.0)
	assert_float(float(small["h"])).is_equal(Merchant.INFO_H)
	assert_int(int(small["lines"])).is_equal(2)
	var big: Dictionary = Merchant.info_plan(21.0, 25.0, 21.0, 2.0, 335.0)
	assert_float(float(big["y"]) + float(big["h"])).is_less_equal(335.0)
	assert_int(int(big["lines"])).is_greater_equal(1)
