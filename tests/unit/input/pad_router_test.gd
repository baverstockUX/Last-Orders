extends GdUnitTestSuite
## PadRouter: the unknown-layout warning (owner report 2026-12-08: a
## friend's Xbox pad had buttons that did not map).


func test_browser_warns_about_a_pad_without_a_layout() -> void:
	assert_bool(PadRouter.warn_unknown_layout(true, false)).is_true()


func test_browser_is_quiet_for_a_pad_with_a_layout() -> void:
	# Chrome, Edge and Safari report Xbox pads with the standard layout.
	assert_bool(PadRouter.warn_unknown_layout(true, true)).is_false()


func test_desktop_never_warns() -> void:
	# SDL maps desktop pads itself.
	assert_bool(PadRouter.warn_unknown_layout(false, false)).is_false()
	assert_bool(PadRouter.warn_unknown_layout(false, true)).is_false()
