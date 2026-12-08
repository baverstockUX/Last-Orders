extends GdUnitTestSuite
## NameTags over real patron views (owner playtest 2026-12-06, "Put names
## above the NPCs"): each tag sits on its figure's real top, follows a patrol
## and a turn, ignores the idle bob, stands the fresh-line candle over the
## name, gives way to its patron's prompt and to conversations, and Tobin's
## tag reads his seated lute art rather than the old standing box. The names
## are the stations' own (the same text as the prompts).

const FLOOR_Y: float = 304.0
const DELTA: float = 1.0 / 60.0


func _patron(id: String, x: float, bob: float = 1.5) -> PatronView:
	var p: PatronView = LutePlayer.new() if id == "tobin" else PatronView.new()
	p.patron_id = id
	p.bob_px = bob
	p.position = Vector2(x, FLOOR_Y)
	add_child(p)
	return auto_free(p) as PatronView


func _tags(cfg: Dictionary = {}) -> NameTags:
	var t := NameTags.new()
	t.cfg = NameTagLayout.config(cfg)
	add_child(t)
	return auto_free(t) as NameTags


## Runs the tags for [param seconds] with the Newcomer at [param hero_x].
func _run(t: NameTags, seconds: float, hero_x: float, walking: bool = true, prompts: Dictionary = {}) -> void:
	for i: int in roundi(seconds / DELTA):
		t.layout()
		t.fade(DELTA, hero_x, walking, prompts)


# == names come from the stations ==

func test_every_patron_station_names_its_patron_and_its_prompt_reads_the_name() -> void:
	for id: String in ["mara", "tobin", "hal", "brenna", "pip", "ysolde"]:
		var st: Dictionary = TavernView.STATIONS.filter(func(s: Dictionary) -> bool: return s["id"] == id)[0]
		var patron_name: String = TavernView.station_name(id)
		assert_str(patron_name).is_not_empty()
		assert_str(TavernView.station_verb(st)).is_equal(TavernView.TALK_VERB % patron_name)


func test_stations_that_are_not_people_have_no_name_and_keep_their_verb() -> void:
	for st: Dictionary in TavernView.STATIONS:
		if str(st["id"]) in ["front_door", "tale_board", "cellar"]:
			assert_str(TavernView.station_name(str(st["id"]))).is_empty()
			assert_str(TavernView.station_verb(st)).is_equal(str(st["verb"]))
	assert_str(TavernView.station_name("ghost")).is_empty()


func test_an_empty_name_adds_no_tag() -> void:
	var t: NameTags = _tags()
	t.add_tag("ghost_676", _patron("ghost", 676.0), "")
	assert_int(t.ids().size()).is_equal(0)
	assert_float(t.stack_top("ghost_676")).is_equal(INF)


# == placement ==

func test_tag_sits_centred_on_the_figures_real_top() -> void:
	var p: PatronView = _patron("mara", 250.0)
	var t: NameTags = _tags({"gap_px": 1})
	t.add_tag("mara", p, "Mara")
	t.layout()
	var r: Rect2 = t.label_rect("mara")
	var body: Rect2 = p.body_rect()
	assert_float(r.end.y).is_equal(body.position.y - NameTagLayout.clearance(t.cfg, p.bob_reach()))
	assert_float(absf(r.get_center().x - body.get_center().x)).is_less_equal(0.5)
	assert_that(r.position).is_equal(r.position.round())
	assert_str(t.text("mara")).is_equal("Mara")


func test_tag_holds_still_through_the_idle_bob() -> void:
	var p: PatronView = _patron("mara", 250.0, 1.5)
	var t: NameTags = _tags()
	t.add_tag("mara", p, "Mara")
	t.layout()
	var first: Rect2 = t.label_rect("mara")
	for i: int in 90:
		p._process(DELTA)
		t.layout()
		assert_that(t.label_rect("mara")).is_equal(first)


func test_tag_follows_a_patrol_and_a_turn() -> void:
	var p: PatronView = _patron("pip", 820.0)
	var t: NameTags = _tags()
	t.add_tag("pip", p, "Pip")
	t.layout()
	var before: Rect2 = t.label_rect("pip")
	p.position.x += 37.4
	t.layout()
	assert_float(t.label_rect("pip").position.x - before.position.x).is_between(37.0, 38.0)
	# Turned to face left: the tag re-centres over the mirrored figure.
	p.face_x(p.position.x - 100.0)
	t.layout()
	assert_float(absf(t.label_rect("pip").get_center().x - p.body_rect().get_center().x)).is_less_equal(0.5)


# Screens round 5 changed this rule on purpose: the candle stood over the
# name, a flame over a plate; it now stands beside the plate, on its left.
func test_candle_stands_beside_the_plate_never_over_it() -> void:
	var p: PatronView = _patron("brenna", 512.0)
	var t: NameTags = _tags({"candle_gap_px": 2})
	t.add_tag("brenna", p, "Brenna")
	t.layout()
	var plate: Rect2 = t.plate_rect("brenna")
	var candle: Vector2 = p.position + p.marker_position()
	assert_float(candle.x + PatronView.CANDLE_GLOW_R).is_less_equal(plate.position.x - 2.0)
	assert_float(candle.y).is_between(plate.position.y, plate.end.y)
	assert_float(t.stack_top("brenna")).is_equal(minf(plate.position.y, candle.y - PatronView.CANDLE_UP_PX))
	assert_bool(t.candle_rect("brenna").intersects(plate)).is_false()


func test_tobins_tag_sits_on_his_seated_lute_art() -> void:
	var p: PatronView = _patron("tobin", 336.0)
	var lute := p as LutePlayer
	if lute._art == null:
		return
	var art: Rect2 = PatronView.art_box(SpriteLibrary.spec(LutePlayer.ART_ID), lute._art.sprite_frames)
	assert_float(p.body_rect().position.y).is_equal(FLOOR_Y + art.position.y)
	assert_float(p.body_rect().size.y).is_less(float(LutePlayer.FIG_H))
	assert_float(p.body_rect().end.y).is_equal(FLOOR_Y)


func test_ysoldes_dais_lifts_her_tag_four_rows() -> void:
	var on_floor: PatronView = _patron("ysolde", 1026.0)
	var on_dais: PatronView = _patron("ysolde", 1126.0)
	on_dais.position.y = FLOOR_Y - 4.0
	var t: NameTags = _tags()
	t.add_tag("a", on_floor, "Ysolde")
	t.add_tag("b", on_dais, "Ysolde")
	t.layout()
	assert_float(t.label_rect("a").position.y - t.label_rect("b").position.y).is_equal(4.0)


func test_tags_of_neighbours_never_overlap_at_rest() -> void:
	var t: NameTags = _tags()
	for st: Dictionary in TavernView.STATIONS:
		var id: String = st["id"]
		if TavernView.station_name(id).is_empty():
			continue
		var p: PatronView = _patron(id, float(st["x"]))
		if id == "ysolde":
			p.position.y = FLOOR_Y - 4.0
		t.add_tag(id, p, TavernView.station_name(id))
	t.layout()
	var ids: PackedStringArray = t.ids()
	for i: int in ids.size():
		for j: int in range(i + 1, ids.size()):
			var a: Rect2 = t.label_rect(ids[i]).grow_individual(1, 0, 1, 0)
			assert_bool(a.intersects(t.label_rect(ids[j]))).override_failure_message("%s and %s overlap" % [ids[i], ids[j]]).is_false()


# == opacity ==

func test_tag_is_full_beside_its_patron_and_modest_across_the_room() -> void:
	var p: PatronView = _patron("mara", 250.0)
	var t: NameTags = _tags({"near_px": 72, "far_px": 224, "far_alpha": 0.55, "fade_per_s": 8})
	t.add_tag("mara", p, "Mara")
	_run(t, 0.5, 260.0)
	assert_float(t.alpha("mara")).is_equal(1.0)
	_run(t, 0.5, 900.0)
	assert_float(t.alpha("mara")).is_equal_approx(0.55, 0.001)


func test_tag_gives_way_to_its_prompt_and_comes_back() -> void:
	var p: PatronView = _patron("mara", 250.0)
	var t: NameTags = _tags({"fade_per_s": 8})
	t.add_tag("mara", p, "Mara")
	_run(t, 0.5, 230.0)
	_run(t, 0.5, 230.0, true, {"mara": true})
	assert_float(t.alpha("mara")).is_equal(0.0)
	assert_bool(t.is_showing("mara")).is_false()
	_run(t, 0.5, 230.0, true, {"mara": false})
	assert_float(t.alpha("mara")).is_equal(1.0)


func test_a_neighbours_prompt_leaves_the_tag_alone() -> void:
	var p: PatronView = _patron("brenna", 512.0)
	var t: NameTags = _tags()
	t.add_tag("brenna", p, "Brenna")
	_run(t, 0.5, 470.0, true, {"hal": true})
	assert_float(t.alpha("brenna")).is_greater(0.5)


func test_tags_hide_in_conversation_and_for_a_hidden_patron() -> void:
	var mara: PatronView = _patron("mara", 250.0)
	var hal: PatronView = _patron("hal", 462.0)
	hal.visible = false
	var t: NameTags = _tags()
	t.add_tag("mara", mara, "Mara")
	t.add_tag("hal", hal, "Hal")
	_run(t, 0.5, 400.0)
	assert_float(t.alpha("mara")).is_greater(0.5)
	assert_float(t.alpha("hal")).is_equal(0.0)
	_run(t, 0.5, 400.0, false)
	assert_float(t.alpha("mara")).is_equal(0.0)
