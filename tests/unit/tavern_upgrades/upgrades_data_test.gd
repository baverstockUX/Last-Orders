extends GdUnitTestSuite
## The shipped data/balance/tavern_upgrades.json and its art
## (design/gdd/tavern-upgrades.md, Formulas and Acceptance Criteria 7 to
## 10): the list is well formed, prices total the renovation sink, every
## piece's sprite exists at its stated size on the master palette plus at
## most one accent ramp with hard alpha, trophies match the bosses, and the
## cues and key hints it names exist.

const DATA: String = "res://data/balance/tavern_upgrades.json"
const ART: String = "res://assets/art/props/tavern/"
## meta-progression.md: cosmetic tavern renovations total 1,200 Embers.
const RENOVATION_SINK: int = 1200
## Art bible 4.1 master palette.
const MASTER: PackedStringArray = [
	"0e0a12", "1c1622", "2e2536", "463b4f", "6a5e6e", "988c94", "cbbfb8", "f4ede1",
	"3a1f1a", "5c3324", "85502f", "b07444", "d9a066", "f2cf8c",
	"4a1420", "7a1f2b", "b3322f", "e0602f", "f7a13b", "ffe27a",
	"142033", "1f3550", "2f5470", "4c7f94", "7fb3b8", "c2e3dc",
	"25381f", "4f6b2e", "94b04a", "3d2459", "6b3f8c", "a574c9"]
## Art bible 4.2 accent ramps (Hearthlight, Mire, Tide, Velvet).
const RAMPS: Dictionary = {
	"H": ["2a140f", "5e2a12", "a84a18", "e07b23", "ffb54d", "ffe8b0"],
	"M": ["1b1a10", "36341c", "5c5a2a", "8a8638", "b8b254", "dcd98e"],
	"T": ["08181c", "0f3036", "175058", "23787a", "4fa9a0", "a6e0cc"],
	"V": ["1a0b1e", "3a1238", "631c55", "8e2c6e", "c04f8a", "f08cb4"]}

var _cfg: Dictionary


func before_test() -> void:
	_cfg = (JSON.parse_string(FileAccess.get_file_as_string(DATA)) as Dictionary)["tavern_upgrades"]


func _list() -> TavernUpgrades:
	return TavernUpgrades.new(_cfg, {})


func test_ten_to_twelve_jobs_totalling_the_renovation_sink() -> void:
	var l := _list()
	assert_int(l.total()).is_between(10, 12)
	assert_int(l.total_cost()).is_equal(RENOVATION_SINK)
	var last_tier: int = 0
	var last_price: int = 0
	for id: String in l.ordered():
		assert_int(l.tier(id)).is_greater_equal(last_tier)
		if l.tier(id) == last_tier:
			assert_int(l.price(id)).override_failure_message("%s cheaper than the job before it" % id).is_greater_equal(last_price)
		last_tier = l.tier(id)
		last_price = l.price(id)
		assert_int(l.price(id)).is_greater(0)
		assert_str(l.tier_name(l.tier(id))).is_not_empty()


func test_tiers_open_in_order() -> void:
	var l := _list()
	var prev: int = -1
	for row: Dictionary in _cfg["tiers"]:
		assert_int(int(row["open_after"])).is_greater(prev)
		prev = int(row["open_after"])
	assert_int(l.tier_open_after(1)).is_equal(0)


func test_every_job_has_its_words_and_no_dashes() -> void:
	var l := _list()
	for id: String in l.ordered():
		var d: Dictionary = l.def(id)
		for key: String in ["name", "desc", "done", "bark"]:
			var s: String = str(d.get(key, ""))
			assert_str(s).override_failure_message("%s has no %s" % [id, key]).is_not_empty()
			assert_bool(s.contains("—") or s.contains("--")).override_failure_message("%s %s has a dash" % [id, key]).is_false()
		assert_vector(l.focus(id)).override_failure_message("%s has no focus" % id).is_not_equal(Vector2.ZERO)
		assert_int(l.pieces_of(id, true).size()).override_failure_message("%s changes nothing" % id).is_greater(0)
		if d.has("requires"):
			assert_str(str(d.get("locked_hint", ""))).is_not_empty()
	for key: String in (_cfg["text"] as Dictionary):
		var s: String = str(_cfg["text"][key])
		assert_bool(s.contains("—") or s.contains("--")).override_failure_message("text.%s has a dash" % key).is_false()


func test_some_jobs_fix_something_visibly_broken() -> void:
	# The room starts with things to mend (Player Fantasy).
	var l := _list()
	var befores: int = 0
	for id: String in l.ordered():
		befores += l.pieces_of(id, false).size()
	assert_int(befores).is_greater_equal(3)


func test_every_piece_sprite_exists_at_its_size_on_the_palette() -> void:
	var l := _list()
	var keys: Dictionary = {}
	for id: String in l.ordered():
		for after: bool in [false, true]:
			for piece: Dictionary in l.pieces_of(id, after):
				keys[str(piece["sprite"])] = true
				assert_bool(TavernUpgrades.LAYERS.has(str(piece["layer"]))).is_true()
	keys["cat_stretch"] = true
	for key: String in keys:
		var file: String = l.sprite_file(key)
		assert_str(file).override_failure_message("sprite %s has no file" % key).is_not_empty()
		_check_art(file)


func test_cat_strips_have_whole_frames() -> void:
	var l := _list()
	var sleep: Texture2D = load(ART + l.sprite_file("cat_sleep"))
	var stretch: Texture2D = load(ART + l.sprite_file("cat_stretch"))
	assert_int(sleep.get_width() % UpgradesDressing.CAT_SLEEP_FRAMES).is_equal(0)
	assert_int(stretch.get_width() % UpgradesDressing.CAT_STRETCH_FRAMES).is_equal(0)
	assert_int(sleep.get_width() / UpgradesDressing.CAT_SLEEP_FRAMES).is_equal(stretch.get_width() / UpgradesDressing.CAT_STRETCH_FRAMES)
	assert_int(sleep.get_height()).is_equal(stretch.get_height())


func test_trophies_match_the_bosses_and_their_art() -> void:
	var enemies: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/enemies.json"))
	var bosses: Array = []
	for e: Variant in enemies["enemies"]:
		if e is Dictionary and str((e as Dictionary).get("tier", "")) == "boss":
			bosses.append(str(e["id"]))
	var t := TavernTrophies.new(_cfg["trophies"], {}, {}, Callable())
	assert_int(t.bosses().size()).is_equal(bosses.size())
	for boss: String in t.bosses():
		assert_bool(bosses.has(boss)).override_failure_message("%s is not a boss" % boss).is_true()
		assert_str(t.trophy_name(boss)).is_not_empty()
		assert_str(str(t.mount(boss).get("line", ""))).is_not_empty()
		for vet: bool in [false, true]:
			var file: String = t.file(boss, vet)
			_check_art(file)
			var tex: Texture2D = load(ART + file)
			assert_vector(Vector2(tex.get_size())).is_equal(Vector2(24, 36) if vet else Vector2(24, 30))


func test_cues_and_key_hints_exist() -> void:
	var audio: String = FileAccess.get_file_as_string("res://data/audio.json")
	var l := _list()
	for key: String in ["sfx_tap", "sfx_puff", "sfx_mote", "sfx_paid", "sfx_denied", "sfx_trophy"]:
		assert_bool(audio.contains("\"id\": \"%s\"" % l.ui_str(key, ""))).override_failure_message("cue %s" % key).is_true()
	assert_bool(audio.contains("\"id\": \"%s\"" % str(l.scene()["drip"]["sfx"]))).is_true()
	var ui: String = FileAccess.get_file_as_string("res://data/balance/ui.json")
	assert_bool(ui.contains("\"upgrades\": [{\"keys\"")).is_true()


# The file exists, its name's WxH (when it has one) is its size, and its
# pixels are opaque master palette colours plus at most one accent ramp.
func _check_art(file: String) -> void:
	var path: String = ART + file
	assert_bool(ResourceLoader.exists(path)).override_failure_message("%s missing" % file).is_true()
	if not ResourceLoader.exists(path):
		return
	var tex: Texture2D = load(path)
	var m: RegExMatch = RegEx.create_from_string("_(\\d+)x(\\d+)\\.png$").search(file)
	if m != null:
		assert_vector(Vector2(tex.get_size())).override_failure_message("%s size" % file).is_equal(Vector2(m.get_string(1).to_int(), m.get_string(2).to_int()))
	var img: Image = tex.get_image()
	if img.is_compressed():
		img.decompress()
	var ramps: Dictionary = {}
	for y: int in img.get_height():
		for x: int in img.get_width():
			var c: Color = img.get_pixel(x, y)
			if c.a8 == 0:
				continue
			assert_int(c.a8).override_failure_message("%s soft alpha at %d,%d" % [file, x, y]).is_equal(255)
			var hex: String = c.to_html(false).to_lower()
			if MASTER.has(hex):
				continue
			var found: bool = false
			for r: String in RAMPS:
				if (RAMPS[r] as Array).has(hex):
					ramps[r] = true
					found = true
			assert_bool(found).override_failure_message("%s off palette %s" % [file, hex]).is_true()
	assert_int(ramps.size()).override_failure_message("%s uses ramps %s" % [file, str(ramps.keys())]).is_less_equal(1)


func test_props_sit_in_the_painting_tint_and_shadow() -> void:
	var list := _list()
	var tint: Variant = list.scene().get("prop_tint")
	assert_bool(tint is Array and (tint as Array).size() == 3).is_true()
	for v: Variant in tint:
		# A multiply that darkens a little, never brightens or blacks out.
		assert_float(float(v)).is_between(0.6, 1.0)
	var shadow: Dictionary = list.scene().get("prop_shadow", {})
	assert_float(float(shadow.get("alpha", 0.0))).is_between(0.1, 0.7)
	for key: Variant in shadow.get("sprites", []):
		assert_bool(str(key) == "trophy" or list.sprite_file(str(key)) != "").override_failure_message("unknown shadow sprite %s" % key).is_true()
