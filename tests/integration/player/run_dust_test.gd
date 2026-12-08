extends GdUnitTestSuite
## Run dust (polish plan item 6.5): the real Newcomer scene's step tick lays
## one painted step-dust sheet behind the heel per footfall, facing the way
## it runs, and none when balance.combat.fx.painted.run_dust is off, in the
## code style, or when it is not running.
##
## Boots the real data, as the other player integration tests do.

const PLAYER_SCENE: String = "res://src/gameplay/player/player.tscn"
## A run speed and a tick long enough to cover one whole stride.
const RUN_SPEED: float = 200.0

var _player: PlayerBody
var _cues: Array[StringName] = []


func before() -> void:
	if not GameData.db.balance_sections().has("player"):
		Composition.register_effects(GameData.effects)
		GameData.load_all()
	SceneRouter.input_service.apply_controls(GameData.db.controls())


func before_test() -> void:
	_cues.clear()
	_player = (load(PLAYER_SCENE) as PackedScene).instantiate() as PlayerBody
	_player.sfx = func(cue: StringName) -> void: _cues.append(cue)
	add_child(_player)
	var streams := RngStreams.new()
	streams.begin_run(1)
	_player.setup(RunData.new(), GameData.db, streams, {})
	_player.set_physics_process(false)
	_player.fx.set_process(false)
	_player.fx.cfg = _player.fx.cfg.duplicate(true)
	_player.fx.cfg["style"] = "painted"
	_player.fx._fx.clear()


func after_test() -> void:
	_player.queue_free()
	await get_tree().process_frame


func _stride(facing: int) -> void:
	_player.motor.state = PlayerMotor.State.RUN
	_player.motor.facing = facing
	_player.velocity = Vector2(RUN_SPEED * facing, 0.0)
	_player._step_left = 1.0
	_player._tick_steps(0.1)


func _sheets() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in _player.fx._fx:
		if int(e["k"]) == CombatFx.KIND_SHEET:
			out.append(e)
	return out


func test_a_running_footfall_lays_one_step_dust_facing_the_run() -> void:
	_stride(1)
	assert_int(_sheets().size()).is_equal(1)
	assert_bool(bool(_sheets()[0]["flip"])).is_false()
	assert_that(_sheets()[0]["p"]).is_equal(_player.global_position)
	_stride(-1)
	assert_int(_sheets().size()).is_equal(2)
	assert_bool(bool(_sheets()[1]["flip"])).is_true()
	assert_int(_cues.count(&"player_step")).is_equal(2)


func test_no_dust_when_the_switch_is_off_or_the_style_is_code() -> void:
	_player.fx.cfg["painted"]["run_dust"] = false
	_stride(1)
	assert_int(_player.fx.count()).is_equal(0)
	_player.fx.cfg["painted"]["run_dust"] = true
	_player.fx.cfg["style"] = "code"
	_stride(1)
	assert_int(_player.fx.count()).is_equal(0)
	assert_int(_cues.count(&"player_step")).is_equal(2)


func test_no_dust_between_footfalls_or_when_not_running() -> void:
	_player.motor.state = PlayerMotor.State.RUN
	_player.velocity = Vector2(RUN_SPEED, 0.0)
	_player._step_left = 90.0
	_player._tick_steps(0.1)
	assert_int(_player.fx.count()).is_equal(0)
	_player.motor.state = PlayerMotor.State.IDLE
	_player._step_left = 1.0
	_player._tick_steps(0.1)
	assert_int(_player.fx.count()).is_equal(0)
