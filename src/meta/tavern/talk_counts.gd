class_name TalkCounts
extends RefCounted
## Counts conversations in the tavern (data/flags.json [code]talks.*[/code]
## and [code]pip_talks[/code]): every time the player opens a conversation
## with a patron, that patron's [code]talks.<id>[/code] goes up by one, and
## Pip's also raises [code]pip_talks[/code], which his ally beat reads
## ([code]pip_ally[/code] in data/dialogue/pip.json).
## [codeblock]
## TalkCounts.record(flags, "pip")   # TavernView._talk, before the runner starts
## [/codeblock]

## Per-patron flag family.
const FAMILY: String = "talks."
## Pip's own counter (the ally beat's condition).
const PIP_FLAG: String = "pip_talks"
## The patron whose talks also count into [constant PIP_FLAG].
const PIP: String = "pip"


## Counts one conversation with [param patron] in [param flags]. Returns the
## new [code]talks.<patron>[/code] value (0 when nothing was counted).
static func record(flags: FlagStore, patron: String) -> int:
	if flags == null or patron.is_empty():
		return 0
	var n: int = flags.add(FAMILY + patron, 1)
	if patron == PIP:
		flags.add(PIP_FLAG, 1)
	return n
