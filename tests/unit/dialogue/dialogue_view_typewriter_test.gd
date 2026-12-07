# A loading hitch (one very long frame) must not reveal a whole line at once:
# the typewriter counts at most DialogueView.MAX_REVEAL_STEP_S per frame.
extends GdUnitTestSuite

const LINE_TEXT: String = "Sit, you're dripping on my floor. First one's on the house. So's the last one, as it happens."

var _view: DialogueView


func before_test() -> void:
	_view = auto_free(DialogueView.new())
	add_child(_view)
	await get_tree().process_frame
	_view.show_line({"speaker": "mara", "name": "Mara", "text": LINE_TEXT})


func after_test() -> void:
	if is_instance_valid(_view):
		_view.queue_free()


func test_a_long_frame_does_not_finish_the_line() -> void:
	_view._process(5.0)
	assert_bool(_view.is_typing()).is_true()


func test_ordinary_frames_still_finish_the_line() -> void:
	for i: int in 400:
		if not _view.is_typing():
			break
		_view._process(1.0 / 60.0)
	assert_bool(_view.is_typing()).is_false()
