class_name MomentSplash
extends RefCounted
## Boss splash cards (polish plan item 6.4): which illustrated card a boss
## entrance shows and where its two layers and its lettering sit. Pure
## helpers over [code]balance.rooms.moments.splash[/code]; [RoomMoments]
## resolves the card and [MomentCards] draws it.
##
## A card is two textures: a backdrop (the card itself, act coloured) and a
## figure that stands on the card's near end and breaks out of its top
## edge. Cards are authored for the left of the screen, figure facing right;
## on the right the whole card is mirrored. A Veteran form shows its own
## card; a form or boss with none falls back (form to boss, boss to the
## plain name card).
##
## Usage:
## [codeblock]
## var id: String = MomentSplash.card_id(cfg, "cellar_warden", "iron_warden")
## var rects: Dictionary = MomentSplash.layout(view, -1, MomentSplash.block(cfg))
## [/codeblock]

## The splash block of [param cfg] (balance.rooms.moments), or empty.
static func block(cfg: Dictionary) -> Dictionary:
	var v: Variant = cfg.get("splash", {})
	return v if v is Dictionary else {}


## True when splash cards are switched on in [param cfg].
static func enabled(cfg: Dictionary) -> bool:
	return bool(block(cfg).get("enabled", false))


## The card id for boss [param boss_id] in Veteran form [param form_id]
## (may be empty): the form's card, else the boss's, else "".
static func card_id(cfg: Dictionary, boss_id: String, form_id: String = "") -> String:
	if not enabled(cfg):
		return ""
	var cards: Variant = block(cfg).get("cards", {})
	if not (cards is Dictionary):
		return ""
	for id: String in [form_id, boss_id]:
		if id != "" and str((cards as Dictionary).get(id, "")) != "":
			return id
	return ""


## Every card id in [param cfg], in file order.
static func card_ids(cfg: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	var cards: Variant = block(cfg).get("cards", {})
	if cards is Dictionary:
		for id: Variant in (cards as Dictionary).keys():
			out.append(str(id))
	return out


## Path of card [param id]'s backdrop texture.
static func backdrop_path(cfg: Dictionary, id: String) -> String:
	return _path(cfg, id, "backdrop", "card_px")


## Path of card [param id]'s figure texture.
static func figure_path(cfg: Dictionary, id: String) -> String:
	return _path(cfg, id, "figure", "figure_px")


## The boss id and Veteran form id of [param boss] (an [EnemyBody] or any
## node with a [code]def[/code] carrying [code]id[/code] and
## [code]form_id[/code]); empty strings when it has none.
static func ids_of(boss: Node) -> PackedStringArray:
	var out := PackedStringArray(["", ""])
	if boss == null or not is_instance_valid(boss):
		return out
	var def: Variant = boss.get(&"def")
	if def is Object:
		out[0] = str((def as Object).get(&"id")) if (def as Object).get(&"id") != null else ""
		out[1] = str((def as Object).get(&"form_id")) if (def as Object).get(&"form_id") != null else ""
	return out


## Loads card [param id]: {"id", "backdrop": Texture2D, "figure": Texture2D}.
## Empty when [param id] is empty or a file is missing, so the caller falls
## back to the plain name card.
static func load_card(cfg: Dictionary, id: String) -> Dictionary:
	if id == "":
		return {}
	var back: String = backdrop_path(cfg, id)
	var fig: String = figure_path(cfg, id)
	if not ResourceLoader.exists(back) or not ResourceLoader.exists(fig):
		return {}
	var b: Texture2D = load(back) as Texture2D
	var f: Texture2D = load(fig) as Texture2D
	if b == null or f == null:
		return {}
	return {"id": id, "backdrop": b, "figure": f}


## Where the card sits for a view of [param view] px on [param side] (-1
## left, 1 right): {"card": Rect2, "figure": Rect2, "text": Rect2,
## "caption_y": float, "rest_shift": float}. The figure's foot is the card's
## foot; the lettering takes the card from text_inset_px to its far end.
## rest_shift is how far (px, signed towards the screen edge) the card
## travels to be fully off screen.
static func layout(view: Vector2, side: int, s: Dictionary) -> Dictionary:
	var card_px: Vector2 = _size(s, "card_px", Vector2(384, 96))
	var fig_px: Vector2 = _size(s, "figure_px", Vector2(128, 120))
	var margin: float = float(s.get("margin_px", 16.0))
	var pad: float = float(s.get("text_pad_px", 10.0))
	var inset: float = float(s.get("text_inset_px", fig_px.x))
	var y: float = roundf(view.y * float(s.get("centre_y", 0.45)) - card_px.y * 0.5)
	var x: float = margin if side < 0 else view.x - margin - card_px.x
	var card := Rect2(x, y, card_px.x, card_px.y)
	var fig_x: float = x if side < 0 else card.end.x - fig_px.x
	var figure := Rect2(fig_x, card.end.y - fig_px.y, fig_px.x, fig_px.y)
	var text_w: float = card_px.x - inset - pad
	var text_x: float = x + inset if side < 0 else x + pad
	# The lettering may use the card's whole height but for its frame lines.
	var text := Rect2(text_x, y + 3.0, text_w, card_px.y - 6.0)
	var shift: float = -(card.end.x) if side < 0 else view.x - card.position.x
	return {"card": card, "figure": figure, "text": text,
		"caption_y": card.end.y + float(s.get("caption_gap_px", 5.0)), "rest_shift": shift}


## The x offset of a layer that is [param k] of the way in (0 off screen, 1
## at rest), whole pixels. [param rest_shift] comes from [method layout];
## [param reach] above 1 starts the layer further out (the figure).
static func slide_offset(k: float, rest_shift: float, reach: float = 1.0) -> float:
	return roundf(rest_shift * maxf(reach, 1.0) * (1.0 - clampf(k, 0.0, 1.0)))


static func _path(cfg: Dictionary, id: String, layer: String, size_key: String) -> String:
	var s: Dictionary = block(cfg)
	var cards: Variant = s.get("cards", {})
	var slug: String = str((cards as Dictionary).get(id, "")) if cards is Dictionary else ""
	if slug == "":
		return ""
	var px: Vector2 = _size(s, size_key, Vector2.ZERO)
	return "%sui_splash-%s_%s_%dx%d.png" % [str(s.get("dir", "")), slug, layer, int(px.x), int(px.y)]


static func _size(s: Dictionary, key: String, fallback: Vector2) -> Vector2:
	var v: Variant = s.get(key, null)
	if v is Array and (v as Array).size() >= 2:
		return Vector2(float(v[0]), float(v[1]))
	return fallback
