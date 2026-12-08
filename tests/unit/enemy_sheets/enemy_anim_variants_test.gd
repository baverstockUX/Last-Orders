extends GdUnitTestSuite
## EnemyAnimVariants: which state-named strip a Card Knight or a Dice Imp
## asks for, and the fallback when a sheet does not carry it (lane 6B).

const CELL: int = 8


func _frames(names: Array[String]) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	var tex: ImageTexture = ImageTexture.create_from_image(Image.create_empty(CELL, CELL, false, Image.FORMAT_RGBA8))
	for n: String in names:
		SpriteLibrary.add_strip(sf, n, {"frames": 1, "fps": 10, "loop": false}, tex, CELL, CELL)
	return sf


func test_card_knight_plain_guard_asks_for_nothing() -> void:
	assert_str(String(EnemyAnimVariants.card_knight(false, false))).is_empty()


func test_card_knight_guard_up_asks_for_up() -> void:
	assert_str(String(EnemyAnimVariants.card_knight(false, true))).is_equal("up")


func test_card_knight_broken_guard_wins_over_guard_up() -> void:
	assert_str(String(EnemyAnimVariants.card_knight(true, true))).is_equal("broken")
	assert_str(String(EnemyAnimVariants.card_knight(true, false))).is_equal("broken")


func test_dice_imp_shows_each_rolled_face_while_winding_up() -> void:
	for face: int in range(1, 7):
		assert_str(String(EnemyAnimVariants.dice_imp("die_throw", true, face))).is_equal("f%d" % face)


func test_dice_imp_face_is_only_shown_during_the_tell() -> void:
	assert_str(String(EnemyAnimVariants.dice_imp("die_throw", false, 4))).is_empty()
	assert_str(String(EnemyAnimVariants.dice_imp("", false, 4))).is_empty()


func test_dice_imp_out_of_range_face_asks_for_nothing() -> void:
	assert_str(String(EnemyAnimVariants.dice_imp("die_throw", true, 0))).is_empty()
	assert_str(String(EnemyAnimVariants.dice_imp("die_throw", true, 7))).is_empty()


func test_dice_imp_blink_wins_in_tell_and_release() -> void:
	assert_str(String(EnemyAnimVariants.dice_imp("blink", true, 3))).is_equal("blink")
	assert_str(String(EnemyAnimVariants.dice_imp("blink", false, 3))).is_equal("blink")


func test_resolve_plays_the_named_strip_when_the_sheet_has_it() -> void:
	var sf: SpriteFrames = _frames(["idle", "windup", "windup_f3"])
	assert_str(String(EnemyAnimVariants.resolve(&"windup", &"f3", sf))).is_equal("windup_f3")


func test_resolve_falls_back_to_the_plain_animation() -> void:
	var sf: SpriteFrames = _frames(["idle", "windup", "attack"])
	assert_str(String(EnemyAnimVariants.resolve(&"attack", &"f3", sf))).is_equal("attack")
	assert_str(String(EnemyAnimVariants.resolve(&"windup", &"", sf))).is_equal("windup")


func test_resolve_falls_back_to_idle_when_the_animation_is_missing() -> void:
	var sf: SpriteFrames = _frames(["idle"])
	assert_str(String(EnemyAnimVariants.resolve(&"hurt", &"broken", sf))).is_equal("idle")


func test_resolve_without_a_sheet_keeps_the_animation_name() -> void:
	assert_str(String(EnemyAnimVariants.resolve(&"windup", &"up", null))).is_equal("windup")


func test_for_brain_reads_the_card_knights_guard() -> void:
	var e: Dictionary = EnemyFixtures.grunt({"id": "card_knight", "ai": "card_knight", "act": 3,
		"params": {"move": "walker", "guard": true, "turn_up_s": 1.0}})
	var brain: StandardBrain = BrainRegistry.create(EnemyFixtures.def_of(e, 3), EnemyFixtures.tune(), EnemyFixtures.rng())
	assert_str(String(EnemyAnimVariants.for_brain(brain))).is_empty()
	(brain as CardKnightBrain).guard_up = true
	assert_str(String(EnemyAnimVariants.for_brain(brain))).is_equal("up")
	brain.state = EnemyBrain.State.STAGGER
	assert_str(String(EnemyAnimVariants.for_brain(brain))).is_equal("broken")


func test_for_brain_reads_the_dice_imps_face_and_blink() -> void:
	var e: Dictionary = EnemyFixtures.grunt({"id": "dice_imp", "ai": "dice_imp", "act": 3})
	var brain: StandardBrain = BrainRegistry.create(EnemyFixtures.def_of(e, 3), EnemyFixtures.tune(), EnemyFixtures.rng())
	brain.die_face = 5
	assert_str(String(EnemyAnimVariants.for_brain(brain))).is_empty()
	brain.state = EnemyBrain.State.WINDUP
	assert_str(String(EnemyAnimVariants.for_brain(brain))).is_equal("f5")


func test_for_brain_of_a_plain_enemy_asks_for_nothing() -> void:
	var brain: StandardBrain = BrainRegistry.create(EnemyFixtures.def_of(EnemyFixtures.grunt({}), 1), EnemyFixtures.tune(), EnemyFixtures.rng())
	assert_str(String(EnemyAnimVariants.for_brain(brain))).is_empty()
