extends GdUnitTestSuite
## LedgerHooks (design/gdd/ledger.md, Recording): the Ledger key of an enemy
## body, and that nothing is written outside a live run.

class FakeDef:
	extends RefCounted
	var form_id: String = ""


class FakeBody:
	extends RefCounted
	var enemy_id: String = ""
	var is_boss: bool = false
	var def: FakeDef = null


func test_foe_key_is_the_enemy_id() -> void:
	var body := FakeBody.new()
	body.enemy_id = "cellar_grunt"
	assert_str(LedgerHooks.foe_key(body)).is_equal("cellar_grunt")
	body.def = FakeDef.new()
	assert_str(LedgerHooks.foe_key(body)).is_equal("cellar_grunt")


func test_foe_key_is_the_form_id_for_a_veteran_form() -> void:
	var body := FakeBody.new()
	body.enemy_id = "cellar_warden"
	body.def = FakeDef.new()
	body.def.form_id = "iron_warden"
	assert_str(LedgerHooks.foe_key(body)).is_equal("iron_warden")


func test_foe_key_of_nothing_is_empty() -> void:
	assert_str(LedgerHooks.foe_key(null)).is_equal("")
	assert_str(LedgerHooks.foe_key(RefCounted.new())).is_equal("")


func test_hooks_write_nothing_when_no_run_is_live() -> void:
	var was: RunData = RunState.data
	RunState.data = RunData.new()
	var before: String = JSON.stringify(Profile.data.ledger)
	var body := FakeBody.new()
	body.enemy_id = "cellar_grunt"
	LedgerHooks.foe_met(body)
	LedgerHooks.foe_felled(body)
	assert_str(JSON.stringify(Profile.data.ledger)).is_equal(before)
	RunState.data = was
