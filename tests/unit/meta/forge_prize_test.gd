extends GdUnitTestSuite
## The House's Marker (data/forge.json house_marker): a House Stakes prize
## in Brenna's forge, hidden until the board opens, locked until a night is
## won at 12 stake points (stakes_best_won), then bought like any upgrade
## and adding 30 gold at every night's start. Reads the shipped data.

const ID: String = "house_marker"

var _db: GameDb
var _profile: ProfileData
var _flags: FlagStore
var _forge: Forge


func before_test() -> void:
	_db = VeteranTestData.db()
	_profile = ProfileData.new()
	_flags = FlagStore.new(_profile, _db)
	var reg := EffectRegistry.new()
	Composition.register_effects(reg)
	_forge = Forge.new(_db, _profile, _flags, reg)


func test_hidden_until_the_board_opens() -> void:
	assert_str(String(_forge.state(ID))).is_equal(String(Forge.HIDDEN))
	_flags.set_value("veteran_open", true)
	assert_str(String(_forge.state(ID))).is_equal(String(Forge.LOCKED))


func test_locked_below_twelve_points_and_says_why() -> void:
	_flags.set_value("veteran_open", true)
	_flags.set_value("stakes_best_won", 11)
	assert_str(String(_forge.state(ID))).is_equal(String(Forge.LOCKED))
	assert_str(_forge.locked_reason(ID)).is_equal("Win a night at 12 stake points")


func test_a_win_at_twelve_points_makes_it_available() -> void:
	_flags.set_value("veteran_open", true)
	_flags.set_value("stakes_best_won", 12)
	_profile.add_embers(200)
	assert_str(String(_forge.state(ID))).is_equal(String(Forge.AVAILABLE))
	assert_bool(_forge.buy(ID)).is_true()
	assert_str(String(_forge.state(ID))).is_equal(String(Forge.PURCHASED))


func test_owned_marker_adds_thirty_gold_at_night_start() -> void:
	# Arrange
	_flags.set_value("veteran_open", true)
	_flags.set_value("stakes_best_won", 12)
	_profile.add_embers(200)
	_forge.buy(ID)
	var run := RunData.new()
	run.gold = 10
	# Act: what MetaRunStart.apply_extras applies for the forge.
	var reg := EffectRegistry.new()
	Composition.register_effects(reg)
	var ctx := EffectContext.new(_db, null)
	ctx.run = run
	ctx.profile = _profile
	reg.apply_all(_forge.run_effects(), ctx)
	# Assert
	assert_int(run.gold).is_equal(40)


func test_marker_is_a_prize_so_renovations_do_not_wait_for_it() -> void:
	# The renovation threshold counts only the "forge" category.
	assert_str(str(_forge.item(ID).get("category", ""))).is_equal(Forge.PRIZE)
