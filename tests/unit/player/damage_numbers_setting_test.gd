extends GdUnitTestSuite
## PlayerBody.read_damage_numbers: the Damage numbers setting is read again
## whenever settings change, so the pause menu toggle applies in this room.

var _numbers_on: bool = false


func _lookup(key: String, fallback: Variant) -> Variant:
	return _numbers_on if key == "damage_numbers" else fallback


func test_toggling_the_setting_is_picked_up_at_once() -> void:
	# Arrange
	var body: PlayerBody = auto_free(PlayerBody.new())
	body.settings_lookup = _lookup
	body.read_damage_numbers()
	assert_bool(body.show_damage_numbers).is_false()
	# Act: the player turns numbers on in the pause menu.
	_numbers_on = true
	body.read_damage_numbers()
	# Assert
	assert_bool(body.show_damage_numbers).is_true()
	_numbers_on = false
	body.read_damage_numbers()
	assert_bool(body.show_damage_numbers).is_false()
