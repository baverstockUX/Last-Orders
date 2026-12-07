extends GdUnitTestSuite
## Content guard for the lane 6C boss sheets (the Rat King with his litter,
## the Lantern-Keeper, the Croupier): the data points at the sheets, cells
## match the art bible size table (5.1), every attack in the data has a tell
## and a strike strip (or the generic pair), the state strips and props
## exist, tells fit their telegraph, pixels keep the palette lock (4.2) and
## hard alpha, and EnemyVisual builds the sheet with its state view.
## Reads the shipped assets on purpose: it is a wiring test, not a logic test.

const MASTER: Array[String] = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9",
]
const RAMPS: Dictionary = {
	"M": ["1b1a10", "36341c", "5c5a2a", "8a8638", "b8b254", "dcd98e"],
	"T": ["08181c", "0f3036", "175058", "23787a", "4fa9a0", "a6e0cc"],
	"V": ["1a0b1e", "3a1238", "631c55", "8e2c6e", "c04f8a", "f08cb4"],
}
const BASE: Array[String] = ["idle", "move", "windup", "attack", "hurt", "death"]
## id: cell and anchor (bible 5.1), accent ramp, state strips, props, idle
## height range in px (figure with what it carries), strips with their own attack art.
const SHEETS: Dictionary = {
	"rat_king": {"cell": [320, 224], "anchor": [160, 223], "ramp": "M", "height": [96, 136],
		"extra": ["throne_idle", "throne_move", "throne_windup", "throne_attack", "throne_hurt", "throne_phase",
			"throne_windup_plague_cough", "throne_attack_crown_toss", "windup_plague_cough", "attack_crown_toss"],
		"props": ["throne_empty"], "own_attacks": []},
	"lantern_keeper": {"cell": [320, 224], "anchor": [160, 223], "ramp": "T", "height": [150, 208],
		"extra": ["phase", "dazed"], "props": ["lantern", "chain_link"],
		"own_attacks": ["hammer_fall", "chain_lash", "banked_fire"]},
	"croupier": {"cell": [384, 256], "anchor": [192, 255], "ramp": "V", "height": [184, 196],
		"extra": ["phase", "dazed"], "props": ["hand_dice", "hand_cards", "hand_wheel", "remains"],
		"own_attacks": ["die_burst", "card_deal", "wheel_sweep", "roulette", "last_wager"]},
}


func _entry(id: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	for e: Variant in (parsed as Dictionary)["enemies"]:
		if str((e as Dictionary)["id"]) == id:
			return e
	return {}


func _image(id: String, file: String) -> Image:
	var tex: Texture2D = load(SpriteLibrary.ROOT + id + "/" + file)
	return tex.get_image()


func _bad_pixels(img: Image, ok: Dictionary) -> int:
	var bad: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a8 == 0:
				continue
			if c.a8 != 255 or not ok.has(c.to_html(false)):
				bad += 1
	return bad


func _palette(id: String) -> Dictionary:
	var ok: Dictionary = {}
	for hex: String in MASTER:
		ok[hex] = true
	for hex: String in RAMPS[str(SHEETS[id]["ramp"])]:
		ok[hex] = true
	return ok


func test_data_points_each_boss_at_its_own_sheet() -> void:
	for id: String in SHEETS:
		var e: Dictionary = _entry(id)
		assert_str(str(e["art_id"])).is_equal(id)
		assert_str(str(e["sprite"])).is_equal("res://assets/art/sprites/%s/sprite.json" % id)
		assert_bool(SpriteLibrary.has_art(id)).override_failure_message("no sheet for " + id).is_true()


func test_cell_and_anchor_match_the_size_table() -> void:
	for id: String in SHEETS:
		var s: Dictionary = SpriteLibrary.spec(id)
		assert_array(s["cell"]).override_failure_message(id).is_equal(SHEETS[id]["cell"].map(func(v: int) -> float: return float(v)))
		assert_array(s["anchor"]).override_failure_message(id).is_equal(SHEETS[id]["anchor"].map(func(v: int) -> float: return float(v)))


func test_every_strip_exists_and_is_frames_times_cell() -> void:
	for id: String in SHEETS:
		var s: Dictionary = SpriteLibrary.spec(id)
		var names: Array = BASE.duplicate()
		names.append_array(SHEETS[id]["extra"])
		for atk: String in SHEETS[id]["own_attacks"]:
			names.append("windup_" + atk)
			names.append("attack_" + atk)
		for anim: String in names:
			var msg: String = "%s %s" % [id, anim]
			assert_bool((s["anims"] as Dictionary).has(anim)).override_failure_message("missing " + msg).is_true()
			var a: Dictionary = s["anims"][anim]
			var img: Image = _image(id, str(a["file"]))
			assert_int(img.get_width()).override_failure_message(msg).is_equal(int(a["frames"]) * int(s["cell"][0]))
			assert_int(img.get_height()).override_failure_message(msg).is_equal(int(s["cell"][1]))
			assert_int((a["frame_ms"] as Array).size()).override_failure_message(msg).is_equal(int(a["frames"]))


func test_every_attack_in_the_data_has_a_tell_and_a_strike_of_its_own() -> void:
	for id: String in ["lantern_keeper", "croupier"]:
		var anims: Dictionary = SpriteLibrary.spec(id)["anims"]
		for atk: Variant in _entry(id)["attacks"]:
			var aid: String = str((atk as Dictionary)["id"])
			assert_bool(anims.has("windup_" + aid)).override_failure_message("%s has no tell strip for %s" % [id, aid]).is_true()
			assert_bool(anims.has("attack_" + aid)).override_failure_message("%s has no strike strip for %s" % [id, aid]).is_true()


func test_each_tell_fits_inside_its_telegraph_and_ends_on_a_held_frame() -> void:
	for id: String in ["lantern_keeper", "croupier"]:
		var anims: Dictionary = SpriteLibrary.spec(id)["anims"]
		for atk: Variant in _entry(id)["attacks"]:
			var aid: String = str((atk as Dictionary)["id"])
			var ms: Array = anims["windup_" + aid]["frame_ms"]
			var total: float = 0.0
			for v: Variant in ms:
				total += float(v)
			var msg: String = "%s %s" % [id, aid]
			assert_float(total / 1000.0).override_failure_message(msg).is_less_equal(float((atk as Dictionary)["telegraph_s"]) + 0.001)
			assert_float(float(ms[ms.size() - 1])).override_failure_message(msg).is_greater_equal(300.0)
			assert_bool(bool(anims["windup_" + aid]["loop"])).is_false()


func test_rat_king_throne_tells_fit_his_shortest_telegraph() -> void:
	var anims: Dictionary = SpriteLibrary.spec("rat_king")["anims"]
	var shortest: float = 99.0
	for atk: Variant in _entry("rat_king")["attacks"]:
		shortest = minf(shortest, float((atk as Dictionary)["telegraph_s"]))
	var total: float = 0.0
	for v: Variant in anims["throne_windup"]["frame_ms"]:
		total += float(v)
	assert_float(total / 1000.0).is_less_equal(shortest + 0.03)
	var cough: float = 0.0
	for v: Variant in anims["throne_windup_plague_cough"]["frame_ms"]:
		cough += float(v)
	assert_float(cough / 1000.0).is_less_equal(1.0)


func test_phase_strips_fit_the_phase_shift_and_do_not_loop() -> void:
	var shift_s: float = float((JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/enemies.json")) as Dictionary).get("phase_shift_s", 1.5))
	for pair: Array in [["rat_king", "throne_phase"], ["lantern_keeper", "phase"], ["croupier", "phase"]]:
		var a: Dictionary = SpriteLibrary.spec(str(pair[0]))["anims"][str(pair[1])]
		var total: float = 0.0
		for v: Variant in a["frame_ms"]:
			total += float(v)
		assert_bool(bool(a["loop"])).is_false()
		assert_float(total / 1000.0).override_failure_message(str(pair[0])).is_less_equal(shift_s)
		assert_float(total / 1000.0).override_failure_message(str(pair[0])).is_greater_equal(shift_s * 0.6)


func test_props_exist_at_their_cell_size() -> void:
	for id: String in SHEETS:
		var props: Dictionary = SpriteLibrary.spec(id).get("props", {})
		for name: String in SHEETS[id]["props"]:
			var msg: String = "%s prop %s" % [id, name]
			assert_bool(props.has(name)).override_failure_message("missing " + msg).is_true()
			var p: Dictionary = props[name]
			var img: Image = _image(id, str(p["file"]))
			assert_int(img.get_width()).override_failure_message(msg).is_equal(int(p["frames"]) * int(p["cell"][0]))
			assert_int(img.get_height()).override_failure_message(msg).is_equal(int(p["cell"][1]))
	var sf: SpriteFrames = BossSheetView.prop_frames("croupier", ["hand_dice", "hand_cards", "hand_wheel"])
	for hand: String in ["dice", "cards", "wheel"]:
		assert_bool(sf.has_animation("hand_" + hand)).override_failure_message(hand).is_true()


func test_lantern_prop_has_a_frame_for_every_chain_state() -> void:
	var s: Dictionary = SpriteLibrary.spec("lantern_keeper")
	var per: int = int(s["lantern_frames_per_chain"])
	assert_int(int(s["props"]["lantern"]["frames"])).is_equal(4 * per)
	assert_int(BossSheetView.lantern_frame(3, per, per - 1)).is_equal(int(s["props"]["lantern"]["frames"]) - 1)


func test_lantern_keeper_strips_carry_a_crook_point_per_frame() -> void:
	var s: Dictionary = SpriteLibrary.spec("lantern_keeper")
	for anim: String in s["anims"]:
		var a: Dictionary = s["anims"][anim]
		assert_int((a.get("points", []) as Array).size()).override_failure_message(anim).is_equal(int(a["frames"]))


func test_pixels_keep_the_palette_lock_and_hard_alpha() -> void:
	for id: String in SHEETS:
		var ok: Dictionary = _palette(id)
		var s: Dictionary = SpriteLibrary.spec(id)
		var files: Dictionary = {}
		for anim: String in s["anims"]:
			files[str(s["anims"][anim]["file"])] = true
		for name: String in s.get("props", {}):
			files[str(s["props"][name]["file"])] = true
		for file: String in files:
			var bad: int = _bad_pixels(_image(id, file), ok)
			assert_int(bad).override_failure_message("%s %s: %d pixels off the palette or soft" % [id, file, bad]).is_equal(0)


func test_idle_stands_on_the_anchor_row_at_its_table_height() -> void:
	for id: String in SHEETS:
		var s: Dictionary = SpriteLibrary.spec(id)
		var img: Image = _image(id, str(s["anims"]["idle"]["file"]))
		var used: Rect2i = img.get_region(Rect2i(0, 0, int(s["cell"][0]), int(s["cell"][1]))).get_used_rect()
		assert_int(used.end.y - 1).override_failure_message(id).is_equal(int(s["anchor"][1]))
		assert_int(used.size.y).override_failure_message("%s is %d px" % [id, used.size.y]).is_between(int(SHEETS[id]["height"][0]), int(SHEETS[id]["height"][1]))


func test_no_frame_is_empty() -> void:
	for id: String in SHEETS:
		var s: Dictionary = SpriteLibrary.spec(id)
		var cw: int = int(s["cell"][0])
		for anim: String in s["anims"]:
			var img: Image = _image(id, str(s["anims"][anim]["file"]))
			for i: int in int(s["anims"][anim]["frames"]):
				var used: Rect2i = img.get_region(Rect2i(i * cw, 0, cw, img.get_height())).get_used_rect()
				assert_bool(used.size.x > 0).override_failure_message("%s %s frame %d is empty" % [id, anim, i]).is_true()


func _visual(id: String, options: Dictionary = {}) -> EnemyVisual:
	var db: GameDb = GameData.db
	if db == null or not db.is_loaded():
		GameData.load_all()
		db = GameData.db
	var entry: Dictionary = db.enemy(id)
	if not options.is_empty():
		entry = VeteranMods.apply(db, entry, options)
	var def: EnemyDef = EnemyDef.from_entry(entry, int(entry.get("act", 1)), EnemyTuning.from_dict(db.balance("enemies")), options)
	var v: EnemyVisual = auto_free(EnemyVisual.new())
	v.build(def)
	return v


func test_enemy_visual_builds_each_sheet_with_its_state_view() -> void:
	for id: String in SHEETS:
		var v: EnemyVisual = _visual(id)
		assert_bool(v.has_art()).override_failure_message(id).is_true()
		assert_object(v.boss_sheet).override_failure_message(id).is_not_null()
		v.play(&"windup")
		assert_str(String(v.sprite.animation)).override_failure_message(id).is_equal("windup")


func test_state_view_plays_attack_and_state_strips() -> void:
	var lk: EnemyVisual = _visual("lantern_keeper")
	lk.boss_sheet.attack_id = "chain_lash"
	lk.play(&"windup")
	assert_str(String(lk.sprite.animation)).is_equal("windup_chain_lash")
	lk.play(&"attack")
	assert_str(String(lk.sprite.animation)).is_equal("attack_chain_lash")
	lk.boss_sheet.mode = &"phase"
	lk.play(&"windup")
	assert_str(String(lk.sprite.animation)).is_equal("phase")
	var rk: EnemyVisual = _visual("rat_king")
	rk.boss_sheet.seated = true
	rk.play(&"idle")
	assert_str(String(rk.sprite.animation)).is_equal("throne_idle")
	rk.boss_sheet.attack_id = "crown_toss"
	rk.play(&"attack")
	assert_str(String(rk.sprite.animation)).is_equal("throne_attack_crown_toss")
	rk.boss_sheet.seated = false
	rk.play(&"idle")
	assert_str(String(rk.sprite.animation)).is_equal("idle")
	rk.play(&"attack")
	assert_str(String(rk.sprite.animation)).is_equal("attack_crown_toss")


func test_veteran_rat_king_forms_keep_the_sheet_and_their_tint() -> void:
	for form: String in ["plague_king", "gilded_king"]:
		var v: EnemyVisual = _visual("rat_king", {"boss_form": form})
		assert_bool(v.has_art()).override_failure_message(form).is_true()
		assert_object(v.boss_sheet).override_failure_message(form).is_not_null()
		assert_float(v.base_tint_amount()).override_failure_message(form).is_greater(0.0)
		v.boss_sheet.seated = true
		v.boss_sheet.attack_id = "rat_tide"
		v.play(&"windup")
		assert_str(String(v.sprite.animation)).override_failure_message(form).is_equal("throne_windup")
