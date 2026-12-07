extends GdUnitTestSuite
## PatronView wiring (tavern cast art pass, owner request 2026-12-06): a
## patron with an art folder is drawn from it (SpriteLibrary), one without
## falls back to the PixelFigures placeholder; animations play by role (idle,
## talk while held, react on a tap); body_rect() follows the art's real
## bounds and mirrors with the facing; the ghost tint reaches the art.

## An id no art folder will ever use, so the fallback test cannot be
## changed by new art.
const NO_ART: String = "no_such_patron"
## The art the lane ships with a talk loop (assets/art/sprites/mara).
const ART: String = "mara"


func _view(id: String, ghost: bool = false) -> PatronView:
	var p := PatronView.new()
	p.patron_id = id
	p.ghostly = ghost
	p.bob_px = 0.0
	add_child(p)
	return auto_free(p) as PatronView


func _names(list: Array) -> PackedStringArray:
	return PackedStringArray(list)


# == roles (pure) ==

func test_roles_take_the_conventional_names_when_present() -> void:
	var r: Dictionary = PatronView.roles_for(_names(["idle", "talk", "react", "gesture", "walk"]))
	assert_str(String(r["idle"])).is_equal("idle")
	assert_str(String(r["talk"])).is_equal("talk")
	assert_str(String(r["react"])).is_equal("react")
	assert_str(String(r["gesture"])).is_equal("gesture")
	assert_str(String(r["walk"])).is_equal("walk")


func test_missing_roles_fall_back_down_their_list() -> void:
	var r: Dictionary = PatronView.roles_for(_names(["idle", "react"]))
	assert_str(String(r["talk"])).is_equal("react")
	assert_str(String(r["react"])).is_equal("react")
	assert_str(String(r["gesture"])).is_empty()
	assert_str(String(r["walk"])).is_empty()


func test_tobin_style_names_still_play() -> void:
	var r: Dictionary = PatronView.roles_for(_names(["idle_play", "nod", "pause", "flourish"]))
	assert_str(String(r["idle"])).is_equal("idle_play")
	assert_str(String(r["talk"])).is_equal("pause")
	assert_str(String(r["react"])).is_equal("nod")
	assert_str(String(r["gesture"])).is_equal("flourish")


func test_idle_falls_back_to_the_first_animation() -> void:
	var r: Dictionary = PatronView.roles_for(_names(["sway", "wave"]))
	assert_str(String(r["idle"])).is_equal("sway")
	assert_str(String(r["talk"])).is_empty()


func test_a_sidecar_can_name_its_own_role_animations() -> void:
	var r: Dictionary = PatronView.roles_for(_names(["idle", "talk", "chat"]), {"talk": "chat", "react": "missing"})
	assert_str(String(r["talk"])).is_equal("chat")
	assert_str(String(r["react"])).is_equal("talk")


# == boxes (pure) ==

func test_a_cell_box_maps_to_local_pixels_with_the_feet_at_the_origin() -> void:
	# Cell 96 x 80, anchor (48, 79): the sole row 79 sits just above the origin.
	var r: Rect2 = PatronView.cell_to_local(Rect2i(40, 30, 20, 50), Vector2i(48, 79))
	assert_that(r).is_equal(Rect2(-8, -50, 20, 50))


func test_the_box_mirrors_about_the_origin_when_facing_left() -> void:
	var box := Rect2(-8, -50, 20, 50)
	assert_that(PatronView.flip_box(box, false)).is_equal(box)
	assert_that(PatronView.flip_box(box, true)).is_equal(Rect2(-12, -50, 20, 50))


func test_the_sidecar_body_entry_sets_the_art_box() -> void:
	var spec: Dictionary = {"cell": [96, 80], "anchor": [48, 79], "body": [39, 29, 23, 51]}
	assert_that(PatronView.art_box(spec, null)).is_equal(Rect2(-9, -51, 23, 51))


func test_without_a_body_entry_the_box_is_the_union_of_the_idle_frames() -> void:
	var a := Image.create_empty(16, 8, false, Image.FORMAT_RGBA8)
	a.fill_rect(Rect2i(2, 3, 2, 5), Color.WHITE)
	var b := Image.create_empty(16, 8, false, Image.FORMAT_RGBA8)
	b.fill_rect(Rect2i(5, 1, 3, 7), Color.WHITE)
	var sf := SpriteFrames.new()
	sf.add_animation(&"idle")
	sf.add_frame(&"idle", ImageTexture.create_from_image(a))
	sf.add_frame(&"idle", ImageTexture.create_from_image(b))
	assert_that(PatronView.used_box(sf, &"idle")).is_equal(Rect2i(2, 1, 6, 7))
	# Cell 16 x 8 with the anchor at (8, 7): the box sits left of and above the feet.
	assert_that(PatronView.art_box({"cell": [16, 8], "anchor": [8, 7]}, sf)).is_equal(Rect2(-6, -7, 6, 7))


func test_with_nothing_known_the_art_box_is_empty() -> void:
	assert_that(PatronView.art_box({"cell": [16, 8]}, null)).is_equal(Rect2())


# == the view ==

func test_a_patron_without_art_shows_the_placeholder_figure() -> void:
	var p: PatronView = _view(NO_ART)
	assert_bool(p.has_art()).is_false()
	assert_str(String(p.current_animation())).is_empty()
	p.position = Vector2(100, 300)
	assert_that(p.body_rect()).is_equal(Rect2(Vector2(100, 300) + PixelFigures.offset(NO_ART), Vector2(PixelFigures.W, PixelFigures.H)))


func test_a_patron_with_art_plays_it_and_hides_the_placeholder() -> void:
	assert_bool(SpriteLibrary.has_art(ART)).is_true()
	var p: PatronView = _view(ART)
	assert_bool(p.has_art()).is_true()
	assert_str(String(p.current_animation())).is_equal("idle")
	assert_bool(p._sprite.visible).is_false()
	assert_bool(p._anim.visible).is_true()


func test_body_rect_follows_the_arts_bounds_and_its_facing() -> void:
	var p: PatronView = _view(ART)
	p.position = Vector2(250, 304)
	var local: Rect2 = PatronView.art_box(SpriteLibrary.spec(ART), null)
	assert_that(p.body_rect()).is_equal(Rect2(Vector2(250, 304) + local.position, local.size))
	# The feet are inside the box and its bottom is the sole row.
	assert_bool(p.body_rect().has_point(Vector2(250, 302))).is_true()
	assert_float(p.body_rect().end.y).is_equal(304.0)
	p._set_flip(true)
	assert_that(p.body_rect()).is_equal(Rect2(Vector2(250, 304) + PatronView.flip_box(local, true).position, local.size))


func test_holding_plays_talk_and_letting_go_returns_to_idle() -> void:
	var p: PatronView = _view(ART)
	p.hold(true)
	assert_str(String(p.current_animation())).is_equal("talk")
	p.hold(false)
	assert_str(String(p.current_animation())).is_equal("idle")


func test_a_tap_reacts_once_then_returns_to_the_base_loop() -> void:
	var p: PatronView = _view(ART)
	p.pulse()
	var react: StringName = p._anim_roles["react"]
	assert_str(String(p.current_animation())).is_equal(String(react))
	assert_float(p._one_shot_left).is_greater(0.0)
	p._process(p._one_shot_left + 0.01)
	assert_str(String(p.current_animation())).is_equal("idle")


func test_the_ghost_tint_reaches_the_art() -> void:
	var p: PatronView = _view(ART, true)
	assert_that(p._anim.modulate).is_equal(PatronView.GHOST_TINT)


func test_the_ghost_tint_reaches_the_placeholder() -> void:
	var p: PatronView = _view(NO_ART, true)
	assert_that(p._sprite.modulate).is_equal(PatronView.GHOST_TINT)
