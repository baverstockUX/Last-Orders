extends GdUnitTestSuite
## Art round 8 (lane combat): the rules behind the round 8 combat fixes
## (design/gdd/scorecard/combat-art-round8.md): the boss light cap and its
## Bone rim, the flat hostile marks (arrow, orb, fire patch), the hero
## brackets that stop above the key hint strip and the decor light cap.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")
const ACT1_TINT := Color(0.679, 0.649, 0.756)
const CHARACTER_LIGHT := Color(0.67, 0.65, 0.617)


static func _lighting_block() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance/rooms.json"))
	if not parsed is Dictionary:
		return {}
	var d: Dictionary = parsed
	return d.get("rooms", d).get("lighting", {})


# --- Boss light cap and rim ----------------------------------------------------

func test_the_act_one_boss_rim_is_bone() -> void:
	assert_that(EnemyVisual.boss_rim_for(1)).is_equal(P.BONE)
	assert_that(EnemyVisual.boss_rim_for(3)).is_equal(P.VELVET[5])


func test_the_boss_cap_ceiling_is_its_rim_luma() -> void:
	assert_float(EnemyVisual.lit_luma_cap_for(1, true)).is_equal_approx(EnemyVisual.luma(P.BONE), 0.0001)
	assert_float(EnemyVisual.lit_luma_cap_for(3, true)).is_equal_approx(EnemyVisual.luma(P.VELVET[5]), 0.0001)


func test_a_lit_candle_hood_never_clips_to_white() -> void:
	# The Cellar Warden's hood is painted Candle N8; round 7 showed #FFFAFB.
	var lit: Color = EnemyVisual.capped_lit(P.CANDLE, ACT1_TINT, CHARACTER_LIGHT, EnemyVisual.lit_luma_cap_for(1, true), 1.2)
	assert_float(EnemyVisual.luma(lit)).is_less_equal(EnemyVisual.luma(P.BONE) + 0.001)
	assert_float(maxf(lit.r, maxf(lit.g, lit.b))).is_less(0.97)


# --- Hostile marks ---------------------------------------------------------------

func test_arrow_parts_are_a_head_and_two_vanes() -> void:
	var parts: Array[PackedVector2Array] = EnemyProjectile.arrow_shapes(Vector2.RIGHT)
	assert_int(parts.size()).is_equal(3)
	# The head sits at the tip, the vanes behind the shaft.
	assert_float(parts[0][0].x).is_greater(0.0)
	for v: Vector2 in parts[1]:
		assert_float(v.x).is_less(0.0)


func test_orb_spikes_reach_past_the_rim() -> void:
	var spikes: Array[PackedVector2Array] = EnemyProjectile.orb_spikes(6.0)
	assert_int(spikes.size()).is_equal(4)
	for sp: PackedVector2Array in spikes:
		assert_float(sp[1].length()).is_equal_approx(12.0, 0.001)


func test_fire_spikes_sit_on_whole_pixels_inside_the_patch() -> void:
	var spikes: Array[PackedVector2Array] = HazardPatch.fire_spikes(48.0, 0.37, 1.0)
	assert_int(spikes.size()).is_greater(0)
	for sp: PackedVector2Array in spikes:
		for v: Vector2 in sp:
			assert_float(v.x).is_equal(roundf(v.x))
			assert_float(v.y).is_equal(roundf(v.y))
		assert_float(sp[0].x).is_greater_equal(-48.0)
		assert_float(sp[2].x).is_less_equal(48.0)


func test_fire_spikes_shrink_away_instead_of_fading() -> void:
	var full: Array[PackedVector2Array] = HazardPatch.fire_spikes(48.0, 0.0, 1.0)
	var none: Array[PackedVector2Array] = HazardPatch.fire_spikes(48.0, 0.0, 0.0)
	assert_int(full.size()).is_greater(0)
	assert_int(none.size()).is_equal(0)


func test_fire_ticks_fall_between_the_ends() -> void:
	for x: float in HazardPatch.fire_ticks(48.0):
		assert_float(x).is_between(-47.0, 47.0)


# --- Hero brackets and the hint strip ----------------------------------------------

func test_a_box_past_the_strip_is_raised_to_it() -> void:
	var r := Rect2(10, 100, 30, 60)
	var out: Rect2 = TellMarks.clamp_box_bottom(r, 150.0, 16.0)
	assert_float(out.end.y).is_equal(150.0)
	assert_float(out.position.y).is_equal(100.0)


func test_a_box_above_the_strip_is_unchanged() -> void:
	var r := Rect2(10, 100, 30, 40)
	assert_that(TellMarks.clamp_box_bottom(r, 150.0, 16.0)).is_equal(r)


func test_a_clamped_box_keeps_room_for_its_arms() -> void:
	var out: Rect2 = TellMarks.clamp_box_bottom(Rect2(10, 100, 30, 60), 105.0, 16.0)
	assert_float(out.size.y).is_equal(16.0)


func test_no_strip_means_no_limit() -> void:
	assert_float(TellMarks.hint_strip_top(null)).is_equal(INF)


# --- Decor light cap ---------------------------------------------------------------

func test_the_shipped_decor_cap_keeps_bone_and_candle() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {})
	assert_float(cfg.decor_keep_luma).is_less_equal(EnemyVisual.luma(P.BONE))
	assert_float(cfg.decor_keep_luma).is_greater(EnemyVisual.luma(P.PEWTER))
	assert_object(RoomLighting.decor_cap_material(cfg)).is_not_null()


func test_the_legacy_look_turns_the_decor_cap_off() -> void:
	var cfg := RoomLightingConfig.new(_lighting_block(), {"readability_legacy": true})
	assert_float(cfg.decor_keep_luma).is_greater(1.0)
	assert_object(RoomLighting.decor_cap_material(cfg)).is_null()
