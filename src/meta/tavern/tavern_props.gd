class_name TavernProps
extends Node2D
## The tavern's drawn props over the painted background (tavern-hub.md,
## Layout): Ysolde's velvet table, the Tale board, the kegs stacked against
## the cold second forge, the dresser, the founder's portrait, the ghost
## table, the bell by the cellar door and the Croupier's card nailed to it.
## Each prop is a palette sprite in assets/art/props/tavern/ (built by
## assets/art/_wip/tale_book/props.py: generated props through pixelize.py
## and despeckle.py, the bell, Tale notes and Croupier's card drawn by hand).
## Only the live parts are drawn here: the candle flame on Ysolde's table,
## the pins on the Tale notes and the warm light under the cellar door.
##
## Two instances are used: [member front] false behind the patrons, true in
## front of them (table tops, the ghost table). Purely visual.

const P = preload("res://src/meta/tavern/tavern_palette.gd")
## The cork of the notice board painted on near.png (first wall tile).
const PAINTED_BOARD: Rect2 = Rect2(553, 131, 61, 40)
const ART: String = "res://assets/art/props/tavern/"
const DRESSER: Texture2D = preload(ART + "prop_tavern-dresser_84x132.png")
const KEGS: Texture2D = preload(ART + "prop_tavern-kegs_116x66.png")
const YSOLDE_TABLE: Texture2D = preload(ART + "prop_ysolde-table_55x40.png")
const PORTRAIT: Texture2D = preload(ART + "prop_founder-portrait_39x54.png")
const GHOST_TABLE: Texture2D = preload(ART + "prop_ghost-table_53x37.png")
const BELL: Texture2D = preload(ART + "prop_cellar-bell_14x18.png")
const CARD: Texture2D = preload(ART + "prop_croupier-card_12x16.png")
const NOTES: Array[Texture2D] = [
	preload(ART + "prop_tale-note_0_15x20.png"),
	preload(ART + "prop_tale-note_1_15x20.png"),
	preload(ART + "prop_tale-note_2_15x20.png"),
]
const NOTES_LIT: Array[Texture2D] = [
	preload(ART + "prop_tale-note_0-lit_15x20.png"),
	preload(ART + "prop_tale-note_1-lit_15x20.png"),
	preload(ART + "prop_tale-note_2-lit_15x20.png"),
]
## The table candle's flame (6 frames at 90 ms), shared with the Hearth scene.
const FLAME: Texture2D = preload("res://assets/art/scenes/vfx_candle-flame_table_strip06.png")
const FLAME_FRAMES: int = 6
const FLAME_FRAME_S: float = 0.09
## Where the unlit wick sits on Ysolde's table sprite (sprite px from its top left).
const TABLE_WICK: Vector2 = Vector2(12, 1)

## Where the tavern Ledger lies on the bar top (design/gdd/ledger.md): the
## middle of its bottom edge, against near.png.
const LEDGER_AT: Vector2 = Vector2(178, 214)

## Front layer (drawn over the patrons).
var front: bool = false
## Number of Tale notes pinned to the board, and which one is chosen (-1 none).
var tale_notes: int = 3
var tale_chosen: int = -1
## Indices of notes never drawn before (a red pin).
var tale_new: Array[int] = []
## The cellar door may open (warm light under it).
var door_ready: bool = false
## Story progress 0 to 3 (the portrait's mourning ribbon comes off after the first).
var hands: int = 0
## The Croupier's card is nailed to the cellar door (the third Hand).
var card: bool = false
## The ghost regulars have come back.
var ghosts: bool = false
## near.png paints the notice board (manifest-environments.md, note 2): the
## Tale notes are pinned to it instead of a second, free-standing board.
var painted_board: bool = false

var _t: float = 0.0


func _process(delta: float) -> void:
	_t += delta
	if front or door_ready:
		queue_redraw()


func _draw() -> void:
	if front:
		_ysolde_table(Vector2(1004, 304))
		_ghost_table(Vector2(752, 304))
	else:
		_dresser(Rect2(656, 172, 74, 132))
		_ledger(LEDGER_AT)
		_kegs(Vector2(1131, 304))
		_portrait(Vector2(865, 56))
		if painted_board:
			_tale_notes(PAINTED_BOARD)
		else:
			_tale_board(Rect2(566, 168, 54, 70))
		_cellar_door(Rect2(1210, 187, 46, 75))
		_bell(Vector2(1196, 168))


## [param tex] with its bottom centre on [param foot] (whole pixels).
func _stand(tex: Texture2D, foot: Vector2) -> Vector2:
	var at := Vector2(roundf(foot.x - tex.get_width() / 2.0), foot.y - tex.get_height())
	draw_texture(tex, at)
	return at


## The tavern Ledger: a thick closed book lying on the bar, wine leather
## with gilt corners, a clasp and a ribbon marker hanging over the edge.
func _ledger(foot: Vector2) -> void:
	var o := Vector2(foot.x - 13.0, foot.y - 12.0)
	# Its shadow on the bar top.
	draw_rect(Rect2(o.x + 1, o.y + 12, 26, 1), Color(P.N1, 0.5))
	# Lower board, the block of pages, upper board.
	draw_rect(Rect2(o.x, o.y + 9, 26, 3), P.N1)
	draw_rect(Rect2(o.x + 1, o.y + 10, 24, 1), P.F2)
	draw_rect(Rect2(o.x + 2, o.y + 4, 23, 5), P.N1)
	draw_rect(Rect2(o.x + 3, o.y + 4, 21, 5), P.W6)
	draw_rect(Rect2(o.x + 3, o.y + 5, 21, 1), P.W5)
	draw_rect(Rect2(o.x + 3, o.y + 7, 21, 1), P.W5)
	# The spine wraps the left end.
	draw_rect(Rect2(o.x, o.y + 1, 4, 10), P.N1)
	draw_rect(Rect2(o.x + 1, o.y + 2, 2, 8), P.F3)
	draw_rect(Rect2(o.x + 1, o.y + 4, 2, 1), P.F5)
	draw_rect(Rect2(o.x + 1, o.y + 7, 2, 1), P.F5)
	draw_rect(Rect2(o.x, o.y, 26, 4), P.N1)
	draw_rect(Rect2(o.x + 1, o.y + 1, 24, 2), P.F3)
	draw_rect(Rect2(o.x + 3, o.y + 1, 18, 1), P.F4)
	# Gilt corners and the clasp.
	draw_rect(Rect2(o.x + 23, o.y + 1, 2, 2), P.F5)
	draw_rect(Rect2(o.x + 19, o.y + 3, 3, 7), P.N1)
	draw_rect(Rect2(o.x + 20, o.y + 3, 1, 6), P.F6)
	# The ribbon marker hangs over the bar's edge.
	draw_rect(Rect2(o.x + 9, o.y + 9, 3, 5), P.N1)
	draw_rect(Rect2(o.x + 10, o.y + 9, 1, 4), P.F4)


func _dresser(r: Rect2) -> void:
	_stand(DRESSER, Vector2(r.get_center().x, r.end.y))


func _kegs(base: Vector2) -> void:
	# The sack spills to the right of the stack, as the old drawing's did.
	_stand(KEGS, base + Vector2(12, 0))


func _portrait(c: Vector2) -> void:
	var at: Vector2 = _stand(PORTRAIT, Vector2(c.x, c.y + PORTRAIT.get_height() / 2.0))
	if hands < 1:
		# A black mourning ribbon across the top-left corner until the first Hand is won.
		var o: Vector2 = at + Vector2(1, 1)
		draw_colored_polygon(PackedVector2Array([o, o + Vector2(11, 0), o + Vector2(0, 11)]), P.N1)
		draw_colored_polygon(PackedVector2Array([o + Vector2(2, 0), o + Vector2(7, 0), o + Vector2(0, 7), o + Vector2(0, 2)]), P.N3)


func _tale_board(r: Rect2) -> void:
	# Legs, then the cork board.
	draw_rect(Rect2(r.position.x + 6, r.end.y - 4, 3, 28), P.W1)
	draw_rect(Rect2(r.end.x - 9, r.end.y - 4, 3, 28), P.W1)
	draw_rect(r.grow(1.0), P.N1)
	draw_rect(r, P.W3)
	draw_rect(r.grow(-3), P.W4.lerp(P.W3, 0.4))
	draw_rect(Rect2(r.position.x - 3, r.position.y - 5, r.size.x + 6, 5), P.W2)
	_tale_notes(Rect2(r.position + Vector2(5, 8), Vector2(r.size.x - 10, r.size.y - 22)))


## Tonight's Tale notes pinned inside [param area]: up to three, staggered,
## the chosen one lit and underlined, new ones with a red pin.
func _tale_notes(area: Rect2) -> void:
	var n: int = clampi(tale_notes, 0, 3)
	var w: float = float(NOTES[0].get_width())
	var step: float = floorf((area.size.x - w + 2.0) / 2.0)
	for i: int in n:
		var at := Vector2(area.position.x - 1.0 + float(i) * step, area.position.y - 1.0 + float(i % 2) * 6.0)
		var lit: bool = i == tale_chosen
		draw_texture((NOTES_LIT if lit else NOTES)[i % NOTES.size()], at)
		# The pin: a 2 x 2 head with an Ink rim, Ember red for a Tale never drawn.
		var pin := Rect2(at + Vector2(6, 1), Vector2(3, 3))
		draw_rect(pin, P.N1)
		draw_rect(Rect2(pin.position + Vector2(0, 0), Vector2(2, 2)), P.F3 if tale_new.has(i) else P.N6)
		if lit:
			draw_rect(Rect2(at.x + 1, at.y + 20, 13, 1), P.H5)


func _cellar_door(r: Rect2) -> void:
	# The Croupier's card, nailed above the ring once the third Hand is won.
	if card:
		draw_texture(CARD, Vector2(roundf(r.get_center().x - CARD.get_width() / 2.0), r.position.y + 8))
	if door_ready:
		var glow: float = 0.55 + 0.15 * sin(_t * 3.0)
		draw_rect(Rect2(r.position.x + 2, r.end.y - 2, r.size.x - 4, 2), Color(P.H5, glow))
		draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + 2, r.end.y), Vector2(r.end.x - 2, r.end.y), Vector2(r.end.x + 14, r.end.y + 10), Vector2(r.position.x - 14, r.end.y + 10)]), Color(P.H5, glow * 0.25))


func _bell(c: Vector2) -> void:
	# The bracket's wall plate sits where the old drawn hanger met the wall.
	draw_texture(BELL, Vector2(c.x - 7, c.y - 12))


func _ysolde_table(base: Vector2) -> void:
	# The velvet-clothed table, then its candle flame on the wick (live).
	var at: Vector2 = _stand(YSOLDE_TABLE, base)
	var fw: float = float(FLAME.get_width()) / float(FLAME_FRAMES)
	var frame: int = int(_t / FLAME_FRAME_S) % FLAME_FRAMES
	var wick: Vector2 = at + TABLE_WICK
	draw_texture_rect_region(FLAME, Rect2(Vector2(roundf(wick.x - fw / 2.0), wick.y - FLAME.get_height()), Vector2(fw, FLAME.get_height())),
		Rect2(fw * frame, 0, fw, FLAME.get_height()))
	draw_circle(wick + Vector2(0, -4), 7.0, Color(P.H5, 0.12))


func _ghost_table(base: Vector2) -> void:
	_stand(GHOST_TABLE, base)
	if ghosts:
		draw_circle(Vector2(base.x, base.y - 24.0), 18.0, Color(P.C6, 0.06))
