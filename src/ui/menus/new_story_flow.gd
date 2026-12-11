class_name NewStoryFlow
extends RefCounted
## "Begin a new story as the Hedge Witch" (veterans-and-classes.md rule 8),
## shared by the tavern (Mara's menu) and the title menu: shows the class
## select screen ([ClassSelectScreen]), where the new class's card says it
## begins a new story; choosing it asks in plain words, then on yes resets
## the profile through [method Legacy.begin_new_story], forgets any run in
## progress, saves, plays the cue and routes to the tavern as a first
## night. Choosing the class already played, or leaving, changes nothing.
##
## Usage:
## [codeblock]
## var began: bool = await NewStoryFlow.ask(overlay, GameData.db, Profile.data)
## [/codeblock]

## Audio cue played when a new story begins.
const CUE: StringName = &"new_story_begin"


## Shows the class select screen on [param host], then the confirmation
## when a class that begins a new story was chosen and, on yes, begins the
## new story and routes to the tavern. Returns true when it began.
## [param min_h] is the touch target height for the buttons.
static func ask(host: Node, db: GameDb, profile: ProfileData, min_h: int = 20) -> bool:
	var legacy := Legacy.new(db, profile)
	if legacy.offered_class().is_empty():
		return false
	var class_id: String = await ClassSelectScreen.pick(host, db, profile, min_h)
	if not starts_new_story(db, profile, class_id):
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
	# A new traveller on the road: the opening story plays again (opening-story.md rule 1).
	SceneRouter.go(PrologueGate.first_night_scene(profile, db))
	return true


## True when choosing [param class_id] on the class select screen begins a
## new story: it is unlocked, it is not the class already played, and the
## class choice has not opened yet (the rule [method Legacy.offered_class]
## states, asked for one class).
static func starts_new_story(db: GameDb, profile: ProfileData, class_id: String) -> bool:
	if class_id.is_empty():
		return false
	return ClassSelectModel.new(db, profile).outcome(class_id) == ClassSelectModel.Outcome.NEW_STORY


## The state change alone (no dialog, no routing): the profile reset, the
## run forgotten and an immediate save.
static func begin(db: GameDb, profile: ProfileData, class_id: String) -> void:
	Legacy.new(db, profile).begin_new_story(class_id)
	RunState.clear()
	SaveService.save_now()
