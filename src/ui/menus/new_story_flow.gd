class_name NewStoryFlow
extends RefCounted
## "Begin a new story as the Hedge Witch" (veterans-and-classes.md rule 8),
## shared by the tavern (Mara's menu) and the title menu: asks in plain
## words, then on yes resets the profile through [method Legacy.begin_new_story],
## forgets any run in progress, saves, plays the cue and routes to the tavern
## as a first night.
##
## Usage:
## [codeblock]
## var began: bool = await NewStoryFlow.ask(overlay, GameData.db, Profile.data)
## [/codeblock]

## Audio cue played when a new story begins.
const CUE: StringName = &"new_story_begin"


## Shows the confirmation on [param host] and, on yes, begins the new story
## and routes to the tavern. Returns true when it began. [param min_h] is the
## touch target height for the answers.
static func ask(host: Node, db: GameDb, profile: ProfileData, min_h: int = 20) -> bool:
	var legacy := Legacy.new(db, profile)
	var class_id: String = legacy.offered_class()
	if class_id.is_empty():
		return false
	var d := ConfirmDialog.new()
	host.add_child(d)
	d.ask(legacy.text("new_story.question", class_id, "Begin a new story?"),
		legacy.text("new_story.yes", class_id, "Begin anew"),
		legacy.text("new_story.no", class_id, "Not yet"), min_h)
	var yes: bool = await d.answered
	if not yes:
		return false
	begin(db, profile, class_id)
	AudioDirector.play_sfx(CUE)
	SceneRouter.go(&"tavern")
	return true


## The state change alone (no dialog, no routing): the profile reset, the
## run forgotten and an immediate save.
static func begin(db: GameDb, profile: ProfileData, class_id: String) -> void:
	Legacy.new(db, profile).begin_new_story(class_id)
	RunState.clear()
	SaveService.save_now()
