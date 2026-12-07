extends GdUnitTestSuite
## The interlude scene views (ChestView, CampfireView, ShopCounterView,
## NodeBackdrop): frame choice on whole frames, art timings from the art
## bible (section 6: hearth 8 frames and torch 6 frames at 100 ms), the
## shipped strips match the cells the code expects, the public API the
## screens call is unchanged, and the scene art keeps the palette lock
## (master 32 plus at most one accent ramp) with binary alpha.

const MASTER: Array[String] = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9",
]
const RAMPS: Dictionary = {
	"H": ["2a140f", "5e2a12", "a84a18", "e07b23", "ffb54d", "ffe8b0"],
	"M": ["1b1a10", "36341c", "5c5a2a", "8a8638", "b8b254", "dcd98e"],
	"T": ["08181c", "0f3036", "175058", "23787a", "4fa9a0", "a6e0cc"],
	"V": ["1a0b1e", "3a1238", "631c55", "8e2c6e", "c04f8a", "f08cb4"],
}


func _hex(c: Color) -> String:
	return c.to_html(false).to_lower()


## Accent ramps used by an image, and whether every pixel is opaque or clear
## and on the master palette or a ramp.
func _census(img: Image) -> Dictionary:
	var ramps: Dictionary = {}
	var off: int = 0
	var semi: int = 0
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			var a: int = roundi(c.a * 255.0)
			if a == 0:
				continue
			if a != 255:
				semi += 1
			var h: String = _hex(c)
			if h in MASTER:
				continue
			var found: bool = false
			for r: String in RAMPS:
				if h in RAMPS[r]:
					ramps[r] = true
					found = true
			if not found:
				off += 1
	return {"ramps": ramps.keys(), "off": off, "semi": semi}


func test_lid_frames_are_whole_and_ordered() -> void:
	assert_int(ChestView.frame_for(0.0)).is_equal(0)
	assert_int(ChestView.frame_for(1.0)).is_equal(ChestView.FRAMES - 1)
	assert_int(ChestView.frame_for(0.5)).is_equal(2)
	# The opening tween overshoots (TRANS_BACK); frames never leave the strip.
	assert_int(ChestView.frame_for(1.2)).is_equal(ChestView.FRAMES - 1)
	assert_int(ChestView.frame_for(-0.3)).is_equal(0)
	var last: int = -1
	for i: int in 21:
		var f: int = ChestView.frame_for(float(i) / 20.0)
		assert_bool(f >= last).is_true()
		last = f


func test_alcove_files_follow_the_act() -> void:
	assert_str(ChestView.alcove_files(2)[0]).contains("act2")
	assert_str(ChestView.alcove_files(9)[0]).contains("act3")
	assert_str(ChestView.alcove_files(0)[1]).contains("act1")


func test_flame_loops_at_the_bible_timings() -> void:
	# Hearth: 8 frames at 100 ms; slower under Reduce motion.
	assert_int(CampfireView.FLAME_FRAMES).is_equal(8)
	assert_float(CampfireView.FLAME_FRAME_S).is_equal(0.1)
	assert_int(CampfireView.flame_frame(0.0, false)).is_equal(0)
	assert_int(CampfireView.flame_frame(0.15, false)).is_equal(1)
	assert_int(CampfireView.flame_frame(0.81, false)).is_equal(0)
	assert_int(CampfireView.flame_frame(0.15, true)).is_equal(0)
	# Torch-sized flames (sconces, lantern, table candle): 6 frames at 100 ms.
	assert_int(ShopCounterView.LANTERN_FRAMES).is_equal(6)
	assert_float(ShopCounterView.LANTERN_FRAME_S).is_equal(0.1)
	assert_int(NodeBackdrop.CANDLE_FRAMES).is_equal(6)
	assert_int(ChestView.SCONCE_FRAMES).is_equal(6)
	assert_int(NodeBackdrop.loop_frame(0.65, 6, 0.1)).is_equal(0)
	assert_int(NodeBackdrop.loop_frame(-0.05, 6, 0.1)).is_equal(5)
	assert_int(NodeBackdrop.loop_frame(1.0, 0, 0.1)).is_equal(0)


func test_swell_rises_with_the_fire() -> void:
	assert_float(CampfireView.swell_for(0.8, 0.0)).is_equal(0.0)
	assert_float(CampfireView.swell_for(1.35, 0.0)).is_equal(1.0)
	assert_bool(CampfireView.swell_for(1.0, 0.0) < CampfireView.swell_for(1.1, 0.0)).is_true()
	assert_bool(CampfireView.swell_for(0.9, 1.0) > 0.0).is_true()


func test_keeper_nods_blinks_and_breathes() -> void:
	assert_int(ShopCounterView.keeper_frame(1.0, 1.0)).is_equal(ShopCounterView.KEEPER_NOD)
	assert_int(ShopCounterView.keeper_frame(ShopCounterView.BLINK_EVERY_S + 0.05, 0.0)).is_equal(ShopCounterView.KEEPER_BLINK)
	var seen: Dictionary = {}
	for i: int in 40:
		seen[ShopCounterView.keeper_frame(0.5 + float(i) * 0.1, 0.0)] = true
	assert_bool(seen.has(ShopCounterView.KEEPER_IDLE)).is_true()
	assert_bool(seen.has(ShopCounterView.KEEPER_BREATH)).is_true()
	for i: int in 50:
		var s: int = ShopCounterView.keeper_sway(float(i) * 0.37)
		assert_bool(s >= -1 and s <= 1).is_true()
		var f: int = ShopCounterView.scales_frame(float(i) * 0.37)
		assert_bool(f >= 0 and f < ShopCounterView.SCALES_FRAMES).is_true()


func test_candle_breath_stays_in_range() -> void:
	for i: int in 60:
		var b: float = NodeBackdrop.candle_breath(float(i) * 0.21)
		assert_bool(b >= 0.0 and b <= 1.0).is_true()


func test_backdrop_files_by_mode() -> void:
	var b: NodeBackdrop = auto_free(NodeBackdrop.new())
	b.act = 2
	assert_str(b.backdrop_file()).is_equal("bg_interlude_act2_640x360.png")
	b.warm = true
	assert_str(b.backdrop_file()).is_equal("bg_interlude_hearth_640x360.png")
	b.results = true
	assert_str(b.backdrop_file()).is_equal("bg_results-table_640x360.png")
	assert_bool(b.is_processing()).is_true()


func test_shipped_strips_match_the_cells() -> void:
	var cases: Array = [
		["prop_chest_open-loot_strip05.png", ChestView.CELL, ChestView.FRAMES],
		["prop_chest_open-empty_strip05.png", ChestView.CELL, ChestView.FRAMES],
		["vfx_glint_strip04.png", ChestView.GLINT_CELL, ChestView.GLINT_FRAMES],
		["vfx_candle-flame_sconce_strip06.png", ChestView.SCONCE_CELL, ChestView.SCONCE_FRAMES],
		["vfx_campfire_burn_strip08.png", CampfireView.FLAME_CELL, CampfireView.FLAME_FRAMES],
		["vfx_campfire_roar_strip08.png", CampfireView.FLAME_CELL, CampfireView.FLAME_FRAMES],
		["char_merchant_idle_strip04.png", ShopCounterView.KEEPER_CELL, 4],
		["prop_merchant-scales_tilt_strip05.png", ShopCounterView.SCALES_CELL, ShopCounterView.SCALES_FRAMES],
		["prop_merchant-lantern_act1_strip06.png", ShopCounterView.LANTERN_CELL, ShopCounterView.LANTERN_FRAMES],
		["prop_merchant-lantern_act2_strip06.png", ShopCounterView.LANTERN_CELL, ShopCounterView.LANTERN_FRAMES],
		["prop_merchant-lantern_act3_strip06.png", ShopCounterView.LANTERN_CELL, ShopCounterView.LANTERN_FRAMES],
		["vfx_candle-flame_table_strip06.png", NodeBackdrop.CANDLE_CELL, NodeBackdrop.CANDLE_FRAMES],
	]
	for c: Array in cases:
		var tex: Texture2D = NodeBackdrop.art(c[0])
		assert_object(tex).override_failure_message("missing %s" % c[0]).is_not_null()
		var cell: Vector2i = c[1]
		assert_int(tex.get_width()).override_failure_message(c[0]).is_equal(cell.x * int(c[2]))
		assert_int(tex.get_height()).override_failure_message(c[0]).is_equal(cell.y)
	for a: int in [1, 2, 3]:
		for f: String in ChestView.alcove_files(a):
			var t: Texture2D = NodeBackdrop.art(f)
			assert_object(t).is_not_null()
			assert_vector(Vector2(t.get_size())).is_equal(Vector2(ChestView.ALCOVE))
		assert_vector(Vector2(NodeBackdrop.art("bg_merchant-stall_act%d_640x96.png" % a).get_size())).is_equal(Vector2(ShopCounterView.STALL))
	assert_vector(Vector2(NodeBackdrop.art("bg_hearth-alcove_640x170.png").get_size())).is_equal(Vector2(CampfireView.ALCOVE))


func test_scene_art_keeps_the_palette_lock() -> void:
	var dir := DirAccess.open(NodeBackdrop.ART_DIR)
	assert_object(dir).is_not_null()
	var count: int = 0
	for f: String in dir.get_files():
		if not f.ends_with(".png"):
			continue
		var tex: Texture2D = NodeBackdrop.art(f)
		assert_object(tex).override_failure_message(f).is_not_null()
		var c: Dictionary = _census(tex.get_image())
		assert_int(int(c["off"])).override_failure_message("%s off palette" % f).is_equal(0)
		assert_int(int(c["semi"])).override_failure_message("%s semi alpha" % f).is_equal(0)
		assert_int((c["ramps"] as Array).size()).override_failure_message("%s ramps %s" % [f, c["ramps"]]).is_less_equal(1)
		count += 1
	assert_int(count).is_greater_equal(30)


## Opaque pixels with no 8-neighbour of the same colour (Ink line work is
## exempt), art bible 8.2.
func _orphans(img: Image) -> int:
	var im: Image = img.duplicate()
	im.convert(Image.FORMAT_RGBA8)
	var w: int = im.get_width()
	var h: int = im.get_height()
	var d: PackedByteArray = im.get_data()
	var key := PackedInt32Array()
	key.resize(w * h)
	for p: int in w * h:
		var o: int = p * 4
		key[p] = -1 if d[o + 3] == 0 else (d[o] << 16) | (d[o + 1] << 8) | d[o + 2]
	var ink: int = 0x0e0a12
	var n: int = 0
	for y: int in h:
		for x: int in w:
			var k: int = key[y * w + x]
			if k < 0 or k == ink:
				continue
			var lonely: bool = true
			for dy: int in range(-1, 2):
				var yy: int = y + dy
				if yy < 0 or yy >= h:
					continue
				for dx: int in range(-1, 2):
					var xx: int = x + dx
					if (dx != 0 or dy != 0) and xx >= 0 and xx < w and key[yy * w + xx] == k:
						lonely = false
						break
				if not lonely:
					break
			if lonely:
				n += 1
	return n


func test_orphan_check_finds_a_lone_pixel_but_not_ink_or_pairs() -> void:
	# Arrange: a clear 6 x 4 image with one lone Candle pixel, a Candle pair
	# and a lone Ink pixel.
	var img := Image.create(6, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.set_pixel(0, 0, Color.html("#f7a13b"))
	img.set_pixel(3, 1, Color.html("#f7a13b"))
	img.set_pixel(4, 2, Color.html("#f7a13b"))
	img.set_pixel(5, 0, Color.html("#0e0a12"))
	# Act
	var n: int = _orphans(img)
	# Assert: only the lone Candle pixel counts.
	assert_int(n).is_equal(1)


func test_scene_art_has_no_orphan_pixels() -> void:
	var dir := DirAccess.open(NodeBackdrop.ART_DIR)
	assert_object(dir).is_not_null()
	for f: String in dir.get_files():
		if not f.ends_with(".png"):
			continue
		var tex: Texture2D = NodeBackdrop.art(f)
		assert_int(_orphans(tex.get_image())).override_failure_message("%s orphans" % f).is_equal(0)


func test_views_keep_the_api_the_screens_use() -> void:
	var chest: ChestView = auto_free(ChestView.new())
	assert_bool(chest.has_signal("tapped")).is_true()
	chest.act = 3
	chest.locked = true
	chest.loot = false
	chest.rattle()
	assert_float(chest._rattle).is_equal(1.0)
	assert_float(ChestView.OPEN_S).is_greater(0.0)
	var fire: CampfireView = auto_free(CampfireView.new())
	assert_bool(fire.has_signal("tapped")).is_true()
	fire.kettle = true
	assert_object(fire.fire()).is_not_null()
	fire.set_reduced_motion(true)
	assert_bool(fire._reduced).is_true()
	var shop: ShopCounterView = auto_free(ShopCounterView.new())
	assert_bool(shop.has_signal("tapped")).is_true()
	shop.act = 2
	shop.nod = 1.0
	assert_int(shop.act).is_equal(2)


func test_views_draw_in_a_tree() -> void:
	var chest: ChestView = auto_free(ChestView.new())
	chest.size = Vector2(610, 140)
	add_child(chest)
	chest.open_amount = 1.0
	var fire: CampfireView = auto_free(CampfireView.new())
	fire.size = Vector2(610, 170)
	fire.kettle = true
	add_child(fire)
	var shop: ShopCounterView = auto_free(ShopCounterView.new())
	shop.size = Vector2(610, 96)
	add_child(shop)
	var table: NodeBackdrop = auto_free(NodeBackdrop.new())
	table.size = Vector2(640, 360)
	table.results = true
	add_child(table)
	await await_idle_frame()
	await await_idle_frame()
	assert_bool(chest.is_inside_tree() and fire.is_inside_tree() and shop.is_inside_tree()).is_true()
	# The shared fire sits at the foot of the drawn flames.
	assert_vector(fire.fire().position).is_equal((fire._alcove_at() + Vector2(CampfireView.FIRE_FOOT)).round())
