extends GdUnitTestSuite
## Art round 9 (lane combat): the rules behind the round 9 combat fixes
## (design/gdd/scorecard/combat-art-round9.md): the hurt blink's ghost frame
## that keeps the outline and rim, the flat Ink edged spike traps, the
## shelf lip clamp and the Act 2 cold halo.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
const GHOST_SHADER: Shader = preload("res://src/gameplay/player/hero_ghost.gdshader")
const PLATE_W: float = 48.0


static func _lighting_block() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/rooms.json"))
	if not parsed is Dictionary:
		return {}
	var d: Dictionary = parsed
	return d.get("rooms", d).get("lighting", {})


static func _sprite() -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = SpriteFrames.new()
	return s


# --- Hurt blink ghost ----------------------------------------------------------

func test_a_ghost_sprite_fades_by_shader_and_keeps_full_modulate() -> void:
	var s: AnimatedSprite2D = auto_free(_sprite())
	PlayerAnimator.set_ghost(s, true)
	var m: ShaderMaterial = s.material as ShaderMaterial
	assert_object(m).is_not_null()
	assert_object(m.shader).is_equal(GHOST_SHADER)
	assert_float(float(m.get_shader_parameter(&"ghost_alpha"))).is_equal_approx(PlayerAnimator.BLINK_GHOST_ALPHA, 0.0001)
	assert_float(s.self_modulate.a).is_equal(1.0)


func test_a_lit_frame_restores_the_fill() -> void:
	var s: AnimatedSprite2D = auto_free(_sprite())
	PlayerAnimator.set_ghost(s, true)
	PlayerAnimator.set_ghost(s, false)
	assert_float(float((s.material as ShaderMaterial).get_shader_parameter(&"ghost_alpha"))).is_equal(1.0)
	assert_float(s.self_modulate.a).is_equal(1.0)


func test_the_capped_hero_material_takes_the_ghost_parameter() -> void:
	var s: AnimatedSprite2D = auto_free(_sprite())
	var cap := ShaderMaterial.new()
	cap.shader = RoomLighting.HERO_CAP_SHADER
	s.material = cap
	PlayerAnimator.set_ghost(s, true)
	assert_object(s.material).is_same(cap)
	assert_float(float(cap.get_shader_parameter(&"ghost_alpha"))).is_equal_approx(PlayerAnimator.BLINK_GHOST_ALPHA, 0.0001)
	assert_float(s.self_modulate.a).is_equal(1.0)


func test_a_puppet_still_fades_whole() -> void:
	var n: Node2D = auto_free(Node2D.new())
	PlayerAnimator.set_ghost(n, true)
	assert_float(n.self_modulate.a).is_equal_approx(PlayerAnimator.BLINK_GHOST_ALPHA, 0.0001)


# --- Spike traps ---------------------------------------------------------------

func test_spikes_use_only_ink_and_the_tell_colour() -> void:
	for imminent: bool in [false, true]:
		var img: Image = TellMarks.spike_image(imminent)
		var fill: Color = P.FLAME if imminent else P.TELL
		for y: int in 16:
			for x: int in 16:
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.0:
					assert_bool(c.is_equal_approx(P.INK) or c.is_equal_approx(fill) or c.is_equal_approx(P.TELL)).is_true()


func test_every_spike_pixel_is_edged_in_ink() -> void:
	var img: Image = TellMarks.spike_image(false)
	for y: int in range(0, 13):
		for x: int in 16:
			if not img.get_pixel(x, y).is_equal_approx(P.TELL):
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.x > 15 or q.y < 0:
					continue
				var c: Color = img.get_pixel(q.x, q.y)
				assert_bool(c.a > 0.0).is_true()


func test_the_imminent_spikes_are_flame() -> void:
	assert_that(TellMarks.spike_image(true).get_pixel(2, 10)).is_equal(P.FLAME)
	assert_that(TellMarks.spike_image(false).get_pixel(2, 10)).is_equal(P.TELL)


func test_the_hazard_plate_is_unshaded_ink_and_tell_on_whole_pixels() -> void:
	var plate: Polygon2D = auto_free(Polygon2D.new())
	TellMarks.dress_hazard_plate(plate, PLATE_W)
	assert_object(plate.material).is_same(TellMarks.unshaded_material())
	assert_that(plate.color).is_equal(P.INK)
	for c: Node in plate.get_children():
		var part: Polygon2D = c
		assert_bool(part.use_parent_material).is_true()
		assert_bool(part.color.is_equal_approx(P.INK) or part.color.is_equal_approx(P.TELL)).is_true()
		for v: Vector2 in part.polygon:
			assert_that(v).is_equal(v.round())


func test_plate_ticks_sit_between_teeth() -> void:
	var teeth: Array[float] = TellMarks.plate_teeth(PLATE_W)
	var ticks: Array[float] = TellMarks.plate_ticks(PLATE_W)
	assert_int(ticks.size()).is_equal(teeth.size() - 1)
	for i: int in ticks.size():
		assert_float(ticks[i]).is_greater(teeth[i] + 2.0)
		assert_float(ticks[i]).is_less(teeth[i + 1])


# --- Shelf lip and Act 2 halo --------------------------------------------------

func test_the_lip_clamp_redraws_the_pale_lip_in_the_act_edge_colour() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	var edge: Color = cfg.shown_edge_colours(1)[0]
	var m: ShaderMaterial = RoomLighting.lip_clamp_material(edge)
	var to: Vector3 = m.get_shader_parameter(&"lip_to")
	assert_vector(to).is_equal_approx(Vector3(edge.r, edge.g, edge.b), Vector3.ONE * 0.001)
	assert_that(edge).is_equal(Color("#B8B254"))


func test_the_act_two_halo_is_a_cold_shadow() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	assert_that(cfg.halo_colour_for(2)).is_equal(Color("#08181C"))
	assert_that(cfg.halo_colour_for(1)).is_equal(cfg.halo_colour)
	assert_that(cfg.halo_colour_for(3)).is_equal(cfg.halo_colour)
