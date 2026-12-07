extends GdUnitTestSuite
## Content guard for the lane 6B sprite sheets (Cinder Guest, Card Knight,
## Dice Imp): the data points at the sheets, every strip the fight asks for
## exists at the cell size the sidecar promises, the state-named strips are
## present, tells last their data time, and the pixels keep the palette lock
## (art bible 4.2: master 32 plus one accent ramp; alpha 0 or 255).
## Reads the shipped assets on purpose: it is a wiring test, not a logic test.

const MASTER: Array[String] = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9",
]
const RAMPS: Dictionary = {
	"H": ["2a140f", "5e2a12", "a84a18", "e07b23", "ffb54d", "ffe8b0"],
	"V": ["1a0b1e", "3a1238", "631c55", "8e2c6e", "c04f8a", "f08cb4"],
}
const BASE: Array[String] = ["idle", "move", "windup", "attack", "hurt", "death"]
## id: cell, anchor, accent ramp, extra strips, idle height range in px (the figure with
## what it holds: brand and flame, lance, juggled die), tell attack id.
const SHEETS: Dictionary = {
	"cinder_guest": {"cell": [96, 80], "anchor": [48, 79], "ramp": "H", "extra": [], "height": [40, 56], "tell": "club_lunge"},
	"card_knight": {"cell": [128, 80], "anchor": [64, 79], "ramp": "V", "height": [50, 66], "tell": "suit_thrust",
		"extra": ["idle_up", "move_up", "windup_up", "attack_up", "hurt_broken"]},
	"dice_imp": {"cell": [64, 48], "anchor": [32, 47], "ramp": "V", "height": [22, 28], "tell": "die_throw",
		"extra": ["windup_f1", "windup_f2", "windup_f3", "windup_f4", "windup_f5", "windup_f6", "windup_blink", "attack_blink"]},
}


func _entry(id: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	for e: Variant in (parsed as Dictionary)["enemies"]:
		if str((e as Dictionary)["id"]) == id:
			return e
	return {}


func _image(id: String, anim: String) -> Image:
	var a: Dictionary = SpriteLibrary.spec(id)["anims"][anim]
	var tex: Texture2D = load(SpriteLibrary.ROOT + id + "/" + str(a["file"]))
	return tex.get_image()


func test_data_points_each_enemy_at_its_own_sheet() -> void:
	for id: String in SHEETS:
		var e: Dictionary = _entry(id)
		assert_str(str(e["art_id"])).is_equal(id)
		assert_str(str(e["sprite"])).is_equal("res://assets/art/sprites/%s/sprite.json" % id)
		assert_bool(SpriteLibrary.has_art(id)).override_failure_message("no sheet for " + id).is_true()


func test_cinder_guest_no_longer_wears_the_grunt_tint() -> void:
	assert_bool((_entry("cinder_guest")["params"] as Dictionary).has("tint")).is_false()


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
		for anim: String in names:
			var msg: String = "%s %s" % [id, anim]
			assert_bool((s["anims"] as Dictionary).has(anim)).override_failure_message("missing " + msg).is_true()
			var a: Dictionary = s["anims"][anim]
			var img: Image = _image(id, anim)
			assert_int(img.get_width()).override_failure_message(msg).is_equal(int(a["frames"]) * int(s["cell"][0]))
			assert_int(img.get_height()).override_failure_message(msg).is_equal(int(s["cell"][1]))
			assert_int((a["frame_ms"] as Array).size()).override_failure_message(msg).is_equal(int(a["frames"]))


func test_sprite_frames_build_with_every_strip() -> void:
	for id: String in SHEETS:
		var sf: SpriteFrames = SpriteLibrary.frames(id)
		assert_object(sf).is_not_null()
		for anim: String in SpriteLibrary.spec(id)["anims"]:
			assert_bool(sf.has_animation(anim)).override_failure_message("%s %s" % [id, anim]).is_true()
		assert_bool(sf.get_animation_loop(&"idle")).is_true()
		assert_bool(sf.get_animation_loop(&"death")).is_false()


func test_tell_strips_last_no_longer_than_their_telegraph() -> void:
	for id: String in SHEETS:
		var tell_s: float = 0.0
		for atk: Variant in _entry(id)["attacks"]:
			if str((atk as Dictionary)["id"]) == str(SHEETS[id]["tell"]):
				tell_s = float((atk as Dictionary)["telegraph_s"])
		var ms: float = 0.0
		for v: Variant in SpriteLibrary.spec(id)["anims"]["windup"]["frame_ms"]:
			ms += float(v)
		assert_float(ms / 1000.0).override_failure_message(id).is_less_equal(tell_s + 0.12)
		assert_float(ms / 1000.0).override_failure_message(id).is_greater_equal(0.3)


func test_dice_imp_blink_tell_fits_the_blink_telegraph() -> void:
	var ms: float = 0.0
	for v: Variant in SpriteLibrary.spec("dice_imp")["anims"]["windup_blink"]["frame_ms"]:
		ms += float(v)
	assert_float(ms / 1000.0).is_equal_approx(0.4, 0.001)


func test_pixels_keep_the_palette_lock_and_hard_alpha() -> void:
	for id: String in SHEETS:
		var ok: Dictionary = {}
		for hex: String in MASTER:
			ok[hex] = true
		for hex: String in RAMPS[str(SHEETS[id]["ramp"])]:
			ok[hex] = true
		for anim: String in SpriteLibrary.spec(id)["anims"]:
			var img: Image = _image(id, anim)
			var bad: int = 0
			for y: int in img.get_height():
				for x: int in img.get_width():
					var c: Color = img.get_pixel(x, y)
					if c.a8 == 0:
						continue
					if c.a8 != 255 or not ok.has(c.to_html(false)):
						bad += 1
			assert_int(bad).override_failure_message("%s %s: %d pixels off the palette or soft" % [id, anim, bad]).is_equal(0)


func test_idle_stands_on_the_anchor_row_at_its_table_height() -> void:
	for id: String in SHEETS:
		var s: Dictionary = SpriteLibrary.spec(id)
		var img: Image = _image(id, "idle")
		var used: Rect2i = img.get_region(Rect2i(0, 0, int(s["cell"][0]), int(s["cell"][1]))).get_used_rect()
		assert_int(used.end.y - 1).override_failure_message(id).is_equal(int(s["anchor"][1]))
		assert_int(used.size.y - 2).override_failure_message(id).is_between(int(SHEETS[id]["height"][0]), int(SHEETS[id]["height"][1]))


func test_no_frame_is_empty() -> void:
	for id: String in SHEETS:
		var s: Dictionary = SpriteLibrary.spec(id)
		var cw: int = int(s["cell"][0])
		for anim: String in s["anims"]:
			var img: Image = _image(id, anim)
			for i: int in int(s["anims"][anim]["frames"]):
				var used: Rect2i = img.get_region(Rect2i(i * cw, 0, cw, img.get_height())).get_used_rect()
				assert_bool(used.size.x > 0).override_failure_message("%s %s frame %d is empty" % [id, anim, i]).is_true()


func test_enemy_visual_uses_the_sheet_and_plays_state_strips() -> void:
	for id: String in SHEETS:
		var def: EnemyDef = EnemyFixtures.def_of(_entry(id), int(_entry(id)["act"]))
		var v: EnemyVisual = auto_free(EnemyVisual.new())
		v.build(def, true)
		assert_bool(v.has_art()).override_failure_message(id).is_true()
		v.play(&"idle")
		assert_str(String(v.sprite.animation)).is_equal("idle")
	var knight: EnemyVisual = auto_free(EnemyVisual.new())
	knight.build(EnemyFixtures.def_of(_entry("card_knight"), 3), true)
	knight.play(&"idle", -1.0, &"up")
	assert_str(String(knight.sprite.animation)).is_equal("idle_up")
	assert_str(String(knight.current())).is_equal("idle")
	knight.play(&"hurt", -1.0, &"broken")
	assert_str(String(knight.sprite.animation)).is_equal("hurt_broken")
	knight.play(&"death", -1.0, &"broken")
	assert_str(String(knight.sprite.animation)).is_equal("death")
	var imp: EnemyVisual = auto_free(EnemyVisual.new())
	imp.build(EnemyFixtures.def_of(_entry("dice_imp"), 3), true)
	imp.play(&"windup", 0.6, &"f2")
	assert_str(String(imp.sprite.animation)).is_equal("windup_f2")
	imp.play(&"windup", 0.6, &"f5")
	assert_str(String(imp.sprite.animation)).is_equal("windup_f5")
	imp.play(&"attack", 0.1, &"blink")
	assert_str(String(imp.sprite.animation)).is_equal("attack_blink")
