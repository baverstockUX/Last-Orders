extends GdUnitTestSuite
## The HUD's level row at a changed Text size (hud-and-menus.md, HUD left
## cluster): "Lv 1" and its XP figure must never overlap. A Text size change
## reaches the labels' theme a frame after settings_changed, so the row is
## laid out again when the level label's metrics change.

const HUD_SCENE: String = "res://src/ui/hud/hud.tscn"

var _pct_before: Variant


func before_test() -> void:
	_pct_before = Profile.data.settings.get("text_scale_pct", null)


func after_test() -> void:
	if _pct_before == null:
		Profile.data.settings.erase("text_scale_pct")
	else:
		Profile.data.set_setting("text_scale_pct", _pct_before)
	_apply_text_size()


func _apply_text_size() -> void:
	AccessibilityApplier.new(load(UiShell.THEME_PATH) as Theme).apply(Profile.data.effective_settings())
	Bus.settings_changed.emit(&"text_scale_pct")


# The level label's real text width in the font size it has now.
func _lv_width(hud: Node) -> float:
	var l: Label = hud.get("_lv_label")
	var font: Font = l.get_theme_font(&"font")
	return font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size(&"font_size")).x


func _assert_clear(hud: Node) -> void:
	var lv: Label = hud.get("_lv_label")
	var xp: Label = hud.get("_xp_label")
	assert_float(xp.position.x).override_failure_message("XP at %s overlaps level label ending at %s" % [xp.position.x, lv.position.x + _lv_width(hud)]) \
		.is_greater_equal(lv.position.x + _lv_width(hud))


func test_level_row_relays_out_when_text_size_changes_live() -> void:
	var hud: Node = auto_free((load(HUD_SCENE) as PackedScene).instantiate())
	add_child(hud)
	await get_tree().process_frame
	await get_tree().process_frame
	_assert_clear(hud)
	Profile.data.set_setting("text_scale_pct", 150)
	_apply_text_size()
	for i: int in 4:
		await get_tree().process_frame
	_assert_clear(hud)
	Profile.data.set_setting("text_scale_pct", 100)
	_apply_text_size()
	for i: int in 4:
		await get_tree().process_frame
	_assert_clear(hud)
