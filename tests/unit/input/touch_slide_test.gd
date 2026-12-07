extends GdUnitTestSuite
## A thumb sliding over the touch pad (input-and-controls.md rule 4): it moves
## between the arrows, but never slides onto the down arrow, which drops
## through a one-way platform and so takes its own touch
## (player-controller.md R6). The shipped controls.json slide list is the two
## arrows; the optional slide_into list lets down be left but never entered.

## controls.json touch.slide_actions as shipped (slide_into defaults to it).
const SHIPPED: PackedStringArray = ["move_left", "move_right"]
const WITH_DOWN: PackedStringArray = ["move_left", "move_right", "move_down"]


func test_thumb_slides_between_the_arrows() -> void:
	assert_str(TouchControls.drag_target("move_left", "move_right", SHIPPED, SHIPPED)).is_equal("move_right")
	assert_str(TouchControls.drag_target("move_right", "move_left", SHIPPED, SHIPPED)).is_equal("move_left")


func test_thumb_drifting_up_off_an_arrow_onto_down_lets_go_and_does_not_press_down() -> void:
	assert_str(TouchControls.drag_target("move_left", "move_down", SHIPPED, SHIPPED)).is_equal("")
	assert_str(TouchControls.drag_target("move_right", "move_down", SHIPPED, SHIPPED)).is_equal("")


func test_thumb_from_empty_space_slides_onto_an_arrow_but_not_onto_down() -> void:
	assert_str(TouchControls.drag_target("", "move_left", SHIPPED, SHIPPED)).is_equal("move_left")
	assert_str(TouchControls.drag_target("", "move_down", SHIPPED, SHIPPED)).is_equal("")


func test_thumb_on_down_keeps_it_while_it_stays_and_lets_go_when_it_leaves() -> void:
	assert_str(TouchControls.drag_target("move_down", "move_down", SHIPPED, SHIPPED)).is_equal("move_down")
	assert_str(TouchControls.drag_target("move_down", "move_left", SHIPPED, SHIPPED)).is_equal("")
	assert_str(TouchControls.drag_target("move_down", "", SHIPPED, SHIPPED)).is_equal("")


func test_other_buttons_never_follow_a_slide() -> void:
	assert_str(TouchControls.drag_target("jump", "attack", SHIPPED, SHIPPED)).is_equal("")
	assert_str(TouchControls.drag_target("jump", "jump", SHIPPED, SHIPPED)).is_equal("jump")
	assert_str(TouchControls.drag_target("move_left", "jump", SHIPPED, SHIPPED)).is_equal("")
	assert_str(TouchControls.drag_target("move_left", "", SHIPPED, SHIPPED)).is_equal("")


func test_slide_into_list_lets_a_thumb_leave_down_for_an_arrow_but_never_enter_it() -> void:
	assert_str(TouchControls.drag_target("move_down", "move_left", WITH_DOWN, SHIPPED)).is_equal("move_left")
	assert_str(TouchControls.drag_target("move_left", "move_down", WITH_DOWN, SHIPPED)).is_equal("")
	assert_str(TouchControls.drag_target("move_down", "move_down", WITH_DOWN, SHIPPED)).is_equal("move_down")

