extends GdUnitTestSuite
## TalkCounts: opening a conversation counts talks.<patron> and Pip's
## pip_talks, so Pip's ally beat (data/dialogue/pip.json pip_ally, needs
## pip_talks >= 8 and a hand won) can fire. Reads the shipped data on purpose.

static var _shared_db: GameDb = null

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore


static func _load_db() -> GameDb:
	if _shared_db == null:
		var registry := EffectRegistry.new()
		Composition.register_effects(registry)
		_shared_db = GameDb.new(SchemaTable.new(), registry)
		_shared_db.load_from_dir("res://data")
	return _shared_db


func before_test() -> void:
	_db = _load_db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)


func _pip_ally_eligible() -> bool:
	var derived := DerivedFlags.new(_profile, _db)
	for head: String in DerivedFlags.HEADS:
		derived.set_provider(head, func(_k: String) -> Variant: return null)
	_flags.set_derived(derived)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var sel := LineSelector.new(_db, _flags, _profile.dialogue_history, rng)
	for line: Dictionary in sel.eligible("pip"):
		if str(line.get("id", "")) == "pip_ally":
			return true
	return false


func test_a_talk_counts_for_that_patron_only() -> void:
	# Act
	var n: int = TalkCounts.record(_flags, "mara")
	TalkCounts.record(_flags, "mara")
	# Assert
	assert_int(n).is_equal(1)
	assert_int(_flags.get_int("talks.mara")).is_equal(2)
	assert_int(_flags.get_int("talks.pip")).is_equal(0)
	assert_int(_flags.get_int("pip_talks")).is_equal(0)


func test_talking_to_pip_raises_pip_talks_too() -> void:
	for i: int in 3:
		TalkCounts.record(_flags, "pip")
	assert_int(_flags.get_int("talks.pip")).is_equal(3)
	assert_int(_flags.get_int("pip_talks")).is_equal(3)


func test_nothing_is_counted_without_a_patron_or_flags() -> void:
	assert_int(TalkCounts.record(_flags, "")).is_equal(0)
	assert_int(TalkCounts.record(null, "pip")).is_equal(0)
	assert_int(_flags.get_int("pip_talks")).is_equal(0)


func test_pips_ally_beat_becomes_eligible_after_eight_talks_and_a_won_hand() -> void:
	# Arrange: a hand won, seven talks so far.
	_flags.set_value("hands_won", 1)
	for i: int in 7:
		TalkCounts.record(_flags, "pip")
	assert_bool(_pip_ally_eligible()).is_false()
	# Act: the eighth conversation.
	TalkCounts.record(_flags, "pip")
	# Assert
	assert_bool(_pip_ally_eligible()).is_true()
