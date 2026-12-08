class_name ResultsRecapCard
extends PanelContainer
## "What got you": the death recap card of the night-ends page, in the
## killer card's place when the night left a damage log
## (design/gdd/scorecard/recap-restart.md). Draws a [DeathRecap]
## description, top to bottom:
## [br]- the killer in its wind-up pose in the killer card's cold light, and
## beside it the killing hit: its name, the attack and its damage, the HP
## the player had, and what the player was doing (mid-swing, in the air,
## off screen);
## [br]- the ONE advice line on a parchment strip, the line the page exists
## to teach;
## [br]- the last hits as a line of numbers, oldest first, the killing one
## in red (under the killing hit);
## [br]- the source of most of the night's damage.
## [member reveal] runs 0 to 1 as the card comes out of the dark, as on
## [ResultsKillerCard]; the advice and the strip land last. [method fit]
## sheds the strip and then the top source line when big text leaves no
## room, never the killing hit or the advice.
## [codeblock]
## var card := ResultsRecapCard.new()
## card.setup(DeathRecap.build(result, db, cfg), cfg)
## add_child(card)
## card.reveal = 1.0
## [/codeblock]

## Share of [member reveal] by which the card itself has faded in.
const CARD_IN: float = 0.35
## Feet line above the stage's bottom edge, px.
const FLOOR_PX: int = 8
## Extra columns between the card's frame and the figure's stage, on top of
## the card's content margin.  # [lane:screens]
const STAGE_INSET_PX: float = 2.0
## Gap between the parts of the card, px.
const SEP: int = 2

## How far out of the dark the card is, 0 to 1.
var reveal: float = 0.0:
	set(v):
		reveal = clampf(v, 0.0, 1.0)
		_apply()

var _recap: Dictionary = {}
var _cfg: Dictionary = {}
var _words: Dictionary = {}
var _stage: ResultsKillerCard.Stage
var _figure: Node2D
var _art: ProceduralEnemyArt
var _drawn: Vector2 = Vector2.ZERO
## The middle of the painted figure, in source pixels right of its feet
## (a boss swinging one arm wide stands off its own anchor).  # [lane:screens]
var _drawn_cx: float = 0.0
var _facts: VBoxContainer
var _states: Label
var _advice: PanelContainer
var _advice_label: Label
var _strip_caption: Label
var _strip: HBoxContainer
var _top: Label
## The spare parts that had something to show when built (fit restores
## these before it hides any, so a second, roomier fit can bring them back).
var _spare: Array[Control] = []


## Sets what the card shows: [param recap] from [method DeathRecap.build],
## [param cfg] is [code]balance.recap[/code].
func setup(recap: Dictionary, cfg: Dictionary) -> void:
	_recap = recap
	_cfg = cfg
	_words = cfg.get("words", {}) if cfg.get("words") is Dictionary else {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	var k: Dictionary = _recap.get("killing", {}) if _recap.get("killing") is Dictionary else {}
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", SEP)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	var caption: Label = _label(str(_words.get("title", "")), &"LabelMicro")
	# Left, over the figure and the facts beside it (screens round 2: a
	# centred header floated apart from the left-aligned block).
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	col.add_child(caption)
	col.add_child(_killing_row(k))
	col.add_child(_advice_strip())
	var top: Dictionary = _recap.get("top", {}) if _recap.get("top") is Dictionary else {}
	_top = _label(str(_words.get("top_source", "")).format({"name": str(top.get("name", "")), "pct": int(top.get("pct", 0))}) if not top.is_empty() else "", &"LabelMicro")
	_top.visible = not top.is_empty()
	_top.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_top.clip_text = true
	col.add_child(_top)
	accessibility_name = _a11y(caption.text, k)
	for part: Control in [_top, _strip, _states]:
		if part.visible:
			_spare.append(part)
	_stage.resized.connect(_place)
	_place()
	_apply()


## Hides what the card can spare, in order (the top source line, the last
## hits, then the state words), until it fits [param max_h] px.
## [param width] is the card's width on the page (its own size may still be
## stale before layout). Returns true when it fits.
func fit(max_h: float, width: float = -1.0) -> bool:
	for part: Control in _spare:
		part.visible = true
	_wrap_to(width if width > 0.0 else size.x)
	for part: Control in [_top, _strip, _states]:
		if needed_height() <= max_h:
			return true
		part.visible = false
	# A later, smaller part may have freed enough room for an earlier one:
	# give back what fits, the last hits before the top line.
	for part: Control in [_states, _strip, _top]:
		if part.visible or not _spare.has(part):
			continue
		part.visible = true
		if needed_height() > max_h:
			part.visible = false
	return needed_height() <= max_h


## The height the card needs with what is shown now, worked out from its
## leaves (the containers' own size caches only refresh on the next layout
## pass, so they cannot be asked while fitting).
func needed_height() -> float:
	var facts_h: float = 0.0
	for c: Node in _facts.get_children():
		if c is Control and (c as Control).visible:
			facts_h += _leaf_h(c as Control)
	var row_h: float = maxf(_stage.custom_minimum_size.y if _stage.visible else 0.0, facts_h)
	var advice_h: float = 0.0
	if _advice.visible:
		advice_h = _advice.get_theme_stylebox(&"panel").get_minimum_size().y + maxf(10.0, _advice_label.custom_minimum_size.y)
	var col: VBoxContainer = _advice.get_parent() as VBoxContainer
	var parts: Array[float] = []
	for c: Node in col.get_children():
		if not (c is Control and (c as Control).visible):
			continue
		if c == _advice:
			parts.append(advice_h)
		elif c == _stage.get_parent():
			parts.append(row_h)
		else:
			parts.append(_leaf_h(c as Control))
	var total: float = get_theme_stylebox(&"panel").get_minimum_size().y + float(SEP) * float(maxi(0, parts.size() - 1))
	for h: float in parts:
		total += h
	return total


# A label's height, or the tallest label of a row of labels.
static func _leaf_h(c: Control) -> float:
	if c is Label:
		return maxf((c as Label).custom_minimum_size.y, (c as Label).get_minimum_size().y)
	var h: float = 0.0
	for k: Node in c.get_children():
		if k is Control and (k as Control).visible:
			h = maxf(h, _leaf_h(k as Control))
	return h


# Gives every wrapping label its width and the height its words need at
# that width (a wrapping label cannot know its height before layout), for a
# card [param card_w] px wide.
func _wrap_to(card_w: float) -> void:
	var inner: float = card_w - get_theme_stylebox(&"panel").get_minimum_size().x
	var facts_w: float = floorf(inner - _stage.custom_minimum_size.x - 4.0 - STAGE_INSET_PX - 4.0)
	# The figure's stage keeps one width (layout.figure_w) on every recap at
	# a given Text size, its sprite centred in it with room to the frame
	# (screens round 4: it narrowed for a long strip, so the text column
	# jumped between melee, ranged and boss). A name or a hit too long for
	# one line steps down a size; only if one still cannot fit (large Text)
	# does the stage narrow to figure_w_compact; a strip too wide for the
	# facts column moves under the figure on a line of its own; a name that
	# still cannot fit in two lines sends the figure away.  # [lane:screens]
	var layout: Dictionary = _cfg.get("layout", {}) if _cfg.get("layout") is Dictionary else {}
	_stage.custom_minimum_size.x = float(layout.get("figure_w", 96))
	facts_w = floorf(inner - _stage.custom_minimum_size.x - 4.0 - STAGE_INSET_PX - 4.0)
	var name_label: Label = _facts.get_child(0) as Label
	var hit_label: Label = _facts.get_child(1) as Label
	_one_line_or_smaller(name_label, facts_w, &"Label")
	_one_line_or_smaller(hit_label, facts_w, &"LabelMicro")
	if _line_w(name_label) > facts_w or _line_w(hit_label) > facts_w:
		_stage.custom_minimum_size.x = minf(_stage.custom_minimum_size.x, float(layout.get("figure_w_compact", 60)))
		facts_w = floorf(inner - _stage.custom_minimum_size.x - 4.0 - STAGE_INSET_PX - 4.0)
	if _line_w(name_label) > facts_w * 2.2:
		_stage.visible = false
		var row_in: Node = _stage.get_parent()  # [lane:screens] the inset goes with it
		if row_in != null and row_in.get_child_count() > 0 and row_in.get_child(0) != _stage:
			(row_in.get_child(0) as Control).visible = false
		facts_w = floorf(inner)
	# Separation first, then the fit: round 6 measured the strip at 3 px
	# gaps and widened them after, so "Last hits" ran 2 px from the frame.
	# The oldest hits drop (down to TIMELINE_MIN_HITS) before the strip
	# leaves the facts column.  # [lane:screens]
	var micro_font: Font = _strip_caption.get_theme_font(&"font")  # [lane:screens]
	_strip.add_theme_constant_override(&"separation", maxi(3, ceili(micro_font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, _strip_caption.get_theme_font_size(&"font_size")).x)))  # [lane:screens]
	if _strip.get_parent() == _facts:  # [lane:screens]
		trim_timeline(_strip, facts_w, TIMELINE_MIN_HITS)  # [lane:screens]
	if _strip.get_combined_minimum_size().x > facts_w and _strip.get_parent() == _facts:
		var row: Control = _stage.get_parent() as Control
		var col: Control = row.get_parent() as Control
		_facts.remove_child(_strip)
		col.add_child(_strip)
		col.move_child(_strip, row.get_index() + 1)
	var hp_line: Label = _facts.get_child(2) as Label
	# One line always: the short form when the full one would wrap.
	var hp_font: Font = hp_line.get_theme_font(&"font")
	var short: String = str(hp_line.get_meta(&"short", ""))
	if short != "" and hp_font.get_string_size(hp_line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, hp_line.get_theme_font_size(&"font_size")).x > facts_w:
		hp_line.text = short
	hp_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for l: Label in [_facts.get_child(0) as Label, _facts.get_child(1) as Label, hp_line, _states]:
		_wrap(l, facts_w)
	# The numbers of the last hits stay a space apart at any Text size.
	var micro: Font = _strip_caption.get_theme_font(&"font")
	_strip.add_theme_constant_override(&"separation", maxi(3, ceili(micro.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, _strip_caption.get_theme_font_size(&"font_size")).x)))
	var advice_w: float = floorf(inner - _advice.get_theme_stylebox(&"panel").get_minimum_size().x - 14.0)
	_wrap(_advice_label, advice_w)
	# The top source wraps rather than lose the name to an ellipsis.
	_top.clip_text = false
	_top.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	_top.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wrap(_top, floorf(inner))


static func _line_w(l: Label) -> float:
	return l.get_theme_font(&"font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size(&"font_size")).x


static func _one_line_or_smaller(l: Label, width: float, smaller: StringName) -> void:
	var font: Font = l.get_theme_font(&"font")
	if font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size(&"font_size")).x > width:
		l.theme_type_variation = smaller


static func _wrap(l: Label, width: float) -> void:
	var font: Font = l.get_theme_font(&"font")
	var fs: int = l.get_theme_font_size(&"font_size")
	var h: float = font.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, width, fs).y
	var lines: int = maxi(1, roundi(h / maxf(1.0, font.get_height(fs))))
	l.custom_minimum_size = Vector2(width, ceilf(h + float(l.get_theme_constant(&"line_spacing")) * float(lines - 1)))


## Fewest hits "Last hits" keeps when it is trimmed to fit.  # [lane:screens]
const TIMELINE_MIN_HITS: int = 4


## Hides the oldest hits of [param strip] (caption, then numbers with a
## dot between each) until it is at most [param width] px wide or only
## [param min_hits] numbers are left; the killing hit, last, always stays.
## Returns how many hits it hid.  # [lane:screens]
static func trim_timeline(strip: HBoxContainer, width: float, min_hits: int) -> int:
	var hidden: int = 0
	while strip.get_combined_minimum_size().x > width:
		var shown: Array[Control] = []
		for c: Node in strip.get_children():
			if c is Control and (c as Control).visible:
				shown.append(c as Control)
		# Caption first, then numbers with an optional dot after each but the last.
		var numbers: Array[Control] = []
		for c: Control in shown.slice(1):
			if not c.has_meta(&"dot"):
				numbers.append(c)
		if numbers.size() <= min_hits:
			break
		var at: int = shown.find(numbers[0])
		numbers[0].visible = false  # the oldest number
		if at + 1 < shown.size() and shown[at + 1].has_meta(&"dot"):
			shown[at + 1].visible = false  # its dot
		hidden += 1
	return hidden


## True when the timeline strip is still shown (tests, the page's fitting).
func shows_timeline() -> bool:
	return _strip != null and _strip.visible


func _label(value: String, variation: StringName) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.text = value
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


# The killer in its wind-up on the left; the killing hit's facts on the right.
func _killing_row(k: Dictionary) -> HBoxContainer:
	var layout: Dictionary = _cfg.get("layout", {}) if _cfg.get("layout") is Dictionary else {}
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The stage keeps 4 px off the frame's inner edge: the card's own
	# content margin plus this spacer (screens round 5: it butted the frame).  # [lane:screens]
	var inset := Control.new()
	inset.custom_minimum_size = Vector2(STAGE_INSET_PX, 0)
	inset.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(inset)
	_stage = ResultsKillerCard.Stage.new()
	_stage.custom_minimum_size = Vector2(float(layout.get("figure_w", 96)), float(layout.get("figure_h", 80)))
	_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(_stage)
	_build_figure(k)
	_facts = VBoxContainer.new()
	_facts.add_theme_constant_override(&"separation", 0)
	_facts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_facts.alignment = BoxContainer.ALIGNMENT_CENTER
	_facts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_facts)
	var name: Label = _label(str(k.get("name", "")), &"LabelHeading")
	name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Straw held as an override so a long name stepped down to the body
	# size keeps it (screens round 4: the boss at 150% fell back to Candle).
	name.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.STRAW, UiKit.surface(&"oak")))  # [lane:screens]
	# Every killer's name in the card's Straw heading, a boss's too: the
	# attack under it is the one Flame line, so the two never merge
	# (screens round 3).
	_facts.add_child(name)
	var hit: Label = _label(str(_words.get("killing", "")).format({"attack": str(k.get("attack", "")), "damage": int(k.get("damage", 0))}), &"Label")
	hit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Hostile meaning (Ember red F3) lifted along its ramp to pass AA on
	# Soot: Flame F4, per the art bible 4.3 amendment of 2026-12-08.  # [lane:screens]
	hit.add_theme_color_override(&"font_color", UiPalette.semantic_text(&"hostile", UiKit.surface(&"oak")))  # [lane:screens]
	_facts.add_child(hit)
	var hp_line: Label = _label(str(_words.get("hp_before", "")).format({"hp": int(k.get("hp", 0)), "damage": int(k.get("damage", 0))}), &"LabelMicro")
	hp_line.set_meta(&"short", str(_words.get("hp_before_short", "")).format({"hp": int(k.get("hp", 0)), "damage": int(k.get("damage", 0))}))
	_facts.add_child(hp_line)
	var said: Array = k.get("state_words", []) if k.get("state_words") is Array else []
	_states = _label(ResultsKiller.sentence_case(", ".join(PackedStringArray(said)).to_lower()), &"LabelMicro")
	_states.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Honey: a context tag, not a crit, elite or coin (art bible 4.3; screens round 2).
	_states.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.HONEY, UiKit.surface(&"oak")))
	_states.visible = not said.is_empty()
	_facts.add_child(_states)
	_strip = _timeline()
	_facts.add_child(_strip)
	return row


# The one lesson, in ink on a parchment strip with a star.
func _advice_strip() -> PanelContainer:
	var advice: Dictionary = _recap.get("advice", {}) if _recap.get("advice") is Dictionary else {}
	_advice = PanelContainer.new()
	_advice.theme_type_variation = &"PanelParchment"
	_advice.add_theme_stylebox_override(&"panel", UiKit.plain_parchment(UiThemeBuilder.PANEL_CONTENT[&"parchment"]))
	_advice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiKit.use_ink(_advice)
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_advice.add_child(row)
	var star := PixelIcon.new()
	star.icon = &"star"
	star.custom_minimum_size = Vector2(10, 10)
	star.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(star)
	_advice_label = _label(str(advice.get("text", "")), &"LabelInk")
	_advice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_advice_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_advice_label.custom_minimum_size.x = 60
	row.add_child(_advice_label)
	_advice.visible = not str(advice.get("text", "")).is_empty()
	_advice.accessibility_name = str(_words.get("advice_a11y", "{text}")).format({"text": _advice_label.text})
	return _advice


# The last hits, oldest first, as one line of numbers after "Last hits":
# the killing hit in red. Each number names its hit when hovered.
func _timeline() -> HBoxContainer:
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override(&"separation", 3)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hits: Array = _recap.get("timeline", []) if _recap.get("timeline") is Array else []
	var surface: Color = UiKit.surface(&"oak")
	_strip_caption = _label(str(_words.get("timeline", "")), &"LabelMicro")
	_strip_caption.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.PEWTER, surface))
	strip.add_child(_strip_caption)
	var sep: String = str(_words.get("timeline_sep", ""))
	for i: int in hits.size():
		var h: Dictionary = hits[i]
		var last: bool = i == hits.size() - 1
		if i > 0 and sep != "":
			# A thin dot between hits, so the numbers read as a sequence
			# (screens round 2: "10 19 19 5 19" read as one cryptic run).
			var dot: Label = _label(sep, &"LabelMicro")
			dot.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.ASH, surface))
			dot.set_meta(&"dot", true)  # [lane:screens] trim_timeline drops it with its hit
			strip.add_child(dot)
		var n: Label = _label(str(int(h.get("damage", 0))), &"LabelMicro")
		n.add_theme_color_override(&"font_color", UiPalette.semantic_text(&"hostile", surface) if last else UiPalette.readable_on(UiPalette.BONE, surface))  # [lane:screens]
		n.tooltip_text = str(_words.get("timeline_hit", "")).format({"name": str(h.get("name", "")), "attack": str(h.get("attack", "")), "damage": int(h.get("damage", 0))})
		n.mouse_filter = Control.MOUSE_FILTER_PASS
		strip.add_child(n)
	strip.visible = not hits.is_empty()
	return strip


# The killer's own sprite held on its wind-up, else its procedural figure
# in the wind-up pose, else nothing (a hazard: the cold light alone).
func _build_figure(k: Dictionary) -> void:
	var entry: Dictionary = k.get("entry", {}) if k.get("entry") is Dictionary else {}
	if entry.is_empty():
		var heart := TextureRect.new()
		heart.texture = PixelIcon.make_texture(&"heart_cracked")
		heart.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		heart.stretch_mode = TextureRect.STRETCH_SCALE
		heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
		heart.name = &"Heart"
		_stage.add_child(heart)
		return
	var id: String = str(entry.get("art_id", entry.get("id", "")))
	var sprite: AnimatedSprite2D = SpriteLibrary.make_sprite(id) if id != "" else null
	if sprite != null:
		_drawn = _held(sprite, id)
		_drawn_cx = _held_centre_x(sprite, id)  # [lane:screens]
		_figure = sprite
	else:
		_art = ProceduralEnemyArt.new()
		_art.archetype = str(entry.get("id", id))
		_art.act = int(entry.get("act", 1))
		_art.elite = str(entry.get("tier", "")) == "elite"
		var body: Array = entry.get("body", [28, 44]) if entry.get("body") is Array else [28, 44]
		if body.size() == 2:
			_art.body_size = Vector2(float(body[0]), float(body[1]))
		_art.play(&"windup")
		_art.advance(0.2)
		_drawn = _art.body_size * 1.6
		_figure = _art
	_figure.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_stage.add_child(_figure)


## The scale a figure [param drawn] px is shown at in [param room]: the
## largest of [param scales] that fits, else (a boss taller than every
## step) the largest eighth that fits whole, so no limb is cut by the
## stage (screens round 5: the Warden's raised arm was).  # [lane:screens]
static func fit_scale(drawn: Vector2, room: Vector2, scales: Array) -> float:
	var k: float = ResultsKillerCard.figure_scale(drawn, room, scales)
	if drawn.x * k <= room.x and drawn.y * k <= room.y:
		return k
	if drawn.x <= 0.0 or drawn.y <= 0.0:
		return k
	var exact: float = minf(room.x / drawn.x, room.y / drawn.y)
	return maxf(floorf(exact * 8.0) / 8.0, 0.125) if exact >= 0.125 else exact


# The centre of the held frame's painted pixels, right of the anchor, in
# source pixels (0 when the pixels cannot be read).
static func _held_centre_x(sprite: AnimatedSprite2D, id: String) -> float:  # [lane:screens]
	var sf: SpriteFrames = sprite.sprite_frames
	if sf == null or not sf.has_animation(sprite.animation):
		return 0.0
	var tex: Texture2D = sf.get_frame_texture(sprite.animation, sprite.frame)
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return 0.0
	var used: Rect2i = img.get_used_rect()
	if used.size.x <= 0:
		return 0.0
	var spec: Dictionary = SpriteLibrary.spec(id)
	var cell: Array = spec.get("cell", [img.get_width(), img.get_height()])
	var anchor: Array = spec.get("anchor", [int(cell[0]) / 2, int(cell[1]) - 1])
	return (float(used.position.x) + float(used.size.x) * 0.5) - float(anchor[0])


# Holds [param sprite] on the last frame of its wind-up (idle when it has
# none) and returns the painted size of that frame.
static func _held(sprite: AnimatedSprite2D, id: String) -> Vector2:
	var sf: SpriteFrames = sprite.sprite_frames
	var anim: StringName = &"windup" if sf != null and sf.has_animation(&"windup") else &"idle"
	var cell: Array = SpriteLibrary.spec(id).get("cell", [96, 80])
	var fallback := Vector2(float(cell[0]), float(cell[1]))
	if sf == null or not sf.has_animation(anim) or sf.get_frame_count(anim) == 0:
		return fallback
	sprite.animation = anim
	sprite.frame = sf.get_frame_count(anim) - 1
	sprite.pause()
	var tex: Texture2D = sf.get_frame_texture(anim, sprite.frame)
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return fallback
	var used: Rect2i = img.get_used_rect()
	return Vector2(float(used.size.x), float(img.get_height() - used.position.y)) if used.size.x > 0 else fallback


func _place() -> void:
	if _stage == null:
		return
	var feet := Vector2(floorf(_stage.size.x * 0.5), _stage.size.y - FLOOR_PX)
	_stage.feet = feet
	if _figure != null:
		var layout: Dictionary = _cfg.get("layout", {}) if _cfg.get("layout") is Dictionary else {}
		var scales: Array = layout.get("figure_scales", [1.0]) if layout.get("figure_scales") is Array else [1.0]
		# A 4 px margin each side, so a wide figure never touches the frame.  # [lane:screens]
		var room := Vector2(_stage.size.x - 8.0, feet.y - 2.0)
		var k: float = fit_scale(_drawn, room, scales)
		# Enemies face the ledger, as on the killer card; the painted figure
		# (not its anchor) is centred in the stage (screens round 5).
		_figure.scale = Vector2(-k, k)
		_figure.position = Vector2(roundf(feet.x + _drawn_cx * k), feet.y)
	var heart: TextureRect = _stage.get_node_or_null(^"Heart") as TextureRect
	if heart != null and heart.texture != null:
		var s: Vector2 = heart.texture.get_size() * 3.0
		heart.size = s
		heart.position = Vector2(feet.x - s.x * 0.5, feet.y - s.y - 6.0).floor()
	_stage.queue_redraw()


func _apply() -> void:
	if _stage == null:
		return
	modulate.a = clampf(reveal / CARD_IN, 0.0, 1.0)
	var lit: float = clampf((reveal - CARD_IN) / (1.0 - CARD_IN), 0.0, 1.0)
	var step: float = floorf(lit * 4.0) / 4.0
	for n: Node in _stage.get_children():
		if n is CanvasItem:
			(n as CanvasItem).modulate = Color(step, step, step, 1.0)
	_stage.light = lit
	_facts.modulate.a = lit
	# The lesson and the strip land once the figure is lit.
	var late: float = clampf((lit - 0.5) * 2.0, 0.0, 1.0)
	_advice.modulate.a = late
	_top.modulate.a = late


func _a11y(caption: String, k: Dictionary) -> String:
	var parts := PackedStringArray([caption, str(k.get("name", "")),
		str(_words.get("killing", "")).format({"attack": str(k.get("attack", "")), "damage": int(k.get("damage", 0))}),
		str(_words.get("hp_before", "")).format({"hp": int(k.get("hp", 0)), "damage": int(k.get("damage", 0))})])
	var advice: Dictionary = _recap.get("advice", {}) if _recap.get("advice") is Dictionary else {}
	if advice.has("text"):
		parts.append(str(_words.get("advice_a11y", "{text}")).format({"text": str(advice["text"])}))
	var list := PackedStringArray()
	for h: Variant in _recap.get("timeline", []):
		if h is Dictionary:
			list.append(str((h as Dictionary).get("damage", 0)))
	if not list.is_empty():
		parts.append(str(_words.get("timeline_a11y", "{list}")).format({"list": ", ".join(list)}))
	return ". ".join(parts)
