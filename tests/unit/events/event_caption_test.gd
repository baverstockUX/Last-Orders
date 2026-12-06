extends GdUnitTestSuite
## EventCaption: the short caption under the plate (critics round 1: it
## wrapped a lone "reroll)" and said "No roll" while a check was open), its
## two-line split, the stat icon it names and the low-HP warning.

const CHARM := {"available": true, "has_check": true, "stat": &"charm", "dc": 12, "dc_name": "Medium",
	"parts": [{"value": 2, "label": "Charm"}, {"value": 0, "label": "Relics"}],
	"chance": 0.55, "chance_luck": 0.8, "advantage": 0}
const CERTAIN := {"available": true, "has_check": false}
const LOCKED := {"available": false, "has_check": true, "stat": &"might", "reason": "Needs 15 gold"}


func _view(over: Dictionary) -> Dictionary:
	var v: Dictionary = CHARM.duplicate(true)
	v.merge(over, true)
	return v


func test_check_caption_is_one_short_line() -> void:
	assert_str(EventCaption.text(CHARM)).is_equal("+2 Charm · DC 12 Medium · 55%, 80% with Luck")


func test_caption_splits_into_check_and_odds() -> void:
	var l: PackedStringArray = EventCaption.lines(CHARM)
	assert_str(l[0]).is_equal("+2 Charm · DC 12 Medium")
	assert_str(l[1]).is_equal("55%, 80% with Luck")


func test_no_luck_drops_the_luck_odds() -> void:
	assert_str(EventCaption.lines(_view({"chance_luck": 0.55}))[1]).is_equal("55%")


func test_zero_parts_still_name_the_stat() -> void:
	var v: Dictionary = _view({"parts": [{"value": 0, "label": "Wits"}], "stat": &"wits"})
	assert_str(EventCaption.lines(v)[0]).is_equal("+0 Wits · DC 12 Medium")


func test_several_parts_are_joined() -> void:
	var v: Dictionary = _view({"parts": [{"value": 2, "label": "Charm"}, {"value": 1, "label": "Ring"}]})
	assert_str(EventCaption.lines(v)[0]).is_equal("+2 Charm, +1 Ring · DC 12 Medium")


func test_advantage_and_disadvantage_follow_the_odds() -> void:
	assert_str(EventCaption.lines(_view({"advantage": 1}))[1]).ends_with(" · Advantage")
	assert_str(EventCaption.lines(_view({"advantage": -1}))[1]).ends_with(" · Disadvantage")


func test_no_roll_reads_certain_on_one_line() -> void:
	var l: PackedStringArray = EventCaption.lines(CERTAIN)
	assert_str(l[0]).is_equal(EventCaption.CERTAIN)
	assert_str(l[1]).is_empty()
	assert_str(EventCaption.text(CERTAIN)).is_equal(EventCaption.CERTAIN)


func test_unavailable_choice_shows_its_reason() -> void:
	assert_str(EventCaption.text(LOCKED)).is_equal("Needs 15 gold")


func test_stat_is_named_only_for_an_open_check() -> void:
	assert_str(String(EventCaption.stat(CHARM))).is_equal("charm")
	assert_str(String(EventCaption.stat(CERTAIN))).is_empty()
	assert_str(String(EventCaption.stat(LOCKED))).is_empty()


func test_every_check_stat_has_an_icon() -> void:
	for stat: StringName in [&"might", &"finesse", &"wits", &"charm"]:
		assert_object(StatIcons.texture(EventCaption.stat(_view({"stat": stat})))).is_not_null()


func test_low_hp_warning_follows_the_view() -> void:
	assert_bool(EventCaption.warns(_view({"warn_low_hp": true}))).is_true()
	assert_bool(EventCaption.warns(CHARM)).is_false()
