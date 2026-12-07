class_name ClassCard
extends PanelContainer
## One class on the class select screen ([ClassSelectScreen]): a card in
## the kit's card frame with the class's name in the title font, its
## one-line identity, its idle sprite on a small dark stage (animated, a
## whole-number scale, nearest), and beside it the health, starting weapon
## and spell with their icons, then the trait. A locked class is a dark
## silhouette with a hint of how to meet them and no kit.
##
## The card is focusable and behaves as a button: hover is focus, and
## accept, a click or a tap presses it. Focus lights the frame, lifts the
## card a few whole pixels and plays the sprite's flourish once; Reduce
## motion keeps the light and drops the lift. What a press means is the
## screen's business, not the card's.
## [codeblock]
## var card := ClassCard.new(model.card("hedge_witch"), cfg)
## card.pressed.connect(_on_card_pressed.bind(card))
## slot.add_child(card)
## [/codeblock]

## The card was pressed (accept, click or tap).
signal pressed

## Side of a kit row's icon, viewport px (IconLibrary.SIZE_CARD).
const ICON_PX: int = 24
const LIT_FRAME_FALLBACK: String = "common"

## The card data (see [method ClassSelectModel.card]).
var data: Dictionary = {}
## Extra pixels the card is raised right now (the screen's slot reads it).
var lift: int = 0:
	set(value):
		if lift != value:
			lift = value
			_place()

var _cfg: Dictionary = {}
var _sprite: AnimatedSprite2D
var _lift_tween: Tween
var _lit: bool = false
var _pressed_inside: bool = false


## [param card] is a [method ClassSelectModel.card]; [param cfg] is balance
## ui.class_select (sprite scale and crop, lifts and timings).
func _init(card: Dictionary = {}, cfg: Variant = null) -> void:
	data = card
	_cfg = cfg if cfg is Dictionary else {}
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	name = StringName("Card_" + str(data.get("id", "")))
	accessibility_name = str(data.get("accessibility", data.get("name", "")))
	custom_minimum_size = Vector2(card_width(_cfg, UiThemeBuilder.live_text_pct()), 0)
	UiKit.use_ink(self)
	_build()
	_restyle()
	focus_entered.connect(_on_focus_entered)
	focus_exited.connect(_on_focus_exited)
	mouse_entered.connect(_on_mouse_entered)


## The class this card shows.
func class_id() -> String:
	return str(data.get("id", ""))


## True when the card shows a locked class.
func is_locked() -> bool:
	return bool(data.get("locked", false))


## Plays the sprite's flourish once (the class's own, from
## ui.class_select.cards), then returns to idle. Does nothing for a locked
## class or a sprite without that animation. Returns true when it played.
func flourish() -> bool:
	var anim := StringName(str(data.get("flourish", "")))
	if _sprite == null or is_locked() or anim == &"" or not _sprite.sprite_frames.has_animation(anim):
		return false
	_sprite.play(anim)
	return true


## A short sideways shake in whole pixels: the card can not be chosen.
## Nothing moves under Reduce motion.
func shake() -> void:
	if _reduced():
		return
	var px: int = int(_cfg.get("denied_shake_px", 2))
	var secs: float = float(_cfg.get("denied_s", 0.2))
	var t: Tween = create_tween()
	for dx: int in [-px, px, -px, 0]:
		t.tween_callback(func() -> void: _shift_x(dx))
		t.tween_interval(secs / 4.0)


## Raises the card [param px] whole pixels over [param secs], one pixel at
## a time (at once when [param secs] is 0 or under Reduce motion, where the
## card never lifts at all).
func lift_to(px: int, secs: float) -> void:
	if _lift_tween != null and _lift_tween.is_valid():
		_lift_tween.kill()
	if _reduced():
		lift = 0
		return
	if secs <= 0.0 or px == lift:
		lift = px
		return
	_lift_tween = create_tween()
	_lift_tween.tween_method(func(v: float) -> void: lift = roundi(v), float(lift), float(px), secs)


## The card's width in viewport px at Text size [param text_pct]:
## ui.class_select.card_w, widened by large_text_card_scale when the text is
## larger than 100% so the kit's words keep to whole lines (the screen then
## shrinks to fit, [UiFit]).
static func card_width(cfg: Dictionary, text_pct: int) -> float:
	var w: float = float(cfg.get("card_w", 286))
	if text_pct > 100:
		w *= maxf(1.0, float(cfg.get("large_text_card_scale", 1.3)))
	return roundf(w)


## How the frame looks for the card's state: [code][rarity, lit, disabled][/code].
## A locked card is the kit's disabled card and never lights.
static func frame_for(card: Dictionary, focused: bool) -> Array:
	if bool(card.get("locked", false)):
		return [LIT_FRAME_FALLBACK, false, true]
	return [str(card.get("frame", LIT_FRAME_FALLBACK)), focused, false]


func _gui_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept") and not event.is_echo():
		accept_event()
		pressed.emit()
		return
	var mb := event as InputEventMouseButton
	if mb == null or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	accept_event()
	if mb.pressed:
		_pressed_inside = true
		grab_focus()
	elif _pressed_inside:
		_pressed_inside = false
		if Rect2(Vector2.ZERO, size).has_point(mb.position):
			pressed.emit()


func _draw() -> void:
	# The shared focus ring (FocusPulse breathes it and redraws the owner).
	if has_focus():
		var t: Theme = UiKit.shared_theme()
		if t != null and t.has_stylebox(&"focus", &"LineEdit"):
			draw_style_box(t.get_stylebox(&"focus", &"LineEdit"), Rect2(Vector2.ZERO, size))


func _on_mouse_entered() -> void:
	# Hover is focus (one highlight for mouse, pad, keys and touch).
	if not has_focus() and focus_mode != Control.FOCUS_NONE:
		grab_focus()


func _on_focus_entered() -> void:
	_lit = true
	_restyle()
	lift_to(int(_cfg.get("focus_lift_px", 3)) if not is_locked() else 0, float(_cfg.get("lift_s", 0.08)))
	flourish()
	queue_redraw()


func _on_focus_exited() -> void:
	_lit = false
	_restyle()
	lift_to(0, float(_cfg.get("lift_s", 0.08)))
	queue_redraw()


func _restyle() -> void:
	var f: Array = frame_for(data, _lit)
	add_theme_stylebox_override(&"panel", UiKit.card_style(str(f[0]), bool(f[1]), bool(f[2])))


# The card fills its slot (a plain Control the screen lays out) and rides
# up inside it by the lift, so the row never reflows.
func _place() -> void:
	offset_top = -lift
	offset_bottom = -lift


func _shift_x(dx: int) -> void:
	offset_left = dx
	offset_right = dx


func _reduced() -> bool:
	return AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())


# ------------------------------------------------------------------ build

func _build() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(col)
	# The name, in the title font (blackletter at 2x: the typography rule).
	var title := Label.new()
	title.name = &"Name"
	title.text = str(data.get("name", ""))
	title.theme_type_variation = &"LabelTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# The blackletter's line box carries air above its capitals and below
	# its descenders; the holder trims it so the name sits close to the rail.
	var trim: int = int(_cfg.get("name_trim_px", 4))
	var holder := Control.new()
	holder.name = &"NameHolder"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(holder)
	holder.add_child(title)
	title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = -trim
	var fit_name := func() -> void:
		holder.custom_minimum_size = Vector2(0, maxf(0.0, title.get_combined_minimum_size().y - trim * 2))
	title.minimum_size_changed.connect(fit_name)
	fit_name.call()
	var tagline := _text(str(data.get("tagline", "")), &"LabelInk")
	tagline.name = &"Tagline"
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(tagline)
	var mid := HBoxContainer.new()
	mid.add_theme_constant_override(&"separation", 8)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(mid)
	mid.add_child(_stage())
	var kit := VBoxContainer.new()
	kit.name = &"Kit"
	kit.add_theme_constant_override(&"separation", 3)
	kit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kit.alignment = BoxContainer.ALIGNMENT_CENTER
	kit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid.add_child(kit)
	if not is_locked():
		kit.add_child(_row(PixelIcon.make_texture(&"heart"), str(data.get("health", "")), &"Health"))
		var weapon: Dictionary = data.get("weapon", {})
		kit.add_child(_row(IconLibrary.texture_or_fallback(&"weapon", str(weapon.get("id", ""))), str(weapon.get("name", "")), &"Weapon"))
		var spell: Dictionary = data.get("spell", {})
		var spell_id: String = str(spell.get("id", ""))
		var spell_row: Control = _row(IconLibrary.texture_or_fallback(&"spell", spell_id) if not spell_id.is_empty() else null,
			str(spell.get("name", "")), &"Spell")
		if spell_id.is_empty():
			spell_row.modulate.a = 0.7
		kit.add_child(spell_row)
		var trait_d: Dictionary = data.get("trait", {})
		if not str(trait_d.get("name", "")).is_empty():
			kit.add_child(_row(PixelIcon.make_texture(StringName(str(trait_d.get("icon", "star")))), str(trait_d.get("name", "")), &"Trait"))
			var about := _text(str(trait_d.get("text", "")), &"LabelInk")
			about.name = &"TraitText"
			col.add_child(about)
	# The note keeps its row on every card, so the cards line up.
	var note := _text(str(data.get("note", "")), &"LabelInkMicro")
	note.name = &"Note"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	col.add_child(note)
	if bool(data.get("current", false)):
		var tick := TextureRect.new()
		tick.name = &"Tick"
		tick.texture = PixelIcon.make_texture(&"tick")
		tick.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tick.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tick.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		tick.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		tick.grow_vertical = Control.GROW_DIRECTION_BEGIN
		note.add_child(tick)


# The sprite's little stage: a dark inset window that clips a crop of the
# sprite cell, the feet on its floor.
func _stage() -> Control:
	var well := PanelContainer.new()
	well.name = &"Stage"
	well.theme_type_variation = &"PanelInset"
	well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var scale_k: int = maxi(1, int(_cfg.get("sprite_scale", 2)))
	var crop: Rect2 = crop_rect(_cfg.get("sprite_crop"))
	var view := Control.new()
	view.name = &"View"
	view.clip_contents = true
	view.custom_minimum_size = crop.size * scale_k
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.add_child(view)
	var entity: String = str(data.get("entity", ""))
	_sprite = SpriteLibrary.make_sprite(entity)
	if _sprite == null:
		return well
	_sprite.name = &"Sprite"
	_sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	_sprite.scale = Vector2(scale_k, scale_k)
	_sprite.position = sprite_origin(SpriteLibrary.spec(entity), crop, scale_k)
	_sprite.animation_finished.connect(_back_to_idle)
	if is_locked():
		# A dark shape and nothing more: flat colour, held on one frame.
		_sprite.modulate = silhouette_colour(str(_cfg.get("silhouette", "INK")))
		_sprite.pause()
	view.add_child(_sprite)
	return well


func _back_to_idle() -> void:
	if _sprite != null and _sprite.sprite_frames.has_animation(&"idle"):
		_sprite.play(&"idle")


## The part of the sprite cell the stage shows, from balance
## ui.class_select.sprite_crop ([x, y, w, h]); a sensible window around the
## hero when the value is missing or malformed.
static func crop_rect(value: Variant) -> Rect2:
	if value is Array and (value as Array).size() == 4:
		var a: Array = value
		var r := Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
		if r.size.x >= 1.0 and r.size.y >= 1.0:
			return r
	return Rect2(40, 14, 58, 66)


## Where the sprite node sits in the stage so the crop [param crop] of its
## cell fills the view at [param scale_k]: the node origin is the anchor
## column on the cell's bottom row ([method SpriteLibrary.offset]).
static func sprite_origin(spec: Dictionary, crop: Rect2, scale_k: int) -> Vector2:
	var cell: Array = spec.get("cell", [128, 80])
	var anchor: Array = spec.get("anchor", [int(cell[0]) / 2, int(cell[1]) - 1])
	return Vector2((float(anchor[0]) - crop.position.x) * scale_k, (float(cell[1]) - crop.position.y) * scale_k)


## The colour a locked class's sprite is multiplied by, dark enough that
## only its shape is left: the UiPalette constant named
## [param palette_name], Ink for an unknown name.
static func silhouette_colour(palette_name: String) -> Color:
	var v: Variant = (UiPalette as Script).get_script_constant_map().get(palette_name)
	return v if v is Color else UiPalette.INK


func _row(icon: Texture2D, text: String, row_name: StringName) -> Control:
	var row := HBoxContainer.new()
	row.name = row_name
	row.add_theme_constant_override(&"separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := TextureRect.new()
	pic.texture = icon
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	pic.custom_minimum_size = Vector2(ICON_PX, ICON_PX)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(pic)
	var label := _text(text, &"LabelInk")
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	return row


func _text(text: String, variation: StringName) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(40, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
