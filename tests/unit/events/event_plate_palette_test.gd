extends GdUnitTestSuite
## Content gate for the event plates (art bible 4.2, 4.3, 6 and 8.2, and the
## round 1 critics): every plate keeps to the master palette plus at most one
## accent ramp, Act 3 plates leave Candle to the d20, the two Tale plates the
## critics failed carry no Hearthlight, no pixel is an orphan, no 2 x 2
## checker is left, and no plate carries a baked, stepped edge ring. Like the
## coverage test it reads the shipped plates and data/events.json; the rule
## helpers are checked first on small built images.

const EVENTS_FILE: String = "res://data/events.json"
## Master palette (bible 4.1): Ash, Wood, Ember, Steel, Moss, Arcane.
const MASTER: Dictionary = {
	"N": ["0E0A12", "1C1622", "2E2536", "463B4F", "6A5E6E", "988C94", "CBBFB8", "F4EDE1"],
	"W": ["3A1F1A", "5C3324", "85502F", "B07444", "D9A066", "F2CF8C"],
	"F": ["4A1420", "7A1F2B", "B3322F", "E0602F", "F7A13B", "FFE27A"],
	"C": ["142033", "1F3550", "2F5470", "4C7F94", "7FB3B8", "C2E3DC"],
	"L": ["25381F", "4F6B2E", "94B04A"],
	"A": ["3D2459", "6B3F8C", "A574C9"],
}
## Accent ramps (bible 4.2): Hearthlight, Cellar Mould, Drowned Teal, Velvet.
const ACCENTS: Dictionary = {
	"H": ["2A140F", "5E2A12", "A84A18", "E07B23", "FFB54D", "FFE8B0"],
	"M": ["1B1A10", "36341C", "5C5A2A", "8A8638", "B8B254", "DCD98E"],
	"T": ["08181C", "0F3036", "175058", "23787A", "4FA9A0", "A6E0CC"],
	"V": ["1A0B1E", "3A1238", "631C55", "8E2C6E", "C04F8A", "F08CB4"],
}
const CANDLE: int = 0xF4EDE1
## Tale plates that failed the lock in round 1 (H beside T).
const NO_HEARTHLIGHT: Array[String] = ["grooms_toast", "smiths_mark"]
## Edge seam score at or above which a plate reads as ringed. The round 1
## baked rings scored 0.14 to 0.88 (23 of 26 at 0.41 or more); the rebuilt
## plates score at most 0.23.
const SEAM_LIMIT: float = 0.35

static var _lookup: Dictionary = {}
static var _plates: Dictionary = {}
static var _acts: Dictionary = {}


func before() -> void:
	_lookup = ramp_lookup()
	_plates.clear()
	_acts.clear()
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(EVENTS_FILE))
	if not (parsed is Dictionary):
		return
	for e: Variant in (parsed as Dictionary).get("events", []):
		if not (e is Dictionary):
			continue
		var id: String = str((e as Dictionary).get("id", ""))
		var tex: Texture2D = load(EventArt.path(id)) as Texture2D
		if tex == null:
			continue
		_plates[id] = tex.get_image()
		_acts[id] = (e as Dictionary).get("acts", [])


## Colour key (0xRRGGBB) to [ramp, step] for the master and accent ramps.
static func ramp_lookup() -> Dictionary:
	var out: Dictionary = {}
	for table: Dictionary in [MASTER, ACCENTS]:
		for ramp: String in table:
			var hexes: Array = table[ramp]
			for i: int in hexes.size():
				out[str(hexes[i]).hex_to_int()] = [ramp, i + 1]
	return out


## Per-pixel colour keys (0xRRGGBB) of [param img], row by row.
static func keys(img: Image) -> PackedInt32Array:
	var im: Image = img.duplicate() as Image
	im.convert(Image.FORMAT_RGBA8)
	var data: PackedByteArray = im.get_data()
	var out := PackedInt32Array()
	out.resize(im.get_width() * im.get_height())
	for i: int in out.size():
		out[i] = (data[i * 4] << 16) | (data[i * 4 + 1] << 8) | data[i * 4 + 2]
	return out


## Pixels whose colour none of their eight neighbours shares.
static func orphans(k: PackedInt32Array, w: int, h: int) -> int:
	var n: int = 0
	for y: int in h:
		for x: int in w:
			var c: int = k[y * w + x]
			var alone: bool = true
			for dy: int in [-1, 0, 1]:
				for dx: int in [-1, 0, 1]:
					if (dx != 0 or dy != 0) and x + dx >= 0 and x + dx < w and y + dy >= 0 and y + dy < h \
							and k[(y + dy) * w + x + dx] == c:
						alone = false
			if alone:
				n += 1
	return n


## 2 x 2 checkers: a = d, b = c, a != b.
static func checkers(k: PackedInt32Array, w: int, h: int) -> int:
	var n: int = 0
	for y: int in h - 1:
		for x: int in w - 1:
			var a: int = k[y * w + x]
			var b: int = k[y * w + x + 1]
			if a != b and a == k[(y + 1) * w + x + 1] and b == k[(y + 1) * w + x]:
				n += 1
	return n


## Edge seam score: across the contour where the round 1 rings began (a
## superellipse at 0.92), the share of pixel pairs 3 px apart that step
## darker outward minus the share that step lighter.
static func seam(img: Image) -> float:
	var w: int = img.get_width()
	var h: int = img.get_height()
	var cx: float = float(w - 1) / 2.0
	var cy: float = float(h - 1) / 2.0
	var darker: int = 0
	var lighter: int = 0
	var total: int = 0
	for y: int in h:
		for x: int in w:
			var d: float = _super(x, y, cx, cy)
			if d <= 0.92 or d > 0.94:
				continue
			var vx: float = cx - float(x)
			var vy: float = cy - float(y)
			var vlen: float = sqrt(vx * vx + vy * vy)
			var ix: int = clampi(roundi(float(x) + vx / vlen * 3.0), 0, w - 1)
			var iy: int = clampi(roundi(float(y) + vy / vlen * 3.0), 0, h - 1)
			if _super(ix, iy, cx, cy) > 0.92:
				continue
			var o: float = _luma(img.get_pixel(x, y))
			var i: float = _luma(img.get_pixel(ix, iy))
			total += 1
			if o < i - 1.0:
				darker += 1
			elif o > i + 1.0:
				lighter += 1
	return 0.0 if total == 0 else float(darker - lighter) / float(total)


static func _super(x: int, y: int, cx: float, cy: float) -> float:
	return pow(pow(absf((float(x) - cx) / cx), 4.0) + pow(absf((float(y) - cy) / cy), 4.0), 0.25)


static func _luma(c: Color) -> float:
	return (c.r * 0.299 + c.g * 0.587 + c.b * 0.114) * 255.0


func _flat(w: int, h: int, c: Color) -> Image:
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(c)
	return img


# The rule helpers, on built images.

func test_lone_pixel_is_an_orphan_and_a_pair_is_not() -> void:
	var img: Image = _flat(8, 8, Color("#463B4F"))
	img.set_pixel(3, 3, Color("#CBBFB8"))
	assert_int(orphans(keys(img), 8, 8)).is_equal(1)
	img.set_pixel(4, 3, Color("#CBBFB8"))
	assert_int(orphans(keys(img), 8, 8)).is_equal(0)


func test_two_by_two_checker_is_counted() -> void:
	var img: Image = _flat(6, 6, Color("#463B4F"))
	img.set_pixel(2, 2, Color("#CBBFB8"))
	img.set_pixel(3, 3, Color("#CBBFB8"))
	assert_int(checkers(keys(img), 6, 6)).is_equal(1)


func test_a_stepped_ring_scores_above_the_limit_and_a_flat_plate_does_not() -> void:
	var w: int = 64
	var h: int = 48
	var flat: Image = _flat(w, h, Color("#85502F"))
	var ringed: Image = flat.duplicate() as Image
	var cx: float = float(w - 1) / 2.0
	var cy: float = float(h - 1) / 2.0
	for y: int in h:
		for x: int in w:
			if _super(x, y, cx, cy) > 0.92:
				ringed.set_pixel(x, y, Color("#5C3324"))
	assert_float(seam(flat)).is_equal(0.0)
	assert_float(seam(ringed)).is_greater_equal(SEAM_LIMIT)


# The shipped plates.

func test_plates_were_read() -> void:
	assert_int(_plates.size()).override_failure_message("no plates read").is_greater(0)


func test_every_plate_keeps_to_the_master_palette_and_one_accent() -> void:
	for id: String in _plates:
		var used: Dictionary = {}
		var off: int = 0
		for c: int in keys(_plates[id]):
			if _lookup.has(c):
				used[_lookup[c][0]] = true
			else:
				off += 1
		var accents: Array = used.keys().filter(func(r: String) -> bool: return ACCENTS.has(r))
		assert_int(off).override_failure_message("%s has %d pixels off the palette" % [id, off]).is_equal(0)
		assert_int(accents.size()).override_failure_message("%s uses accents %s" % [id, accents]).is_less_equal(1)


func test_act_three_plates_leave_candle_to_the_d20() -> void:
	for id: String in _plates:
		var acts: Array = _acts[id]
		if acts.size() != 1 or int(acts[0]) != 3:
			continue
		var n: int = Array(keys(_plates[id])).count(CANDLE)
		assert_int(n).override_failure_message("%s has %d Candle pixels" % [id, n]).is_equal(0)


func test_the_two_failed_tale_plates_carry_no_hearthlight() -> void:
	for id: String in NO_HEARTHLIGHT:
		assert_bool(_plates.has(id)).is_true()
		var n: int = 0
		for c: int in keys(_plates[id]):
			if _lookup.has(c) and _lookup[c][0] == "H":
				n += 1
		assert_int(n).override_failure_message("%s has %d Hearthlight pixels" % [id, n]).is_equal(0)


func test_no_plate_has_an_orphan_or_a_checker() -> void:
	for id: String in _plates:
		var img: Image = _plates[id]
		var k: PackedInt32Array = keys(img)
		var o: int = orphans(k, img.get_width(), img.get_height())
		var c: int = checkers(k, img.get_width(), img.get_height())
		assert_int(o).override_failure_message("%s has %d orphans" % [id, o]).is_equal(0)
		assert_int(c).override_failure_message("%s has %d checkers" % [id, c]).is_equal(0)


func test_no_plate_carries_a_baked_edge_ring() -> void:
	for id: String in _plates:
		var s: float = seam(_plates[id])
		assert_float(s).override_failure_message("%s edge seam %.2f" % [id, s]).is_less(SEAM_LIMIT)
