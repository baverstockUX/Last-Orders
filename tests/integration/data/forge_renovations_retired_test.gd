extends GdUnitTestSuite
## Brenna's flag-only renovations are retired in the shipped data: Mara's
## tavern improvements (tavern-upgrades.md) are the one renovation sink, so
## the forge never offers them even with the forge fully bought.


func test_shipped_forge_never_opens_renovations() -> void:
	var registry := EffectRegistry.new()
	Composition.register_effects(registry)
	var db := GameDb.new(SchemaTable.new(), registry)
	db.load_from_dir("res://data")
	var profile := ProfileData.new()
	var forge := Forge.new(db, profile, FlagStore.new(profile, db), registry)
	profile.add_embers(5000)
	for e: Dictionary in forge.items():
		if str(e.get("category", "")) == "forge":
			while forge.buy(str(e["id"])):
				pass
	assert_bool(forge.renovations_open()).is_false()
	assert_str(String(forge.state("rehung_sign"))).is_equal(String(Forge.HIDDEN))
