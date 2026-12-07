class_name BuildBadge
extends Control
## The build badge of the combat HUD (design/gdd/scorecard/builds.md rule 4):
## once a build family holds 2 items it names the build ("The Gambler")
## under the relic strip, with the family emblem and one pip per set tier
## (lit when on). When a set bonus switches on, the badge pops, flashes and
## shows the new rule for a few seconds ("Gambler 2: your first attack in
## each room is a guaranteed crit."), with the relic landing chime.
##
## Self-contained: it polls [code]RunState.data[/code] (cheap: the summary is
## rebuilt only when the owned relics or perks change) and places itself
## under the HUD's relic strip. The HUD adds it with one line.
## [codeblock]
## _root.add_child(BuildBadge.new())
## [/codeblock]

## Pixel emblems per family (12 x 12; "#" ink outline, "o" family colour,
## "." clear). Drawn here so the badge needs no art files.
const EMBLEMS: Dictionary = {
	"die": [
		"..########..",
		".#oooooooo#.",
		"#oo#oooo#oo#",
		"#oo#oooo#oo#",
		"#oooooooooo#",
		"#oooo##oooo#",
		"#oooo##oooo#",
		"#oooooooooo#",
		"#oo#oooo#oo#",
		"#oo#oooo#oo#",
		".#oooooooo#.",
		"..########..",
	],
	"fist": [
		"..#.#.#.#...",
		".#o#o#o#o#..",
		".#o#o#o#o#..",
		"#oooooooooo#",
		"#oooooooooo#",
		"#ooooooooo#.",
		"#o###oooooo#",
		"#ooooooooo#.",
		".#oooooooo#.",
		"..#ooooooo#.",
		"..#oooooo#..",
		"...######...",
	],
	"book": [
		"............",
		".####..####.",
		"#oooo##oooo#",
		"#o##o#o##oo#",
		"#oooo#ooooo#",
		"#o##o#o##oo#",
		"#oooo#ooooo#",
		"#o##o#o##oo#",
		"#oooo#ooooo#",
		"#####o######",
		".....#......",
		"............",
	],
	"boot": [
		"...######...",
		"...#oooo#...",
		"...#oooo#...",
		"...#oooo#...",
		"...#oooo#...",
		"...#oooo#...",
		"..#ooooo#...",
		".#oooooo####",
		"#oooooooooo#",
		"#oooooooooo#",
		"############",
		"............",
	],
	"coin": [
		"...######...",
		"..#oooooo#..",
		".#oo####oo#.",
		"#oo#oooo#oo#",
		"#oo#ooooooo#",
		"#oo#ooooooo#",
		"#oo#ooooooo#",
		"#oo#oooo#oo#",
		".#oo####oo#.",
		"..#oooooo#..",
		"...######...",
		"............",
	],
	"shield": [
		"############",
		"#oooo##oooo#",
		"#oooo##oooo#",
		"#oooo##oooo#",
		"############",
		"#oooo##oooo#",
		".#ooo##ooo#.",
		".#ooo##ooo#.",
		"..#oo##oo#..",
		"...#o##o#...",
		"....####....",
		"............",
	],
}
## How often the run is polled, seconds.
const POLL_S: float = 0.25
## How long a new set rule stays up, seconds.
const NEWS_S: float = 3.2
## Gap under the relic strip, px.
const GAP: float = 3.0

static var _emblem_cache: Dictionary = {}

var _signature: String = ""
var _poll_t: float = 0.0
var _family: String = ""
var _tiers_on: Dictionary = {}
var _row: HBoxContainer
var _emblem: TextureRect
var _name: Label
var _pips: HBoxContainer
var _news: Label
var _news_t: float = 0.0
var _primed: bool = false


func _ready() -> void:
	name = "BuildBadge"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_row = HBoxContainer.new()
	_row.add_theme_constant_override(&"separation", 3)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	_emblem = TextureRect.new()
	_emblem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_emblem)
	_name = Label.new()
	_name.theme_type_variation = &"LabelHud"
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_name)
	_pips = HBoxContainer.new()
	_pips.add_theme_constant_override(&"separation", 2)
	_pips.alignment = BoxContainer.ALIGNMENT_CENTER
	_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_pips)
	_news = Label.new()
	_news.theme_type_variation = &"LabelHud"
	_news.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_news.custom_minimum_size = Vector2(190, 0)
	_news.add_theme_color_override(&"font_color", UiPalette.CANDLE)
	_news.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_news.visible = false
	add_child(_news)


func _process(delta: float) -> void:
	_poll_t -= delta
	if _poll_t <= 0.0:
		_poll_t = POLL_S
		_poll()
	if _news_t > 0.0:
		_news_t -= delta
		_news.modulate.a = clampf(_news_t / 0.6, 0.0, 1.0)
		if _news_t <= 0.0:
			_news.visible = false
	_place()


## The family shown ("" while hidden), for bots, tests and evidence.
func family_shown() -> String:
	return _family if visible else ""


## The set rule on show ("" when none), for bots, tests and evidence.
func news_shown() -> String:
	return _news.text if _news.visible else ""


func _poll() -> void:
	var run: RunData = RunState.data if RunState != null else null
	var db: GameDb = GameData.db
	if run == null or db == null or not run.is_active() or not BuildIdentity.enabled(db):
		visible = false
		return
	var sig: String = signature(run)
	if sig == _signature:
		return
	_signature = sig
	refresh(BuildIdentity.summary(run, db), db)


## The owned relic and perk ids as one string (changes when the build does).
static func signature(run: RunData) -> String:
	var parts: PackedStringArray = []
	for r: Dictionary in run.relics:
		parts.append(str(r.get("id", "")))
	parts.append("|")
	for p: String in run.perk_ids:
		parts.append(p)
	return ",".join(parts)


## Shows [param summary] ([method BuildIdentity.summary]); a set bonus that
## was not on before gets the flourish (not on the first look at a resumed run).
func refresh(summary: Dictionary, db: GameDb) -> void:
	var fam: String = str(summary.get("family_id", ""))
	var fresh: Array[Dictionary] = []
	var now_on: Dictionary = {}
	for b: Dictionary in summary.get("set_bonuses_active", []):
		var key: String = "%s:%d" % [b["family"], int(b["tier"])]
		now_on[key] = true
		if _primed and not _tiers_on.has(key):
			fresh.append(b)
	_tiers_on = now_on
	var first_look: bool = not _primed
	_primed = true
	if fam == "":
		visible = false
		_family = ""
		return
	var colour: Color = summary.get("colour", UiPalette.BONE)
	var changed: bool = fam != _family
	_family = fam
	_emblem.texture = emblem_texture(str(BuildIdentity.family(db, fam).get("emblem", "die")), colour)
	_name.text = str(summary.get("name", ""))
	_name.add_theme_color_override(&"font_color", colour)
	for c: Node in _pips.get_children():
		c.queue_free()
	var count: int = int(summary.get("count", 0))
	for t: int in BuildIdentity.tiers(db, fam):
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(5, 5)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := StyleBoxFlat.new()
		sb.bg_color = colour if count >= t else UiPalette.UMBRA
		sb.border_color = UiPalette.INK
		sb.set_border_width_all(1)
		pip.add_theme_stylebox_override(&"panel", sb)
		_pips.add_child(pip)
	visible = true
	_row.reset_size()
	size = _row.size
	if first_look:
		return
	if not fresh.is_empty():
		var b: Dictionary = fresh.back()
		_show_news("%s %d: %s" % [BuildIdentity.short_name(db, str(b["family"])), int(b["tier"]), str(b["text"])])
		_flourish(colour)
	elif changed:
		_flourish(colour)


func _show_news(text: String) -> void:
	_news.text = text
	_news.visible = true
	_news.modulate.a = 1.0
	_news_t = NEWS_S


func _flourish(colour: Color) -> void:
	AudioDirector.play_sfx(&"relic_land")
	pivot_offset = size * Vector2(1.0, 0.5)
	var reduced: bool = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	var t := create_tween()
	modulate = Color(2.0, 2.0, 2.0, 1.0) if not reduced else Color.WHITE
	t.tween_property(self, "modulate", Color.WHITE, 0.35)
	if not reduced:
		scale = Vector2(1.4, 1.4)
		t.parallel().tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_name.add_theme_color_override(&"font_color", colour)


# Right-aligned under the HUD's relic strip (a sibling: same coordinates),
# or under the top right corner of the parent.
func _place() -> void:
	var parent := get_parent() as Control
	if parent == null:
		return
	var right: float = parent.size.x - 6.0
	var top: float = 40.0
	var strip: Variant = null
	var n: Node = parent
	while n != null and strip == null:
		strip = n.get(&"_relic_box")
		n = n.get_parent()
	if strip is Control and (strip as Control).is_visible_in_tree():
		var c := strip as Control
		right = c.position.x + c.size.x
		top = c.position.y + c.size.y + GAP
	_row.reset_size()
	size = _row.size
	position = Vector2(roundf(right - size.x), roundf(top))
	_row.position = Vector2.ZERO
	_news.size = Vector2(190, 0)
	_news.position = Vector2(roundf(size.x - 190.0), size.y + 2.0)


## The 12 x 12 emblem [param emblem_id] in [param colour] with an Ink
## outline (cached per emblem and colour).
static func emblem_texture(emblem_id: String, colour: Color) -> Texture2D:
	var key: String = "%s:%s" % [emblem_id, colour.to_html(false)]
	if _emblem_cache.has(key):
		return _emblem_cache[key]
	var rows: Array = EMBLEMS.get(emblem_id, EMBLEMS["die"])
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in mini(row.length(), 12):
			match row[x]:
				"#":
					img.set_pixel(x, y, UiPalette.INK)
				"o":
					img.set_pixel(x, y, colour)
	var tex := ImageTexture.create_from_image(img)
	_emblem_cache[key] = tex
	return tex
