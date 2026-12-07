class_name Keepsakes
extends RefCounted
## The run side of keepsakes (design/gdd/scorecard/bonds-keepsakes.md): applies
## the carried keepsake at the cellar door and exposes its passive build
## effects. The carried keepsake lives on the run as
## [code]run.run_flags["keepsake"] = {"id", "rank", "family"}[/code], so a
## resumed night keeps it.
##
## [code]effects[/code] of the rank apply once through the effect registry
## (start Luck, start gold, run modifiers, stat bonuses). [code]build[/code]
## effects are passive [code]build_modifier[/code] and [code]build_hook[/code]
## entries: [ModifierStack], [RelicHooks] and [EconomyRules] add them through
## [method build_effects] and [method hook_owner].
##
## Usage:
## [codeblock]
## Keepsakes.apply_at_start(run, db, registry, streams, profile, options.get("keepsake_id", ""))
## stack.add_effects(Keepsakes.build_effects(run, db))
## [/codeblock]

## run_flags key of the carried keepsake.
const RUN_FLAG: String = "keepsake"
## Effect source prefix ("keepsake:<id>").
const SOURCE_PREFIX: String = "keepsake:"


## The keepsake entry, or {}.
static func def(db: GameDb, keepsake_id: String) -> Dictionary:
	if db == null or keepsake_id.is_empty():
		return {}
	return db.entry(&"keepsakes", keepsake_id)


## The rank entry (1 to 3) of [param keepsake_id], or {}.
static func rank_def(db: GameDb, keepsake_id: String, rank: int) -> Dictionary:
	var ranks: Array = def(db, keepsake_id).get("ranks", [])
	if ranks.is_empty():
		return {}
	return ranks[clampi(rank, 1, ranks.size()) - 1]


## Applies [param keepsake_id] to the fresh [param run]: checks the profile
## owns it (unless [param force]), applies its rank's start effects, marks the
## run and records it as held and chosen on the profile. "" or an unowned id
## clears the held keepsake and applies nothing. With [param force] an
## unowned id applies anyway, and "" takes the [code]--keepsake[/code] debug
## argument. Returns true when applied.
static func apply_at_start(run: RunData, db: GameDb, registry: EffectRegistry, streams: RngStreams,
		profile: ProfileData, keepsake_id: String, force: bool = false) -> bool:
	if run == null or db == null or profile == null:
		return false
	var book := BondBook.new(db, profile)
	if force and keepsake_id.is_empty():
		keepsake_id = BondDebug.keepsake_arg()
	var entry: Dictionary = def(db, keepsake_id)
	if entry.is_empty() or (not force and not book.owns(keepsake_id)):
		book.set_held("")
		run.run_flags.erase(RUN_FLAG)
		return false
	var rank: int = book.rank(keepsake_id)
	run.run_flags[RUN_FLAG] = {"id": keepsake_id, "rank": rank, "family": str(entry.get("family", ""))}
	book.set_held(keepsake_id)
	if book.owns(keepsake_id):
		book.choose(keepsake_id)
	if registry != null:
		var ctx := EffectContext.new(db, streams)
		ctx.run = run
		ctx.profile = profile
		ctx.source = StringName(SOURCE_PREFIX + keepsake_id)
		registry.apply_all(rank_def(db, keepsake_id, rank).get("effects", []), ctx)
	return true


## True in a debug build started with [code]--keepsake=<id>[/code]: the run
## carries that keepsake even when the profile does not own it.
static func debug_forced() -> bool:
	return not BondDebug.keepsake_arg().is_empty()


## The keepsake [param run] carries: {"id", "rank", "family"} or {}.
static func held(run: RunData) -> Dictionary:
	if run == null:
		return {}
	var v: Variant = run.run_flags.get(RUN_FLAG)
	return v if v is Dictionary and str((v as Dictionary).get("id", "")) != "" else {}


## The passive build effects of the carried keepsake (empty when none).
static func build_effects(run: RunData, db: GameDb) -> Array:
	var h: Dictionary = held(run)
	if h.is_empty():
		return []
	return rank_def(db, str(h["id"]), int(h.get("rank", 1))).get("build", [])


## An owner entry shaped like [RelicHooks]' relic owners, so the keepsake's
## build hooks fire; {} when nothing is carried. Hook state lives in
## [code]run.run_flags["keepsake"]["state"][/code].
static func hook_owner(run: RunData, db: GameDb) -> Dictionary:
	var h: Dictionary = held(run)
	if h.is_empty():
		return {}
	if not (h.get("state") is Dictionary):
		h["state"] = {}
	var id: String = str(h["id"])
	return {"source": SOURCE_PREFIX + id, "kind": "keepsake", "id": id, "stacks": 1,
		"effects": build_effects(run, db), "state": h["state"]}


## Display line for HUD, pause page and map: "Ysolde's Bone Die (rank 2)".
static func label(run: RunData, db: GameDb) -> String:
	var h: Dictionary = held(run)
	if h.is_empty():
		return ""
	var name: String = str(def(db, str(h["id"])).get("name", str(h["id"])))
	return "%s (rank %d)" % [name, int(h.get("rank", 1))]
