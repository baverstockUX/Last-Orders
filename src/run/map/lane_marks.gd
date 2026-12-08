class_name LaneMarks
extends RefCounted
## Draws the greedy and safe lanes on the cellar cutaway
## (design/gdd/scorecard/map-routes.md "Presentation"), above the darkness
## like the other map marks:
## - a pennant hung on the rock at the top left of every lane chamber: the
##   greedy lane's is a gold swallowtail with a coin, the safe lane's a
##   square-cut moss banner with a flame, so the two differ in shape as well
##   as colour; a chamber beyond the lantern keeps a dim pennant (the lane is
##   painted on the rock, its contents are not shown);
## - beside the pennant of a lit greedy chamber, its purse ("+14");
## - on the lane's first chamber, once lit, a tally tag of what the whole
##   lane pays: for the greedy lane its Elites (skulls), the gold on it and
##   the relic at its end; for the safe lane its Hearth and Merchant. That is
##   the lantern preview before the player commits.
##
## Pure layout helpers ([method pennant_origin], [method tally_items]) are
## unit-tested; the draw calls take the canvas and fonts from the view.

## Pennant size in game px.
const PENNANT := Vector2i(9, 12)
## Gap between the pennant and the purse or tally: 3 px of clear rock
## between the pennant's Ink edge and the tag's (screens round 3).
const GAP: float = 4.0
## Clear rows between a tag's Ink edge and the top of the chamber's focus
## bracket (drawn 3 px outside the chamber), at every Text size.
const BRACKET_CLEAR: float = 3.0
## How far above the chamber the pennant's foot hangs, so a tag centred on
## it clears the focus bracket at Text size 100%.
const PENNANT_LIFT: float = 10.0
## Icon sizes in the tally: the map's 12 px reward icons and 16 px chamber
## icons, each at 1x on the pixel grid.
const ICON: float = 12.0
const CHAMBER_ICON: float = 16.0


## Where the pennant of [param c] hangs: on the rock just above the
## chamber's outer top corner (the left one for a lane down the left edge,
## [param right] for one down the right edge), inset to clear the arch's
## shoulder.
static func pennant_origin(c: CutawayLayout.Chamber, right: bool = false) -> Vector2:
	var x: float = c.rect.end.x - 3.0 - float(PENNANT.x) if right else c.rect.position.x + 3.0
	return Vector2(roundf(x), roundf(c.rect.position.y - float(PENNANT.y) - PENNANT_LIFT))


## The top of a tag [param tag_h] tall (its Ink edge included) beside a
## pennant at [param at] over a chamber whose top is [param chamber_top]:
## centred on the pennant, lifted when a large Text size would bring its
## foot within [constant BRACKET_CLEAR] px of the focus bracket.
static func tag_top(at: Vector2, tag_h: float, chamber_top: float) -> float:
	var centred: float = roundf(at.y + float(PENNANT.y) * 0.5 - tag_h * 0.5)
	var lowest: float = chamber_top - 3.0 - BRACKET_CLEAR - tag_h
	return minf(centred, lowest)


## The left x of a tag [param w] wide beside a pennant at [param at]: to its
## right on a left lane, to its left on a right lane.
static func tag_x(at: Vector2, w: float, right: bool) -> float:
	return at.x - GAP - 1.0 - w if right else at.x + float(PENNANT.x) + GAP + 1.0


## The tally tag of a lane as icon tokens {"icon": StringName, "text": String,
## "kind": "reward" | "chamber"} from a [method RouteLanes.summary].
static func tally_items(lane: StringName, sum: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if sum.is_empty():
		return out
	if lane == RouteLanes.GREEDY:
		if int(sum.get("elites", 0)) > 0:
			out.append({"icon": &"elite", "text": "×%d" % int(sum["elites"]), "kind": "chamber"})
		if int(sum.get("purse", 0)) > 0:
			out.append({"icon": &"gold", "text": "+%d" % int(sum["purse"]), "kind": "reward"})
		if bool(sum.get("relic", false)):
			out.append({"icon": &"relic", "text": "", "kind": "reward"})
	else:
		if int(sum.get("hearth", 0)) > 0:
			out.append({"icon": &"hearth", "text": "", "kind": "chamber"})
		if int(sum.get("merchant", 0)) > 0:
			out.append({"icon": &"merchant", "text": "", "kind": "chamber"})
		if int(sum.get("elites", 0)) == 0:
			out.append({"icon": &"", "text": "No elites", "kind": "text"})
	return out


## Draws every lane mark of [param graph] on [param ci] (already in world
## coordinates). [param known] (func(MapNode) -> bool) says whether the
## lantern shows a chamber's type; [param font] and [param fs] are the
## LabelMicro font and size from the view's theme.
## [param clip_y] (same coordinates): a pennant or tag that would reach
## below it is not drawn, so none pokes half out from under the key hint
## strip (screens round 4).  # [lane:screens]
static func draw(ci: CanvasItem, plan: CutawayLayout, graph: MapGraph, known: Callable, font: Font, fs: int, clip_y: float = INF) -> void:
	for lane: StringName in [RouteLanes.GREEDY, RouteLanes.SAFE]:
		var nodes: Array[MapNode] = RouteLanes.lane_nodes(graph, lane)
		if nodes.is_empty():
			continue
		var sum: Dictionary = RouteLanes.summary(graph, lane)
		for i: int in nodes.size():
			var n: MapNode = nodes[i]
			var c: CutawayLayout.Chamber = plan.chamber(n.id())
			if c == null:
				continue
			var lit: bool = known.call(n)
			var right: bool = n.index > 0
			var at: Vector2 = pennant_origin(c, right)
			if clipped(at.y + float(PENNANT.y) + 1.0, clip_y):
				continue
			draw_pennant(ci, lane, at, 1.0 if lit else 0.45)
			if not lit:
				continue
			var items: Array[Dictionary] = []
			if i == 0:
				items = tally_items(lane, sum)
			elif int(n.content.get(RouteLanes.KEY_PURSE, 0)) > 0:
				items = [{"icon": &"gold", "text": "+%d" % int(n.content[RouteLanes.KEY_PURSE]), "kind": "reward"}]
			if not items.is_empty():
				var w: float = tag_width(items, font, fs)
				# The box is drawn 1 px inside its Ink edge.
				var tag_h: float = tag_height(items, font, fs) + 2.0
				var top: float = tag_top(at, tag_h, c.rect.position.y)
				if clipped(top + tag_h, clip_y):
					continue
				_tag(ci, items, Vector2(tag_x(at, w, right), top + 1.0), font, fs)


## True when a mark whose lowest row is [param bottom] reaches below
## [param clip_y] (the top of the key hint strip).  # [lane:screens]
static func clipped(bottom: float, clip_y: float) -> bool:
	return bottom > clip_y


## A lane pennant with its top left at [param at]: crisp pixel rects in the
## art bible 4.1 palette with an Ink outline. [param alpha] dims it.
static func draw_pennant(ci: CanvasItem, lane: StringName, at: Vector2, alpha: float = 1.0) -> void:
	var ink := Color(RunPalette.N1, alpha)
	var greedy: bool = lane == RouteLanes.GREEDY
	# Greedy: a Blood cloth with a gold coin, so it never reads as the gold
	# treasure chest beside it in the legend (screens round 2: colour and
	# shape both differ); safe: Lichen with a hearth flame.
	var face := Color(RunPalette.F2 if greedy else RunPalette.L3, alpha)
	var shade := Color(RunPalette.F1 if greedy else RunPalette.L2, alpha)
	var w: float = float(PENNANT.x)
	var h: float = float(PENNANT.y)
	# The nail and the cloth's top hem.
	ci.draw_rect(Rect2(at + Vector2(-1, -1), Vector2(w + 2, 3)), ink)
	ci.draw_rect(Rect2(at, Vector2(w, 1)), Color(RunPalette.W3, alpha))
	# The cloth: an outline, then the face column by column.
	for x: int in PENNANT.x:
		var drop: float = h - 1.0
		if greedy:
			# Swallowtail: the middle columns are cut short.
			var mid: float = absf(float(x) - (w - 1.0) * 0.5)
			drop = h - 1.0 - maxf(0.0, 4.0 - mid * 2.0)
		ci.draw_rect(Rect2(at + Vector2(float(x) - 1.0, 1.0), Vector2(3, drop + 1.0)), ink)
	for x: int in PENNANT.x:
		var drop: float = h - 2.0
		if greedy:
			var mid: float = absf(float(x) - (w - 1.0) * 0.5)
			drop = h - 2.0 - maxf(0.0, 4.0 - mid * 2.0)
		ci.draw_rect(Rect2(at + Vector2(float(x), 1.0), Vector2(1, drop)), face if x < PENNANT.x - 1 else shade)
	# The device: a coin (greedy) or a small flame (safe).
	if greedy:
		# A round 5 px coin: Gold rim, Spark face, Tan stamp.
		ci.draw_rect(Rect2(at + Vector2(3, 2), Vector2(3, 5)), Color(RunPalette.F5, alpha))
		ci.draw_rect(Rect2(at + Vector2(2, 3), Vector2(5, 3)), Color(RunPalette.F5, alpha))
		ci.draw_rect(Rect2(at + Vector2(3, 3), Vector2(3, 3)), Color(RunPalette.F6, alpha))
		ci.draw_rect(Rect2(at + Vector2(4, 4), Vector2(1, 1)), Color(RunPalette.W4, alpha))
	else:
		ci.draw_rect(Rect2(at + Vector2(4, 2), Vector2(1, 1)), Color(RunPalette.F6, alpha))
		ci.draw_rect(Rect2(at + Vector2(3, 3), Vector2(3, 2)), Color(RunPalette.F4, alpha))
		ci.draw_rect(Rect2(at + Vector2(4, 4), Vector2(1, 1)), Color(RunPalette.F6, alpha))
		ci.draw_rect(Rect2(at + Vector2(2, 6), Vector2(5, 1)), Color(RunPalette.W2, alpha))


## The width of a tag holding [param items] in [param font] at [param fs].
static func tag_width(items: Array[Dictionary], font: Font, fs: int) -> float:
	var w: float = 2.0
	for it: Dictionary in items:
		w += _icon_px(it)
		if str(it["text"]) != "":
			w += 1.0 + ceilf(font.get_string_size(str(it["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		w += 2.0
	return w


## The height of a tag's box holding [param items] (its Ink edge not
## included) in [param font] at [param fs].
static func tag_height(items: Array[Dictionary], font: Font, fs: int) -> float:
	var h: float = roundf(font.get_height(fs))
	for it: Dictionary in items:
		h = maxf(h, _icon_px(it))
	return h + 2.0


# A dark tag holding icon tokens, top left at [param at].
static func _tag(ci: CanvasItem, items: Array[Dictionary], at: Vector2, font: Font, fs: int) -> void:
	if items.is_empty():
		return
	var asc: float = roundf(font.get_ascent(fs))
	var text_h: float = roundf(font.get_height(fs))
	var h: float = text_h
	for it: Dictionary in items:
		h = maxf(h, _icon_px(it))
	var w: float = tag_width(items, font, fs)
	var box := Rect2(at.round(), Vector2(w, h + 2.0))
	ci.draw_rect(box.grow(1.0), RunPalette.N1)
	ci.draw_rect(box, Color(RunPalette.N2, 0.94))
	ci.draw_rect(Rect2(box.position, Vector2(box.size.x, 1)), RunPalette.N4)
	var x: float = box.position.x + 2.0
	for it: Dictionary in items:
		var px: float = _icon_px(it)
		var iy: float = box.position.y + 1.0 + roundf((h - px) * 0.5)
		var tex: Texture2D = null
		if px > 0.0:
			tex = MapArt.icon_texture(it["icon"]) if str(it["kind"]) == "chamber" else MapArt.reward_texture(it["icon"])
		if tex != null:
			ci.draw_texture_rect(tex, Rect2(Vector2(x, iy), Vector2(px, px)), false)
		x += px
		var t: String = str(it["text"])
		if t != "":
			var ty: float = box.position.y + 1.0 + roundf((h - text_h) * 0.5) + asc
			ci.draw_string(font, Vector2(x + 1.0, ty), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, RunPalette.F6)
			x += 1.0 + ceilf(font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		x += 2.0


static func _icon_px(it: Dictionary) -> float:
	match str(it.get("kind", "")):
		"chamber":
			return CHAMBER_ICON
		"reward":
			return ICON
	return 0.0
