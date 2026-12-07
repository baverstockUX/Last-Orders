extends GdUnitTestSuite
## BlobTerrain.lookup_at and the "phases" block of blob47.json (polish B,
## lane 6A, second revision): art that spans several cells (the Vault's
## panels, two tiles wide and two tall) gets one set of tops, fills and blob
## cells per position in a cols x rows grid, so posts and rails line up
## across a wall. Without the block lookup_at is lookup. Fixtures are built
## in code; the shipped tables are read once to guard the wiring. Also the
## per-act plank edge height the Vault shelf needs (RoomLightingConfig).

const COLS: int = 2
const ROWS: int = 2
## [top row, fill row, blob shift] per grid position, row-major.
const SETS: Array = [[0, 1, 0], [10, 11, 8], [18, 19, 16], [26, 27, 24]]
const BLOB_CELL := Vector2i(3, 5)
const BLOB_MASK: int = 17
const LAST_ROW: int = 29


static func _phased(sets: Array = SETS) -> BlobTerrain:
	return BlobTerrain.new({"mask_to_cell": {str(BLOB_MASK): [BLOB_CELL.x, BLOB_CELL.y]},
		"phases": {"cols": COLS, "rows": ROWS, "sets": sets}})


func test_without_phases_lookup_at_is_lookup() -> void:
	var blob := BlobTerrain.new({"mask_to_cell": {str(BLOB_MASK): [BLOB_CELL.x, BLOB_CELL.y]}})
	assert_bool(blob.phase_sets.is_empty()).is_true()
	for cell: Vector2i in [Vector2i(0, 0), Vector2i(1, 1), Vector2i(-3, 7)]:
		for mask: int in [BlobTerrain.MASK_FULL, BlobTerrain.MASK_OPEN_ABOVE, BLOB_MASK]:
			assert_vector(blob.lookup_at(cell, mask, 5)).is_equal(blob.lookup(mask, 5))
	assert_int(blob.last_row).is_equal(BLOB_CELL.y)


func test_each_grid_position_reads_its_own_set() -> void:
	var blob: BlobTerrain = _phased()
	assert_int(blob.phase_sets.size()).is_equal(COLS * ROWS)
	for y: int in ROWS:
		for x: int in COLS:
			var one: Array = SETS[y * COLS + x]
			var cell := Vector2i(x, y)
			assert_vector(blob.lookup_at(cell, BlobTerrain.MASK_OPEN_ABOVE, 5)).is_equal(Vector2i(5, int(one[0])))
			assert_vector(blob.lookup_at(cell, BlobTerrain.MASK_FULL, 6)).is_equal(Vector2i(6, int(one[1])))
			assert_vector(blob.lookup_at(cell, BLOB_MASK, 0)).is_equal(BLOB_CELL + Vector2i(0, int(one[2])))


func test_the_grid_repeats_and_holds_for_negative_cells() -> void:
	var blob: BlobTerrain = _phased()
	for cell: Vector2i in [Vector2i(4, 6), Vector2i(-2, -2), Vector2i(-1, 0), Vector2i(7, -1)]:
		var home := Vector2i(posmod(cell.x, COLS), posmod(cell.y, ROWS))
		assert_vector(blob.lookup_at(cell, BlobTerrain.MASK_FULL, 2)).is_equal(blob.lookup_at(home, BlobTerrain.MASK_FULL, 2))
		assert_vector(blob.lookup_at(cell, BLOB_MASK, 2)).is_equal(blob.lookup_at(home, BLOB_MASK, 2))


func test_last_row_grows_to_hold_every_set() -> void:
	assert_int(_phased().last_row).is_equal(LAST_ROW)


func test_a_malformed_phases_block_is_ignored_whole() -> void:
	for bad: Variant in [[], {"cols": 2, "rows": 2}, {"cols": 2, "rows": 2, "sets": [[0, 1, 0]]},
			{"cols": 1, "rows": 1, "sets": [[0, 1, 0]]}, {"cols": 2, "rows": 1, "sets": [[0, 1, 0], [10, 11]]},
			{"cols": 2, "rows": 1, "sets": [[0, 1, 0], [10, -1, 8]]}, {"cols": 0, "rows": 2, "sets": []}]:
		var blob := BlobTerrain.new({"mask_to_cell": {str(BLOB_MASK): [BLOB_CELL.x, BLOB_CELL.y]}, "phases": bad})
		assert_bool(blob.phase_sets.is_empty()).is_true()
		assert_int(blob.last_row).is_equal(BLOB_CELL.y)
		assert_vector(blob.lookup_at(Vector2i(1, 1), BLOB_MASK, 0)).is_equal(BLOB_CELL)


func test_only_the_vault_ships_phase_sets_and_its_atlas_holds_them() -> void:
	for biome: String in ["act1", "act2"]:
		assert_bool(BlobTerrain.load_biome(biome).phase_sets.is_empty()).is_true()
	var blob: BlobTerrain = BlobTerrain.load_biome("act3")
	assert_int(blob.phase_cols).is_equal(COLS)
	assert_int(blob.phase_rows).is_equal(ROWS)
	assert_int(blob.phase_sets.size()).is_equal(COLS * ROWS)
	# Position (0, 0) is the contract's own rows.
	assert_vector(blob.phase_sets[0]).is_equal(Vector3i(BlobTerrain.ROW_TOP, BlobTerrain.ROW_FILL, 0))
	var tiles := RoomTileset.new("act3", "V")
	assert_object(tiles.blob).is_not_null()
	assert_int(tiles.texture.get_height()).is_greater_equal((blob.last_row + 1) * RoomTileset.CELL)
	# Every cell the builder can ask for exists in the TileSet, with the
	# builder's full-square collision.
	var src: TileSetAtlasSource = tiles.tileset.get_source(RoomTileset.SOURCE_ID) as TileSetAtlasSource
	for at: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		for mask: int in [BlobTerrain.MASK_FULL, BlobTerrain.MASK_OPEN_ABOVE, 0, BLOB_MASK]:
			var coords: Vector2i = blob.lookup_at(at, mask, 3)
			assert_bool(src.has_tile(coords)).override_failure_message("no tile at %s" % coords).is_true()
			assert_int(src.get_tile_data(coords, 0).get_collision_polygons_count(RoomTileset.PHYSICS_SOLID)).is_equal(1)


func test_room_builder_lays_the_vault_by_grid_position() -> void:
	var blob: BlobTerrain = _phased()
	var layout := RoomLayout.new()
	layout.width = 6
	layout.height = 6
	for x: int in layout.width:
		for y: int in layout.height:
			layout.cells[Vector2i(x, y)] = RoomLayout.TILE_SOLID
	for cell: Vector2i in [Vector2i(2, 2), Vector2i(3, 2), Vector2i(2, 3), Vector2i(3, 3)]:
		var one: Array = SETS[posmod(cell.y, ROWS) * COLS + posmod(cell.x, COLS)]
		assert_int(RoomBuilder.solid_coords(layout, cell, true, blob).y).is_equal(int(one[1]))


func test_plank_edge_height_can_be_set_for_one_act() -> void:
	var cfg := RoomLightingConfig.new({"plane": {"oneway_edge_px": 1, "oneway_edge_px_by_act": {"3": 0}}})
	assert_int(cfg.oneway_edge_px_for(1)).is_equal(1)
	assert_int(cfg.oneway_edge_px_for(2)).is_equal(1)
	assert_int(cfg.oneway_edge_px_for(3)).is_equal(0)
	assert_int(RoomLightingConfig.new({}).oneway_edge_px_for(3)).is_equal(RoomLightingConfig.new({}).oneway_edge_px)
	# Out of range and malformed values fall back or clamp.
	assert_int(RoomLightingConfig.new({"plane": {"oneway_edge_px_by_act": {"3": 9}}}).oneway_edge_px_for(3)).is_equal(2)
	assert_int(RoomLightingConfig.new({"plane": {"oneway_edge_px_by_act": {"3": "x"}}}).oneway_edge_px_for(3)).is_equal(1)
