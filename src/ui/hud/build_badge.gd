class_name BuildBadge
extends Control
## The build badge of the combat HUD (design/gdd/scorecard/builds.md rule 4):
## once a build family holds 2 items it names the build ("The Gambler")
## under the relic strip, with the family emblem and one pip per set tier
## (lit when on). When a set bonus switches on, the badge flashes Candle, a
## four-ray burst lights the new pip, and a two-line card as wide as the badge
## names the rule for a few seconds ("Hot streak" / "Crits: next +20%"), with
## the relic landing chime. Hovering the badge shows every set rule in full.
##
## Self-contained: it polls [code]RunState.data[/code] (cheap: the summary is
## rebuilt only when the owned relics or perks change) and places itself
## under the HUD's relic strip. The HUD adds it with one line.
## [codeblock]
## _root.add_child(BuildBadge.new())
## [/codeblock]

## Family emblem symbols (art critiques rounds 2 to 6): hand-drawn 3/4 objects
## in their own materials, in the [PaletteGrid] legend, outlined in Ink. The
## 16 px emblem sets the 12 x 12 symbol in a chamfered Soot frame whose ring
## is the family colour from builds.json (one frame for the whole set); the
## 12 px emblem is a separate hand-drawn symbol for small spots, never a
## downscale. Keys are the [code]emblem[/code] ids of builds.json: a Bone d6
## (Gambler), a clenched fist with stepped knuckles and the thumb folded across
## (Bruiser), an open book whose page tops dip 1 px toward the spine, with 3
## single-pixel Arcane light lines per page (1 px tall, 1 px gaps), staggered
## in start and length so no page reads as a letter or a bar code (2 Arcane
## lines per page and an Arcane deep spine gap at the small size), and a
## Honey ribbon marker hanging from the spine as its one warm accent
## (Spellwright), "boot" the natural-1 d20 of art bible 7, redrawn from
## scratch in round 7 and refaced in round 8: a point-up hexagon (2 px Ink
## point, 2 px slope steps, vertical sides) round an upward Pewter N6
## triangle face (apex on the top point, base 6 px wide); Bone N7 facet
## upper left, Ash N5 upper right, and two lower facets meeting at the
## bottom point (Ash left, Dusk right), with no band across the waist; a
## 1 px wide, 5 px tall Soot "1" with a 1 px flag on the N6 face, and a
## 7 px Ink crack (one pixel a step) from the upper right facet to the
## lower left facet that crosses the numeral's foot (at the small size the
## hexagon, one Bone facet line from the top point, an Ash right facet
## and a jagged 4 px crack that stops inside the face; no band and no
## numeral) (Fumbler), a
## drawstring purse with a round Gold coin
## (Gold body, Honey rim on the bottom and right, Spark glint top left, Ink
## outline; no Flame) against its belly (Purse) and a heater shield with a
## Frost band and a domed iron boss in an Ink ring (Bulwark; at the small
## size straight sides, square top corners, an Ash rim and a 2 x 2 Bone and
## Pewter boss, so it reads as a metal shield and not a gem).
const EMBLEMS: Dictionary = {
	"die": {
		"big": [
			"............",
			"....88888...",
			"...882888.6.",
			"..88888886..",
			".777777766..",
			".727772766..",
			".777777656..",
			".777277766..",
			".777777765..",
			".727772765..",
			".77777776...",
			"............",
		],
		"small": [
			"..........",
			"...88886..",
			"..888886..",
			".7777766..",
			".7277276..",
			".7777766..",
			".7727765..",
			".7777765..",
			".777776...",
			"..........",
		],
	},
	"fist": {
		"big": [
			"............",
			"....fe......",
			"..fefdfe....",
			"..ededdefe..",
			"..edededed..",
			"..cccccccd..",
			"..edededed..",
			".feeeeecdd..",
			".dddddbcdd..",
			"..bbbbbcd...",
			"...dddcc....",
			"............",
		],
		"small": [
			"..........",
			"...fe.....",
			".fefdfe...",
			".edededfe.",
			".ccccccdd.",
			"feeeeecdd.",
			"dddddbcd..",
			".bbbbbcc..",
			"..ddcc....",
			"..........",
		],
	},
	"book": {
		"big": [
			"............",
			".888....888.",
			".8888768888.",
			".8rrr768rr8.",
			".8888768888.",
			".88rr76rrr8.",
			".8888768888.",
			".8rr876rr88.",
			".7777767777.",
			".qqqqqeqqqq.",
			"..ppppepppp.",
			".......e....",
		],
		"small": [
			"...........",
			".88.....88.",
			".8888p8888.",
			".8qq8pqq88.",
			".8888p8888.",
			".88qqp8qq8.",
			".7777p7777.",
			".qqqqeqqqq.",
			"..pppeppp..",
			"......e....",
		],
	},

	"boot": {
		"big": [
			",,,,,11,,,,,",
			",,,116611,,,",
			",1176626511,",
			"177762265151",
			"177766261551",
			"177666216551",
			"177666166551",
			"177661666551",
			"155515444441",
			",1115544411,",
			",,,115411,,,",
			",,,,,11,,,,,",
		],
		"small": [
			",,,,11,,,,",
			",,117611,,",
			"1167661611",
			"1676661551",
			"1766616551",
			"1666616551",
			"1666666551",
			"1166666511",
			",,116611,,",
			",,,,11,,,,",
		],
	},

	"coin": {
		"big": [
			"............",
			"......b.b...",
			".......b....",
			"......cdc...",
			".....edddc..",
			"....1edddcc.",
			"..FEE1dddcc.",
			".EEEEe1ddcc.",
			".EEEEe1dccc.",
			".EEEEe1cccc.",
			"..eee1bcccb.",
			"............",
		],
		"small": [
			"..........",
			".....b.b..",
			"......b...",
			".....cdc..",
			"....edddc.",
			"..FE1dddc.",
			".EEEe1ddc.",
			".EEEe1dcc.",
			"..ee1ccc..",
			"..........",
		],
	},

	"shield": {
		"big": [
			"............",
			".iiiiiiiiii.",
			".ijjjjjjjjh.",
			".kkkk11kkkk.",
			".jjj1761jjh.",
			".jjj1665jjh.",
			".ijjj55jjhh.",
			"..ijj11jjh..",
			"..iijjjjhh..",
			"...iijjhh...",
			"....ihhh....",
			"............",
		],
		"small": [
			"..........",
			".55555555.",
			".5jjjjjh5.",
			".5kk76kk5.",
			".5jj66jh5.",
			".5jjjjjh5.",
			".5ijjjhh5.",
			"..5ijjh5..",
			"...5hh5...",
			"....55....",
		],
	},

}
## Emblem sizes in px: the framed HUD emblem and the small one.
const EMBLEM_PX: int = 16
const EMBLEM_SMALL_PX: int = 12
## Set pips: [constant PIP_PX] square with an Ink edge, lit Gold, unlit Dusk.
const PIP_PX: int = 6
const PIP_GAP: int = 2
## Size of the Signature gem pip, px (build-progression.md A1).
const SIG_PX: int = 10
## Extra width of a Signature card over the badge, px (critic round 6:
## none, so the card lines up with the badge edge for edge).
const SIG_CARD_EXTRA: float = 0.0
## Padding inside the oak tag, px.
const PAD := Vector2(4, 3)
## The set-rule card is as wide as the badge, and never narrower than this, px.
const CARD_MIN_W: float = 112.0
## The badge's Candle flash and the new pip's spark, seconds.
const FLASH_S: float = 0.06
const SPARK_S: float = 0.45
## How often the run is polled, seconds.
const POLL_S: float = 0.25
## How long a new set rule stays up, seconds (ui.json build_badge.news_s wins).
const NEWS_S: float = 3.2
## The flourish burst: a four-ray burst on the new pip (Gold rays, a Spark
## centre, a Candle tip on each ray), as unit steps from its centre.
const BURST_RAYS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
## Gap under the relic strip, px.
const GAP: float = 3.0

static var _emblem_cache: Dictionary = {}

var _signature: String = ""
var _poll_t: float = 0.0
var _family: String = ""
var _colour: Color = UiPalette.BONE
var _tiers_on: Dictionary = {}
var _row: HBoxContainer
var _emblem: TextureRect
var _name: Label
var _pips: Control
var _pip_count: int = 0
var _pips_lit: int = 0
## Index of the Signature pip (build-progression.md A1), -1 for none.
var _sig_pip: int = -1
var _card: Control
var _news: RichTextLabel
var _news_plain: String = ""
## Extra card width for a Signature card, px (room for the gem and padding).
var _card_extra: float = 0.0
## True while the card shows a Signature (its gem is drawn in the margin).
var _card_gem: bool = false
var _news_t: float = 0.0
var _flash_t: float = 0.0
var _spark_t: float = 0.0
var _spark_pip: int = -1
var _primed: bool = false
## Debug only: [code]--badge-flash-hold=<s>[/code] keeps the flourish's flash
## and burst on for that long, so a still capture can show them (evidence).
var _hold_s: float = 0.0


func _ready() -> void:
	name = "BuildBadge"
	# PASS (not STOP) so the badge shows its full set rules on hover without
	# eating clicks meant for the room.
	mouse_filter = Control.MOUSE_FILTER_PASS
	if OS.is_debug_build():
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--badge-flash-hold="):
				_hold_s = maxf(a.get_slice("=", 1).to_float(), 0.0)
	visible = false
	_row = HBoxContainer.new()
	_row.add_theme_constant_override(&"separation", 3)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	_emblem = TextureRect.new()
	_emblem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	_emblem.custom_minimum_size = Vector2(EMBLEM_PX, EMBLEM_PX)
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_child(_emblem)
	_name = Label.new()
	_name.theme_type_variation = &"LabelHud"
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_name.add_theme_constant_override(&"shadow_offset_x", 0)
	_name.add_theme_constant_override(&"shadow_offset_y", 0)
	_row.add_child(_name)
	_pips = Control.new()
	_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_pips.draw.connect(_draw_pips)
	_row.add_child(_pips)
	_card = Control.new()
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.visible = false
	_card.draw.connect(func() -> void:
		draw_oak_tag(_card, Rect2(Vector2.ZERO, _card.size))
		if _card_gem:
			_card.draw_texture(signature_gem(true), Vector2(PAD.x + 2.0, PAD.y + 2.0)))
	add_child(_card)
	_news = RichTextLabel.new()
	_news.bbcode_enabled = true
	_news.fit_content = true
	_news.scroll_active = false
	_news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_news.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_news.add_theme_color_override(&"default_color", UiPalette.CANDLE)
	_news.add_theme_constant_override(&"line_separation", -1)
	_card.add_child(_news)


func _process(delta: float) -> void:
	_poll_t -= delta
	if _poll_t <= 0.0:
		_poll_t = POLL_S
		_poll()
	if _news_t > 0.0:
		_news_t -= delta
		_card.modulate.a = clampf(_news_t / 0.4, 0.0, 1.0)
		if _news_t <= 0.0:
			_card.visible = false
	if _flash_t > 0.0 or _spark_t > 0.0:
		if _hold_s > 0.0:
			_hold_s = maxf(_hold_s - delta, 0.0)
		else:
			_flash_t = maxf(_flash_t - delta, 0.0)
			_spark_t = maxf(_spark_t - delta, 0.0)
		queue_redraw()
		_pips.queue_redraw()
	_place()


## The family shown ("" while hidden), for bots, tests and evidence.
func family_shown() -> String:
	return _family if visible else ""


## The set rule on show ("" when none), for bots, tests and evidence.
func news_shown() -> String:
	return _news_plain if _card.visible else ""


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
	_colour = colour
	var changed: bool = fam != _family
	_family = fam
	_emblem.texture = emblem_texture(str(BuildIdentity.family(db, fam).get("emblem", "die")), colour)
	_name.text = str(summary.get("name", ""))
	tooltip_text = rules_tooltip(db, fam)
	_name.add_theme_color_override(&"font_color", colour)
	var count: int = int(summary.get("count", 0))
	var tiers: Array = BuildIdentity.tiers(db, fam)
	_pip_count = tiers.size()
	_sig_pip = tiers.find(BuildIdentity.signature_tier(db, fam))
	_pips_lit = 0
	for t: Variant in tiers:
		if count >= int(t):
			_pips_lit += 1
	_pips.custom_minimum_size = Vector2(_pip_count * PIP_PX + maxi(_pip_count - 1, 0) * PIP_GAP + (SIG_PX - PIP_PX + 1 if _sig_pip >= 0 else 0), PIP_PX)
	_pips.queue_redraw()
	visible = true
	_row.reset_size()
	size = _row.size + PAD * 2.0
	queue_redraw()
	if first_look:
		return
	if not fresh.is_empty():
		var b: Dictionary = fresh.back()
		var c: Dictionary = card_text(db, str(b["family"]), int(b["tier"]), str(b["text"]))
		var is_sig: bool = int(b["tier"]) == BuildIdentity.signature_tier(db, str(b["family"]))
		_show_news(str(c["title"]), str(c["line"]), _news_seconds(db), is_sig)
		_flourish(colour, signature_cue(str(b["family"])) if int(b["tier"]) == BuildIdentity.signature_tier(db, str(b["family"])) else &"")
	elif changed:
		_flourish(colour)


## The two lines of the set-rule card for [param family_id] at [param tier]:
## {"title", "line"} from ui.json [code]build_badge.cards[/code], else made from
## the rule [param text] (its name before a colon, or the family's short name).
## No tier number: the badge's pips already show the tiers (art critique round 2).
static func card_text(db: GameDb, family_id: String, tier: int, text: String) -> Dictionary:
	var v: Variant = db.balance_value("ui", "build_badge.cards.%s.%d" % [family_id, tier], null) if db != null else null
	if v is Dictionary and (v as Dictionary).has("title") and (v as Dictionary).has("line"):
		return {"title": str(v["title"]), "line": str(v["line"])}
	var cut: int = text.find(": ")
	if cut > 0 and cut <= 24:
		return {"title": text.left(cut), "line": text.substr(cut + 2)}
	return {"title": BuildIdentity.short_name(db, family_id) if db != null else family_id.capitalize(), "line": text}


## The card as bbcode: the title in the family [param colour], then the line
## under it (Candle, the label's default colour).
static func card_bbcode(title: String, line: String, colour: Color) -> String:
	return "[color=#%s]%s[/color]\n%s" % [colour.to_html(false), title, line]


## The full set rules of [param family_id], one tier a line, for the hover
## tooltip ("2 items: Your first attack in each room is a guaranteed crit.").
static func rules_tooltip(db: GameDb, family_id: String) -> String:
	var lines: PackedStringArray = [str(BuildIdentity.family(db, family_id).get("name", family_id))]
	for t: int in BuildIdentity.tiers(db, family_id):
		lines.append("%d items: %s" % [t, str(BuildIdentity.set_bonus(db, family_id, t).get("text", ""))])
	return "\n".join(lines)


func _news_seconds(db: GameDb) -> float:
	var v: Variant = db.balance_value("ui", "build_badge.news_s", NEWS_S) if db != null else NEWS_S
	return float(v) if (v is float or v is int) else NEWS_S


func _gem_col() -> float:
	return float(SIG_PX + 4) if _card_gem else 0.0


func _card_w() -> float:
	return maxf(size.x, CARD_MIN_W) + _card_extra


func _show_news(title: String, line: String, seconds: float = NEWS_S, signature: bool = false) -> void:
	_news_plain = "%s: %s" % [title, line]
	var f: Font = get_theme_font(&"font", &"LabelMicro")
	if f != null:
		_news.add_theme_font_override(&"normal_font", f)
	_news.add_theme_font_size_override(&"normal_font_size", get_theme_font_size(&"font_size", &"LabelMicro"))
	_news.text = card_bbcode(title, line, UiPalette.STRAW if signature else _colour)
	_card_extra = SIG_CARD_EXTRA if signature else 0.0
	if signature:
		# A Candle SIGNATURE kicker, the name a size up in Straw, the effect
		# stepped back to Bone (critic rounds 3, 6 and 7). The card grows
		# leftward from the badge's right edge when the name needs it.
		_news.clear()
		_news.push_color(UiPalette.CANDLE)
		_news.add_text(SIGNATURE_KICKER + "\n")
		_news.pop()
		var big: Font = _sig_name_font()
		if big != null:
			_news.push_font(big, _sig_name_px())
		_news.push_color(UiPalette.STRAW)
		_news.add_text(title + "\n")
		_news.pop()
		if big != null:
			_news.pop()
		_news.push_color(UiPalette.BONE)
		_news.add_text(line)
		_news.pop()
		_card_extra = sig_extra(_sig_need_w(title, line, f), maxf(size.x, CARD_MIN_W))
	_card_gem = signature
	# A Signature card keeps a column for its gem; both lines start after it.
	_news.position = PAD + Vector2(1 + (SIG_PX + 4 if signature else 0), -1)
	var w: float = _card_w()
	_news.custom_minimum_size = Vector2(w - PAD.x * 2.0 - 2.0 - _gem_col(), 0)
	_news.size = _news.custom_minimum_size
	_card.size = Vector2(w, 0.0)
	_fit_card()
	_card.visible = true
	_card.modulate.a = 1.0
	_news_t = seconds
	_place()
	var reduced: bool = AccessibilityApplier.motion_reduced(UiThemeBuilder.live_settings())
	if reduced:
		_card.modulate.a = 0.0
		create_tween().tween_property(_card, "modulate:a", 1.0, 0.12)
	else:
		# Swings down from its top rail like a hanging sign (art bible 7).
		_card.pivot_offset = Vector2(_card.size.x * 0.5, 0.0)
		_card.scale = Vector2(1.0, 0.0)
		var t := create_tween()
		# Overshoots by one pixel only (art bible 7; critic round 7).
		t.tween_property(_card, "scale", Vector2(1.0, 1.0 + 1.0 / maxf(_card.size.y, 1.0)), 0.11)
		t.tween_property(_card, "scale", Vector2.ONE, 0.05)


# The Signature name's font: Jersey 15 in the Jersey style (one size up
# from the card's Jersey 10, critic round 7), else the heading font.
func _sig_name_font() -> Font:
	if UiFonts.live_style() == UiFonts.JERSEY_STYLE:
		return UiFonts.family_font(UiFonts.JERSEY15)
	return UiFonts.font_for(&"heading")


func _sig_name_px() -> int:
	if UiFonts.live_style() == UiFonts.JERSEY_STYLE:
		return UiFonts.NATIVE[UiFonts.JERSEY15]
	return UiThemeBuilder.live_role_size(&"heading")


# The width a Signature card needs so neither its name nor its effect
# wraps (critic round 7): the gem column, the wider line and the padding.
func _sig_need_w(title: String, line: String, small: Font) -> float:
	var small_px: int = get_theme_font_size(&"font_size", &"LabelMicro")
	var w: float = 0.0
	var big: Font = _sig_name_font()
	if big != null:
		w = big.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, _sig_name_px()).x
	if small != null:
		w = maxf(w, small.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, small_px).x)
		w = maxf(w, small.get_string_size(SIGNATURE_KICKER, HORIZONTAL_ALIGNMENT_LEFT, -1, small_px).x)
	return ceilf(w) + PAD.x * 2.0 + 4.0 + float(SIG_PX + 4)


## How much wider than the badge ([param badge_w]) a Signature card that
## needs [param need_w] is: none when it fits, else at least
## [constant SIG_STEP_MIN] px so the step reads as deliberate (round 8).
static func sig_extra(need_w: float, badge_w: float) -> float:
	var extra: float = ceilf(need_w - badge_w)
	if extra <= 0.0:
		return 0.0
	return maxf(extra, SIG_STEP_MIN)


## Least step, px, between a wider Signature card and the badge edge.
const SIG_STEP_MIN: float = 6.0


## The kicker over a Signature card's name.
const SIGNATURE_KICKER: String = "SIGNATURE"


## The sting of [param family_id]'s Signature ("signature_gambler").
static func signature_cue(family_id: String) -> StringName:
	return StringName("signature_" + family_id)


func _flourish(_colour_unused: Color, cue: StringName = &"") -> void:
	AudioDirector.play_sfx(cue if cue != &"" else &"relic_land")
	_flash_t = FLASH_S
	_spark_t = SPARK_S
	_spark_pip = _pips_lit - 1
	queue_redraw()
	_pips.queue_redraw()


func _draw() -> void:
	if not visible:
		return
	var r := Rect2(Vector2.ZERO, size)
	draw_oak_tag(self, r)
	if _flash_t > 0.0:
		var calm: bool = AccessibilityApplier.reduce_flashing(UiThemeBuilder.live_settings())
		# Art critique round 3: never a translucent fill (Candle over Soot
		# mixes to Pewter, the fumble colour, and reads as disabled). The flash
		# lights the tag's rim in solid Candle and keeps the Soot fill.
		if not calm:
			draw_rect(Rect2(r.position + Vector2(1.5, 1.5), r.size - Vector2(3, 3)), UiPalette.CANDLE, false, 1.0)
		draw_rect(Rect2(r.position + Vector2(0.5, 0.5), r.size - Vector2.ONE), UiPalette.CANDLE, false, 1.0)


func _draw_pips() -> void:
	for i: int in _pip_count:
		var at := Vector2(i * (PIP_PX + PIP_GAP), 0)
		if i == _sig_pip:
			draw_signature_pip(_pips, at + Vector2(0, -float(SIG_PX - PIP_PX) / 2.0), i < _pips_lit)
			continue
		_pips.draw_rect(Rect2(at, Vector2(PIP_PX, PIP_PX)), UiPalette.INK)
		_pips.draw_rect(Rect2(at + Vector2.ONE, Vector2(PIP_PX - 2, PIP_PX - 2)), UiPalette.GOLD if i < _pips_lit else UiPalette.DUSK)
		if i < _pips_lit:
			_pips.draw_rect(Rect2(at + Vector2.ONE, Vector2(1, 1)), UiPalette.SPARK)
	if _spark_t > 0.0 and _spark_pip >= 0 and _spark_pip < _pip_count:
		# A four-ray burst on the new pip (a cousin of the crit burst): Spark
		# centre, Gold rays and a Candle tip on each ray, 7 x 7 so the tips break
		# out past the pip's Ink edge. It holds full size
		# for the first half, then shrinks to the bare centre.
		var c := Vector2i(_spark_pip * (PIP_PX + PIP_GAP) + PIP_PX / 2 - 1, PIP_PX / 2 - 1)
		var reach: int = 3 if (_hold_s > 0.0 or _spark_t > SPARK_S * 0.5) else (1 if _spark_t > SPARK_S * 0.2 else 0)
		for d: Vector2i in BURST_RAYS:
			for k: int in range(1, reach + 1):
				var col: Color = UiPalette.CANDLE if k == 3 else UiPalette.GOLD
				_pips.draw_rect(Rect2(Vector2(c + d * k), Vector2.ONE), col)
		_pips.draw_rect(Rect2(Vector2(c), Vector2.ONE), UiPalette.SPARK)


## The Signature gem (build-progression.md A1; critic rounds 1 and 2): a
## cut 10 x 10 diamond, a size up from the square tier pips. Lit: a Straw rim
## on the upper left and a Straw girdle line, Spark crown facets, a Gold
## pavilion with a Spark ridge down its middle and Flame lower right facets.
## Unlit: a Dusk stone with an Ash rim, girdle, ridge and culet (so the
## whole diamond reads on the Soot tag) and a 2 px Honey catchlight on its
## upper left (there is more to come). Keys: K Ink,
## S Straw, C Candle, Y Spark, G Gold, F Flame, U Umbra, D Dusk, H Honey,
## A Ash.
const SIG_GEM: Dictionary = {
	"lit": [
		"....KK....",
		"...KSSK...",
		"..KCSYYK..",
		".KSYYYYGK.",
		"KSYYYYYGFK",
		"KGGGGGGFFK",
		".KGGYGFFK.",
		"..KGGYFK..",
		"...KGFK...",
		"....KK....",
	],
	"unlit": [
		"....KK....",
		"...KAAK...",
		"..KAPDDK..",
		".KAHDDDAK.",
		"KAAAAAAAAK",
		"KDDDADDDDK",
		".KDDADDDK.",
		"..KDADDK..",
		"...KAAK...",
		"....KK....",
	],
}
const _GEM_COLOURS: Dictionary = {"K": UiPalette.INK, "S": UiPalette.STRAW, "C": UiPalette.CANDLE, "Y": UiPalette.SPARK,
	"G": UiPalette.GOLD, "F": UiPalette.FLAME, "U": UiPalette.UMBRA, "D": UiPalette.DUSK, "H": UiPalette.HONEY, "A": UiPalette.ASH, "P": UiPalette.PEWTER}
static var _gem_cache: Dictionary = {}


## The Signature gem texture, lit or unlit (cached).
static func signature_gem(lit: bool) -> Texture2D:
	var key: String = "lit" if lit else "unlit"
	if _gem_cache.has(key):
		return _gem_cache[key]
	var rows: Array = SIG_GEM[key]
	var img := Image.create_empty(SIG_PX, SIG_PX, false, Image.FORMAT_RGBA8)
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			var ch: String = row[x]
			if _GEM_COLOURS.has(ch):
				img.set_pixel(x, y, _GEM_COLOURS[ch])
	var tex := ImageTexture.create_from_image(img)
	_gem_cache[key] = tex
	return tex


## Draws the Signature gem with its top left at [param at].
static func draw_signature_pip(ci: CanvasItem, at: Vector2, lit: bool) -> void:
	ci.draw_texture(signature_gem(lit), at)


## The HUD's oak tag (art bible 7 panels, small): Ink outside, a Dark oak
## edge, Soot fill, a Honey highlight along the top and left, chamfered
## corners and a brass stud at each top corner.
static func draw_oak_tag(ci: CanvasItem, r: Rect2) -> void:
	var p: Vector2 = r.position
	var w: float = r.size.x
	var h: float = r.size.y
	ci.draw_rect(Rect2(p + Vector2(1, 0), Vector2(w - 2, h)), UiPalette.INK)
	ci.draw_rect(Rect2(p + Vector2(0, 1), Vector2(w, h - 2)), UiPalette.INK)
	ci.draw_rect(Rect2(p + Vector2(1, 1), Vector2(w - 2, h - 2)), UiPalette.DARK_OAK)
	ci.draw_rect(Rect2(p + Vector2(2, 2), Vector2(w - 4, h - 4)), UiPalette.SOOT)
	ci.draw_rect(Rect2(p + Vector2(2, 2), Vector2(w - 4, 1)), UiPalette.HONEY)
	ci.draw_rect(Rect2(p + Vector2(2, 3), Vector2(1, h - 5)), UiPalette.HONEY)
	for x: float in [2.0, w - 4.0]:
		ci.draw_rect(Rect2(p + Vector2(x, 2), Vector2(2, 2)), UiPalette.GOLD)
		ci.draw_rect(Rect2(p + Vector2(x, 2), Vector2(1, 1)), UiPalette.SPARK)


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
	size = (_row.size + PAD * 2.0).round()
	position = Vector2(roundf(right - size.x), roundf(top))
	_row.position = PAD
	if _card.visible:
		_fit_card()
	_card.position = Vector2(roundf(size.x - _card.size.x), size.y + 2.0)


# The card hugs the wrapped rule text (it settles after the text's layout pass).
func _fit_card() -> void:
	var h: float = roundf(float(_news.get_content_height()) + PAD.y * 2.0 - 1.0 + (1.0 if _card_gem else 0.0))
	var w: float = _card_w()
	if not is_equal_approx(_card.size.y, h) or not is_equal_approx(_card.size.x, w):
		_card.size = Vector2(w, h)
		_news.custom_minimum_size.x = w - PAD.x * 2.0 - 2.0 - _gem_col()
		_card.pivot_offset = Vector2(w * 0.5, 0.0)
		_card.queue_redraw()


## The family emblem [param emblem_id] with [param colour] as its frame ring
## at [param px] (16: framed, for the HUD badge; 12: the small symbol alone).
## Cached per emblem, colour and size.
static func emblem_texture(emblem_id: String, colour: Color, px: int = EMBLEM_PX) -> Texture2D:
	var key: String = "%s:%s:%d" % [emblem_id, colour.to_html(false), px]
	if _emblem_cache.has(key):
		return _emblem_cache[key]
	var art: Dictionary = EMBLEMS.get(emblem_id, EMBLEMS["die"])
	var img: Image
	if px <= EMBLEM_SMALL_PX:
		img = Image.create_empty(EMBLEM_SMALL_PX, EMBLEM_SMALL_PX, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		PaletteGrid.stamp(img, PaletteGrid.image(art["small"]), Vector2i(1, 1))
	else:
		img = PaletteGrid.image(_frame_rows(EMBLEM_PX), true, {"X": colour})
		PaletteGrid.stamp(img, PaletteGrid.image(art["big"]), Vector2i(2, 2))
	var tex := ImageTexture.create_from_image(img)
	_emblem_cache[key] = tex
	return tex


# A chamfered square frame: "X" ring (the family colour), Soot inside.
static func _frame_rows(n: int) -> Array:
	var rows: Array = []
	for y: int in n:
		var r: String = ""
		for x: int in n:
			if x == 0 or y == 0 or x == n - 1 or y == n - 1 or ((x == 1 or x == n - 2) and (y == 1 or y == n - 2)):
				r += "."
			elif x == 1 or y == 1 or x == n - 2 or y == n - 2:
				r += "X"
			else:
				r += "2"
		rows.append(r)
	return rows
