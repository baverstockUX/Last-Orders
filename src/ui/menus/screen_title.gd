class_name ScreenTitle
extends RefCounted
## The one title style for every screen (polish round 3): the kit's header
## ribbon (art bible 7) with the title on it, as the level-up and Spoils
## panels show it. Panels hang it across the top rail of their frame like a
## banner nailed to a sign; full-screen node scenes pin it at the top left.
## Text size and font come from theme variations only (decision 1), so the
## font switch in data/balance/ui.json reaches every title.
## [codeblock]
## var ribbon: PanelContainer = ScreenTitle.ribbon("Brenna's Forge")
## ScreenTitle.hang(self, ribbon, frame_rect)     # centred on the frame's top rail
## [/codeblock]

## The Label variation for titles on a ribbon: the Kit lane's ribbon heading
## when the shared theme has it, else the heading role.
const VARIATIONS: Array[StringName] = [&"LabelRibbon", &"LabelHeading"]
## How far a hung ribbon rises above the frame's top edge, as a share of its
## height (half: the banner straddles the rail).
const HANG_SHARE: float = 0.5

## Ribbon moods: Hearthlight for the tavern and good news, Blood for Spoils
## and boss rewards (UiKit.RIBBONS: red keeps meaning harm).
const MOOD_HEARTH: StringName = &"hearth"
const MOOD_BLOOD: StringName = &"blood"


## A header ribbon reading [param text] in [param mood]. Ignores the mouse,
## so it never blocks a tap on the frame under it.
static func ribbon(text: String, mood: StringName = MOOD_HEARTH) -> PanelContainer:
	var p := PanelContainer.new()
	p.name = &"ScreenTitle"
	p.theme_type_variation = UiKit.ribbon_type(mood)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Label.new()
	l.name = &"Text"
	l.text = text
	l.theme_type_variation = label_variation()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override(&"font_color", text_colour(mood))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return p


## The Label variation titles use (see [constant VARIATIONS]).
static func label_variation() -> StringName:
	var t: Theme = UiKit.shared_theme()
	for v: StringName in VARIATIONS:
		if t != null and t.is_type_variation(v, &"Label"):
			return v
	return &"LabelHeading"


## The title colour on a ribbon of [param mood]: Spark, made readable on the
## ribbon's cloth.
static func text_colour(mood: StringName) -> Color:
	var face: Color = UiKit.surface(&"ribbon" if mood == MOOD_BLOOD else &"ribbon_hearth")
	return UiPalette.readable_on(UiPalette.SPARK, face)


## The text shown on [param title] (a [method ribbon]).
static func text_of(title: Control) -> String:
	var l: Label = title.get_node_or_null(^"Text") as Label
	return l.text if l != null else ""


## Where a ribbon of [param ribbon_size] hangs on a frame at
## [param frame_rect]: centred on it, straddling its top edge, on whole
## pixels.
static func hang_position(frame_rect: Rect2, ribbon_size: Vector2) -> Vector2:
	var x: float = frame_rect.position.x + (frame_rect.size.x - ribbon_size.x) * 0.5
	var y: float = frame_rect.position.y - ribbon_size.y * HANG_SHARE
	return Vector2(x, y).round()


## How far [param title] (a hung ribbon) rises above its frame's top edge,
## viewport px: the room a screen must keep above the frame.
static func rise(title: Control) -> int:
	return ceili(title.get_combined_minimum_size().y * HANG_SHARE)


## Where a ribbon of [param ribbon_size] is pinned on a frame at
## [param frame_rect]: [param inset] px in from the frame's left edge,
## straddling its top edge, on whole pixels (full-screen node scenes, whose
## right end holds the action buttons).
static func pin_position(frame_rect: Rect2, ribbon_size: Vector2, inset: float = 16.0) -> Vector2:
	return Vector2(frame_rect.position.x + inset, frame_rect.position.y - ribbon_size.y * HANG_SHARE).round()


## Adds [param title] to [param parent] and keeps it pinned at the left of
## the frame at [param frame_rect] (see [method pin_position]) whenever its
## size changes.
static func pin(parent: Control, title: PanelContainer, frame_rect: Rect2, inset: float = 16.0) -> void:
	parent.add_child(title)
	var place := func() -> void:
		var s: Vector2 = title.get_combined_minimum_size()
		title.size = s
		title.position = pin_position(frame_rect, s, inset)
	title.minimum_size_changed.connect(place)
	place.call()


## The room a hung ribbon takes inside the frame, below its top edge (the
## frame's content should start under it), viewport px.
static func inner_drop(ribbon_size: Vector2) -> int:
	return ceili(ribbon_size.y * (1.0 - HANG_SHARE))


## Adds [param title] to [param parent] and keeps it hung on the frame at
## [param frame_rect] (in [param parent]'s coordinates) whenever its size
## changes, for example when the text size setting grows the label.
static func hang(parent: Control, title: PanelContainer, frame_rect: Rect2) -> void:
	parent.add_child(title)
	var place := func() -> void:
		var s: Vector2 = title.get_combined_minimum_size()
		title.size = s
		title.position = hang_position(frame_rect, s)
	title.minimum_size_changed.connect(place)
	place.call()


## Hangs a ribbon reading [param text] on the top rail of [param frame], a
## panel that a container lays out (a modal centred on screen), and returns
## it. The ribbon sits under a plain Control that becomes the first child of
## [param column] (the frame's content box): the column leaves room for the
## part of the ribbon inside the frame, and the ribbon moves, swings and
## hides with the frame.
## [codeblock]
## var ribbon := ScreenTitle.crown(panel, box, "Paused")
## [/codeblock]
static func crown(frame: Control, column: Container, text: String, mood: StringName = MOOD_HEARTH) -> PanelContainer:
	var head := Control.new()
	head.name = &"TitleHead"
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(head)
	column.move_child(head, 0)
	var title: PanelContainer = ribbon(text, mood)
	head.add_child(title)
	var place := func() -> void:
		var s: Vector2 = title.get_combined_minimum_size()
		title.size = s
		# The frame in the head's coordinates: the head is the column's first
		# child, the column sits at the frame's content margins.
		var origin: Vector2 = column.position + head.position
		title.position = hang_position(Rect2(-origin, frame.size), s)
		head.custom_minimum_size = Vector2(0, head_height(s, column.position.y))
	title.minimum_size_changed.connect(place)
	frame.resized.connect(place)
	column.resized.connect(place)
	place.call()
	return title


## Height of the room a crowned frame's column keeps for a ribbon of
## [param ribbon_size] when the column starts [param content_top] px below
## the frame's top edge (the ribbon's lower edge may sit a few px into the
## first row's air).
static func head_height(ribbon_size: Vector2, content_top: float) -> float:
	return maxf(0.0, float(inner_drop(ribbon_size)) - content_top - 4.0)
