class_name BlobTerrain
extends RefCounted
## The 47-tile blob terrain set of a biome atlas (art manifest
## manifest-environments.md, "Tileset layout"): rows 4 to 9 of
## res://assets/art/tiles/<biome>/tiles.png, mapped by
## res://assets/art/tiles/<biome>/blob47.json.
##
## A solid cell's tile comes from its 8-neighbour mask. A diagonal bit counts
## only when both orthogonal neighbours beside it are solid (the standard 47
## reduction). Two masks use the contract rows instead of their blob cell, for
## variety: all solid (255) takes one of the 8 fills of row 1, and open above
## only (124) takes one of the 8 lit tops of row 0.
## [codeblock]
## var blob := BlobTerrain.load_biome("act1")   # null when the biome has none
## var mask: int = BlobTerrain.mask_at(cell, layout.is_solid)
## var coords: Vector2i = blob.lookup_at(cell, mask, blob.variant_at(cell, hash))
## [/codeblock]
## A set whose art spans more than one cell (the Vault's panels, two tiles
## wide and two tall) adds a "phases" block: the room is cut into a grid of
## cols x rows cells and each position in it reads its own set of tops, fills
## and blob cells lower in the atlas, see [method lookup_at].

const N: int = 1
const NE: int = 2
const E: int = 4
const SE: int = 8
const S: int = 16
const SW: int = 32
const W: int = 64
const NW: int = 128
## Every neighbour solid.
const MASK_FULL: int = 255
## Every neighbour solid except the three above (a walkable top).
const MASK_OPEN_ABOVE: int = E | SE | S | SW | W
## Contract rows used for the two variety masks.
const ROW_TOP: int = 0
const ROW_FILL: int = 1
const VARIANTS: int = 8
const PATH: String = "res://assets/art/tiles/%s/blob47.json"

## Reduced mask -> atlas cell.
var cells: Dictionary = {}
## Highest atlas row the table uses (sizes the TileSet).
var last_row: int = 0
## Optional larger props on the same atlas (the tavern's "props_32"):
## id -> pixel [Rect2i].
var props: Dictionary = {}


## Rationed "mark" variants (optional "marks" block of blob47.json): the
## decorated fills and tops (a drain, a carving, an inlay) that would read as
## a repeat if every cell could roll them. Empty: all 8 variants are equal.
var mark_variants: Array[int] = []
## The variants every other cell picks from (the 8 less [member mark_variants]).
var plain_variants: Array[int] = []
## One mark at most per this many cells of a row.
var mark_window: int = 0
## The mark sits in one of the first [member mark_span] cells of its window,
## so two marks in a row are never closer than window - span + 1 cells.
var mark_span: int = 1
## Within a window only every [member mark_row_step]-th row may carry the
## mark, so marks do not stack down a wall.
var mark_row_step: int = 1

## Width in cells of the repeating art grid ("phases" block; 1 without one).
var phase_cols: int = 1
## Height in cells of the repeating art grid.
var phase_rows: int = 1
## One entry per grid position (row * [member phase_cols] + column):
## Vector3i(atlas row of its 8 tops, atlas row of its 8 fills, rows added to
## a blob cell). Empty without a "phases" block.
var phase_sets: Array[Vector3i] = []


## Builds the table from the parsed blob47.json [param data]
## ({"mask_to_cell": {"<mask>": [col, row]}, optional "props_32": {"<id>":
## [x, y, w, h]}, optional "marks": {"variants": [3, 6], "window": 10,
## "span": 3, "row_step": 4}, optional "phases": {"cols": 2, "rows": 2,
## "sets": [[top row, fill row, blob shift], ...]}}). Malformed entries are
## skipped; a malformed "phases" block is ignored whole.
func _init(data: Dictionary = {}) -> void:
	_read_marks(data.get("marks", {}))
	var table: Variant = data.get("mask_to_cell", {})
	if not table is Dictionary:
		return
	for key: Variant in (table as Dictionary).keys():
		var v: Variant = (table as Dictionary)[key]
		if not (v is Array and (v as Array).size() == 2):
			continue
		var c := Vector2i(int((v as Array)[0]), int((v as Array)[1]))
		cells[int(str(key))] = c
		last_row = maxi(last_row, c.y)
	var extra: Variant = data.get("props_32", {})
	if extra is Dictionary:
		for id: Variant in (extra as Dictionary).keys():
			var r: Variant = (extra as Dictionary)[id]
			if r is Array and (r as Array).size() == 4:
				var a: Array = r
				props[str(id)] = Rect2i(int(a[0]), int(a[1]), int(a[2]), int(a[3]))
	_read_phases(data.get("phases", {}))


func _read_phases(raw: Variant) -> void:
	if not raw is Dictionary or cells.is_empty():
		return
	var block: Dictionary = raw
	var cols: int = int(block.get("cols", 1))
	var rows: int = int(block.get("rows", 1))
	var listed: Variant = block.get("sets", [])
	if cols < 1 or rows < 1 or cols * rows < 2 or not listed is Array or (listed as Array).size() != cols * rows:
		return
	var sets: Array[Vector3i] = []
	var deepest: int = last_row
	for item: Variant in (listed as Array):
		if not (item is Array and (item as Array).size() == 3):
			return
		var a: Array = item
		var one := Vector3i(int(a[0]), int(a[1]), int(a[2]))
		if one.x < 0 or one.y < 0 or one.z < 0:
			return
		sets.append(one)
		deepest = maxi(deepest, maxi(maxi(one.x, one.y), last_row + one.z))
	phase_cols = cols
	phase_rows = rows
	phase_sets = sets
	last_row = deepest


func _read_marks(raw: Variant) -> void:
	if not raw is Dictionary:
		return
	var block: Dictionary = raw
	var listed: Variant = block.get("variants", [])
	var window: int = int(block.get("window", 0))
	if not listed is Array or window < 1:
		return
	for item: Variant in (listed as Array):
		var id: int = int(item)
		if id >= 0 and id < VARIANTS and not mark_variants.has(id):
			mark_variants.append(id)
	for id: int in VARIANTS:
		if not mark_variants.has(id):
			plain_variants.append(id)
	if mark_variants.is_empty() or plain_variants.is_empty():
		mark_variants.clear()
		plain_variants.clear()
		return
	mark_window = window
	mark_span = clampi(int(block.get("span", 1)), 1, window)
	mark_row_step = maxi(int(block.get("row_step", 1)), 1)


## The fill or top variant (0 to 7) for the solid [param cell], from its
## position hash [param hash_value]. Without a "marks" block this is the hash
## wrapped to 0 to 7. With one, each row is cut into windows of
## [member mark_window] cells; one cell near the start of each window takes a
## mark variant (on every [member mark_row_step]-th row only) and every other
## cell a plain one, so a decorated tile never shows twice in a short run.
func variant_at(cell: Vector2i, hash_value: int) -> int:
	if mark_variants.is_empty():
		return posmod(hash_value, VARIANTS)
	var window: int = floori(float(cell.x) / float(mark_window))
	var slot: int = RoomPalette.hash3(window, cell.y, 17) % mark_span
	var on_row: bool = posmod(cell.y + RoomPalette.hash3(window, 0, 29), mark_row_step) == 0
	if on_row and posmod(cell.x, mark_window) == slot:
		return mark_variants[posmod(hash_value, mark_variants.size())]
	return plain_variants[posmod(hash_value, plain_variants.size())]


## The blob table for [param biome], or null when the biome ships none (the
## caller then falls back to rows 0 to 3).
static func load_biome(biome: String) -> BlobTerrain:
	var path: String = PATH % biome
	if not FileAccess.file_exists(path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		push_warning("BlobTerrain: %s is not a JSON object" % path)
		return null
	var blob := BlobTerrain.new(parsed as Dictionary)
	return blob if not blob.cells.is_empty() else null


## The reduced 8-neighbour mask of [param cell]; [param is_solid] is a
## [code]func(cell: Vector2i) -> bool[/code].
static func mask_at(cell: Vector2i, is_solid: Callable) -> int:
	var m: int = 0
	if is_solid.call(cell + Vector2i.UP):
		m |= N
	if is_solid.call(cell + Vector2i.RIGHT):
		m |= E
	if is_solid.call(cell + Vector2i.DOWN):
		m |= S
	if is_solid.call(cell + Vector2i.LEFT):
		m |= W
	if m & N and m & E and is_solid.call(cell + Vector2i(1, -1)):
		m |= NE
	if m & S and m & E and is_solid.call(cell + Vector2i(1, 1)):
		m |= SE
	if m & S and m & W and is_solid.call(cell + Vector2i(-1, 1)):
		m |= SW
	if m & N and m & W and is_solid.call(cell + Vector2i(-1, -1)):
		m |= NW
	return m


## Drops the diagonal bits of a raw 8-bit mask whose orthogonal neighbours
## are not both solid (the same reduction as [method mask_at]).
static func reduce(raw: int) -> int:
	var m: int = raw & (N | E | S | W)
	for pair: Array in [[NE, N, E], [SE, S, E], [SW, S, W], [NW, N, W]]:
		if raw & int(pair[0]) and m & int(pair[1]) and m & int(pair[2]):
			m |= int(pair[0])
	return m


## True when the table has a cell for every one of the 47 reduced masks.
func is_complete() -> bool:
	for raw: int in 256:
		if not cells.has(reduce(raw)):
			return false
	return true


## Atlas cell for a solid tile with reduced [param mask]. [param variant]
## (any int, wrapped to 0 to 7) picks the fill or top variant for the two
## variety masks. A mask missing from the table falls back to a fill, or a
## lit top when the cell is open above.
func lookup(mask: int, variant: int) -> Vector2i:
	var v: int = posmod(variant, VARIANTS)
	if mask == MASK_FULL:
		return Vector2i(v, ROW_FILL)
	if mask == MASK_OPEN_ABOVE:
		return Vector2i(v, ROW_TOP)
	if cells.has(mask):
		return cells[mask]
	return Vector2i(v, ROW_FILL if mask & N else ROW_TOP)


## Atlas cell for the solid tile at room [param cell]: [method lookup], moved
## to the set of the cell's position in the art grid when the table has a
## "phases" block. Art that spans several cells (the quarters of a panel) then
## lines up across a wall whatever the wall's shape. Without the block this
## is [method lookup].
func lookup_at(cell: Vector2i, mask: int, variant: int) -> Vector2i:
	var base: Vector2i = lookup(mask, variant)
	if phase_sets.is_empty():
		return base
	var one: Vector3i = phase_sets[posmod(cell.y, phase_rows) * phase_cols + posmod(cell.x, phase_cols)]
	if base.y == ROW_TOP:
		return Vector2i(base.x, one.x)
	if base.y == ROW_FILL:
		return Vector2i(base.x, one.y)
	return Vector2i(base.x, base.y + one.z)
