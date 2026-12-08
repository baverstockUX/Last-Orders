class_name BondEffects
extends RefCounted
## Effect types of bonds and keepsakes, registered once at boot from
## [method Composition.register_effects]
## (design/gdd/scorecard/bonds-keepsakes.md):
## [codeblock]
## {"type": "give_keepsake", "keepsake": "ysoldes_bone_die"}   # hand-over line of a step 2 scene
## [/codeblock]
## The handler finds the profile in [code]ctx.profile[/code] or through the
## dialogue's [FlagStore] ([code]ctx.extra["flags"][/code]) and does nothing
## when neither is there, so data validates at boot.


## Registers the bond effect types into [param registry].
static func register(registry: EffectRegistry) -> void:
	registry.register(&"give_keepsake", _give_keepsake, {"keepsake": {"type": "ref", "to": "keepsakes"}})


static func _give_keepsake(effect: Dictionary, ctx: EffectContext) -> void:
	var profile: ProfileData = ctx.profile
	if profile == null:
		var flags: FlagStore = ctx.extra.get("flags") as FlagStore
		if flags != null:
			profile = flags.owner_profile()
	if profile == null or ctx.db == null:
		return
	BondBook.new(ctx.db, profile).give(str(effect.get("keepsake", "")))
