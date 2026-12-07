extends GdUnitTestSuite
## SettingsModel's Assist tab (gentle-nights.md rule 1): data-driven options,
## stepping and Cancel.


func before_test() -> void:
	SettingsModel.use_assist_config(AssistFixture.cfg())


func after_test() -> void:
	SettingsModel.use_assist_config({})


func test_assist_tab_lists_every_option_in_order() -> void:
	assert_bool(SettingsModel.TABS.has(&"assist")).is_true()
	var keys: PackedStringArray = SettingsModel.keys_in_tab(&"assist", false, false, false)
	assert_array(Array(keys)).is_equal(Array(Assist.KEYS))


func test_damage_steps_through_the_data_options() -> void:
	var m := SettingsModel.new(Assist.neutral(AssistFixture.cfg()))
	assert_str(m.display(Assist.KEY_DAMAGE)).is_equal("100%")
	m.step(Assist.KEY_DAMAGE, 1)
	assert_int(int(m.value(Assist.KEY_DAMAGE))).is_equal(80)
	m.step(Assist.KEY_DAMAGE, -1)
	m.step(Assist.KEY_DAMAGE, -1)
	assert_int(int(m.value(Assist.KEY_DAMAGE))).is_equal(40)


func test_options_come_from_the_config() -> void:
	var cfg: Dictionary = AssistFixture.cfg()
	(cfg["options"] as Dictionary)["assist_tell_pct"] = [[100, "Normal"], [200, "Double"]]
	SettingsModel.use_assist_config(cfg)
	var m := SettingsModel.new({})
	m.step(Assist.KEY_TELL, 1)
	assert_str(m.display(Assist.KEY_TELL)).is_equal("Double")


func test_junk_saved_value_falls_back_to_neutral() -> void:
	var m := SettingsModel.new({Assist.KEY_LUCK: 7, Assist.KEY_STEADYING: "yes"})
	assert_int(int(m.value(Assist.KEY_LUCK))).is_equal(0)
	assert_bool(m.value(Assist.KEY_STEADYING)).is_false()


func test_cancel_reverts_the_assist_tab_only() -> void:
	var m := SettingsModel.new({"volume_music": 70})
	m.step(Assist.KEY_TELL, 1)
	m.step("volume_music", -1)
	var reverted: PackedStringArray = m.revert(&"assist")
	assert_array(Array(reverted)).contains([Assist.KEY_TELL])
	assert_int(int(m.value(Assist.KEY_TELL))).is_equal(100)
	assert_int(int(m.value("volume_music"))).is_equal(65)


func test_existing_tabs_are_unchanged() -> void:
	assert_bool(SettingsModel.keys_in_tab(&"display", true, false).has("reduce_motion")).is_true()
	assert_bool(SettingsModel.keys_in_tab(&"gameplay", true, false).has(Assist.KEY_DAMAGE)).is_false()
