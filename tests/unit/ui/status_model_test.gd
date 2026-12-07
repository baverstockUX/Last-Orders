extends GdUnitTestSuite
## StatusModel: which timed states of the hero the HUD shows, their order,
## the cap and how each pip drains. HudGlyphs: every glyph the config names
## is drawn on the 12 px grid. SpellBadge: the ready rule. Also checks the
## shipped config against the states the game has.

const UI_JSON: String = "res://data/balance/ui.json"
const CONSUMABLES_JSON: String = "res://data/consumables.json"
const SPELLS_JSON: String = "res://data/spells.json"


func _cfg() -> Dictionary:
	return {
		"order": ["ward", "mana_regen", "tipsy"],
		"max_shown": 2,
		"ending_s": 2.0,
		"states": {"ward": {"glyph": "shield", "name": "Ward"}, "tipsy": {"glyph": "tankard", "name": "Tipsy"}},
	}


func _hud_cfg() -> Dictionary:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(UI_JSON)) as Dictionary
	return (data["ui"] as Dictionary)["hud"] as Dictionary


func test_nothing_active_shows_nothing() -> void:
	var m := StatusModel.new(_cfg())
	assert_int(m.update({}).size()).is_equal(0)
	assert_int(m.update({"ward": 0.0}).size()).is_equal(0)


func test_states_show_in_config_order_whatever_order_they_arrive_in() -> void:
	var m := StatusModel.new(_cfg())
	var shown: Array[Dictionary] = m.update({"tipsy": 20.0, "ward": 5.0})
	assert_int(shown.size()).is_equal(2)
	assert_str(str(shown[0]["id"])).is_equal("ward")
	assert_str(str(shown[0]["glyph"])).is_equal("shield")
	assert_str(str(shown[0]["name"])).is_equal("Ward")
	assert_str(str(shown[1]["id"])).is_equal("tipsy")


func test_a_state_the_config_does_not_list_never_shows() -> void:
	var m := StatusModel.new(_cfg())
	assert_int(m.update({"burning": 3.0}).size()).is_equal(0)


func test_the_row_is_capped() -> void:
	var m := StatusModel.new(_cfg())
	var shown: Array[Dictionary] = m.update({"ward": 5.0, "mana_regen": 10.0, "tipsy": 20.0})
	assert_int(shown.size()).is_equal(2)
	assert_str(str(shown[1]["id"])).is_equal("mana_regen")
	# a state with no look of its own falls back to the spark and its id
	assert_str(str(shown[1]["glyph"])).is_equal("spark")
	assert_str(str(shown[1]["name"])).is_equal("Mana Regen")


func test_the_pip_drains_from_the_longest_time_seen() -> void:
	var m := StatusModel.new(_cfg())
	assert_float(float(m.update({"ward": 5.0})[0]["fraction"])).is_equal(1.0)
	assert_float(float(m.update({"ward": 2.5})[0]["fraction"])).is_equal_approx(0.5, 0.001)
	assert_bool(bool(m.update({"ward": 2.5})[0]["ending"])).is_false()
	assert_bool(bool(m.update({"ward": 1.9})[0]["ending"])).is_true()


func test_a_refreshed_or_restarted_state_refills_its_pip() -> void:
	var m := StatusModel.new(_cfg())
	m.update({"tipsy": 20.0})
	m.update({"tipsy": 5.0})
	# drinking again refreshes the buff
	assert_float(float(m.update({"tipsy": 20.0})[0]["fraction"])).is_equal(1.0)
	# it ends, then a shorter one starts: full again, not a quarter
	m.update({})
	assert_float(float(m.update({"tipsy": 5.0})[0]["fraction"])).is_equal(1.0)


func test_pip_pixels_are_whole_and_never_empty_while_it_lasts() -> void:
	assert_int(StatusModel.pip_px(1.0, 10)).is_equal(10)
	assert_int(StatusModel.pip_px(0.5, 10)).is_equal(5)
	assert_int(StatusModel.pip_px(0.01, 10)).is_equal(1)
	assert_int(StatusModel.pip_px(0.0, 10)).is_equal(0)
	assert_int(StatusModel.pip_px(3.0, 10)).is_equal(10)


func test_signature_changes_only_when_the_row_looks_different() -> void:
	var m := StatusModel.new(_cfg())
	var a: String = StatusModel.signature(m.update({"ward": 5.0}), 10)
	var b: String = StatusModel.signature(m.update({"ward": 4.99}), 10)
	var c: String = StatusModel.signature(m.update({"ward": 4.4}), 10)
	assert_str(a).is_equal(b)
	assert_str(c).is_not_equal(a)
	assert_str(StatusModel.signature([], 10)).is_equal("")


func test_shipped_states_are_states_the_game_has() -> void:
	var cfg: Dictionary = _hud_cfg()["status"] as Dictionary
	var buff_ids: Dictionary = {}
	var consumables: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CONSUMABLES_JSON)) as Dictionary
	for c: Dictionary in consumables["consumables"]:
		for e: Dictionary in c.get("effects", []):
			if str(e.get("type", "")) == "buff":
				buff_ids[str(e["id"])] = true
	var m := StatusModel.new(cfg)
	assert_int(m.order().size()).is_greater(0)
	for id: String in m.order():
		assert_bool(id == "ward" or buff_ids.has(id)).override_failure_message("status %s is not a state of the game" % id).is_true()
		var look: Dictionary = (cfg["states"] as Dictionary)[id] as Dictionary
		assert_bool(HudGlyphs.has(StringName(str(look["glyph"])))).override_failure_message("no glyph for %s" % id).is_true()
		assert_str(str(look["name"])).is_not_empty()
	# every timed belt buff has an icon
	for id: String in buff_ids:
		assert_bool(m.order().has(id)).override_failure_message("belt buff %s has no status icon" % id).is_true()


func test_glyphs_are_twelve_by_twelve_on_the_master_palette() -> void:
	for id: StringName in HudGlyphs.GLYPHS:
		var rows: Array = HudGlyphs.GLYPHS[id]
		assert_int(rows.size()).override_failure_message("%s rows" % id).is_equal(HudGlyphs.SIZE)
		for row: String in rows:
			assert_int(row.length()).override_failure_message("%s row '%s'" % [id, row]).is_equal(HudGlyphs.SIZE)
			for ch: String in row:
				if ch != ".":
					assert_float(HudGlyphs.colour_of(ch).a).override_failure_message("%s uses unknown '%s'" % [id, ch]).is_equal(1.0)
		var img: Image = HudGlyphs.image(id)
		assert_int(img.get_width()).is_equal(HudGlyphs.SIZE)


func test_a_dimmed_glyph_keeps_its_shape_on_the_neutral_ramp() -> void:
	var lit: Image = HudGlyphs.image(&"flame", HudGlyphs.LIT)
	var dim: Image = HudGlyphs.image(&"flame", HudGlyphs.DIM)
	var solid: Image = HudGlyphs.image(&"flame", HudGlyphs.SOLID)
	var differs: bool = false
	for y: int in HudGlyphs.SIZE:
		for x: int in HudGlyphs.SIZE:
			var a: Color = lit.get_pixel(x, y)
			var d: Color = dim.get_pixel(x, y)
			assert_float(d.a).is_equal(a.a)
			assert_float(solid.get_pixel(x, y).a).is_equal(a.a)
			if a.a == 0.0:
				continue
			if a.is_equal_approx(UiPalette.INK):
				assert_bool(d.is_equal_approx(UiPalette.INK)).is_true()
				assert_bool(solid.get_pixel(x, y).is_equal_approx(UiPalette.INK)).is_true()
			else:
				assert_bool(HudGlyphs.DIM_RAMP.has(d)).is_true()
				assert_bool(solid.get_pixel(x, y).is_equal_approx(UiPalette.CANDLE)).is_true()
				differs = differs or not d.is_equal_approx(a)
	assert_bool(differs).is_true()


func test_spell_is_ready_only_when_mana_covers_the_cost() -> void:
	assert_bool(SpellBadge.is_ready(25.0, 25.0)).is_true()
	assert_bool(SpellBadge.is_ready(24.0, 25.0)).is_false()
	assert_bool(SpellBadge.is_ready(100.0, -1.0)).is_false()
	assert_bool(SpellBadge.became_ready(false, true)).is_true()
	assert_bool(SpellBadge.became_ready(true, true)).is_false()
	assert_bool(SpellBadge.became_ready(true, false)).is_false()
	assert_int(SpellBadge.glint_frame(1.0)).is_equal(2)
	assert_int(SpellBadge.glint_frame(0.3)).is_equal(1)
	assert_int(SpellBadge.glint_frame(0.0)).is_equal(0)


func test_every_shipped_spell_has_a_glyph_and_no_cooldown_to_draw() -> void:
	var cfg: Dictionary = _hud_cfg()["spell"] as Dictionary
	var spells: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SPELLS_JSON)) as Dictionary
	for s: Dictionary in spells["spells"]:
		var glyph: StringName = SpellBadge.glyph_for(str(s["id"]), cfg)
		assert_bool(HudGlyphs.has(glyph)).override_failure_message("no glyph for spell %s" % s["id"]).is_true()
		# The badge shows mana readiness only. A spell with a cooldown needs a sweep first.
		assert_float(float(s.get("cooldown_s", 0.0))).override_failure_message("spell %s has a cooldown the HUD does not draw" % s["id"]).is_equal(0.0)
	assert_bool(HudGlyphs.has(SpellBadge.glyph_for("some_new_spell", cfg))).is_true()


func test_status_row_sits_clear_under_the_badge() -> void:
	var rows: PackedFloat32Array = HudLayout.left_rows(12)
	var badge_bottom: float = rows[2] + HudLayout.BADGE / 2.0
	assert_float(HudLayout.status_top(badge_bottom)).is_equal(badge_bottom + 3.0)
	assert_float(HudLayout.status_top(55.4)).is_equal(58.0)
