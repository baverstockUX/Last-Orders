extends GdUnitTestSuite
## The Act 2 (Cistern) and Act 3 (Vault) tile sets (polish B, lane 6A): the
## atlases exist at the size the art manifest fixes, obey the pixel rules
## (master palette plus the act's one ramp, alpha 0 or 255), carry the lit
## lip and the 6 px one-way pieces where RoomTileset expects them, ship a
## complete blob47 table, and are the tile sets the rooms actually pick.

const ATLAS_W: int = 128
## The contract atlas (rows 0 to 9). Act 3 adds three more phase sets of
## eight rows each under it (BlobTerrain "phases").
const ATLAS_H: int = 160
const PHASE_SET_ROWS: int = 8
const CELL: int = RoomTileset.CELL
const BLOB_CELLS: int = 47

const MASTER_HEX: Array[String] = [
	"0E0A12", "1C1622", "2E2536", "463B4F", "6A5E6E", "988C94", "CBBFB8", "F4EDE1",
	"3A1F1A", "5C3324", "85502F", "B07444", "D9A066", "F2CF8C",
	"4A1420", "7A1F2B", "B3322F", "E0602F", "F7A13B", "FFE27A",
	"142033", "1F3550", "2F5470", "4C7F94", "7FB3B8", "C2E3DC",
	"25381F", "4F6B2E", "94B04A", "3D2459", "6B3F8C", "A574C9",
]
## Biome, the one accent ramp it may use (art bible 4.2) and its act.
const BIOMES: Array[Dictionary] = [
	{"biome": "act2", "ramp": "T", "act": 2, "height": ATLAS_H},
	{"biome": "act3", "ramp": "V", "act": 3, "height": ATLAS_H + 3 * PHASE_SET_ROWS * CELL},
]
## Dark oak of the Vault wainscot (master W1 to W3) and its groove (V1).
const OAK_FIELD: String = "3a1f1a"
const OAK_FRAME: String = "5c3324"
const OAK_LIT: String = "85502f"


static func _image(biome: String) -> Image:
	var tex: Texture2D = load("res://assets/art/tiles/%s/tiles.png" % biome) as Texture2D
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	return img


static func _allowed(ramp_id: String) -> Dictionary:
	var out: Dictionary = {}
	for h: String in MASTER_HEX:
		out[h.to_lower()] = true
	for h: String in RoomPalette.RAMPS[ramp_id]:
		out[h.trim_prefix("#").to_lower()] = true
	return out


static func _hex(c: Color) -> String:
	return c.to_html(false).to_lower()


func test_atlases_exist_at_the_manifest_size() -> void:
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		assert_object(img).override_failure_message("%s atlas missing" % b["biome"]).is_not_null()
		assert_int(img.get_width()).is_equal(ATLAS_W)
		assert_int(img.get_height()).is_equal(int(b["height"]))


func test_palette_lock_and_binary_alpha() -> void:
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		var pal: Dictionary = _allowed(b["ramp"])
		var off: int = 0
		var partial: int = 0
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				var a: int = roundi(c.a * 255.0)
				if a != 0 and a != 255:
					partial += 1
				elif a == 255 and not pal.has(_hex(c)):
					off += 1
		assert_int(off).override_failure_message("%s: %d off-palette pixels" % [b["biome"], off]).is_equal(0)
		assert_int(partial).override_failure_message("%s: %d partial-alpha pixels" % [b["biome"], partial]).is_equal(0)


func test_solid_tiles_are_fully_opaque_except_rounded_corners() -> void:
	# Rows 0, 1 and 3 to 9 are collision-solid: nothing but the four corner
	# pixels of a cell may be clear, or the art would not match the hitbox.
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		var holes: int = 0
		for y: int in img.get_height():
			if y / CELL == RoomTileset.ROW_PROPS:
				continue
			for x: int in img.get_width():
				var corner: bool = (x % CELL == 0 or x % CELL == CELL - 1) and (y % CELL == 0 or y % CELL == CELL - 1)
				if not corner and img.get_pixel(x, y).a < 0.5:
					holes += 1
		assert_int(holes).override_failure_message("%s: %d clear pixels inside solid tiles" % [b["biome"], holes]).is_equal(0)


func test_walkable_tops_carry_a_lit_lip_from_the_act_ramp() -> void:
	# Art bible 6: a 2 px lip in the area ramp; the top row is step 5 or 6 and
	# the row under it is one or two steps down (step 4 or 5), never darker,
	# so no dark band sits between the lip and what is under it.
	# Every phase set's tops carry it (Act 3 has four).
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		var bright: Array[String] = [_hex(RoomPalette.ramp(b["ramp"], 5)), _hex(RoomPalette.ramp(b["ramp"], 6))]
		var second: Array[String] = [_hex(RoomPalette.ramp(b["ramp"], 4)), _hex(RoomPalette.ramp(b["ramp"], 5))]
		var top_rows: Array[int] = [RoomTileset.ROW_TOP]
		for one: Vector3i in BlobTerrain.load_biome(b["biome"]).phase_sets:
			if not top_rows.has(one.x):
				top_rows.append(one.x)
		for row: int in top_rows:
			for x: int in ATLAS_W:
				assert_bool(bright.has(_hex(img.get_pixel(x, row * CELL)))).override_failure_message("%s top row %d x=%d is not ramp step 5 or 6" % [b["biome"], row, x]).is_true()
				assert_bool(second.has(_hex(img.get_pixel(x, row * CELL + 1)))).override_failure_message("%s top row %d x=%d: the second lip row is not ramp step 4 or 5" % [b["biome"], row, x]).is_true()


func test_one_way_pieces_are_six_pixel_slabs_with_a_lit_lip() -> void:
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		var lip: Array[String] = [_hex(RoomPalette.ramp(b["ramp"], 5)), _hex(RoomPalette.ramp(b["ramp"], 6))]
		var o: Vector2i = RoomTileset.ONEWAY_MID * CELL
		for x: int in CELL:
			assert_bool(lip.has(_hex(img.get_pixel(o.x + x, o.y)))).is_true()
			for y: int in CELL:
				var want: bool = y < RoomTileset.PLANK_PX
				assert_bool(img.get_pixel(o.x + x, o.y + y).a > 0.5).override_failure_message("%s one-way middle (%d, %d)" % [b["biome"], x, y]).is_equal(want)
		# The end pieces keep the slab and hang a bracket below it.
		for end: Vector2i in [RoomTileset.ONEWAY_LEFT, RoomTileset.ONEWAY_RIGHT]:
			var e: Vector2i = end * CELL
			var slab: int = 0
			var bracket: int = 0
			for x: int in CELL:
				for y: int in CELL:
					if img.get_pixel(e.x + x, e.y + y).a > 0.5:
						if y < RoomTileset.PLANK_PX:
							slab += 1
						else:
							bracket += 1
			# A rounded end may drop its two corner pixels.
			assert_int(slab).is_greater_equal((CELL - 1) * RoomTileset.PLANK_PX - 2)
			assert_int(bracket).is_greater(0)


func test_one_way_lip_is_unbroken_and_the_slab_has_an_underside() -> void:
	# Critic R1: the grate's standable edge is ramp step 6 from end to end and
	# both platforms close on a row of the darkest tone, so they read away
	# from a candle and have thickness.
	var under: Dictionary = {"act2": _hex(RoomPalette.ramp("T", 1)), "act3": "3a1f1a"}
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		var o: Vector2i = RoomTileset.ONEWAY_MID * CELL
		var first: String = _hex(img.get_pixel(o.x, o.y))
		for x: int in CELL:
			if b["biome"] == "act2":
				assert_str(_hex(img.get_pixel(o.x + x, o.y))).is_equal(_hex(RoomPalette.ramp("T", 6)))
			assert_str(_hex(img.get_pixel(o.x + x, o.y + RoomTileset.PLANK_PX - 1))).is_equal(under[b["biome"]])
		assert_bool(first != under[b["biome"]]).is_true()


func _vault_sets() -> Array[Vector3i]:
	return BlobTerrain.load_biome("act3").phase_sets


func _cell_hex(img: Image, col: int, row: int, x: int, y: int) -> String:
	return _hex(img.get_pixel(col * CELL + x, row * CELL + y))


func test_vault_wainscot_is_dark_oak_and_leaves_the_magenta_to_the_characters() -> void:
	# Critics R1 and R2: the wall must sit under the Card Knight's suit and
	# apart from the purple back wall. Every fill of every phase set is mostly
	# the W1 oak field and carries no velvet above step 1; the tops keep the
	# velvet to the 2 px runner lip.
	var img: Image = _image("act3")
	var velvet: Array[String] = []
	for step: int in range(2, 7):
		velvet.append(_hex(RoomPalette.ramp("V", step)))
	assert_int(_vault_sets().size()).is_equal(4)
	for one: Vector3i in _vault_sets():
		for v: int in RoomTileset.COLS:
			var n_field: int = 0
			var n_velvet: int = 0
			for x: int in CELL:
				for y: int in CELL:
					var hex: String = _cell_hex(img, v, one.y, x, y)
					if hex == OAK_FIELD:
						n_field += 1
					elif velvet.has(hex):
						n_velvet += 1
					if y >= 2 and velvet.has(_cell_hex(img, v, one.x, x, y)):
						n_velvet += 1
			assert_int(n_field).override_failure_message("fill %d of row %d: the field is not mostly oak" % [v, one.y]).is_greater(CELL * CELL / 3)
			assert_int(n_velvet).override_failure_message("variant %d of rows %d and %d: %d velvet pixels" % [v, one.x, one.y, n_velvet]).is_equal(0)


func test_vault_posts_and_rails_line_up_in_every_variant() -> void:
	# Critic R2: stiles must not stagger like brickwork. In each phase set the
	# post column and the rail rows are the same in all 8 fills, so
	# posts and rails run unbroken whichever variants the builder picks; a
	# left half opens on a stile, a right half closes on its lit arris, and an
	# upper half starts under a rail.
	var img: Image = _image("act3")
	var sets: Array[Vector3i] = _vault_sets()
	for k: int in sets.size():
		var row: int = sets[k].y
		var left_half: bool = k % 2 == 0
		var upper_half: bool = k / 2 == 0
		for v: int in RoomTileset.COLS:
			for i: int in CELL:
				var post_x: int = 0 if left_half else CELL - 1
				assert_str(_cell_hex(img, v, row, post_x, i)).override_failure_message("set %d fill %d: the post differs at row %d" % [k, v, i]).is_equal(_cell_hex(img, 0, row, post_x, i))
				if upper_half and i > 1 and i < CELL - 2:
					assert_str(_cell_hex(img, v, row, i, 0)).is_equal(OAK_LIT)
					assert_str(_cell_hex(img, v, row, i, 1)).is_equal(OAK_FRAME)
		if left_half:
			assert_str(_cell_hex(img, 0, row, 0, 8)).is_equal(OAK_FRAME)
		else:
			assert_str(_cell_hex(img, 0, row, CELL - 1, 8)).is_equal(OAK_LIT)


func test_vault_panel_halves_join_across_the_seam_for_any_pair_of_plain_variants() -> void:
	# A panel is two tiles tall. The grain that crosses its middle seam sits
	# at the same columns in every plain variant, so the last row of any upper
	# half equals the first row of any lower half of the same side.
	var img: Image = _image("act3")
	var blob: BlobTerrain = BlobTerrain.load_biome("act3")
	var sets: Array[Vector3i] = blob.phase_sets
	for side: int in 2:
		var upper: int = sets[side].y
		var lower: int = sets[2 + side].y
		for a: int in blob.plain_variants:
			for x: int in CELL:
				var above: String = _cell_hex(img, a, upper, x, CELL - 1)
				assert_str(_cell_hex(img, blob.plain_variants[0], lower, x, 0)).override_failure_message("side %d variant %d: seam breaks at x=%d" % [side, a, x]).is_equal(above)
				assert_str(_cell_hex(img, a, lower, x, 0)).is_equal(above)


func test_vault_brass_is_rationed_to_the_mark_variants() -> void:
	# The coin and the keyhole plate (bright brass, W5 and W6) show only on
	# the two rationed mark variants, never on a plain fill.
	var img: Image = _image("act3")
	var blob: BlobTerrain = BlobTerrain.load_biome("act3")
	var brass: Array[String] = ["d9a066", "f2cf8c"]
	var marked: int = 0
	for one: Vector3i in blob.phase_sets:
		for v: int in RoomTileset.COLS:
			var n: int = 0
			for x: int in CELL:
				for y: int in CELL:
					if brass.has(_cell_hex(img, v, one.y, x, y)):
						n += 1
			if blob.mark_variants.has(v):
				marked += n
			else:
				assert_int(n).override_failure_message("plain fill %d of row %d carries brass" % [v, one.y]).is_equal(0)
	assert_int(marked).is_greater(40)


func test_hazard_and_prop_cells_are_drawn() -> void:
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		var cells: Array[Vector2i] = [RoomTileset.SPIKES]
		for id: String in RoomTileset.DECOR:
			cells.append(RoomTileset.DECOR[id])
		for cell: Vector2i in cells:
			var n: int = 0
			for x: int in CELL:
				for y: int in CELL:
					if img.get_pixel(cell.x * CELL + x, cell.y * CELL + y).a > 0.5:
						n += 1
			assert_int(n).override_failure_message("%s prop cell %s is empty" % [b["biome"], cell]).is_greater(20)
		# Spikes keep the Ember red threat rim (art bible 4.3).
		var red: int = 0
		for x: int in CELL:
			for y: int in CELL:
				if _hex(img.get_pixel(RoomTileset.SPIKES.x * CELL + x, RoomTileset.SPIKES.y * CELL + y)) == _hex(RoomPalette.EMBER_RED):
					red += 1
		assert_int(red).is_greater(8)


func test_blob_table_covers_all_47_masks_inside_the_atlas() -> void:
	for b: Dictionary in BIOMES:
		var blob: BlobTerrain = BlobTerrain.load_biome(b["biome"])
		assert_object(blob).override_failure_message("%s has no blob47.json" % b["biome"]).is_not_null()
		var atlas_rows: int = int(b["height"]) / CELL
		assert_int(blob.last_row).is_less(atlas_rows)
		var seen: Dictionary = {}
		for raw: int in 256:
			var m: int = BlobTerrain.reduce(raw)
			if seen.has(m):
				continue
			var cell: Vector2i = blob.lookup(m, 0)
			seen[m] = cell
			assert_bool(cell.x >= 0 and cell.x < RoomTileset.COLS and cell.y >= 0 and cell.y < ATLAS_H / CELL).is_true()
			# Every position of the art grid stays inside the atlas too.
			for at: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				var moved: Vector2i = blob.lookup_at(at, m, 0)
				assert_bool(moved.x == cell.x and moved.y >= 0 and moved.y < atlas_rows).is_true()
		assert_int(seen.size()).is_equal(BLOB_CELLS)


func test_room_tileset_loads_the_art_with_edges_and_blob() -> void:
	for b: Dictionary in BIOMES:
		var tiles := RoomTileset.new(b["biome"], b["ramp"])
		assert_bool(tiles.from_art).is_true()
		assert_bool(tiles.has_edges).is_true()
		assert_object(tiles.blob).is_not_null()
		# Collision is the builder's, untouched by the art: full squares on the
		# solid rows, a one-way 6 px slab on the three platform pieces.
		var src: TileSetAtlasSource = tiles.tileset.get_source(RoomTileset.SOURCE_ID) as TileSetAtlasSource
		assert_int(src.get_tile_data(Vector2i(0, RoomTileset.ROW_TOP), 0).get_collision_polygons_count(RoomTileset.PHYSICS_SOLID)).is_equal(1)
		var mid: TileData = src.get_tile_data(RoomTileset.ONEWAY_MID, 0)
		assert_int(mid.get_collision_polygons_count(RoomTileset.PHYSICS_ONEWAY)).is_equal(1)
		assert_bool(mid.is_collision_polygon_one_way(RoomTileset.PHYSICS_ONEWAY, 0)).is_true()
		assert_int(mid.get_collision_polygons_count(RoomTileset.PHYSICS_SOLID)).is_equal(0)


func test_acts_do_not_share_an_atlas() -> void:
	var a1: Image = _image("act1")
	for b: Dictionary in BIOMES:
		var img: Image = _image(b["biome"])
		assert_bool(img.get_data() == a1.get_data()).is_false()
	assert_bool(_image("act2").get_data() == _image("act3").get_data()).is_false()


func test_biome_follows_the_room_then_the_act_then_the_default() -> void:
	assert_str(RoomTileset.biome_for({"tileset": "tavern"}, {"tileset": "act2"}, 2)).is_equal("tavern")
	assert_str(RoomTileset.biome_for({}, {"tileset": "act2"}, 3)).is_equal("act2")
	assert_str(RoomTileset.biome_for({"tileset": ""}, {}, 3)).is_equal("act3")


func test_balance_names_a_shipped_tile_set_for_every_act() -> void:
	var text: String = FileAccess.get_file_as_string("res://data/balance/rooms.json")
	var parsed: Variant = JSON.parse_string(text)
	assert_bool(parsed is Dictionary).is_true()
	var root: Dictionary = parsed
	var ambience: Dictionary = root.get("ambience", root.get("rooms", {}).get("ambience", {}))
	if ambience.is_empty():
		for key: String in root:
			if root[key] is Dictionary and (root[key] as Dictionary).has("ambience"):
				ambience = root[key]["ambience"]
	for act: int in [1, 2, 3]:
		var biome: String = RoomTileset.biome_for({}, ambience.get(str(act), {}), act)
		assert_str(biome).is_equal("act%d" % act)
		assert_bool(ResourceLoader.exists("res://assets/art/tiles/%s/tiles.png" % biome)).override_failure_message("no atlas for %s" % biome).is_true()
