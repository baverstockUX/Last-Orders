extends GdUnitTestSuite
## Drop-through in a real built room (player-controller.md R6, acceptance 9
## and 14): the real Newcomer scene on RoomBuilder's one-way planks and solid
## stone, driven through the real move_down and jump actions. Pressing down on
## a plank drops to the floor below; on stone, and on a plank's end where it
## meets stone, nothing gives way.
##
## Boots the real data and input actions, as the how-to-play and tavern
## integration tests do (the player scene reads every balance section).

## Row 5: a plank (columns 6 to 11) meeting a stone ledge (columns 12 to 17)
## at the same height; the floor is row 11.
const GRID: Array = [
	"##############################",
	"#............................#",
	"#............................#",
	"#............................#",
	"#............................#",
	"#.....======######...........#",
	"#............................#",
	"#............................#",
	"#............................#",
	"#............................#",
	"#............................#",
	"##############################",
]
const TILE: float = 16.0
const PLANK_TOP_Y: float = 5 * TILE
const FLOOR_Y: float = 11 * TILE
## Stone starts at column 12.
const STONE_EDGE_X: float = 12 * TILE
const PLAYER_SCENE: String = "res://src/gameplay/player/player.tscn"
## Physics frames allowed to settle, and to fall from the plank to the floor.
const SETTLE_FRAMES: int = 12
const FALL_FRAMES: int = 45

var _root: Node2D
var _player: PlayerBody


func before() -> void:
	if not GameData.db.balance_sections().has("player"):
		Composition.register_effects(GameData.effects)
		GameData.load_all()
	SceneRouter.input_service.apply_controls(GameData.db.controls())


func before_test() -> void:
	_root = auto_free(Node2D.new())
	add_child(_root)
	var layout: RoomLayout = RoomParser.parse({"id": "drop_test", "kind": "fight", "grid": GRID})
	var ctx := HazardContext.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	ctx.cosmetic = rng
	RoomBuilder.new(RoomTileset.new("act1", "M"), {}, 1, false, ctx).build(layout, _root)


func after_test() -> void:
	Input.action_release(&"move_down")
	Input.action_release(&"jump")
	await get_tree().physics_frame


## Spawns the Newcomer with its feet at [param x], just above the surface at
## [param surface_y], and lets it settle.
func _spawn(x: float, surface_y: float) -> void:
	_player = (load(PLAYER_SCENE) as PackedScene).instantiate() as PlayerBody
	_player.position = Vector2(x, surface_y - 2.0)
	_root.add_child(_player)
	var streams := RngStreams.new()
	streams.begin_run(1)
	_player.setup(RunData.new(), GameData.db, streams, {})
	await _frames(SETTLE_FRAMES)


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().physics_frame


## Holds down for [param n] physics frames.
func _hold_down(n: int) -> void:
	Input.action_press(&"move_down")
	await _frames(n)


func test_down_on_a_plank_drops_to_the_floor_below() -> void:
	await _spawn(8 * TILE, PLANK_TOP_Y)
	assert_bool(_player.is_on_floor()).is_true()
	assert_float(_player.global_position.y).is_equal_approx(PLANK_TOP_Y, 1.0)
	await _hold_down(FALL_FRAMES)
	assert_bool(_player.is_on_floor()).is_true()
	assert_float(_player.global_position.y).is_equal_approx(FLOOR_Y, 1.0)
	# One-way collision is back once the window has passed.
	assert_bool(_player.get_collision_mask_value(PhysicsLayers.BIT_WORLD_ONEWAY)).is_true()


func test_down_on_stone_does_not_drop() -> void:
	await _spawn(15 * TILE, PLANK_TOP_Y)
	await _hold_down(FALL_FRAMES)
	assert_bool(_player.is_on_floor()).is_true()
	assert_float(_player.global_position.y).is_equal_approx(PLANK_TOP_Y, 1.0)


func test_down_on_a_plank_end_touching_stone_does_not_drop() -> void:
	# Feet over the plank, 6 px short of the stone: the slide reports only the
	# plank, but the capsule's round foot rests on the stone's corner. Without
	# the probe under the feet the drop started and sank the hero into it.
	await _spawn(STONE_EDGE_X - 6.0, PLANK_TOP_Y)
	Input.action_press(&"move_down")
	var started: bool = false
	for i: int in FALL_FRAMES:
		await get_tree().physics_frame
		started = started or not _player.get_collision_mask_value(PhysicsLayers.BIT_WORLD_ONEWAY)
	assert_bool(started).is_false()
	assert_float(_player.global_position.y).is_equal_approx(PLANK_TOP_Y, 0.5)


func test_down_well_onto_the_plank_beside_stone_drops() -> void:
	await _spawn(STONE_EDGE_X - 14.0, PLANK_TOP_Y)
	await _hold_down(FALL_FRAMES)
	assert_float(_player.global_position.y).is_equal_approx(FLOOR_Y, 1.0)


func test_down_plus_jump_on_a_plank_drops_and_on_stone_jumps() -> void:
	await _spawn(8 * TILE, PLANK_TOP_Y)
	Input.action_press(&"move_down")
	Input.action_press(&"jump")
	await _frames(FALL_FRAMES)
	assert_float(_player.global_position.y).is_equal_approx(FLOOR_Y, 1.0)
	Input.action_release(&"move_down")
	Input.action_release(&"jump")
	_player.queue_free()
	await _frames(2)
	await _spawn(15 * TILE, PLANK_TOP_Y)
	Input.action_press(&"move_down")
	Input.action_press(&"jump")
	await _frames(6)
	assert_float(_player.global_position.y).is_less(PLANK_TOP_Y - 8.0)
