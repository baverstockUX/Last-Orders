extends Control
## Composition root of the Treasure node (scene id "treasure", run-economy.md
## "Treasure node"). A chest drawn in code. A locked chest offers Pick the
## lock (Finesse) or Force it (Might), each showing DC, the natural needed and
## the odds; the roll goes through the roll panel contract, a failure springs
## the needle trap (Wits save, also through the panel). The chest opens either
## way, banks its gold, and offers its relic, and any scroll or weapon, to Take
## or leave. Continue calls [code]RunState.flow.complete_node({"opened": true})[/code].
## State is saved in [code]RunData.node_state["treasure"][/code] after each step.
##
## Debug: [code]-- --route=treasure --demo --act=N --locked|--unlocked --auto=finesse|might|open|take
## --relic=<id> --scroll=<id> --weapon=<id> --shot=<png> --seconds=N[/code]
## (take: opens the chest, then takes its relic, for the reveal's evidence).

const LOCK_STATS: Array[StringName] = [&"finesse", &"might"]
const OFFER_KINDS: Array[StringName] = [&"relic", &"scroll", &"weapon"]
const OFFER_SIZE := Vector2(196, 100)
## Widest an offer card grows when the chest holds fewer than three offers.
const OFFER_MAX_W: float = 280.0
## The chest scene; the caption and the offers sit below its frame.
const VIEW_RECT := Rect2(15, 32, 610, 140)

var _db: GameDb
var _run: RunData
var _demo: bool = false
var _chest: TreasureRoll
var _view: ChestView
var _panel: VBoxContainer
var _caption: Label
var _status: Label
var _toast: Label
var _busy: bool = false
var _closer: ModalCloser


func _ready() -> void:
	_db = GameData.db
	_demo = NodeUiKit.ensure_demo_run(_db)
	_run = RunState.data
	NodeUiKit.apply_theme(self)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_chest = TreasureRoll.new(_db, Rng.streams, _run, Profile.data, NodeUiKit.stat_provider(_run, _demo))
	_chest.open_node(_run.node_state.get("treasure", {}))
	var args: Dictionary = NodeUiKit.user_args()
	if OS.is_debug_build() and args.has("locked") and not bool(_chest.state.get("opened", false)):
		_chest.state["locked"] = true
	elif OS.is_debug_build() and args.has("unlocked") and not bool(_chest.state.get("opened", false)):
		_chest.state["locked"] = false
	# Debug only (evidence shots): --relic=<id>, --scroll=<id>, --weapon=<id>
	# fill the chest with those offers.
	if OS.is_debug_build():
		for key: String in ["relic", "scroll", "weapon"]:
			if args.has(key):
				_chest.state["%s_id" % key] = str(args[key])
	_run.node_state["treasure"] = _chest.state
	_build()
	if bool(_chest.state.get("opened", false)):
		_view.open_amount = 1.0
		_show_loot()
	elif _chest.is_locked():
		_show_lock()
	else:
		_show_closed()
	# A relic taken from the chest gets its reveal, then flies to the status
	# plate (this screen's stand-in for the relic tray).
	RelicRevealLayer.attach(self, _relic_target, func(_id: String) -> void: _refresh_status())
	PauseMenu.attach(self)
	NodeUiKit.schedule_shot(self)
	var auto: String = str(args.get("auto", ""))
	if OS.is_debug_build() and not auto.is_empty():
		get_tree().create_timer(0.8).timeout.connect(_on_auto.bind(StringName(auto)))


func _on_auto(what: StringName) -> void:
	if what in LOCK_STATS:
		_try_lock(what)
	elif what == &"open":
		_open()
	elif what == &"take":
		await _open()
		_take(&"relic")


func _build() -> void:
	var backdrop := NodeBackdrop.new()
	backdrop.act = _run.act
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	_view = ChestView.new()
	_view.act = _run.act
	_view.locked = _chest.is_locked()
	_view.position = VIEW_RECT.position
	_view.size = VIEW_RECT.size
	_view.tapped.connect(_on_chest_tapped)
	# The scene is drawn inside its frame only.
	_view.clip_contents = true
	add_child(_view)
	var frame: PanelContainer = NodeUiKit.kit_frame(VIEW_RECT)
	add_child(frame)
	# The one title style: the kit's ribbon pinned on the frame's top rail.
	ScreenTitle.pin(self, ScreenTitle.ribbon("Treasure"), Rect2(frame.position, frame.size))
	var cap_y: float = VIEW_RECT.end.y + NodeUiKit.FRAME_OUTSET + 2
	_caption = NodeUiKit.label("", NodeUiKit.CANDLE, &"body", true)
	_caption.position = Vector2(15, cap_y)
	_caption.size = Vector2(610, 16)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_caption)
	_panel = VBoxContainer.new()
	_panel.position = Vector2(15, cap_y + 20)
	_panel.size = Vector2(610, 330 - (cap_y + 20))
	_panel.add_theme_constant_override(&"separation", 5)
	add_child(_panel)
	var strip: PanelContainer = NodeUiKit.kit_strip()
	strip.position = Vector2(15, 334)
	strip.size = Vector2(200, 20)
	add_child(strip)
	_status = NodeUiKit.label("", NodeUiKit.CANDLE, &"micro", false, UiKit.surface(&"inset"))
	strip.add_child(_status)
	# Flash messages sit beside the status plate, clear of the key hints.
	_toast = NodeUiKit.label("", NodeUiKit.SPARK, &"micro", true)
	_toast.position = Vector2(222, 336)
	_toast.size = Vector2(170, 16)
	add_child(_toast)
	_refresh_status()


# Where a revealed relic flies to: balance.ui.relic_reveal.targets.treasure.
func _relic_target(_id: String) -> Variant:
	var t: Variant = _db.balance_value("ui", "relic_reveal.targets.treasure", [])
	return Vector2(float(t[0]), float(t[1])) if t is Array and (t as Array).size() >= 2 else null


func _clear_panel() -> void:
	for c: Node in _panel.get_children():
		c.queue_free()


func _row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 8)
	_panel.add_child(row)
	return row


func _button(text: String, cb: Callable, width: float = 200.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 26)
	b.pressed.connect(cb)
	return b


func _show_closed() -> void:
	_clear_panel()
	_caption.text = "An old chest waits in the alcove."
	var b: Button = _button("Open the chest", _open)
	_row().add_child(b)
	b.grab_focus.call_deferred()


func _show_lock() -> void:
	_clear_panel()
	_caption.text = "The chest is locked. A glint of steel in the keyhole."
	var row: HBoxContainer = _row()
	var first: Button = null
	for stat: StringName in LOCK_STATS:
		var v: Dictionary = _chest.lock_view(stat)
		var verb: String = "Pick the lock" if stat == &"finesse" else "Force it"
		var b: Button = _button("%s  (%s)" % [verb, v["label"]], _try_lock.bind(stat), 280.0)
		b.icon = StatIcons.texture(stat)
		b.add_theme_color_override(&"font_color", NodeUiKit.text_colour(NodeUiKit.STAT_COLOURS.get(String(stat), NodeUiKit.CANDLE), NodeUiKit.DARK_OAK))
		b.theme_type_variation = &"ButtonSmall"
		b.accessibility_name = "%s. %s check, DC %d, need %d or more, %d percent." % [verb, String(stat).capitalize(),
			int(v["dc"]), int(v["need"]), roundi(float(v["chance"]) * 100.0)]
		row.add_child(b)
		if first == null:
			first = b
	var hint: Label = NodeUiKit.label("Either way the chest opens. Success adds gold; failure springs a needle trap (Wits save).", NodeUiKit.PEWTER, &"micro")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_panel.add_child(hint)
	first.grab_focus.call_deferred()


func _try_lock(stat: StringName) -> void:
	if _busy or not _chest.is_locked():
		return
	_busy = true
	_view.rattle()
	var roll: RollResult = _chest.lock_check(stat, D20.new(Rng.streams))
	await NodeUiKit.present_roll(self, roll, _run.luck, _chest.reroll)
	var tier: StringName = _chest.finish_lock()
	_save()
	if tier == &"great" or tier == &"success":
		_flash("The lock gives. +%d gold" % int(_chest.state.get("bonus_gold", 0)), NodeUiKit.LICHEN)
	else:
		_view.rattle()
		_caption.text = "A needle springs from the keyhole!"
		AudioDirector.play_sfx(&"trap")
		var save: RollResult = _chest.trap_save(D20.new(Rng.streams))
		await NodeUiKit.present_roll(self, save, _run.luck, _chest.reroll)
		var dmg: int = _chest.finish_trap()
		_flash("The needle bites: -%d HP" % dmg, NodeUiKit.EMBER_RED)
		_save()
	_refresh_status()
	_busy = false
	_open()


func _open() -> void:
	if _busy:
		return
	_busy = true
	var gold: int = _chest.open_chest()
	_save()
	AudioDirector.play_sfx(&"chest_open")
	_view.open()
	if gold > 0:
		_flash("+%d gold" % gold, NodeUiKit.GOLD)
	_refresh_status()
	await get_tree().create_timer(ChestView.OPEN_S).timeout
	_busy = false
	_show_loot()


## A tap on the chest uses it (owner playtest 2026-12-06): a shut chest
## opens; a locked one rattles and points at the two ways in, because which
## stat to risk is the player's choice; an open chest has nothing more to do.
func _on_chest_tapped() -> void:
	if _busy or bool(_chest.state.get("opened", false)):
		return
	if not _chest.is_locked():
		_open()
		return
	_view.rattle()
	AudioDirector.play_sfx(&"door_rattle")
	_caption.text = "Locked tight. Pick the lock or force it."
	var buttons: Array[Node] = _panel.find_children("*", "Button", true, false)
	if not buttons.is_empty():
		(buttons[0] as Button).grab_focus()


func _show_loot() -> void:
	_clear_panel()
	var total: int = int(_chest.state.get("gold", 0)) + int(_chest.state.get("bonus_gold", 0))
	_caption.text = "Inside: %d gold, and more besides." % total
	var row: HBoxContainer = _row()
	var first: Button = null
	var kinds: Array[StringName] = []
	for kind: StringName in OFFER_KINDS:
		if not _offer(kind).is_empty():
			kinds.append(kind)
	var width: float = OFFER_MAX_W if kinds.size() < OFFER_KINDS.size() else OFFER_SIZE.x
	for kind: StringName in kinds:
		var b: Button = _offer_card(kind, _offer(kind), width)
		row.add_child(b)
		if first == null and not b.disabled:
			first = b
	var cont: Button = _button("Continue", _finish, 160.0)
	cont.theme_type_variation = &"ButtonPrimary"
	cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_panel.add_child(cont)
	(first if first != null else cont).grab_focus.call_deferred()
	_offer_close()


# The corner close button appears once the node is settled and does what
# Continue does (finger-sized on a phone). Esc stays the pause key here.
func _offer_close() -> void:
	if _closer == null:
		_closer = ModalCloser.attach(self, self, _finish, CloseRules.new(true, CloseRules.Outside.PASS))
		_closer.handle_cancel = false
	_closer.rules.closable = true


func _offer(kind: StringName) -> Dictionary:
	match kind:
		&"relic":
			var id: String = str(_chest.state.get("relic_id", ""))
			if id.is_empty():
				return {}
			var r: Dictionary = _db.relic(id)
			return {"name": str(r.get("name", id)), "tag": "%s relic" % str(r.get("rarity", "")).capitalize(),
				"rarity": str(r.get("rarity", "common")), "icon": NodeUiKit.entry_icon("relic", id),
				"body": str(r.get("description", "")), "stats": StatTags.of(_db).for_entry(r)}
		&"scroll":
			var id: String = str(_chest.state.get("scroll_id", ""))
			if id.is_empty():
				return {}
			var taken: bool = _is_taken(kind)
			var current: String = "" if _run.spell_id.is_empty() else str(_db.spell(_run.spell_id).get("name", _run.spell_id))
			var old_id: String = _chest.replaced_id(kind)
			var old_name: String = "" if old_id.is_empty() else str(_db.spell(old_id).get("name", old_id))
			return {"name": "%s scroll" % str(_db.spell(id).get("name", id)), "tag": "Spell scroll", "rarity": OakCard.RARITY,
				"icon": NodeUiKit.entry_icon("spell", id), "body": TreasureRoll.replace_line(kind, current, taken, old_name),
				"stats": StatTags.of(_db).for_entry(_db.spell(id))}
		&"weapon":
			var id: String = str(_chest.state.get("weapon_id", ""))
			if id.is_empty():
				return {}
			var taken: bool = _is_taken(kind)
			var current: String = "" if _run.weapon_id.is_empty() else str(_db.weapon(_run.weapon_id).get("name", _run.weapon_id))
			var old_id: String = _chest.replaced_id(kind)
			var old_name: String = "" if old_id.is_empty() else str(_db.weapon(old_id).get("name", old_id))
			return {"name": str(_db.weapon(id).get("name", id)), "tag": "Weapon, tier %d" % int(_chest.state.get("weapon_tier", 0)),
				"rarity": OakCard.RARITY, "icon": NodeUiKit.entry_icon("weapon", id),
				"body": TreasureRoll.replace_line(kind, current, taken, old_name),
				"stats": StatTags.of(_db).for_entry(_db.weapon(id))}
	return {}


func _is_taken(kind: StringName) -> bool:
	return bool((_chest.state.get("taken", {}) as Dictionary).get(String(kind), false))


func _offer_card(kind: StringName, offer: Dictionary, width: float) -> KitCard:
	var taken: bool = _is_taken(kind)
	var b := KitCard.new()
	b.disabled = taken
	# A taken offer says so on its tag line, so the card keeps room for
	# three lines of rules text.
	var tag: String = "%s, taken" % str(offer["tag"]) if taken else str(offer["tag"])
	b.setup(Vector2(width, OFFER_SIZE.y), str(offer.get("rarity", "common")), offer.get("icon") as Texture2D,
		str(offer["name"]), tag, str(offer["body"]))
	b.accessibility_name = "%s %s. %s. %s" % ["Taken:" if taken else "Take", offer["name"], offer["tag"], offer["body"]]
	# The stat the offer buffs (hud-and-menus.md rule 16); none when neutral.
	var stats: Array[StringName] = []
	stats.assign(offer.get("stats", []))
	b.set_stats(stats)
	b.pressed.connect(_take.bind(kind))
	return b


func _take(kind: StringName) -> void:
	if _busy:
		return
	if _chest.take(kind):
		AudioDirector.play_sfx(&"pickup")
		_flash("Taken: %s" % str(_offer(kind).get("name", "")), NodeUiKit.LICHEN)
		_save()
		_refresh_status()
		_show_loot()


func _finish() -> void:
	if _busy:
		return
	_busy = true
	AudioDirector.play_sfx(&"ui_confirm")
	_save()
	RunState.flow.complete_node({"opened": true})
	if _demo:
		SceneRouter.go(&"title")


func _save() -> void:
	_run.node_state["treasure"] = _chest.state
	if not _demo:
		SaveService.request_save(&"node_choice")


func _flash(text: String, colour: Color) -> void:
	_toast.text = text
	_toast.add_theme_color_override(&"font_color", NodeUiKit.text_colour(colour))


func _refresh_status() -> void:
	_status.text = NodeUiKit.status_text(_run, EconomyRules.luck_cap(_db))
