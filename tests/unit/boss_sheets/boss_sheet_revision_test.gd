extends GdUnitTestSuite
## Guards for the lane 6C revision round: the Lantern-Keeper's crook tip
## stays over the lantern's data point while he stands (so the lantern never
## floats off its hook), the Croupier leaves remains that match his last
## death frame, and the remains take over only on that frame.
## Reads the shipped sidecars on purpose: it is a wiring test.

## How far the crook tip may drift from its rest point while standing, px.
const TIP_DRIFT_X: int = 2
const TIP_DRIFT_Y: int = 8


func test_crook_tip_stays_over_the_lantern_while_standing() -> void:
	var s: Dictionary = SpriteLibrary.spec("lantern_keeper")
	var rest: Array = s["anims"]["idle"]["points"][0]
	for anim: String in s["anims"]:
		if anim == "death":
			continue
		for p: Variant in s["anims"][anim]["points"]:
			var msg: String = "%s tip %s" % [anim, str(p)]
			assert_int(absi(int(p[0]) - int(rest[0]))).override_failure_message(msg).is_less_equal(TIP_DRIFT_X)
			assert_int(absi(int(p[1]) - int(rest[1]))).override_failure_message(msg).is_less_equal(TIP_DRIFT_Y)


func test_resting_tip_sits_above_the_high_lantern_point() -> void:
	var s: Dictionary = SpriteLibrary.spec("lantern_keeper")
	var anchor: Array = s["anchor"]
	var rest: Array = s["anims"]["idle"]["points"][0]
	var db: GameDb = GameData.db
	if db == null or not db.is_loaded():
		GameData.load_all()
		db = GameData.db
	var high: Array = db.enemy("lantern_keeper")["params"]["lantern_high"]
	assert_int(absi(int(rest[0]) - int(anchor[0]) - int(high[0]))).is_less_equal(2)
	assert_int(int(rest[1]) - int(anchor[1])).is_less(int(high[1]))


func test_croupier_remains_are_his_last_death_frame() -> void:
	var s: Dictionary = SpriteLibrary.spec("croupier")
	var p: Dictionary = s["props"]["remains"]
	assert_array(p["cell"]).is_equal(s["cell"])
	assert_array(p["anchor"]).is_equal(s["anchor"])
	var death: Dictionary = s["anims"]["death"]
	var strip: Image = (load(SpriteLibrary.ROOT + "croupier/" + str(death["file"])) as Texture2D).get_image()
	var prop: Image = (load(SpriteLibrary.ROOT + "croupier/" + str(p["file"])) as Texture2D).get_image()
	var cw: int = int(s["cell"][0])
	var last: Image = strip.get_region(Rect2i((int(death["frames"]) - 1) * cw, 0, cw, int(s["cell"][1])))
	last.convert(Image.FORMAT_RGBA8)
	prop.convert(Image.FORMAT_RGBA8)
	assert_bool(last.get_data() == prop.get_data()).is_true()


func test_remains_take_over_on_the_last_death_frame_only() -> void:
	var sf := SpriteFrames.new()
	sf.add_animation(&"death")
	for i: int in 3:
		sf.add_frame(&"death", PlaceholderTexture2D.new())
	sf.add_animation(&"idle")
	sf.add_frame(&"idle", PlaceholderTexture2D.new())
	var spr: AnimatedSprite2D = auto_free(AnimatedSprite2D.new())
	spr.sprite_frames = sf
	spr.animation = &"idle"
	assert_bool(BossSheetView.remains_due(spr)).is_false()
	spr.animation = &"death"
	spr.frame = 1
	assert_bool(BossSheetView.remains_due(spr)).is_false()
	spr.frame = 2
	assert_bool(BossSheetView.remains_due(spr)).is_true()
	assert_bool(BossSheetView.remains_due(null)).is_false()
