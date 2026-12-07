extends Control
## Composition root of the run results screen (architecture 6.1 id
## [code]run_results[/code]; foundation-api.md 6.5). Reads
## [code]RunState.data.last_result[/code], which survives the deletion of
## run.json, and shows the outcome, depth, kills, gold and Embers earned on a
## ledger page, then returns to the tavern.
##
## Built from the UI kit (art bible 7): the burnt kit parchment for the page,
## dark ink text, the kit rule under the heading, an inset box for the
## Embers, a wax seal drawn on whole pixels and the kit primary button. The
## table under the page is drawn on the 640x360 grid in palette steps.
##
## As it opens it plays the run's stinger ([StingerChoice]): the falling
## lute of "stinger_defeat" after a death, the flourish of "stinger_victory"
## after a win (once: the cue's min_interval_s stops a repeat when the
## ending has just played it), nothing after an abandoned run. The scene
## keeps the run's music (balance.audio.scene_music "keep");
## [method AudioDirector.play_stinger] ducks it under the stinger.
##
## Debug builds routed here with no result show a sample night; with
## [code]--shot=<png> --seconds=<s>[/code] they save a screenshot and quit
## ([code]--demo=victory[/code] or [code]--demo=abandon[/code] pick the outcome).

## The ledger page, game px (its top leaves room for the title ribbon,
## which rises above the page's edge).
const PAGE := Rect2(150, 22, 340, 292)
## Gap between ledger lines (px): the pixel body font is short, so the
## lines get a little air instead of a hole above the payout.
const ROW_SEP: int = 2
## The "Back to the tavern" button, game px (clear of the key hints, which
## sit at the right edge of the bottom strip).
const BUTTON_RECT := Rect2(235, 322, 170, 26)

var _result: Dictionary = {}
var _page: PanelContainer
var _embers_label: Label
var _seal: ResultsSeal
var _button: Button
var _embers_shown: float = 0.0


func _ready() -> void:
	RunState.flow.credit_if_ended()
	_result = RunState.data.last_result
	if _result.is_empty():
		if not OS.is_debug_build():
			# Called while the router is still fading this scene in: wait, or
			# the request is refused and the screen stays empty.
			while SceneRouter.is_transitioning():
				await get_tree().process_frame
			SceneRouter.go(&"tavern")
			return
		_result = _demo_result(RunShot.arg("demo"))
	_build()
	AudioDirector.play_stinger(StingerChoice.for_outcome(str(_result.get("outcome", StingerChoice.OUTCOME_DEATH))))
	_show_class_reveal()
	RunShot.arm(self)


# After the ending, the class the finished story unlocked
# (veterans-and-classes.md rule 8). Debug: --demo=reveal shows it.
func _show_class_reveal() -> void:
	var demo: String = "hedge_witch" if OS.is_debug_build() and RunShot.arg("demo") == "reveal" else ""
	var card: RevealCard = LegacyCards.class_reveal(GameData.db, Profile.data, demo)
	if card == null:
		return
	add_child(card)
	card.closed.connect(func() -> void: _button.grab_focus())
	if demo.is_empty():
		SaveService.request_save(&"class_reveal")


func _demo_result(kind: String) -> Dictionary:
	var outcome: String = kind if kind in ["victory", "abandon"] else "death"
	return {"outcome": outcome, "act": 3 if outcome == "victory" else 2, "row": 8 if outcome == "victory" else 4,
		"nodes": 27 if outcome == "victory" else 12, "level": 9 if outcome == "victory" else 5,
		"kills": 131 if outcome == "victory" else 46, "gold": 372 if outcome == "victory" else 148,
		"embers": 241 if outcome == "victory" else 52, "embers_rooms": 193 if outcome == "victory" else 40,
		"embers_gold": 18 if outcome == "victory" else 7, "embers_tip": 5, "seed_code": "4F2A9C1E", "tale_id": "missing_brewer",
		"tale_completed": outcome == "victory", "first_tale_completion": false,
		"relic_ids": ["weighted_die", "tavern_tankard", "gamblers_thumb_ring"], "bosses": 3 if outcome == "victory" else 1}


## The heading, subheading and ledger rows for [param result] (pure, for
## tests). [param act_name] and [param tale_name] come from the data.
static func ledger(result: Dictionary, act_name: String, tale_name: String) -> Dictionary:
	var outcome: String = str(result.get("outcome", "death"))
	var heads: Dictionary = {"death": "The night ends", "victory": "The hand is won", "abandon": "You leave the table"}
	var subs: Dictionary = {
		"death": "You fell in %s" % act_name, "victory": "The House pays out, for once",
		"abandon": "You walked out of %s" % act_name,
	}
	var act: int = int(result.get("act", 1))
	var depth: String = "Act %s, row %d" % [MapView._roman(act), int(result.get("row", 0))]
	if int(result.get("row", 0)) == 0:
		depth = "Act %s, the stairs" % MapView._roman(act)
	var rows: Array = [
		["Depth", depth],
		["Rooms walked", str(int(result.get("nodes", 0)))],
		["Level reached", str(int(result.get("level", 1)))],
		["Foes felled", str(int(result.get("kills", 0)))],
		["Bosses beaten", str(int(result.get("bosses", 0)))],
		["Gold in hand", str(int(result.get("gold", 0)))],
		["Relics carried", str((result.get("relic_ids", []) as Array).size())],
	]
	if tale_name != "":
		rows.append(["Tonight's Tale", "%s%s" % [tale_name, ", told" if result.get("tale_completed", false) else ""]])
	return {"heading": str(heads.get(outcome, heads["death"])), "sub": str(subs.get(outcome, subs["death"])), "rows": rows}


## The Embers breakdown line for [param result]: rooms, gold, Mara's tip and
## any bonus (the rest of the total).
static func embers_parts(result: Dictionary) -> String:
	var rooms_e: int = int(result.get("embers_rooms", 0))
	var gold_e: int = int(result.get("embers_gold", 0))
	var tip_e: int = int(result.get("embers_tip", 5))
	var bonus_e: int = maxi(0, int(result.get("embers", 0)) - rooms_e - gold_e - tip_e)
	var parts: String = "Rooms %d   Gold %d   Mara's tip %d" % [rooms_e, gold_e, tip_e]
	if bonus_e > 0:
		parts += "   Bonus %d" % bonus_e
	return parts


func _build() -> void:
	theme = UiKit.shared_theme()
	var table := NodeBackdrop.new()
	table.results = true
	table.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(table)
	var act_name: String = str(MapGenerator.new(GameData.db).act_entry(int(_result.get("act", 1))).get("name", ""))
	var tale_name: String = str(GameData.db.tale(str(_result.get("tale_id", ""))).get("name", ""))
	var text: Dictionary = ledger(_result, act_name, tale_name)
	_page = PanelContainer.new()
	var burnt: StringName = &"PanelParchmentBurnt"
	_page.theme_type_variation = burnt if theme.has_stylebox(&"panel", burnt) else &"PanelParchment"
	_page.position = PAGE.position
	_page.custom_minimum_size = PAGE.size
	_page.size = PAGE.size
	UiKit.use_ink(_page)
	add_child(_page)
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 2)
	_page.add_child(col)
	# The one title style: the kit's ribbon across the page's top edge,
	# Blood when the night was lost, Hearthlight otherwise.
	var mood: StringName = ScreenTitle.MOOD_BLOOD if str(_result.get("outcome", "death")) == "death" else ScreenTitle.MOOD_HEARTH
	ScreenTitle.crown(_page, col, str(text["heading"]), mood)
	var sub: Label = _label(str(text["sub"]), &"LabelMicro")
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)
	col.add_child(UiKit.divider())
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", ROW_SEP)
	col.add_child(rows)
	for r: Array in text["rows"]:
		rows.add_child(_row(str(r[0]), str(r[1])))
	# The payout follows the ledger straight away; the page's spare height
	# goes above the seal, like the space left for a signature.
	col.add_child(_embers_box())
	var footer: HBoxContainer = _footer()
	footer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(footer)
	_button = Button.new()
	_button.theme_type_variation = &"ButtonPrimary"
	_button.text = "Back to the tavern"
	_button.accessibility_name = "Back to the tavern"
	_button.position = BUTTON_RECT.position
	_button.custom_minimum_size = BUTTON_RECT.size
	_button.size = BUTTON_RECT.size
	_button.focus_neighbor_left = _button.get_path_to(_button)
	_button.focus_neighbor_right = _button.get_path_to(_button)
	_button.focus_neighbor_top = _button.get_path_to(_button)
	_button.focus_neighbor_bottom = _button.get_path_to(_button)
	_button.pressed.connect(_on_continue)
	# Corner close button on the ledger page, cancel and the back gesture
	# all go back to the tavern; a tap beside the page does nothing (the
	# night's tally is worth reading).
	ModalCloser.attach(self, _page, _on_continue, CloseRules.new(true, CloseRules.Outside.PASS))
	add_child(_button)
	_button.grab_focus()
	_count_up()


func _label(value: String, variation: StringName) -> Label:
	var l := Label.new()
	l.theme_type_variation = variation
	l.text = value
	return l


# One ledger line: label, a dotted leader, the value.
func _row(label: String, value: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 4)
	# Ledger lines in Soot ink at the micro size (the micro variation
	# alone would turn them Dark oak).
	var name_label: Label = _label(label, &"LabelMicro")
	name_label.add_theme_color_override(&"font_color", UiPalette.SOOT)
	row.add_child(name_label)
	var leader := ResultsLeader.new()
	leader.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(leader)
	var v: Label = _label(value, &"LabelMicro")
	v.add_theme_color_override(&"font_color", UiPalette.SOOT)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(v)
	return row


# The Embers earned, on a dark inset so the count reads as the payout.
func _embers_box() -> PanelContainer:
	var box := PanelContainer.new()
	box.theme_type_variation = &"PanelInset"
	# Light text again inside the dark inset (the page turns labels to ink).
	box.theme = UiKit.shared_theme()
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 0)
	box.add_child(col)
	var top := HBoxContainer.new()
	top.add_theme_constant_override(&"separation", 4)
	col.add_child(top)
	var icon := PixelIcon.new()
	icon.icon = &"ember"
	icon.custom_minimum_size = Vector2(14, 14)
	top.add_child(icon)
	var caption: Label = _label("Embers earned", &"Label")
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(caption)
	_embers_label = _label("0", &"LabelNumber")
	_embers_label.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.GOLD, UiKit.surface(&"inset")))
	top.add_child(_embers_label)
	var parts: Label = _label(embers_parts(_result), &"LabelMicro")
	parts.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.BONE, UiKit.surface(&"inset")))
	col.add_child(parts)
	return box


# Seed code at the left, the wax seal at the right.
func _footer() -> HBoxContainer:
	var row := HBoxContainer.new()
	var seed_label: Label = _label("Seed %s" % str(_result.get("seed_code", "")), &"LabelMicro")
	seed_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seed_label.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(seed_label)
	_seal = ResultsSeal.new()
	_seal.outcome = str(_result.get("outcome", "death"))
	_seal.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(_seal)
	return row


# Counts the Embers up, then stamps the seal; with Reduce motion both land
# at once.
func _count_up() -> void:
	var total: float = float(_result.get("embers", 0))
	if AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings()):
		_set_embers(total)
		_seal.stamp = 1.0
		return
	var t := create_tween()
	t.tween_interval(0.35)
	t.tween_method(_set_embers, 0.0, total, 1.1).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	t.tween_property(_seal, "stamp", 1.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _set_embers(value: float) -> void:
	_embers_shown = value
	_embers_label.text = str(roundi(value))


func _on_continue() -> void:
	if _button.disabled:
		return
	_button.disabled = true
	SceneRouter.go(&"tavern")


## Dotted leader between a ledger label and its value: one pixel every
## three, on the text's baseline.
class ResultsLeader:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(8, 1)

	func _draw() -> void:
		var y: float = floorf(size.y * 0.5 + 3.0)
		var x: float = 0.0
		while x < size.x:
			draw_rect(Rect2(x, y, 1, 1), UiPalette.TAN)
			x += 3.0


## The wax seal stamped on the ledger: a scalloped Blood disc with the
## outcome glyph (crown for a win, cracked heart for a death, a cross for
## leaving), drawn as whole-pixel stepped discs. [member stamp] runs 0 to 1
## as it lands.
class ResultsSeal:
	extends Control

	const R: int = 13

	var outcome: String = "death"
	var stamp: float = 0.0:
		set(v):
			stamp = v
			queue_redraw()
	var _glyph: Texture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(R * 2 + 6, R * 2 + 6)
		var id: StringName = {"victory": &"crown", "abandon": &"cross"}.get(outcome, &"heart_cracked")
		var img: Image = PixelIcon.make_image(id)
		if img != null:
			for y: int in img.get_height():
				for x: int in img.get_width():
					var px: Color = img.get_pixel(x, y)
					if px.a > 0.5:
						# Dark outline and crack pixels stay dark, the rest is gilt.
						img.set_pixel(x, y, UiPalette.WINE if px.get_luminance() < 0.2 else UiPalette.SPARK)
			_glyph = ImageTexture.create_from_image(img)

	func _draw() -> void:
		if stamp <= 0.0:
			return
		var c := Vector2i(int(size.x * 0.5), int(size.y * 0.5))
		var r: int = maxi(1, roundi(R * minf(stamp, 1.15)))
		for i: int in 10:
			var p: Vector2 = Vector2(c) + Vector2.from_angle(TAU * i / 10.0) * r * 0.85
			_disc(Vector2i(p.round()), maxi(1, roundi(r * 0.3)), UiPalette.BLOOD)
		_disc(c, r, UiPalette.BLOOD)
		_disc(c, maxi(1, r - 3), UiPalette.WINE)
		if stamp > 0.9 and _glyph != null:
			draw_texture(_glyph, Vector2(c) - (_glyph.get_size() * 0.5).floor())

	func _disc(c: Vector2i, r: int, colour: Color) -> void:
		for dy: int in range(-r, r + 1):
			var half: int = int(floor(sqrt(float(r * r - dy * dy))))
			draw_rect(Rect2(c.x - half, c.y + dy, half * 2 + 1, 1), colour)
