class_name BossTeaser
extends RefCounted
## Rules of the act boss's teaser on the run map (polish A p3): from the
## first row the lair shows as a faintly lit silhouette at the bottom of the
## cutaway (the map descends), the way Slay the Spire keeps the boss icon at
## the top of its map. Until the boss has been met on an earlier night it is
## only "Something waits below"; afterwards it goes by its name. "Met" is
## read from the profile's story flags: [code]bosses_beaten.<id>[/code] (it
## was beaten) or [code]deaths_by_enemy.<id>[/code] (it killed the hero),
## the two records the game keeps of a boss fight.
## Text and look: balance.ui.map.boss_teaser.
## [codeblock]
## var met: bool = BossTeaser.met(Profile.data.flags, "cellar_warden")
## var title: String = BossTeaser.label("The Cellar Warden", met, cfg)
## [/codeblock]

const DEFAULT_UNMET_LABEL: String = "Something waits below"
const BEATEN_PREFIX: String = "bosses_beaten."
const KILLED_BY_PREFIX: String = "deaths_by_enemy."


## True when [param flags] (the profile's story flags) record a fight with
## [param boss_id] on an earlier night.
static func met(flags: Dictionary, boss_id: String) -> bool:
	if boss_id.is_empty():
		return false
	for prefix: String in [BEATEN_PREFIX, KILLED_BY_PREFIX]:
		var v: Variant = flags.get(prefix + boss_id, 0)
		if (v is int or v is float) and int(v) > 0:
			return true
		if v is bool and v:
			return true
	return false


## What the boss is called on the map and its card: [param boss_name] once
## [param is_met], else the "unmet_label" of [param cfg] (never an empty
## string: a boss with no name in data keeps the unmet label).
static func label(boss_name: String, is_met: bool, cfg: Dictionary = {}) -> String:
	var unmet: String = str(cfg.get("unmet_label", DEFAULT_UNMET_LABEL))
	if unmet.strip_edges().is_empty():
		unmet = DEFAULT_UNMET_LABEL
	return boss_name if is_met and not boss_name.strip_edges().is_empty() else unmet


## The card's line under the label ("met_blurb" or "unmet_blurb" of [param cfg]).
static func blurb(is_met: bool, cfg: Dictionary = {}) -> String:
	return str(cfg.get("met_blurb" if is_met else "unmet_blurb", ""))


## True when the pinned silhouette should show: the teaser is switched on
## and the lair's top edge ([param lair_top], view px after scrolling) is
## still below the part of the view that shows chambers ([param view_h]
## less the [param band] kept for the key hints).
static func pinned(lair_top: float, view_h: float, band: float, cfg: Dictionary = {}) -> bool:
	return bool(cfg.get("enabled", true)) and lair_top > view_h - band


## Where the silhouette's centre sits across the view: under the lair
## ([param lair_x]) when it can, kept clear of the key hints on the left
## ([param left_clear]) and inside the view's right edge.
static func anchor_x(lair_x: float, view_w: float, half_w: float, left_clear: float) -> float:
	var lo: float = left_clear + half_w
	var hi: float = view_w - half_w - 2.0
	return roundf(clampf(lair_x, minf(lo, hi), hi))


## The teaser label's opacity one frame on (map-routes.md, toast fix): while
## a toast is up ([param toast_left] seconds left, above 0) the label fades
## out, so a toast never lands on "Something waits below" at any Text size;
## afterwards it fades back. [param fade_s] is the full fade time.
static func label_alpha(alpha: float, toast_left: float, delta: float, fade_s: float) -> float:
	var target: float = 0.0 if toast_left > 0.0 else 1.0
	if fade_s <= 0.0:
		return target
	return move_toward(alpha, target, delta / fade_s)
