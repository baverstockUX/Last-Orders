extends GdUnitTestSuite
## BossSheetView naming rules (lane 6C): which strip a boss plays for a
## generic animation, a fight state and an attack, and the lantern frame.

const SHEET: Array[StringName] = [&"idle", &"move", &"windup", &"attack", &"hurt", &"death", &"phase", &"dazed",
	&"windup_chain_lash", &"attack_chain_lash"]
const THRONE_SHEET: Array[StringName] = [&"idle", &"windup", &"attack", &"hurt", &"death", &"throne_idle", &"throne_windup",
	&"throne_attack", &"throne_hurt", &"throne_phase", &"throne_attack_crown_toss"]


func _pick(sheet: Array[StringName], anim: StringName, mode: StringName, attack: String, prefix: String = "") -> StringName:
	return BossSheetView.pick(BossSheetView.candidates(anim, mode, attack, prefix), func(n: StringName) -> bool: return sheet.has(n))


func test_an_attack_with_its_own_strips_plays_them() -> void:
	assert_str(String(_pick(SHEET, &"windup", &"", "chain_lash"))).is_equal("windup_chain_lash")
	assert_str(String(_pick(SHEET, &"attack", &"", "chain_lash"))).is_equal("attack_chain_lash")


func test_a_borrowed_attack_without_strips_uses_the_generic_ones() -> void:
	assert_str(String(_pick(SHEET, &"windup", &"", "repo_hook"))).is_equal("windup")
	assert_str(String(_pick(SHEET, &"attack", &"", "repo_hook"))).is_equal("attack")


func test_the_attack_id_never_leaks_into_idle_move_or_hurt() -> void:
	for anim: StringName in [&"idle", &"move", &"hurt"]:
		assert_str(String(_pick(SHEET, anim, &"", "chain_lash"))).is_equal(String(anim))


func test_phase_dazed_and_intro_have_their_own_strip_or_fall_back() -> void:
	assert_str(String(_pick(SHEET, &"windup", &"phase", ""))).is_equal("phase")
	assert_str(String(_pick(SHEET, &"hurt", &"dazed", ""))).is_equal("dazed")
	assert_str(String(_pick(SHEET, &"windup", &"intro", ""))).is_equal("windup")
	var bare: Array[StringName] = [&"idle", &"windup", &"hurt"]
	assert_str(String(_pick(bare, &"windup", &"phase", ""))).is_equal("windup")
	assert_str(String(_pick(bare, &"hurt", &"dazed", ""))).is_equal("hurt")


func test_dead_always_plays_death() -> void:
	assert_str(String(_pick(SHEET, &"idle", &"dead", "chain_lash"))).is_equal("death")
	assert_array(BossSheetView.candidates(&"hurt", &"dead", "", "")).contains_exactly([&"death"])


func test_a_seated_rat_king_plays_only_throne_strips() -> void:
	assert_str(String(_pick(THRONE_SHEET, &"idle", &"", "", BossSheetView.THRONE))).is_equal("throne_idle")
	assert_str(String(_pick(THRONE_SHEET, &"attack", &"", "crown_toss", BossSheetView.THRONE))).is_equal("throne_attack_crown_toss")
	assert_str(String(_pick(THRONE_SHEET, &"windup", &"", "rat_tide", BossSheetView.THRONE))).is_equal("throne_windup")
	assert_str(String(_pick(THRONE_SHEET, &"windup", &"phase", "", BossSheetView.THRONE))).is_equal("throne_phase")
	# No throne_move in this sheet: he stays seated on the throne idle, never the standing walk.
	assert_str(String(_pick(THRONE_SHEET, &"move", &"", "", BossSheetView.THRONE))).is_equal("throne_idle")
	for n: StringName in BossSheetView.candidates(&"move", &"dazed", "tail_lash", BossSheetView.THRONE):
		assert_bool(String(n).begins_with(BossSheetView.THRONE)).is_true()


func test_candidates_run_most_specific_first_without_repeats() -> void:
	assert_array(BossSheetView.candidates(&"windup", &"", "hammer_fall", "")).contains_exactly([&"windup_hammer_fall", &"windup", &"idle"])
	assert_array(BossSheetView.candidates(&"idle", &"", "", "")).contains_exactly([&"idle"])


func test_pick_returns_the_fallback_when_nothing_matches() -> void:
	var none := func(_n: StringName) -> bool: return false
	assert_str(String(BossSheetView.pick([&"a", &"b"], none, &"zzz"))).is_equal("zzz")


func test_lantern_frame_steps_by_chain_and_wraps_the_flicker() -> void:
	assert_int(BossSheetView.lantern_frame(0, 2, 0)).is_equal(0)
	assert_int(BossSheetView.lantern_frame(0, 2, 3)).is_equal(1)
	assert_int(BossSheetView.lantern_frame(2, 2, 4)).is_equal(4)
	assert_int(BossSheetView.lantern_frame(3, 2, 1)).is_equal(7)
	assert_int(BossSheetView.lantern_frame(9, 2, 0)).is_equal(6)
	assert_int(BossSheetView.lantern_frame(-1, 0, 5)).is_equal(0)
