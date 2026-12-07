extends GdUnitTestSuite
## Painted combat effects (polish plan item 6.5): PaintedFx's style switch,
## maps and frame maths, CombatFx's use of them, and the shipped sheets
## (frames exist, strip sizes, master palette only, hard alpha).

const COMBAT_PATH: String = "res://data/balance/combat.json"
## Art bible 4.1: shared VFX use the master palette only (4.2 palette lock).
const MASTER: PackedStringArray = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9"]
const MIN_FRAMES: int = 4
const MAX_FRAMES: int = 8
const FAKE: Dictionary = {"style": "painted", "painted": {"dir": "res://x/",
	"sheets": {"a": {"file": "a.png", "frames": 5, "frame_s": 0.04}, "g": {"file": "g.png", "frames": 6, "frame_s": 0.05, "anchor": "bottom"},
		"k": {"file": "k.png", "frames": 6, "frame_s": 0.05, "origin_px": [26, 16]}},
	"sparks": {"default": "a", "buffed": "b"}, "spark_particles": 3, "dust": {"land": "g", "kick": "k"},
	"puffs": {"FLAME": "a", "PEWTER": "g"}}}


func _fx_cfg() -> Dictionary:
	var parsed: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(COMBAT_PATH))
	return parsed["combat"]["fx"]


func _fx(cfg: Dictionary) -> CombatFx:
	var fx: CombatFx = auto_free(CombatFx.new())
	fx.cfg = cfg
	add_child(fx)
	fx.set_process(false)
	return fx


func _kinds(fx: CombatFx) -> Array[int]:
	var out: Array[int] = []
	for e: Dictionary in fx._fx:
		out.append(int(e["k"]))
	return out


func test_style_is_painted_only_when_the_data_says_so() -> void:
	assert_str(PaintedFx.style({})).is_equal(PaintedFx.STYLE_CODE)
	assert_str(PaintedFx.style({"style": "nonsense"})).is_equal(PaintedFx.STYLE_CODE)
	assert_str(PaintedFx.style(FAKE)).is_equal(PaintedFx.STYLE_PAINTED)
	assert_str(PaintedFx.style(FAKE, "code")).is_equal(PaintedFx.STYLE_CODE)
	assert_str(PaintedFx.style({}, "painted")).is_equal(PaintedFx.STYLE_PAINTED)
	assert_dict(PaintedFx.block(FAKE, "code")).is_empty()
	assert_dict(PaintedFx.block({"style": "code", "painted": FAKE["painted"]})).is_empty()
	assert_dict(PaintedFx.block(FAKE)).is_not_empty()


func test_maps_name_their_sheets() -> void:
	var p: Dictionary = PaintedFx.block(FAKE)
	assert_str(PaintedFx.spark_sheet(p, false)).is_equal("a")
	assert_str(PaintedFx.spark_sheet(p, true)).is_equal("b")
	assert_str(PaintedFx.dust_sheet(p, "land")).is_equal("g")
	assert_str(PaintedFx.dust_sheet(p, "step")).is_equal("")
	assert_dict(PaintedFx.sheet(p, "b")).is_empty()
	assert_dict(PaintedFx.sheet(p, "")).is_empty()
	assert_dict(PaintedFx.sheet({}, "a")).is_empty()
	assert_int(int(PaintedFx.sheet(p, "a")["frames"])).is_equal(5)
	assert_str(PaintedFx.path(p, PaintedFx.sheet(p, "a"))).is_equal("res://x/a.png")


func test_run_dust_needs_its_switch_and_a_step_sheet() -> void:
	var p: Dictionary = PaintedFx.block(FAKE).duplicate(true)
	assert_bool(PaintedFx.run_dust(p)).is_false()
	p["run_dust"] = true
	assert_bool(PaintedFx.run_dust(p)).is_false()
	p["dust"]["step"] = "g"
	assert_bool(PaintedFx.run_dust(p)).is_true()
	p["run_dust"] = false
	assert_bool(PaintedFx.run_dust(p)).is_false()
	assert_bool(PaintedFx.run_dust({})).is_false()
	# the shipped data turns it on, and the code style can never have it
	assert_bool(PaintedFx.run_dust(PaintedFx.block(_fx_cfg()))).is_true()
	assert_bool(PaintedFx.run_dust(PaintedFx.block(_fx_cfg(), "code"))).is_false()


func test_puff_colour_picks_its_sheet_whatever_the_alpha() -> void:
	var p: Dictionary = PaintedFx.block(FAKE)
	assert_str(PaintedFx.puff_sheet(p, CombatPalette.FLAME)).is_equal("a")
	assert_str(PaintedFx.puff_sheet(p, CombatPalette.FLAME * Color(1, 1, 1, 0.7))).is_equal("a")
	assert_str(PaintedFx.puff_sheet(p, CombatPalette.PEWTER * Color(1, 1, 1, 0.45))).is_equal("g")
	assert_str(PaintedFx.puff_sheet(p, CombatPalette.LICHEN)).is_equal("")
	assert_str(PaintedFx.puff_sheet({}, CombatPalette.FLAME)).is_equal("")
	assert_that(PaintedFx.palette_colour("FLAME")).is_equal(CombatPalette.FLAME)
	assert_that(PaintedFx.palette_colour("NOT_A_COLOUR")).is_null()


func test_spark_particles_never_exceed_the_code_count() -> void:
	assert_int(PaintedFx.spark_particles(PaintedFx.block(FAKE), 6)).is_equal(3)
	assert_int(PaintedFx.spark_particles({"spark_particles": 99}, 4)).is_equal(4)
	assert_int(PaintedFx.spark_particles({}, 6)).is_equal(6)


func test_frames_step_at_their_pace_and_hold_on_the_last() -> void:
	assert_int(PaintedFx.frame_at(0.0, 0.04, 5)).is_equal(0)
	assert_int(PaintedFx.frame_at(0.039, 0.04, 5)).is_equal(0)
	assert_int(PaintedFx.frame_at(0.041, 0.04, 5)).is_equal(1)
	assert_int(PaintedFx.frame_at(9.0, 0.04, 5)).is_equal(4)
	assert_int(PaintedFx.frame_at(0.0, 0.04, 5, 1)).is_equal(1)
	assert_int(PaintedFx.frame_at(-1.0, 0.04, 5)).is_equal(0)
	assert_float(PaintedFx.life(5, 0.04)).is_equal_approx(0.2, 0.0001)
	assert_float(PaintedFx.life(0, 0.0)).is_greater(0.0)


func test_origin_is_the_centre_the_foot_or_the_authored_point() -> void:
	var p: Dictionary = PaintedFx.block(FAKE)
	assert_vector(PaintedFx.origin(PaintedFx.sheet(p, "a"), Vector2(32, 32))).is_equal(Vector2(16, 16))
	assert_vector(PaintedFx.origin(PaintedFx.sheet(p, "g"), Vector2(48, 16))).is_equal(Vector2(24, 16))
	assert_vector(PaintedFx.origin(PaintedFx.sheet(p, "k"), Vector2(32, 16))).is_equal(Vector2(26, 16))


func test_code_style_draws_the_old_shapes() -> void:
	var cfg: Dictionary = _fx_cfg().duplicate(true)
	cfg["style"] = "code"
	var fx: CombatFx = _fx(cfg)
	fx.dust(Vector2.ZERO, 0)
	assert_array(_kinds(fx)).contains_exactly([CombatFx.KIND_PUFF, CombatFx.KIND_PUFF, CombatFx.KIND_PUFF])
	fx._fx.clear()
	fx.spark(Vector2.ZERO, HitFeedback.STYLE_NORMAL, 1)
	assert_bool(_kinds(fx).has(CombatFx.KIND_SHARDS)).is_true()
	assert_bool(_kinds(fx).has(CombatFx.KIND_SHEET)).is_false()
	fx._fx.clear()
	fx.step_dust(Vector2.ZERO, 1)
	assert_int(fx.count()).is_equal(0)


func test_painted_style_plays_one_sheet_per_effect() -> void:
	var fx: CombatFx = _fx(_fx_cfg())
	fx.dust(Vector2.ZERO, 0)
	assert_array(_kinds(fx)).contains_exactly([CombatFx.KIND_SHEET])
	fx.dust(Vector2.ZERO, 1)
	fx.dust(Vector2.ZERO, -1)
	assert_bool(bool(fx._fx[1]["flip"])).is_false()
	assert_bool(bool(fx._fx[2]["flip"])).is_true()
	fx._fx.clear()
	fx.puff(Vector2.ZERO, CombatPalette.FLAME * Color(1, 1, 1, 0.7), 10.0)
	fx.puff(Vector2.ZERO, CombatPalette.ARCANE_LIGHT * Color(1, 1, 1, 0.6), 8.0, 0.25)
	fx.step_dust(Vector2.ZERO, 1)
	assert_array(_kinds(fx)).contains_exactly([CombatFx.KIND_SHEET, CombatFx.KIND_SHEET, CombatFx.KIND_SHEET])
	fx._fx.clear()
	fx.spark(Vector2.ZERO, HitFeedback.STYLE_NORMAL, -1)
	assert_bool(_kinds(fx).has(CombatFx.KIND_SHARDS)).is_false()
	assert_int(_kinds(fx).count(CombatFx.KIND_SHEET)).is_equal(1)
	var e: Dictionary = fx._fx[0]
	assert_bool(bool(e["flip"])).is_true()
	assert_float(float(e["life"])).is_equal_approx(PaintedFx.life(int(e["frames"]) - int(e["first"]), float(e["frame_s"])), 0.0001)


func test_a_colour_with_no_sheet_keeps_the_code_puff() -> void:
	var fx: CombatFx = _fx(_fx_cfg())
	fx.puff(Vector2.ZERO, Color(0.1, 0.9, 0.2), 10.0)
	assert_array(_kinds(fx)).contains_exactly([CombatFx.KIND_PUFF])


func test_a_missing_strip_falls_back_to_code() -> void:
	var fx: CombatFx = _fx(FAKE)
	fx.dust(Vector2.ZERO, 0)
	assert_array(_kinds(fx)).contains_exactly([CombatFx.KIND_PUFF, CombatFx.KIND_PUFF, CombatFx.KIND_PUFF])


func test_shipped_maps_point_at_shipped_sheets() -> void:
	var p: Dictionary = PaintedFx.block(_fx_cfg())
	assert_dict(p).is_not_empty()
	var ids: Array[String] = [PaintedFx.spark_sheet(p, false), PaintedFx.spark_sheet(p, true)]
	for kind: String in ["land", "kick", "step"]:
		ids.append(PaintedFx.dust_sheet(p, kind))
	for name: String in p["puffs"]:
		assert_that(PaintedFx.palette_colour(name)).override_failure_message("puffs: %s is not a CombatPalette colour" % name).is_not_null()
		ids.append(str(p["puffs"][name]))
	for id: String in ids:
		assert_dict(PaintedFx.sheet(p, id)).override_failure_message("no sheet %s" % id).is_not_empty()


func test_every_sheet_is_a_strip_of_4_to_8_equal_frames() -> void:
	var p: Dictionary = PaintedFx.block(_fx_cfg())
	for id: String in p["sheets"]:
		var spec: Dictionary = PaintedFx.sheet(p, id)
		var tex: Texture2D = PaintedFx.texture(p, spec)
		assert_object(tex).override_failure_message("sheet %s: no texture at %s" % [id, PaintedFx.path(p, spec)]).is_not_null()
		if tex == null:
			continue
		var frames: int = int(spec["frames"])
		assert_int(frames).is_between(MIN_FRAMES, MAX_FRAMES)
		assert_int(tex.get_width() % frames).is_equal(0)
		assert_str(str(spec["file"])).ends_with("_strip%02d.png" % frames)
		assert_float(float(spec["frame_s"])).is_between(0.02, 0.08)
		var cell := Vector2(tex.get_width() / float(frames), tex.get_height())
		var o: Vector2 = PaintedFx.origin(spec, cell)
		assert_bool(Rect2(Vector2.ZERO, cell).grow(0.5).has_point(o)).is_true()


func test_every_sheet_is_master_palette_with_hard_alpha_and_no_empty_frame() -> void:
	var p: Dictionary = PaintedFx.block(_fx_cfg())
	for id: String in p["sheets"]:
		var spec: Dictionary = PaintedFx.sheet(p, id)
		var tex: Texture2D = PaintedFx.texture(p, spec)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		var frames: int = int(spec["frames"])
		var cell_w: int = img.get_width() / frames
		var filled: Array[int] = []
		filled.resize(frames)
		filled.fill(0)
		var tones: Dictionary = {}
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a8 == 0:
					continue
				assert_int(c.a8).is_equal(255)
				var hex: String = c.to_html(false)
				tones[hex] = true
				if not MASTER.has(hex):
					assert_str(hex).override_failure_message("sheet %s: off-palette %s" % [id, hex]).is_equal("")
					return
				filled[x / cell_w] += 1
		assert_int(tones.size()).override_failure_message("sheet %s: %d tones" % [id, tones.size()]).is_between(2, 3)
		for f: int in frames:
			assert_int(filled[f]).override_failure_message("sheet %s frame %d is empty" % [id, f]).is_greater(0)
