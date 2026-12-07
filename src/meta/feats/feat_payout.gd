class_name FeatPayout
extends RefCounted
## Pays a claimed feat (design/gdd/feats.md rule 4): each feat pays its
## Embers exactly once, when the player claims it from Mara's tab.
##
## Usage:
## [codeblock]
## var paid: int = FeatPayout.claim(book, Profile.data, "clean_apron")   # 10, then 0
## [/codeblock]


## Marks [param id] claimed and adds its Embers to [param profile]. Returns
## the Embers paid; 0 (and nothing changes) unless the feat is claimable.
## Embers above the cap are lost, as with any other Ember income.
static func claim(book: FeatBook, profile: ProfileData, id: String) -> int:
	if not book.is_claimable(id):
		return 0
	var amount: int = book.reward(id)
	if not book.mark_claimed(id):
		return 0
	profile.add_embers(amount)
	return amount


## Claims every claimable feat; returns the Embers paid in total.
static func claim_all(book: FeatBook, profile: ProfileData) -> int:
	var sum: int = 0
	for id: String in book.claimable():
		sum += claim(book, profile, id)
	return sum
