class_name LegacyCards
extends RefCounted
## Builds the one-time story cards from [Legacy] state and the words in
## balance.meta.legacy (veterans-and-classes.md rules 2 and 8): the class
## reveal ("A stranger takes your stool") and the Veteran Nights reveal
## ("Word travels below"). Building a card consumes its state (the pending
## reveal is cleared, veteran_seen is set); the caller adds the card and saves.
##
## Usage:
## [codeblock]
## var card: RevealCard = LegacyCards.class_reveal(GameData.db, Profile.data)
## if card != null:
##     add_child(card)
##     SaveService.request_save(&"reveal")
## [/codeblock]

## Audio cue of the class reveal.
const CUE_CLASS: StringName = &"unlock_class"
## Audio cue of the Veteran reveal.
const CUE_VETERAN: StringName = &"unlock_veteran"


## The class reveal card for the pending class, or null when none is
## pending. [param demo_class] (debug screenshots) shows that class without
## reading or changing the profile.
static func class_reveal(db: GameDb, profile: ProfileData, demo_class: String = "") -> RevealCard:
	var legacy := Legacy.new(db, profile)
	var id: String = demo_class if not demo_class.is_empty() else legacy.pending_reveal()
	if id.is_empty():
		return null
	if demo_class.is_empty():
		legacy.clear_reveal()
	var art: Texture2D = RevealCard.hero_portrait(PlayerClasses.sprite_entity(db, id))
	return RevealCard.make(legacy.text("class_reveal.title", id, "A stranger takes your stool"),
		legacy.text("class_reveal.text", id, ""), legacy.text("class_reveal.button", id, "Continue"), CUE_CLASS, art)


## The Veteran reveal card when it is due (or always with [param demo]),
## else null. Marks it seen unless [param demo].
static func veteran_reveal(db: GameDb, profile: ProfileData, demo: bool = false) -> RevealCard:
	var legacy := Legacy.new(db, profile)
	if not demo:
		if not legacy.veteran_reveal_due():
			return null
		legacy.mark_veteran_seen()
	return RevealCard.make(legacy.text("veteran_reveal.title", "", "Word travels below"),
		legacy.text("veteran_reveal.text", "", ""), legacy.text("veteran_reveal.button", "", "Continue"), CUE_VETERAN)
