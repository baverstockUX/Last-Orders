class_name Hud
extends CanvasLayer
## The in-run HUD (hud-and-menus.md rule 3, art bible 7 "HUD visuals").
## CONTRACT: [method bind_player], [method show_boss], [method hide_boss].
##
## Left: heart and the kit's brass-capped HP bar with a damage trail and the
## low-health warning, the slim mana bar with the spell-cost tick and the
## held spell's glyph ([SpellBadge]: lit and glinting once when mana reaches
## the cost, dimmed when it cannot be cast), the level badge (a 1x brass
## medallion whose groove fills with XP as a kill's motes land on it,
## [XpMotes]) and, under it, the hero's timed states ([StatusModel]: the
## Ward and the belt's timed buffs, each a glyph over a draining pip). Right (right
## edge from Formula 3, moved in when touch controls show): gold with a coin,
## pending Embers, Luck as up to three horseshoes, and the relic strip with
## tooltips. Top centre: the wave counter (act and row live on the map and
## the pause screen); in a boss room
## the boss's name on an oak tag over the boss bar instead, with brass phase
## studs hanging off its right cap (round 3 decision 4: clear of the player's
## bars, the right cluster and the banner at every UI scale). Room banners
## hang on the kit's ribbon.
##
## Combat text (crits, fumbles, save cards, LEVEL UP) comes from
## [code]Bus.roll_presented[/code] and stacks above the player through
## [PopupStack], so no two pieces ever overlap and none covers the room
## banner; it scales with the HUD scale setting like the rest of the HUD.
##
## All HUD art is pixel art at 1x: positions are whole pixels, nothing
## scales by a non-integer factor, and the HUD scale setting is rounded to a
## whole number of screen pixels per art pixel ([method HudLayout.snapped_scale]).
## The HUD only reads state: [code]RunState.data[/code] each frame (cheap
## integer compares), the bound player's signals and the boss's signals. It
## re-reads settings on [code]Bus.settings_changed[/code]: Text size, HUD
## scale, colour-blind palette, Reduce flashing, Reduce motion, Screen
## shake, Roll speed and Show every attack roll.
## [codeblock]
## var hud: Hud = preload("res://src/ui/hud/hud.tscn").instantiate()
## add_child(hud)
## hud.bind_player(player)
## hud.show_boss(boss)
## [/codeblock]

## Canvas layer of the HUD (architecture 9: HUD 10).
const LAYER: int = 10
## Theme variation of the boss's name on its tag (the nearest heading-like
## style the kit offers for a short title over a tag; Micro when too long).
const BOSS_NAME_VARIATION: StringName = &"LabelBody"
## Seconds the boss bar shows its Candle phase flash.
const PHASE_FLASH_S: float = 0.12

var _db: GameDb
var _settings: Dictionary = {}
var _ui: Dictionary = {}
var _hud_cfg: Dictionary = {}
var _safe: bool = false
var _reduce_motion: bool = false
var _player: Node2D
var _boss: Node2D
var _time: float = 0.0
var _scale: float = 1.0

# Cached run values, so the HUD reacts only to changes.
var _gold: int = -1
var _gold_shown: float = 0.0
var _embers: int = -1
var _luck: int = -1
var _level: int = -1
var _xp: int = -1
var _spell_id: String = "\u0000"
var _relic_key: String = ""

var _root: Control
var _popups: Control
var _heart: PixelIcon
var _hp_bar: StatBar
var _hp_label: Label
var _droplet: PixelIcon
var _mana_bar: StatBar
var _mana_label: Label
var _ring: XpRing
var _lv_label: Label
var _relayout_queued: bool = false
var _xp_label: Label
var _right: Control
var _coin: PixelIcon
var _gold_label: Label
var _ember_icon: PixelIcon
var _ember_label: Label
var _luck_box: HBoxContainer
var _relic_box: HBoxContainer
var _relic_more: Label
var _spell: SpellBadge
var _spell_cfg: Dictionary = {}
var _spell_ready: bool = false
var _status_box: Control
var _status_model: StatusModel
var _status_cfg: Dictionary = {}
var _status_sig: String = ""
var _status_ids: String = ""
var _buffs: ConsumableBuffs
var _motes: XpMotes
var _mote_layer: Control
var _mote_cfg: Dictionary = {}
# The ring fraction the XP on record asks for; the ring itself trails it
# while motes are still in flight.
var _ring_target: float = 0.0
var _wave_label: Label
var _banner: PanelContainer
var _banner_label: Label
var _banner_tween: Tween
var _banner_yielding: bool = false
# How far (root px, 0 or less) the banner has lifted out of the popup
# column's way, and the highest it may go (under the top clusters).
var _banner_lift: float = 0.0
var _banner_min_top: float = 0.0
var _boss_box: Control
var _boss_plate: PanelContainer
var _boss_name: Label
var _boss_bar: StatBar
var _boss_phases: HBoxContainer
var _boss_phase: int = 1
var _phase_flash: float = 0.0
var _wave_total: int = 0
var _hp: int = 0
var _hp_max: int = 1

# Combat text, oldest first.
var _stack: Array[RollPopup] = []
# Whole-pixel juice: where layout put each node, and its hop or shake.
var _home: Dictionary = {}
var _hops: Dictionary = {}
var _shakes: Dictionary = {}
var _rises: Dictionary = {}
var _hit_flash: float = 0.0


# Drops the HUD's cached pixel textures as the room closes: they rebuild in
# a few ms, and nothing static outlives the renderer when the game quits.
func _notification(what: int) -> void:
	# The relic overflow label lives outside the tree while every relic fits.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(_relic_more) and _relic_more.get_parent() == null:
		_relic_more.free()


func _exit_tree() -> void:
	HudArt.clear_cache()
	LuckToken.clear_cache()
	HudGlyphs.clear_cache()


func _ready() -> void:
	layer = LAYER
	UiShell.install(SceneRouter)
	_db = GameData.db
	_ui = _db.balance("ui") if _db != null else {}
	var hc: Variant = _ui.get("hud", {})
	_hud_cfg = hc if hc is Dictionary else {}
	_spell_cfg = _hud_block("spell")
	_status_cfg = _hud_block("status")
	_mote_cfg = _hud_block("xp_motes")
	_status_model = StatusModel.new(_status_cfg)
	_motes = XpMotes.new(_mote_cfg)
	_build()
	_read_settings()
	Bus.roll_presented.connect(_on_roll_presented)
	Bus.settings_changed.connect(func(_k: StringName) -> void: _read_settings())
	Bus.input_scheme_changed.connect(func(_s: StringName) -> void: _layout())
	get_viewport().size_changed.connect(_layout)
	_poll_run(true)
	_layout()


## Binds the HUD to the player (a PlayerBody: signals hp_changed(hp, max_hp)
## and mana_changed(mana, max_mana), [code]var health: Health[/code]).
## Typed as CharacterBody2D so the HUD loads before the player module does.
func bind_player(player: CharacterBody2D) -> void:
	if _player != null and is_instance_valid(_player):
		if _player.has_signal(&"hp_changed") and _player.is_connected(&"hp_changed", _on_hp_changed):
			_player.disconnect(&"hp_changed", _on_hp_changed)
		if _player.has_signal(&"mana_changed") and _player.is_connected(&"mana_changed", _on_mana_changed):
			_player.disconnect(&"mana_changed", _on_mana_changed)
	_player = player
	if player == null:
		return
	if player.has_signal(&"hp_changed"):
		player.connect(&"hp_changed", _on_hp_changed)
	if player.has_signal(&"mana_changed"):
		player.connect(&"mana_changed", _on_mana_changed)
	var health: Variant = player.get(&"health")
	if health is Health:
		_hp = (health as Health).hp
		_hp_max = (health as Health).max_hp
		_hp_bar.reset(_hp, _hp_max)
		_hp_label.text = UiFormat.fraction(_hp, _hp_max)
	var mana: int = int(player.get(&"mana")) if player.get(&"mana") != null else 0
	var max_mana: Variant = player.get(&"max_mana")
	var mm: int = int(max_mana) if max_mana != null else maxi(mana, 1)
	_mana_bar.reset(mana, mm)
	_mana_label.text = str(mana)
	_update_spell_tick()
	# No glint for a spell that is ready as the room opens.
	_spell_ready = SpellBadge.is_ready(mana, _mana_bar.tick_value)
	_spell.castable = _spell_ready


## Binds the room's timed belt buffs (Mana Tonic, Flagon Ale), so the status
## row shows them draining. Null unbinds.
func bind_buffs(buffs: ConsumableBuffs) -> void:
	_buffs = buffs


## Sends a kill's XP motes from [param screen_from] (viewport px) to the
## level badge; the ring fills a share as each lands. Cosmetic: the XP is
## already granted. Counts and caps are balance.ui.hud.xp_motes ([XpMotes]).
## Nothing flies with Reduce motion: the ring simply fills.
func xp_motes(screen_from: Vector2, xp: int) -> void:
	if _reduce_motion or _motes == null or _root == null:
		return
	_motes.add_kill((_root.get_global_transform().affine_inverse() * screen_from).round(), xp)
	_mote_layer.queue_redraw()


## How many XP motes are in flight or waiting (tests and the debug bench).
func xp_motes_pending() -> int:
	return _motes.pending() if _motes != null else 0


## The ids of the timed states on screen now, in order (tests and the debug bench).
func shown_statuses() -> PackedStringArray:
	var out := PackedStringArray()
	if _status_box != null:
		for c: Node in _status_box.get_children():
			if c is StatusIcon and not c.is_queued_for_deletion():
				out.append(str((c as StatusIcon).state.get("id", "")))
	return out


## Shows the boss bar for [param boss] (an EnemyBody with [code]is_boss[/code],
## [code]display_name[/code], [code]health[/code] and signal
## [code]phase_changed(phase)[/code]). Phase notches come from
## [code]phase_thresholds()[/code] (HP fractions) or the entry's "phases".
func show_boss(boss: CharacterBody2D) -> void:
	hide_boss()
	_boss = boss
	if boss == null:
		return
	var display: Variant = boss.get(&"display_name")
	var id: String = str(boss.get(&"enemy_id")) if boss.get(&"enemy_id") != null else ""
	var boss_name: String = str(display) if display != null and str(display) != "" else str(_db.enemy(id).get("display_name", _db.enemy(id).get("name", id.capitalize()))) if _db != null else id
	_boss_name.text = boss_name
	_fit_boss_name()
	var health: Variant = boss.get(&"health")
	if health is Health:
		_boss_bar.reset((health as Health).hp, (health as Health).max_hp)
		(health as Health).changed.connect(_on_boss_hp)
	_boss_bar.notches = _phase_notches(boss, id)
	_boss_phase = 1
	_rebuild_phase_pips(_boss_bar.notches.size() + 1)
	if boss.has_signal(&"phase_changed"):
		boss.connect(&"phase_changed", _on_boss_phase)
	if boss.has_signal(&"killed"):
		boss.connect(&"killed", func(_b: Variant) -> void: hide_boss())
	_boss_box.visible = true
	_layout()
	_rise_in(_boss_box)


# A name wider than the bar shrinks to Micro (hud-and-menus.md Edge Cases):
# the theme variation changes, never a font size, so the font switch and
# the Text size setting both reach it. [method _layout] checks it against
# the bar width it actually lays out.
func _fit_boss_name(bar_w: float = -1.0) -> void:
	var limit: float = bar_w if bar_w > 0.0 else float(_hud_i("boss_bar_w", 300))
	_boss_name.theme_type_variation = BOSS_NAME_VARIATION
	if _text_w(_boss_name) > limit - 8.0:
		_boss_name.theme_type_variation = &"LabelMicro"


# Phase thresholds as HP fractions: EnemyBody.phase_thresholds(), else a
# phase_thresholds property, else the enemy entry's "phases" list.
func _phase_notches(boss: Node, id: String) -> PackedFloat32Array:
	var t: Variant = null
	if boss.has_method(&"phase_thresholds"):
		t = boss.call(&"phase_thresholds")
	elif boss.get(&"phase_thresholds") != null:
		t = boss.get(&"phase_thresholds")
	elif _db != null:
		t = _db.enemy(id).get("phases", [])
	var out := PackedFloat32Array()
	if t is Array or t is PackedFloat32Array:
		for v: Variant in t:
			if v is float or v is int:
				out.append(float(v))
	return out


## Hides the boss bar.
func hide_boss() -> void:
	if _boss != null and is_instance_valid(_boss):
		var health: Variant = _boss.get(&"health")
		if health is Health and (health as Health).changed.is_connected(_on_boss_hp):
			(health as Health).changed.disconnect(_on_boss_hp)
		if _boss.has_signal(&"phase_changed") and _boss.is_connected(&"phase_changed", _on_boss_phase):
			_boss.disconnect(&"phase_changed", _on_boss_phase)
	_boss = null
	if _boss_box != null:
		_boss_box.visible = false
	_layout()


## Shows a centre banner ("Room cleared", "Wave 2") on the kit's ribbon for
## balance.ui.banner_s. It swings down like a hanging sign in whole pixels
## with a 1 px overshoot (art bible 7 "UI motion"); with Reduce motion it
## simply appears.
func show_banner(text: String) -> void:
	_banner_label.text = text
	_banner.visible = true
	_banner_yielding = false
	_banner_lift = 0.0
	_banner.modulate.a = 1.0
	_layout()
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	var home: Vector2 = _home.get(_banner, _banner.position)
	_banner_tween = create_tween()
	if not _reduce_motion:
		var swing: float = _f("panel_swing_s", 0.14)
		var drop: float = float(_hud_i("banner_drop_px", 8))
		_banner_tween.tween_method(func(v: float) -> void: _banner.position = home + Vector2(0, roundf(v) + _banner_lift),
			-drop, 1.0, swing * 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_banner_tween.tween_method(func(v: float) -> void: _banner.position = home + Vector2(0, roundf(v) + _banner_lift),
			1.0, 0.0, swing * 0.25)
	_banner_tween.tween_interval(_f("banner_s", 1.2))
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.2)
	_banner_tween.tween_callback(func() -> void: _banner.visible = false)


## Shows "Wave i/n" at the top centre; [param total] 0 hides it (outside
## Fight and Elite rooms).
func set_wave(index: int, total: int) -> void:
	_wave_total = total
	_wave_label.visible = total > 0
	_wave_label.text = "Wave %d/%d" % [index, total]
	_layout()


## The combat text on screen now, oldest first (tests and the debug bench).
func popups() -> Array[RollPopup]:
	_prune_popups()
	return _stack.duplicate()


func _process(delta: float) -> void:
	_time += delta
	_hit_flash = maxf(_hit_flash - delta, 0.0)
	_phase_flash = maxf(_phase_flash - delta, 0.0)
	_boss_bar.flash = _phase_flash > 0.0
	# The boss's name shows once, on the intro ribbon or on its tag.
	_boss_plate.visible = not (_banner.visible and _banner_label.text == _boss_name.text)
	_poll_run(false)
	_tick_spell(delta)
	_tick_statuses()
	_tick_motes(delta)
	_animate_low_hp()
	_animate_juice(delta)
	_place_popups()
	if absf(_gold_shown - _gold) > 0.01:
		_gold_shown = move_toward(_gold_shown, _gold, maxf(absf(_gold - _gold_shown) * 8.0, 20.0) * delta)
		var shown: String = str(roundi(_gold_shown))
		var regrow: bool = shown.length() != _gold_label.text.length()
		_gold_label.text = shown
		# Tabular figures: the width only changes with the digit count.
		if regrow:
			_layout()


# Section: build

func _build() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = preload("res://assets/ui/theme.tres")
	_root.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_root)
	_popups = Control.new()
	_popups.name = "Popups"
	_popups.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_popups.theme = _root.theme
	_popups.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_popups)

	_heart = _icon(&"heart", Vector2(6, 6))
	_hp_bar = _bar(&"hp", _hud_i("hp_bar_w", 120), false)
	_hp_bar.set_timing(_f("chip_delay_s", 0.4), _f("chip_drain_per_s", 1.5))
	_hp_label = _label(Vector2(144, 6), "0/0")
	_droplet = _icon(&"droplet", Vector2(6, 20))
	_mana_bar = _bar(&"mana", _hud_i("mana_bar_w", 120), true)
	_mana_label = _label(Vector2(144, 19), "0")
	_spell = SpellBadge.new()
	_spell.visible = false
	_root.add_child(_spell)
	_status_box = Control.new()
	_status_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_box.visible = false
	_root.add_child(_status_box)
	_ring = XpRing.new()
	_root.add_child(_ring)
	_lv_label = _label(Vector2.ZERO, "Lv 1")
	_lv_label.add_theme_color_override(&"font_color", UiPalette.STRAW)
	_xp_label = _label(Vector2.ZERO, "")
	_xp_label.add_theme_color_override(&"font_color", UiPalette.BONE)
	# Text size changes reach a label's theme a frame after settings_changed:
	# the level row is laid out again once the new font size has landed, so
	# "Lv 1" never runs into "0/20" (the XP figure is placed after its width).
	_lv_label.theme_changed.connect(_on_text_metrics_changed)
	_lv_label.resized.connect(_on_text_metrics_changed)

	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	_coin = PixelIcon.new()
	_coin.icon = &"coin"
	_right.add_child(_coin)
	_gold_label = Label.new()
	_gold_label.theme_type_variation = &"LabelHud"
	_right.add_child(_gold_label)
	_ember_icon = PixelIcon.new()
	_ember_icon.icon = &"ember"
	_right.add_child(_ember_icon)
	_ember_label = Label.new()
	_ember_label.theme_type_variation = &"LabelHud"
	_ember_label.add_theme_color_override(&"font_color", UiPalette.EMBERS_TEXT)  # [lane:screens]
	_right.add_child(_ember_label)
	_luck_box = HBoxContainer.new()
	_luck_box.add_theme_constant_override(&"separation", 2)
	_luck_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right.add_child(_luck_box)
	_relic_box = HBoxContainer.new()
	_relic_box.add_theme_constant_override(&"separation", 2)
	_relic_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right.add_child(_relic_box)
	KeepsakeBadge.attach_hud(_right, _relic_box)  # [lane:bonds-keepsakes]
	_right.add_child(BuildBadge.new())  # [lane:builds]
	_relic_more = Label.new()
	_relic_more.theme_type_variation = &"LabelHud"

	_wave_label = _label(Vector2.ZERO, "")
	_wave_label.visible = false

	# Room banner: the ribbon label on the kit's ribbon.
	_banner = PanelContainer.new()
	_banner.theme_type_variation = &"PanelRibbon"
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.visible = false
	_root.add_child(_banner)
	_banner_label = Label.new()
	_banner_label.theme_type_variation = &"LabelRibbon"
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.STRAW, UiKit.surface(&"ribbon")))
	_banner.add_child(_banner_label)

	# Boss: the name on an oak tag over the bar, phase studs off its right cap.
	_boss_box = Control.new()
	_boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_box.visible = false
	_root.add_child(_boss_box)
	_boss_bar = StatBar.new()
	_boss_bar.setup(&"boss", _hud_i("boss_bar_w", 300))
	_boss_bar.set_timing(_f("chip_delay_s", 0.4), _f("chip_drain_per_s", 1.5))
	_boss_box.add_child(_boss_bar)
	_boss_plate = PanelContainer.new()
	_boss_plate.theme_type_variation = &"PanelTag"
	_boss_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_box.add_child(_boss_plate)
	_boss_name = Label.new()
	_boss_name.theme_type_variation = BOSS_NAME_VARIATION
	_boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_name.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_name.add_theme_color_override(&"font_color", UiPalette.readable_on(UiPalette.STRAW, UiKit.surface(&"tag")))
	_boss_plate.add_child(_boss_name)
	_boss_phases = HBoxContainer.new()
	_boss_phases.add_theme_constant_override(&"separation", 2)
	_boss_phases.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_box.add_child(_boss_phases)

	# XP motes fly over everything else in the HUD; one node draws them all.
	_mote_layer = Control.new()
	_mote_layer.name = "XpMotes"
	_mote_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mote_layer.draw.connect(_draw_motes)
	_root.add_child(_mote_layer)


func _icon(id: StringName, at: Vector2) -> PixelIcon:
	var i := PixelIcon.new()
	i.icon = id
	i.position = at
	_root.add_child(i)
	return i


func _bar(p_look: StringName, width: int, slim: bool) -> StatBar:
	var b := StatBar.new()
	b.setup(p_look, width, slim)
	_root.add_child(b)
	return b


func _label(at: Vector2, text: String) -> Label:
	var l := Label.new()
	l.theme_type_variation = &"LabelHud"
	l.position = at
	l.text = text
	_root.add_child(l)
	return l


# Section: layout

func _layout() -> void:
	if _root == null:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var screen_px: float = get_viewport().get_final_transform().get_scale().x
	var s: float = HudLayout.snapped_scale(AccessibilityApplier.ui_scale(_settings), screen_px)
	_scale = s
	AccessibilityApplier.fit_scaled(_root, vp, s)
	# Combat text scales with the HUD (125% and 150% UI), on whole screen px.
	_popups.scale = Vector2(s, s)
	_popups.size = (vp / s).floor()
	var w: float = _root.size.x
	var h: float = _root.size.y
	var touch: bool = SceneRouter.input_service.scheme == InputService.SCHEME_TOUCH
	var fs: int = _hp_label.get_theme_font_size(&"font_size")
	var line_h: float = _line_h(_hp_label)
	# Left cluster: HP row, mana row, level badge row (HudLayout).
	var rows: PackedFloat32Array = HudLayout.left_rows(fs)
	_put(_heart, Vector2(6, rows[0] - 6))
	_put(_hp_bar, Vector2(20, HudLayout.centred_y(rows[0], _hp_bar.size.y)))
	var label_x: float = 20.0 + _hp_bar.size.x + 4.0
	_put(_hp_label, Vector2(label_x, HudLayout.centred_y(rows[0], line_h)))
	_put(_droplet, Vector2(6, rows[1] - 6))
	_put(_mana_bar, Vector2(20, HudLayout.centred_y(rows[1], _mana_bar.size.y)))
	_put(_mana_label, Vector2(label_x, HudLayout.centred_y(rows[1], line_h)))
	# The spell glyph keeps its place as the mana number changes: it sits
	# after the widest number the bar can show.
	_put(_spell, Vector2(label_x + _digits_w(_mana_label, int(_mana_bar.chip.max_value)) + 3.0, HudLayout.centred_y(rows[1], _spell.size.y)))
	_put(_ring, Vector2(4, rows[2] - XpRing.SIZE / 2.0))
	_put(_lv_label, Vector2(4 + XpRing.SIZE + 4, HudLayout.centred_y(rows[2], line_h)))
	_put(_xp_label, Vector2(level_row_xp_x(), _lv_label.position.y))
	var left_bottom: float = rows[2] + XpRing.SIZE / 2.0
	# Status row: the hero's timed states, under the level badge.
	if _status_box.visible:
		_put(_status_box, Vector2(6, HudLayout.status_top(left_bottom)))
		left_bottom = _status_box.position.y + _status_box.size.y
	_mote_layer.size = _root.size
	# Formula 3 in viewport px, converted into the scaled root's space.
	var x_r: float = w - (vp.x - UiFormat.right_edge(vp.x, touch, 1.0)) / s
	# Right cluster row 1: [luck horseshoes] [ember n] [coin gold], right-aligned.
	var label_y: float = HudLayout.centred_y(rows[0], line_h)
	var x: float = x_r
	x -= _text_w(_gold_label)
	_put(_gold_label, Vector2(roundf(x), label_y))
	x -= 14
	_put(_coin, Vector2(roundf(x), rows[0] - 6))
	x -= 8 + _text_w(_ember_label)
	_put(_ember_label, Vector2(roundf(x), label_y))
	x -= 14
	_put(_ember_icon, Vector2(roundf(x), rows[0] - 6))
	_ember_icon.visible = _embers > 0
	_ember_label.visible = _embers > 0
	if _embers <= 0:
		x = _coin.position.x
	_luck_box.reset_size()
	x -= 8 + _luck_box.size.x
	_put(_luck_box, Vector2(roundf(x), HudLayout.centred_y(rows[0], _luck_box.size.y)))
	# Row 2: relic strip, right-aligned under row 1.
	_relic_box.reset_size()
	_relic_box.position = Vector2(roundf(x_r - _relic_box.size.x), roundf(rows[0] + maxf(line_h / 2.0, 8.0) + 3.0))
	# Top centre, unless the right cluster reaches it (large HUD scale with
	# touch controls): then act and wave move under the level badge.
	var centre_half: float = _text_w(_wave_label) / 2.0 + 6.0
	var right_left: float = minf(_luck_box.position.x, _relic_box.position.x)
	var mana_right: float = _spell.position.x + _spell.size.x if _spell.visible else _mana_label.position.x + _digits_w(_mana_label, int(_mana_bar.chip.max_value))
	var left_right: float = maxf(_hp_label.position.x + _text_w(_hp_label), mana_right)
	var crowded: bool = right_left < w / 2.0 + centre_half or left_right > w / 2.0 - centre_half
	var lines: PackedFloat32Array = HudLayout.centre_lines(fs, line_h, crowded, left_bottom)
	_wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if crowded else HORIZONTAL_ALIGNMENT_CENTER
	_wave_label.size = Vector2(minf(w, 220.0) if crowded else w, line_h)
	_wave_label.position = Vector2(6, lines[0]) if crowded else Vector2(0, lines[0])
	var wave_cx: float = DiceTrayHud.wave_centre_x(w, centre_half, mana_right, _relic_box.position.x if _relic_box.size.x > 0.0 else w) if crowded else -1.0  # [lane:combat]
	var top_cx: float = DiceTrayHud.wave_centre_x(w, centre_half + 6.0, _hp_label.position.x + _text_w(_hp_label), right_left) if crowded else -1.0  # [lane:combat] art round 4
	if top_cx >= 0.0:  # [lane:combat] room on the top row between HP and Luck: the counter stays there, clear of the mana number
		_wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER  # [lane:combat]
		_wave_label.size = Vector2(centre_half * 2.0, line_h)  # [lane:combat]
		_wave_label.position = Vector2(roundf(top_cx - centre_half), HudLayout.centred_y(rows[0], line_h))  # [lane:combat]
	elif wave_cx >= 0.0:  # [lane:combat] the wave counter stays at the top centre, one row down
		_wave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER  # [lane:combat]
		_wave_label.size = Vector2(centre_half * 2.0, line_h)  # [lane:combat]
		_wave_label.position = Vector2(roundf(wave_cx - centre_half), HudLayout.centred_y(rows[1], line_h))  # [lane:combat]
	# Boss box at the top centre; in a boss room it takes the wave line's place.
	var boss_on: bool = _boss_box.visible
	_wave_label.visible = _wave_total > 0 and not boss_on
	var cluster_left: float = maxf(left_right, _xp_label.position.x + _text_w(_xp_label))
	var cluster_right: float = minf(right_left, _ember_icon.position.x if _embers > 0 else _coin.position.x)
	var cluster_bottom: float = maxf(left_bottom, _relic_box.position.y + _relic_box.size.y)
	_boss_phases.reset_size()
	_fit_boss_name()
	_boss_plate.reset_size()
	var plate_w: float = ceilf(_boss_plate.get_combined_minimum_size().x)
	var box: Dictionary = HudLayout.boss_box(w, cluster_left, cluster_right, plate_w, _line_h(_boss_name),
		_boss_phases.size.x, cluster_bottom, float(_hud_i("boss_bar_w", 300)), float(_hud_i("boss_bar_min_w", 120)))
	if plate_w > float(box["bar_w"]) and _boss_name.theme_type_variation != &"LabelMicro":
		# The bar laid out shorter than the name: shrink the name and lay out again.
		_fit_boss_name(float(box["bar_w"]))
		_boss_plate.reset_size()
		plate_w = ceilf(_boss_plate.get_combined_minimum_size().x)
		box = HudLayout.boss_box(w, cluster_left, cluster_right, plate_w, _line_h(_boss_name),
			_boss_phases.size.x, cluster_bottom, float(_hud_i("boss_bar_w", 300)), float(_hud_i("boss_bar_min_w", 120)))
	var bar_w: float = float(box["bar_w"])
	_boss_bar.set_width(int(bar_w))
	_put(_boss_box, Vector2(float(box["x"]), float(box["top"])))
	_boss_box.size = Vector2(float(box["width"]), float(box["height"]))
	_boss_plate.size = Vector2(plate_w, float(box["plate_h"]))
	_boss_plate.position = Vector2(roundf((bar_w - plate_w) / 2.0), 0)
	_boss_bar.position = Vector2(0, float(box["bar_y"]))
	_boss_phases.position = Vector2(float(box["studs_x"]), float(box["bar_y"]) + roundf((HudLayout.BOSS_BAR_H - _boss_phases.size.y) / 2.0))
	# Banner band: centred on the middle third's upper half (y 150 at 1x),
	# pushed under the boss box when the two would meet.
	_banner.reset_size()
	var band_mid: float = roundf(h / 3.0 + h / 12.0) - float(_hud_i("banner_raise_px", 0))  # [lane:combat] art round 4: over the platform tier
	var clear_y: float = float(box["top"]) + float(box["height"]) if boss_on else -INF
	_put(_banner, Vector2(roundf((w - _banner.size.x) / 2.0), HudLayout.banner_top(band_mid, _banner.size.y, clear_y)))
	_banner.position.y += _banner_lift
	_banner_min_top = (clear_y if boss_on else cluster_bottom) + 4.0
	DiceTrayHud.place(self, _root, Vector2(6, left_bottom))  # [lane:dice-tray]


# The level label's font or size changed: lay the HUD out again (once per frame).
func _on_text_metrics_changed() -> void:
	if _relayout_queued:
		return
	_relayout_queued = true
	_relayout_deferred.call_deferred()


func _relayout_deferred() -> void:
	_relayout_queued = false
	_layout()


## The x where the XP figure starts after the level label, from its width
## in the label's current font (the level row's one layout rule).
func level_row_xp_x() -> float:
	return _lv_label.position.x + _text_w(_lv_label) + 4.0


# Places [param node] at its layout home (whole px); juice offsets it from there.
func _put(node: Control, at: Vector2) -> void:
	var p: Vector2 = at.round()
	_home[node] = p
	node.position = p


# Line height of a label's font at its current size.
func _line_h(l: Label) -> float:
	var font: Font = l.get_theme_font(&"font")
	return ceilf(font.get_height(l.get_theme_font_size(&"font_size")))


# Width of a label's current text (labels resize a frame late after a change).
func _text_w(l: Label) -> float:
	var font: Font = l.get_theme_font(&"font")
	var fs: int = l.get_theme_font_size(&"font_size")
	return ceilf(font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) + 2.0


# Width of the widest number up to [param max_value] in a label's font
# (tabular figures: as many digits as the maximum has).
func _digits_w(l: Label, max_value: int) -> float:
	var font: Font = l.get_theme_font(&"font")
	var fs: int = l.get_theme_font_size(&"font_size")
	var widest: String = "0".repeat(str(maxi(max_value, 1)).length())
	return ceilf(font.get_string_size(widest, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x) + 2.0


# Section: run state

func _poll_run(force: bool) -> void:
	if not RunState.has_run() and not force:
		return
	var run: RunData = RunState.data
	if run == null:
		return
	var changed_layout: bool = false
	if run.gold != _gold:
		if _gold >= 0 and run.gold > _gold:
			_hop(_coin)
		_gold = run.gold
		if force:
			_gold_shown = _gold
			_gold_label.text = str(_gold)
		changed_layout = true
	if run.embers_pending != _embers:
		if _embers >= 0 and run.embers_pending > _embers:
			_hop(_ember_icon)
		_embers = run.embers_pending
		_ember_label.text = str(_embers)
		changed_layout = true
	if run.luck != _luck:
		_set_luck(run.luck, _luck >= 0)
		changed_layout = true
	if run.level != _level or run.xp != _xp:
		var levelled: bool = _level > 0 and run.level > _level
		_level = run.level
		_xp = run.xp
		_update_xp(levelled)
		changed_layout = true
	if run.spell_id != _spell_id:
		_spell_id = run.spell_id
		_update_spell_tick()
		_spell_ready = SpellBadge.is_ready(_mana_bar.chip.value, _mana_bar.tick_value)
		_spell.castable = _spell_ready
		changed_layout = true
	var key: String = _relic_signature(run.relics)
	if key != _relic_key:
		var added: bool = run.relics.size() > _relic_key.count(",") and _relic_key != ""
		_relic_key = key
		_rebuild_relics(run.relics, added)
		changed_layout = true
	if changed_layout:
		_layout()


func _relic_signature(relics: Array[Dictionary]) -> String:
	var parts := PackedStringArray()
	for r: Dictionary in relics:
		parts.append(str(r.get("id", "")))
	return ",".join(parts) + ","


func _set_luck(n: int, animate: bool) -> void:
	var cap: int = _db.balance_int("luck", "luck_max", 3) if _db != null else 3
	for c: Node in _luck_box.get_children():
		_luck_box.remove_child(c)
		c.queue_free()
	for i: int in cap:
		var token := LuckToken.new()
		token.filled = i < n
		token.accessibility_name = "Luck token" if i < n else "Empty Luck slot"
		token.tooltip_text = "Luck %d/%d" % [n, cap]
		_luck_box.add_child(token)
		if animate and i < n and i >= _luck:
			_hop(token)
	_luck = n


func _update_xp(levelled: bool) -> void:
	var need: int = _xp_needed(_level)
	_ring.level = _level
	_ring_target = UiFormat.xp_fraction(_xp, need)
	# While a kill's motes fly the ring waits for them (see _tick_motes); a
	# level up, or XP with no motes (Reduce motion, an event's reward), shows at once.
	if levelled or _motes == null or _motes.pending() == 0:
		_ring.progress = _ring_target
	_lv_label.text = "Lv %d" % _level
	_xp_label.text = "MAX" if need <= 0 else UiFormat.fraction(_xp, need)
	if levelled:
		if not _reduce_flashing():
			_ring.flash = 1.0
			var t: Tween = create_tween()
			t.tween_property(_ring, "flash", 0.0, 0.5)
		# The room stages a brief freeze and a ring first (RoomMoments); the
		# pop-up follows it by balance.rooms.moments.level_up.popup_delay_s.
		var delay: float = _db.balance_float("rooms", "moments.level_up.popup_delay_s", 0.0) if _db != null else 0.0
		if delay > 0.0 and is_inside_tree():
			get_tree().create_timer(delay).timeout.connect(func() -> void: _popup(&"level", "LEVEL UP", _f("float_text_s", 0.8) + 0.4))
		else:
			_popup(&"level", "LEVEL UP", _f("float_text_s", 0.8) + 0.4)


# XP to go from level L to L+1 (progression.md F1: round(base x L^exp),
# capped). Read on use so hot reload applies.
func _xp_needed(level: int) -> int:
	if _db == null:
		return 0
	var cap: int = _db.balance_int("progression", "level_cap", 10)
	if level >= cap:
		return 0
	var base: float = _db.balance_float("progression", "xp_base", 20.0)
	var expo: float = _db.balance_float("progression", "xp_exponent", 1.5)
	return roundi(base * pow(level, expo))


## Where relic [param relic_id] sits in the tray, in canvas coordinates (the
## centre of its slot): the fly target of a relic reveal or a picked relic
## card. A relic not shown yet (or folded into "+N") gives the place the
## next slot would take, at the tray's right end.
func relic_fly_target(relic_id: String) -> Vector2:
	for c: Node in _relic_box.get_children():
		var icon := c as RelicIcon
		if icon != null and icon.relic_id == relic_id:
			return icon.get_global_rect().get_center()
	var box: Rect2 = _relic_box.get_global_rect()
	return Vector2(box.end.x, box.position.y + maxf(box.size.y, float(RelicIcon.SLOT_ART) * _scale) * 0.5)


## A revealed relic reached the tray: its slot shows the art and pulses for
## balance.ui.relic_new_pulse_s.
func land_relic(relic_id: String) -> void:
	for c: Node in _relic_box.get_children():
		var icon := c as RelicIcon
		if icon != null and icon.relic_id == relic_id:
			icon.land(_f("relic_new_pulse_s", 2.0))


func _rebuild_relics(relics: Array[Dictionary], newest_pulses: bool) -> void:
	for c: Node in _relic_box.get_children():
		_relic_box.remove_child(c)
		if c != _relic_more:
			c.queue_free()
	var cap: int = int(_f("relic_strip_max", 10))
	var plan: Dictionary = UiFormat.strip_overflow(relics.size(), cap)
	var shown: int = plan["shown"]
	# The newest relic takes the last visible place while it pulses.
	var order: Array[Dictionary] = relics.duplicate()
	if newest_pulses and int(plan["extra"]) > 0:
		var newest: Dictionary = order.pop_back()
		order.insert(shown - 1, newest)
	for i: int in shown:
		var id: String = str(order[i].get("id", ""))
		var icon := RelicIcon.new()
		var entry: Dictionary = _db.relic(id) if _db != null else {}
		# The stat the relic buffs: a coloured lip and the tooltip's stat chip.
		icon.setup(id, entry, _safe, StatTags.of(_db).for_entry(entry))
		# A relic whose reveal is still playing lands later ([method land_relic]).
		icon.arriving = RelicRevealTracker.is_pending(id)
		if newest_pulses and order[i] == relics.back() and not icon.arriving:
			icon.pulse_s = _f("relic_new_pulse_s", 2.0)
		_relic_box.add_child(icon)
	if int(plan["extra"]) > 0:
		_relic_more.text = "+%d" % int(plan["extra"])
		_relic_box.add_child(_relic_more)


# Section: player signals

func _on_hp_changed(hp: int, max_hp: int) -> void:
	var hurt: bool = hp < _hp
	_hp = hp
	_hp_max = maxi(max_hp, 1)
	_hp_bar.set_value(hp, _hp_max)
	_hp_label.text = UiFormat.fraction(hp, max_hp)
	if hurt:
		_shake(_hp_bar)
		_shake(_heart)
		if not _reduce_flashing():
			_hit_flash = _f_hud("hit_flash_s", 0.08)


func _on_mana_changed(mana: int, max_mana: int) -> void:
	_mana_bar.set_value(mana, maxi(max_mana, 1))
	_mana_label.text = str(mana)
	_update_spell_tick()


func _update_spell_tick() -> void:
	var run: RunData = RunState.data
	if _db == null or run == null or run.spell_id.is_empty():
		_mana_bar.tick_value = -1.0
		_spell.visible = false
		return
	var entry: Dictionary = _db.spell(run.spell_id)
	_mana_bar.tick_value = float(entry.get("mana_cost", -1))
	_spell.glyph = SpellBadge.glyph_for(run.spell_id, _spell_cfg)
	_spell.visible = true
	var spell_name: String = str(entry.get("name", run.spell_id.capitalize()))
	_spell.tooltip_text = "%s (%d mana)" % [spell_name, int(_mana_bar.tick_value)]
	_spell.accessibility_name = _spell.tooltip_text


# Spell readiness: the glyph lights when mana covers the cost and dims when
# it does not. Becoming ready glints once (not with Reduce flashing) and
# hops 1 step (not with Reduce motion). Mana only: spells have no cooldown.
func _tick_spell(delta: float) -> void:
	if not _spell.visible:
		return
	var now: bool = SpellBadge.is_ready(_mana_bar.chip.value, _mana_bar.tick_value)
	if SpellBadge.became_ready(_spell_ready, now):
		if not _reduce_flashing():
			_spell.glint = 1.0
		_hop(_spell)
	_spell_ready = now
	_spell.castable = now
	if _spell.glint > 0.0:
		var glint_s: float = maxf(float(_spell_cfg.get("glint_s", 0.24)), 0.01)
		_spell.glint = maxf(_spell.glint - delta / glint_s, 0.0)


# Section: timed states

# Seconds left of each timed state the hero has: the Ward (read from the
# player) and the room's belt buffs.
func _status_left() -> Dictionary:
	var left: Dictionary = {}
	if _player != null and is_instance_valid(_player):
		var ward: Variant = _player.get(&"ward_left")
		var ward_time: Variant = _player.get(&"ward_time")
		if ward != null and ward_time != null and int(ward) > 0:
			left["ward"] = float(ward_time)
	if _buffs != null:
		for id: String in _status_model.order():
			if _buffs.is_active(id):
				left[id] = _buffs.seconds_left(id)
	return left


# Rebuilds the status row only when what it shows changes (an icon comes or
# goes, a pip loses a pixel).
func _tick_statuses() -> void:
	var shown: Array[Dictionary] = _status_model.update(_status_left())
	var sig: String = StatusModel.signature(shown, HudGlyphs.SIZE - 2)
	if sig == _status_sig:
		return
	_status_sig = sig
	var ids := PackedStringArray()
	for st: Dictionary in shown:
		ids.append(str(st["id"]))
	var pip_h: int = int(_status_cfg.get("pip_h_px", 2))
	var gap: int = int(_status_cfg.get("gap_px", 3))
	if ",".join(ids) == _status_ids:
		# Same icons: only the pips moved.
		var i: int = 0
		for c: Node in _status_box.get_children():
			if c is StatusIcon and i < shown.size():
				(c as StatusIcon).setup(shown[i], pip_h, _safe)
				i += 1
		return
	_status_ids = ",".join(ids)
	for c: Node in _status_box.get_children():
		_status_box.remove_child(c)
		c.queue_free()
	var x: float = 0.0
	var icon_size: Vector2 = StatusIcon.icon_size(pip_h)
	for st: Dictionary in shown:
		var icon := StatusIcon.new()
		icon.setup(st, pip_h, _safe)
		icon.position = Vector2(x, 0)
		_status_box.add_child(icon)
		x += icon_size.x + gap
	_status_box.size = Vector2(maxf(x - gap, 0.0), icon_size.y)
	_status_box.visible = not shown.is_empty()
	_layout()


# Section: XP motes

# Moves the motes and lets the ring take a share of the XP still to show as
# each one lands (the cue xp_mote; its own min_interval_s keeps it sparse).
func _tick_motes(delta: float) -> void:
	if _motes == null or (_motes.pending() == 0 and is_equal_approx(_ring.progress, _ring_target)):
		return
	if _reduce_motion:
		_motes.clear()
	var landed: int = _motes.tick(delta)
	for i: int in landed:
		var still: int = _motes.pending() + landed - i
		_ring.progress += (_ring_target - _ring.progress) / float(still)
	if landed > 0:
		AudioDirector.play_sfx(&"xp_mote")
		_hop(_ring)
	if _motes.pending() == 0:
		_ring.progress = _ring_target
	_mote_layer.queue_redraw()


# Each mote: a small Straw square with a Candle core and a Honey corner (the
# ring's own colours) inside a 1 px Ink outline, so it reads over bright and
# dark rooms alike, in whole HUD px.
func _draw_motes() -> void:
	if _motes == null or _motes.live_count() == 0:
		return
	var px: float = maxf(float(_mote_cfg.get("size_px", 3)), 1.0)
	var target: Vector2 = Vector2(_home.get(_ring, _ring.position)) + Vector2(XpRing.SIZE, XpRing.SIZE) / 2.0
	for at: Vector2 in _motes.positions(target):
		var corner: Vector2 = at - Vector2(floorf(px / 2.0), floorf(px / 2.0))
		_mote_layer.draw_rect(Rect2(corner - Vector2.ONE, Vector2(px + 2.0, px + 2.0)), UiPalette.INK)
		_mote_layer.draw_rect(Rect2(corner, Vector2(px, px)), UiPalette.STRAW)
		_mote_layer.draw_rect(Rect2(corner + Vector2(px - 1.0, px - 1.0), Vector2.ONE), UiPalette.HONEY)
		if px >= 3.0:
			_mote_layer.draw_rect(Rect2(corner + Vector2.ONE, Vector2(px - 2.0, px - 2.0)), UiPalette.CANDLE)


# Low health: the heart cracks and a steady 1 px failure-colour frame rings
# the bar (every mode, Reduce motion and Reduce flashing included); on top,
# the fill steps one shade hotter on each beat (1 Hz) and the heart hops
# 1 px, unless flashing or motion is reduced. A hit flashes the fill and the
# heart Candle for a few frames (art bible 4.1; not with Reduce flashing).
func _animate_low_hp() -> void:
	var low: bool = UiFormat.is_low(_hp, _hp_max, _f("low_hp_pct", 0.25))
	var want: StringName = &"heart_cracked" if low else &"heart"
	if _heart.icon != want:
		_heart.icon = want
	var flash: bool = _hit_flash > 0.0
	var colours: Dictionary = _heart_colours(flash)
	if colours != _heart.recolour:
		_heart.recolour = colours
	var beat: bool = false
	if low and not _reduce_flashing():
		var hz: float = _f("low_hp_pulse_hz", 1.0)
		beat = fposmod(_time * hz, 1.0) < 0.25
	_hp_bar.flash = flash
	_hp_bar.bright = 1 if beat else 0
	_hp_bar.alert_outline = UiPalette.semantic(&"failure", _safe) if low else Color(0, 0, 0, 0)
	if low and beat and not _reduce_motion and not _hops.has(_heart):
		_heart.position.y = float(_home.get(_heart, _heart.position).y) - 1.0
	elif not _hops.has(_heart) and not _shakes.has(_heart):
		_heart.position = _home.get(_heart, _heart.position)


func _heart_colours(flash: bool) -> Dictionary:
	if flash:
		return {"R": UiPalette.CANDLE, "r": UiPalette.BONE, "w": UiPalette.CANDLE}
	if _safe:
		return {"R": UiPalette.semantic(&"hp", true).lightened(0.15)}
	return {}


# Section: boss signals

func _on_boss_hp(hp: int, max_hp: int) -> void:
	_boss_bar.set_value(hp, maxi(max_hp, 1))


func _on_boss_phase(phase: int) -> void:
	_boss_phase = phase
	_rebuild_phase_pips(maxi(_boss_phases.get_child_count(), phase))
	_shake(_boss_box)
	if not _reduce_flashing():
		_phase_flash = PHASE_FLASH_S


# Phase studs read like lives: one lit brass stud per phase still to come,
# counting the current one, spent phases are empty sockets on the left.
func _rebuild_phase_pips(count: int) -> void:
	for c: Node in _boss_phases.get_children():
		_boss_phases.remove_child(c)
		c.queue_free()
	if count <= 1:
		return
	for i: int in count:
		var stud := TextureRect.new()
		stud.texture = HudArt.stud(i >= _boss_phase - 1)
		stud.stretch_mode = TextureRect.STRETCH_KEEP
		stud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stud.accessibility_name = "Phase %d of %d" % [_boss_phase, count]
		_boss_phases.add_child(stud)
	_layout()


# Section: rolls

func _on_roll_presented(result: RefCounted) -> void:
	var r := result as RollResult
	if r == null:
		return
	var life: float = _f("float_text_s", 0.8)
	match r.kind:
		&"attack":
			var d20_cfg: Dictionary = _db.balance("d20") if _db != null and _db.balance_sections().has("d20") else {}
			var text: String = RollText.attack_popup(r, bool(_settings.get("show_all_rolls", false)), d20_cfg)
			if text.is_empty():
				return
			var kind: StringName = &"crit" if r.is_crit else (&"fumble" if r.is_fumble else &"plain")
			_popup(kind, text, life)
		&"save":
			_popup_save(r, _f("save_card_s", 1.2))


func _popup(kind: StringName, text: String, life: float = 0.8) -> void:
	var p: RollPopup = _new_popup()
	p.play(kind, text, life)
	_push_popup(p)


# The save card: the single readout of a real-time save (the world text
# that used to repeat it is gone).
func _popup_save(r: RollResult, life: float) -> void:
	var p: RollPopup = _new_popup()
	p.play_save(RollText.save_parts(r), r.success, life)
	_push_popup(p)


func _new_popup() -> RollPopup:
	var p := RollPopup.new()
	p.rise_px = int(_f("float_text_rise_px", 12))
	p.pop_s = _f("popup_pop_s", 0.12)
	p.speed_factor = _roll_speed_factor()
	p.reduce_flashing = _reduce_flashing()
	p.reduce_motion = _reduce_motion
	p.safe_palette = _safe
	_popups.add_child(p)
	return p


func _push_popup(p: RollPopup) -> void:
	_stack.append(p)
	var drop: int = PopupStack.overflow(_stack.size(), _hud_i("popup_max", 4))
	for i: int in drop:
		_stack[i].expire()
	_place_popups()


func _prune_popups() -> void:
	var keep: Array[RollPopup] = []
	for p: RollPopup in _stack:
		if is_instance_valid(p) and not p.is_queued_for_deletion() and not p.finished():
			keep.append(p)
	_stack = keep


# Moves the combat text into its stack over the player's head.
func _place_popups() -> void:
	_prune_popups()
	if _stack.is_empty():
		return
	var sizes: Array[Vector2] = []
	var rises := PackedFloat32Array()
	for p: RollPopup in _stack:
		sizes.append(p.size)
		rises.append(p.rise_px_now())
	var vp: Vector2 = _popups.size
	var margin: float = 4.0
	var bounds := Rect2(margin, margin, vp.x - margin * 2.0, vp.y - margin * 2.0)
	# The player's head in the popups' own (HUD scaled) px.
	var head: Vector2 = _player_screen_pos(Vector2(0, -float(_hud_i("popup_anchor_px", 54))))
	var anchor: Vector2 = ((head - _popups.global_position) / _popups.scale.x).round()
	var banner := Rect2()
	if _banner.visible and not _banner_yielding:
		# The banner lives under the scaled root: map its rect through both.
		var g: Rect2 = _banner.get_global_transform() * Rect2(Vector2.ZERO, _banner.size)
		banner = Rect2((g.position - _popups.global_position) / _popups.scale.x, g.size / _popups.scale.x)
	var at: PackedVector2Array = PopupStack.place(anchor, sizes, rises, float(_hud_i("popup_gap_px", 2)), bounds, banner)
	for i: int in _stack.size():
		_stack[i].position = at[i]
	# The column steps aside from the banner; when it cannot (a wide save
	# card at text size 150%, a narrow screen) the banner lifts above the
	# column, and only when there is no room under the top clusters does it
	# give way and fade at once.
	if banner.has_area() and PopupStack.hits(at, sizes, banner):
		var col_top: float = INF
		for p: Vector2 in at:
			col_top = minf(col_top, p.y)
		var top_root: Vector2 = _root.get_global_transform().affine_inverse() * (_popups.global_position + Vector2(0, col_top) * _popups.scale)
		var lift: float = HudLayout.banner_lift(_home.get(_banner, _banner.position).y, _banner.size.y, top_root.y, _banner_min_top)
		if is_nan(lift):
			_yield_banner()
		else:
			_banner_lift = lift
			_banner.position.y = _home.get(_banner, _banner.position).y + lift


# Fades the room banner out at once (alpha only, 0.1 s).
func _yield_banner() -> void:
	_banner_yielding = true
	if _banner_tween != null and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.1)
	_banner_tween.tween_callback(func() -> void: _banner.visible = false)


func _player_screen_pos(offset: Vector2) -> Vector2:
	if _player != null and is_instance_valid(_player) and _player.is_inside_tree():
		return _player.get_global_transform_with_canvas().origin + offset
	return Vector2(get_viewport().get_visible_rect().size.x / 2.0, 120) + offset * 0.0


func _roll_speed_factor() -> float:
	var factors: Variant = _ui.get("roll_speed_factors", {})
	var key: String = str(_settings.get("roll_speed", "normal"))
	if factors is Dictionary and (factors as Dictionary).has(key):
		return float((factors as Dictionary)[key])
	return 1.0


# Section: juice
# Whole-pixel motion only (art bible 7): hops and shakes offset a node from
# its layout home by integer px and put it back.

func _hop(node: Control) -> void:
	if node == null or _reduce_motion:
		return
	_hops[node] = 0.0


func _shake(node: Control) -> void:
	if node == null or roundf(2.0 * AccessibilityApplier.shake_multiplier(_settings)) <= 0.0:
		return
	_shakes[node] = 0.0


# Fades [param node] in over 0.3 s, settling from above (not with Reduce
# motion, which shows it at once).
func _rise_in(node: Control) -> void:
	if _reduce_motion:
		node.modulate.a = 1.0
		return
	node.modulate.a = 0.0
	_rises[node] = 0.0


func _animate_juice(delta: float) -> void:
	var amp: float = roundf(2.0 * AccessibilityApplier.shake_multiplier(_settings))
	for node: Control in _shakes.keys():
		var t: float = float(_shakes[node]) + delta
		if not is_instance_valid(node) or t >= 0.1:
			_shakes.erase(node)
			if is_instance_valid(node):
				node.position = _home.get(node, node.position)
			continue
		_shakes[node] = t
		var dx: float = amp if t < 0.03 else (-amp if t < 0.07 else 0.0)
		node.position = Vector2(_home.get(node, node.position)) + Vector2(dx, 0)
	for node: Control in _hops.keys():
		var t: float = float(_hops[node]) + delta
		if not is_instance_valid(node) or t >= 0.25:
			_hops.erase(node)
			if is_instance_valid(node):
				node.position = _home.get(node, node.position)
			continue
		_hops[node] = t
		node.position = Vector2(_home.get(node, node.position)) - Vector2(0, roundf(3.0 * sin(PI * t / 0.25)))
	var rise_s: float = 0.3
	for node: Control in _rises.keys():
		var t: float = float(_rises[node]) + delta
		if not is_instance_valid(node) or t >= rise_s:
			_rises.erase(node)
			if is_instance_valid(node):
				node.position = _home.get(node, node.position)
				node.modulate.a = 1.0
			continue
		_rises[node] = t
		# Settles from 8 px higher and fades in, in whole px: it never dips
		# below its home, so it never crosses the key-hint strip.
		var k: float = 1.0 - t / rise_s
		node.position = Vector2(_home.get(node, node.position)) - Vector2(0, roundf(8.0 * k * k))
		node.modulate.a = 1.0 - k


# Section: settings

func _read_settings() -> void:
	var defaults: Variant = _ui.get("settings_defaults", {})
	_settings = (defaults as Dictionary).duplicate() if defaults is Dictionary else {}
	_settings.merge(Profile.data.effective_settings(), true)
	_safe = AccessibilityApplier.colourblind(_settings)
	_reduce_motion = AccessibilityApplier.motion_reduced(_settings)
	_hp_bar.safe_palette = _safe
	_mana_bar.safe_palette = _safe
	_status_sig = ""
	_status_ids = ""
	if _reduce_motion and _motes != null:
		_motes.clear()
	_boss_bar.safe_palette = false
	if _relic_key != "":
		_rebuild_relics(RunState.data.relics, false)
	_fit_boss_name()
	_layout()


func _reduce_flashing() -> bool:
	return AccessibilityApplier.reduce_flashing(_settings)


func _f(key: String, fallback: float) -> float:
	var v: Variant = _ui.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback


func _f_hud(key: String, fallback: float) -> float:
	var v: Variant = _hud_cfg.get(key, fallback)
	return float(v) if (v is float or v is int) else fallback


# A named block of balance.ui.hud ({} when absent).
func _hud_block(key: String) -> Dictionary:
	var v: Variant = _hud_cfg.get(key, {})
	return v as Dictionary if v is Dictionary else {}


func _hud_i(key: String, fallback: int) -> int:
	return int(_f_hud(key, float(fallback)))
