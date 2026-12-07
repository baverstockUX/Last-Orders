extends GdUnitTestSuite
## AutoplayBot.describe_source: how a hit is attributed in batch telemetry.


func _hit(tags: Array[StringName], element: StringName = &"physical", attacker: String = "") -> HitInfo:
	var info := HitInfo.new()
	info.team = &"enemy"
	info.damage = 5
	info.tags = tags
	info.element = element
	info.attacker_id = attacker
	return info


func test_sourceless_hit_keeps_attacker_id() -> void:
	var out: Array[String] = AutoplayBot.describe_source(_hit([], &"physical", "cellar_grunt"))
	assert_str(out[0]).is_equal("cellar_grunt")
	assert_str(out[1]).is_equal("")


func test_sourceless_hazard_names_its_element() -> void:
	var out: Array[String] = AutoplayBot.describe_source(_hit([&"hazard"], &"fire"))
	assert_str(out[1]).is_equal("hazard_fire")


func test_poison_tick_source_is_named_by_element() -> void:
	var src: Node2D = auto_free(Node2D.new())
	var info := _hit([&"dot", &"poison"], &"poison")
	info.source = src
	assert_str(AutoplayBot.describe_source(info)[1]).is_equal("poison_tick")
