class_name TavernBubbles
extends RefCounted
## The tavern's side of the speech bubbles: what the room knows that the
## bubbles need each frame, kept out of [TavernView] so that file only makes
## four calls. Builds the [SpeechBubbles] for every named regular, gathers
## the facts the barks react to ([method refresh]), and each frame
## ([method frame]) works out where each tail aims, what the bubbles must
## stay off (the other regulars' name tags and candles, every prompt that
## is up) and hands it over.
## [codeblock]
## var glue := TavernBubbles.build(db, cosmetic_rng, names, patrons)
## add_child(glue.view)
## glue.refresh(db, profile, flags)            # whenever the tavern refreshes
## glue.frame(delta, view_rect, hero_x, walking, typing, prompts, hud.blocking_rects())   # every frame
## [/codeblock]

## The bubbles' node (add it to the room, after the name tags).
var view: SpeechBubbles
## The facts the barks react to ([BubbleBarks] lists them).
var state: Dictionary = {}

var _names: NameTags
## Leading words a killer's name loses ([code]balance.barks.name_articles[/code]).
var _articles: PackedStringArray = PackedStringArray()
## Station id -> PatronView.
var _patrons: Dictionary = {}


## Air kept between a bubble and a covering screen box (px).  # [lane:screens]
const COVER_GAP_PX: float = 4.0
## A speaker whose bubble anchor is less than this many rows above the
## dialogue box shows only a hood tip or a hairline over it, so counts as
## behind it (screens round 7: with the talk camera's drop, Ysolde's hood
## tip peeked over the box and her "..." sat on the hearth).  # [lane:screens]
const SPEAKER_HEAD_PX: float = 12.0

## Makes the bubbles for every regular who has a name tag in [param names]
## ([param patrons]: station id -> [PatronView]), reading
## [code]balance.barks[/code] from [param db] and drawing on [param rng].
static func build(db: GameDb, rng: RandomNumberGenerator, names: NameTags, patrons: Dictionary) -> TavernBubbles:
	var glue := TavernBubbles.new()
	glue._names = names
	glue._patrons = patrons
	glue.view = SpeechBubbles.new()
	glue.view.name = "SpeechBubbles"
	var barks: Dictionary = db.balance("barks") if db != null and db.balance_sections().has("barks") else {}
	glue.view.setup(barks, rng)
	if barks.get("name_articles") is Array:
		for a: Variant in barks["name_articles"]:
			glue._articles.append(str(a))
	if names != null:
		for id: String in names.ids():
			if patrons.get(id) is PatronView:
				glue.view.add_speaker(id, patrons[id] as PatronView)
	return glue


## Reads the facts again: last night's outcome and killer, Embers, feats
## waiting on Mara's tab, whether a story has been finished (a Veteran),
## nights started, Hands won and deaths.
func refresh(db: GameDb, profile: ProfileData, flags: FlagStore) -> void:
	state = facts(
		flags.get_string("last_run.result"), flags.get_string("last_run.killer"),
		bare_name(str(db.enemy(flags.get_string("last_run.killer")).get("name", "")) if not flags.get_string("last_run.killer").is_empty() else "", _articles),
		profile.embers, FeatBook.from_db(db, profile).claimable().size(),
		int(profile.legacy.get("stories_completed", 0)) > 0,
		flags.get_int("runs_started"), flags.get_int("hands_won"), flags.get_int("deaths_total"))


## [param name] without a leading word from [param articles] ("The Rat
## King" reads "Rat King"), so a bark's own "the" is not doubled.
static func bare_name(name: String, articles: PackedStringArray) -> String:
	for a: String in articles:
		if not a.is_empty() and name.begins_with(a) and name.length() > a.length():
			return name.substr(a.length())
	return name


## The state dictionary for the given facts (pure, for tests and staging).
static func facts(last_result: String, killer: String, killer_name: String, embers: int, feats_claimable: int,
		veteran: bool, runs: int, hands: int, deaths: int) -> Dictionary:
	return {
		"last_result": last_result, "killer": killer, "killer_name": killer_name, "embers": embers,
		"feats_claimable": feats_claimable, "veteran": veteran, "runs": runs, "hands": hands, "deaths": deaths,
	}


## One frame: places and advances every bubble. [param view_rect] is the
## part of the room on screen, [param walking] true while the Newcomer is
## free to walk, [param typing] true while the dialogue box is typing (the
## "..." dots hop), [param prompts] the room's [InteractionPrompt]s,
## [param hud_boxes] the HUD's boxes in viewport pixels
## ([method TavernHud.blocking_rects]): no bubble rises into them.
## [param covers] are screen boxes in viewport pixels that no bubble may
## touch (the open dialogue box: screens round 4 found the "..." bubble
## wedged on its top rail); they are kept [constant COVER_GAP_PX] clear.
func frame(delta: float, view_rect: Rect2, hero_x: float, walking: bool, typing: bool, prompts: Array,
		hud_boxes: Array[Rect2] = [], covers: Array[Rect2] = []) -> void:
	view.set_dots_moving(typing)
	var ceilings: Array[Rect2] = []
	for r: Rect2 in hud_boxes:
		ceilings.append(Rect2(r.position + view_rect.position, r.size))
	var obs: Dictionary = obstacles(prompts)
	for r: Rect2 in covers:  # [lane:screens]
		if r.has_area():
			(obs[""] as Array).append(Rect2(r.position + view_rect.position, r.size).grow(COVER_GAP_PX))
	var at: Dictionary = anchors()
	view.update(delta, view_rect, hero_x, walking, at, obs, state, ceilings)
	# The "..." bubble shows only while its speaker can be seen: when the
	# dialogue box covers them (every bond scene and talk at the bar) it
	# would float over the room with no owner (screens round 5: it sat on
	# the hearth fire), so it hides, as the name plates do.  # [lane:screens]
	var dots: SpeechBubble = view.dots_bubble()
	if dots != null:
		var talker: String = view.talking()
		dots.visible = at.has(talker) and not speaker_covered(at[talker] as Vector2, covers, view_rect.position)


## True when a speaker whose tail would aim at [param anchor] (patrons'
## parent coordinates) stands behind one of [param covers] (viewport
## boxes; [param view_origin] is the room point at the viewport's corner):
## their head is inside the box, or below its top edge within its width.
static func speaker_covered(anchor: Vector2, covers: Array[Rect2], view_origin: Vector2) -> bool:  # [lane:screens]
	for r: Rect2 in covers:
		if not r.has_area():
			continue
		var room := Rect2(r.position + view_origin, r.size)
		if anchor.x >= room.position.x and anchor.x <= room.end.x and anchor.y >= room.position.y - COVER_GAP_PX - SPEAKER_HEAD_PX:  # [lane:screens] round 7
			return true
	return false


## Where each regular's tail aims (id -> point, in the patrons' parent
## coordinates): the middle of their figure, above their fresh-line candle
## when it is lit, else above their name while it shows, else just over
## their head.
func anchors() -> Dictionary:
	var out: Dictionary = {}
	for id: String in _patrons:
		var p: PatronView = _patrons[id] as PatronView
		if p == null or not is_instance_valid(p) or (_names != null and not _names.ids().has(id)):
			continue
		var body: Rect2 = p.body_rect()
		out[id] = Vector2(roundf(body.get_center().x), anchor_y(body.position.y - p.bob_reach(),
			_names.label_rect(id).position.y if _names != null else INF,
			_names.stack_top(id) if _names != null else INF,
			_names != null and _names.alpha(id) > 0.0, p.is_fresh()))
	return out


## The row a tail aims at over one regular: [param stack_top] when their
## candle is lit ([param fresh]), else [param name_top] while their name
## shows ([param named]), else [param head_top].
static func anchor_y(head_top: float, name_top: float, stack_top: float, named: bool, fresh: bool) -> float:
	if fresh and not is_inf(stack_top):
		return minf(head_top, stack_top)
	if named and not is_inf(name_top):
		return minf(head_top, name_top)
	return head_top


## What the bubbles stay off: under each regular's id their name tag (with
## the candle over it when lit), which only their own bubble may ignore;
## under "" every prompt in [param prompts] that is up.
func obstacles(prompts: Array) -> Dictionary:
	var out: Dictionary = {"": []}
	if _names != null:
		for id: String in _names.ids():
			var p: PatronView = _patrons.get(id) as PatronView
			if p == null or not is_instance_valid(p) or not p.is_visible_in_tree():
				continue
			var boxes: Array = []
			var label: Rect2 = _names.label_rect(id)
			if _names.alpha(id) > 0.0:
				boxes.append(label)
			if p.is_fresh():
				# The candle beside the plate (screens round 5).  # [lane:screens]
				var c: Rect2 = _names.candle_rect(id)
				if c.has_area():
					boxes.append(c)
			if not boxes.is_empty():
				out[id] = boxes
	for pr: Variant in prompts:
		var prompt := pr as InteractionPrompt
		if prompt != null and prompt.is_shown():
			(out[""] as Array).append(prompt.rect())
	return out


## Evidence staging ([code]--tavern-bubbles=all|id,id[/code] with
## [code]--tavern-bubble-line=N[/code]): every listed regular says line
## [param line] of their pool at once (wrapping round, skipping lines that
## cannot be said in the current state), and the schedule stops.
func stage(who: String, line: int) -> void:
	view.ambient = false
	var ids: PackedStringArray = view.picker().speakers() if who == "all" or who == "1" else who.split(",", false)
	for id: String in ids:
		var pool: Array = view.picker().pool(id)
		var open: Array[int] = BubbleBarks.eligible(pool, state)
		if open.is_empty():
			continue
		var i: int = line % pool.size() if open.has(line % pool.size()) else open[line % open.size()]
		view.say(id, BubbleBarks.fill(str((pool[i] as Dictionary)["text"]), state))
