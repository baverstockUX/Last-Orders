extends GdUnitTestSuite
## Boss splash cards (polish plan item 6.4): MomentSplash's card choice and
## layout, the plan's slide, the name fit, and the shipped art (a card for
## every boss and Veteran form, sizes from the config, palette lock).

const ROOMS_PATH: String = "res://data/balance/rooms.json"
const ENEMIES_PATH: String = "res://data/enemies.json"
const VETERAN_PATH: String = "res://data/balance/veteran.json"
const FULL: Dictionary = {"reduce_motion": false, "reduce_flashing": false, "stop_mult": 1.0}
const CALM: Dictionary = {"reduce_motion": true, "reduce_flashing": false, "stop_mult": 1.0}
const VIEW: Vector2 = Vector2(640, 360)
## Art bible 4.1: the master palette.
const MASTER: PackedStringArray = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9"]
## Art bible 4.2: the accent ramps (one per asset at most).
const RAMPS: Dictionary = {
	"H": ["2a140f", "5e2a12", "a84a18", "e07b23", "ffb54d", "ffe8b0"],
	"M": ["1b1a10", "36341c", "5c5a2a", "8a8638", "b8b254", "dcd98e"],
	"T": ["08181c", "0f3036", "175058", "23787a", "4fa9a0", "a6e0cc"],
	"V": ["1a0b1e", "3a1238", "631c55", "8e2c6e", "c04f8a", "f08cb4"]}
const FAKE: Dictionary = {"splash": {"enabled": true, "dir": "res://x/", "card_px": [384, 96], "figure_px": [128, 120],
	"margin_px": 8, "centre_y": 0.5, "text_inset_px": 124, "text_pad_px": 4, "caption_gap_px": 5,
	"cards": {"warden": "warden", "iron": "iron-warden"}}}


class FakeDef extends RefCounted:
	var id: String = "cellar_warden"
	var form_id: String = "iron_warden"


class FakeBoss extends Node2D:
	var def: FakeDef = FakeDef.new()


func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _cfg() -> Dictionary:
	return _json(ROOMS_PATH)["rooms"]["moments"]


func _image(path: String) -> Image:
	return (load(path) as Texture2D).get_image()


# The accent ramps an image uses, and any colour outside master plus ramps.
func _census(img: Image) -> Dictionary:
	var ramps: Dictionary = {}
	var stray: Dictionary = {}
	var soft: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a8 == 0:
				continue
			if c.a8 != 255:
				soft += 1
			var hex: String = c.to_html(false)
			if MASTER.has(hex):
				continue
			var found: bool = false
			for r: String in RAMPS:
				if (RAMPS[r] as Array).has(hex):
					ramps[r] = true
					found = true
			if not found:
				stray[hex] = true
	return {"ramps": ramps.keys(), "stray": stray.keys(), "soft": soft}


func test_card_id_prefers_the_form_then_the_boss() -> void:
	assert_str(MomentSplash.card_id(FAKE, "warden", "iron")).is_equal("iron")
	assert_str(MomentSplash.card_id(FAKE, "warden", "unknown_form")).is_equal("warden")
	assert_str(MomentSplash.card_id(FAKE, "warden")).is_equal("warden")
	assert_str(MomentSplash.card_id(FAKE, "nobody", "")).is_equal("")


func test_switched_off_or_missing_config_gives_no_card() -> void:
	var off: Dictionary = FAKE.duplicate(true)
	off["splash"]["enabled"] = false
	assert_str(MomentSplash.card_id(off, "warden", "iron")).is_equal("")
	assert_str(MomentSplash.card_id({}, "warden")).is_equal("")
	assert_dict(MomentSplash.load_card({}, "")).is_empty()
	assert_dict(MomentSplash.load_card(FAKE, "warden")).is_empty()


func test_paths_follow_the_naming_rule() -> void:
	assert_str(MomentSplash.backdrop_path(FAKE, "iron")).is_equal("res://x/ui_splash-iron-warden_backdrop_384x96.png")
	assert_str(MomentSplash.figure_path(FAKE, "iron")).is_equal("res://x/ui_splash-iron-warden_figure_128x120.png")
	assert_str(MomentSplash.figure_path(FAKE, "nobody")).is_equal("")


func test_ids_come_from_the_boss_def() -> void:
	var boss: FakeBoss = auto_free(FakeBoss.new())
	var ids: PackedStringArray = MomentSplash.ids_of(boss)
	assert_str(ids[0]).is_equal("cellar_warden")
	assert_str(ids[1]).is_equal("iron_warden")
	var bare: Node2D = auto_free(Node2D.new())
	assert_str(MomentSplash.ids_of(bare)[0]).is_equal("")
	assert_str(MomentSplash.ids_of(null)[1]).is_equal("")


func test_layout_keeps_the_card_on_screen_and_the_figure_on_its_foot() -> void:
	var s: Dictionary = FAKE["splash"]
	for side: int in [-1, 1]:
		var l: Dictionary = MomentSplash.layout(VIEW, side, s)
		var card: Rect2 = l["card"]
		var figure: Rect2 = l["figure"]
		var text: Rect2 = l["text"]
		assert_bool(Rect2(Vector2.ZERO, VIEW).encloses(card)).is_true()
		assert_float(figure.end.y).is_equal(card.end.y)
		assert_float(figure.position.y).is_less(card.position.y)
		assert_bool(card.encloses(text)).is_true()
		assert_bool(text.intersects(Rect2(figure.position, Vector2(124, figure.size.y)) if side < 0
			else Rect2(figure.end.x - 124, figure.position.y, 124, figure.size.y))).is_false()
		assert_float(float(l["caption_y"])).is_greater(card.end.y)


func test_layout_mirrors_left_and_right() -> void:
	var s: Dictionary = FAKE["splash"]
	var left: Dictionary = MomentSplash.layout(VIEW, -1, s)
	var right: Dictionary = MomentSplash.layout(VIEW, 1, s)
	assert_float((left["card"] as Rect2).position.x).is_equal(VIEW.x - (right["card"] as Rect2).end.x)
	assert_float((left["figure"] as Rect2).position.x).is_equal((left["card"] as Rect2).position.x)
	assert_float((right["figure"] as Rect2).end.x).is_equal((right["card"] as Rect2).end.x)
	assert_float((left["text"] as Rect2).position.x).is_equal(VIEW.x - (right["text"] as Rect2).end.x)


func test_slide_starts_off_screen_and_ends_at_rest() -> void:
	var s: Dictionary = FAKE["splash"]
	for side: int in [-1, 1]:
		var l: Dictionary = MomentSplash.layout(VIEW, side, s)
		var card: Rect2 = l["card"]
		var shift: float = float(l["rest_shift"])
		assert_float(MomentSplash.slide_offset(1.0, shift)).is_equal(0.0)
		var start := Rect2(card.position + Vector2(MomentSplash.slide_offset(0.0, shift), 0.0), card.size)
		assert_bool(start.intersects(Rect2(Vector2.ZERO, VIEW))).is_false()
		# The figure starts further out than its card.
		assert_float(absf(MomentSplash.slide_offset(0.0, shift, 1.35))).is_greater(absf(MomentSplash.slide_offset(0.0, shift)))


func test_plan_slides_the_card_in_to_land_on_the_card_beat() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["boss_entrance"]
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, FULL)
	var slide: float = float(cfg["splash"]["slide_s"])
	assert_float(plan.f("splash_at_s")).is_equal_approx(float(c["card_at_s"]) - slide, 0.0001)
	plan.timeline.advance(plan.f("splash_at_s") * 0.5)
	assert_float(plan.splash_alpha()).is_equal(0.0)
	plan.timeline.advance(plan.f("splash_at_s") * 0.5 + slide * 0.5)
	assert_float(plan.splash_alpha()).is_equal(1.0)
	assert_float(plan.splash_slide()).is_between(0.01, 0.99)
	# The figure trails its card.
	assert_float(plan.splash_slide(plan.f("splash_lag_s"))).is_less(plan.splash_slide())
	plan.timeline.advance(slide * 0.5 + 0.001)
	assert_float(plan.splash_slide()).is_equal(1.0)
	plan.timeline.advance(plan.f("splash_lag_s") + 0.01)
	assert_float(plan.splash_slide(plan.f("splash_lag_s"))).is_equal(1.0)


func test_plan_takes_the_card_away_with_the_bars() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["boss_entrance"]
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, FULL)
	plan.timeline.advance(float(c["bars_out_at_s"]) + float(c["card_out_s"]) * 0.5)
	assert_float(plan.splash_alpha()).is_between(0.01, 0.99)
	# It fades where it stands, with the name on it.
	assert_float(plan.splash_slide()).is_equal(1.0)
	plan.timeline.advance(float(c["card_out_s"]))
	assert_float(plan.splash_alpha()).is_equal(0.0)


func test_reduce_motion_fades_the_card_in_place() -> void:
	var cfg: Dictionary = _cfg()
	var c: Dictionary = cfg["boss_entrance"]
	var plan: MomentPlan = MomentPlan.boss_entrance(cfg, CALM)
	assert_float(plan.f("splash_slide_s")).is_equal(0.0)
	assert_float(plan.f("splash_lag_s")).is_equal(0.0)
	plan.timeline.advance(float(c["card_at_s"]) * 0.5)
	assert_float(plan.splash_slide()).is_equal(1.0)
	assert_float(plan.splash_alpha()).is_equal(0.0)
	plan.timeline.advance(float(c["card_at_s"]) * 0.5 + float(c["card_fade_s"]) + 0.01)
	assert_float(plan.splash_alpha()).is_equal(1.0)
	assert_float(plan.splash_alpha()).is_equal(plan.card_alpha())
	assert_float(plan.splash_slide(plan.f("splash_lag_s"))).is_equal(1.0)


func test_name_fit_rule() -> void:
	assert_bool(MomentCards.name_fits(240.0, 83.0, Vector2(256, 90))).is_true()
	assert_bool(MomentCards.name_fits(260.0, 83.0, Vector2(256, 90))).is_false()
	assert_bool(MomentCards.name_fits(240.0, 118.0, Vector2(256, 90))).is_false()


func test_widest_word_breaks_on_spaces_and_hyphens() -> void:
	var label: Label = auto_free(Label.new())
	var whole: float = MomentCards.widest_word_px(label, "Lantern-Keeper")
	var both: float = MomentCards.widest_word_px(label, "The Lantern-Keeper")
	var one: float = MomentCards.widest_word_px(label, "Lantern-")
	assert_float(both).is_equal(whole)
	assert_float(both).is_equal(one)
	assert_float(MomentCards.widest_word_px(label, "")).is_equal(0.0)


func test_cards_show_the_splash_only_when_given_one() -> void:
	var cards: MomentCards = auto_free(MomentCards.new())
	add_child(cards)
	cards.show_boss_card("The Cellar Warden", "", -1)
	cards.set_boss_splash(1.0, 1.0, 1.0)
	assert_int(cards.get_children().filter(func(n: Node) -> bool: return n is TextureRect and (n as TextureRect).visible).size()).is_equal(0)
	var cfg: Dictionary = _cfg()
	var card: Dictionary = MomentSplash.load_card(cfg, "cellar_warden")
	assert_dict(card).is_not_empty()
	cards.show_boss_card("The Cellar Warden", "", 1, card, MomentSplash.block(cfg))
	cards.set_boss_splash(1.0, 1.0, 1.0)
	var layers: Array = cards.get_children().filter(func(n: Node) -> bool: return n is TextureRect and (n as TextureRect).visible)
	assert_int(layers.size()).is_equal(2)
	for t: TextureRect in layers:
		assert_bool(t.flip_h).is_true()
	cards.set_boss_splash(0.0, 1.0, 1.0)
	assert_int(cards.get_children().filter(func(n: Node) -> bool: return n is TextureRect and (n as TextureRect).visible).size()).is_equal(0)


func test_every_boss_and_veteran_form_has_a_card() -> void:
	var cfg: Dictionary = _cfg()
	var ids: PackedStringArray = MomentSplash.card_ids(cfg)
	var want: Array[String] = []
	for e: Dictionary in _json(ENEMIES_PATH)["enemies"]:
		if str(e.get("tier", "")) == "boss":
			want.append(str(e["id"]))
	var forms: Dictionary = _json(VETERAN_PATH)["veteran"]["boss_forms"]
	for boss: String in forms:
		if forms[boss] is Array:
			for f: Dictionary in forms[boss]:
				want.append(str(f["id"]))
				assert_str(MomentSplash.card_id(cfg, boss, str(f["id"]))).is_equal(str(f["id"]))
	assert_int(want.size()).is_greater_equal(14)
	for id: String in want:
		assert_bool(ids.has(id)).override_failure_message("no splash card for %s" % id).is_true()


func test_every_card_file_exists_at_the_configured_size() -> void:
	var cfg: Dictionary = _cfg()
	var s: Dictionary = MomentSplash.block(cfg)
	for id: String in MomentSplash.card_ids(cfg):
		var card: Dictionary = MomentSplash.load_card(cfg, id)
		assert_dict(card).override_failure_message("card %s does not load" % id).is_not_empty()
		if card.is_empty():
			continue
		assert_vector((card["backdrop"] as Texture2D).get_size()).is_equal(Vector2(float(s["card_px"][0]), float(s["card_px"][1])))
		assert_vector((card["figure"] as Texture2D).get_size()).is_equal(Vector2(float(s["figure_px"][0]), float(s["figure_px"][1])))
		assert_int(int(s["card_px"][0]) % 16).is_equal(0)


func test_every_card_keeps_the_palette_lock() -> void:
	var cfg: Dictionary = _cfg()
	for id: String in MomentSplash.card_ids(cfg):
		for path: String in [MomentSplash.backdrop_path(cfg, id), MomentSplash.figure_path(cfg, id)]:
			var census: Dictionary = _census(_image(path))
			assert_array(census["stray"]).override_failure_message("%s: off-palette %s" % [path, census["stray"]]).is_empty()
			assert_int((census["ramps"] as Array).size()).override_failure_message("%s: ramps %s" % [path, census["ramps"]]).is_less_equal(1)
			assert_int(int(census["soft"])).is_equal(0)


func test_every_figure_carries_its_rim_and_ink_outline() -> void:
	# Bible 4.5 and 4.6: an Ink outline and at least one step 5 or 6 pixel.
	var cfg: Dictionary = _cfg()
	var bright: Array[String] = ["cbbfb8", "f4ede1", "a6e0cc", "f08cb4", "ffb54d", "ffe8b0", "4fa9a0", "c04f8a"]
	for id: String in MomentSplash.card_ids(cfg):
		var img: Image = _image(MomentSplash.figure_path(cfg, id))
		var ink: int = 0
		var lit: int = 0
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a8 == 0:
					continue
				var hex: String = c.to_html(false)
				ink += int(hex == "0e0a12")
				lit += int(bright.has(hex))
		assert_int(ink).override_failure_message("%s: no Ink outline" % id).is_greater(100)
		assert_int(lit).override_failure_message("%s: no rim" % id).is_greater(20)


func test_bench_gives_every_boss_its_own_line() -> void:
	# The dev bench (splash_bench.gd) captions each card with the line of the
	# Tale that boss speaks in: every boss has one, and no two share it.
	var bench: GDScript = load("res://src/gameplay/rooms/dev/splash_bench.gd")
	var tales: Dictionary = {}
	for t: Variant in _json("res://data/tales.json").get("tales", []):
		if t is Dictionary:
			tales[str(t.get("id", ""))] = t
	var map: Dictionary = bench.get_script_constant_map()["BOSS_TALES"]
	var seen: Dictionary = {}
	for boss_id: String in map.keys():
		var tale_id: String = str(map[boss_id])
		assert_bool(tales.has(tale_id)).override_failure_message("no tale %s for %s" % [tale_id, boss_id]).is_true()
		var line: String = str(tales[tale_id].get("boss_line", ""))
		assert_str(line).override_failure_message("%s has no boss line" % boss_id).is_not_empty()
		assert_bool(seen.has(line)).override_failure_message("%s shares a line" % boss_id).is_false()
		seen[line] = true
	for card_id: String in (_cfg()["splash"]["cards"] as Dictionary).keys():
		var forms: Dictionary = _json(VETERAN_PATH)["veteran"]["boss_forms"]
		var boss_id: String = card_id
		for b: String in forms.keys():
			if forms[b] is Array:
				for f: Variant in forms[b]:
					if f is Dictionary and str(f.get("id", "")) == card_id:
						boss_id = b
		assert_bool(map.has(boss_id)).override_failure_message("card %s has no bench line" % card_id).is_true()
