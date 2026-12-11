class_name TitleMenuModel
extends RefCounted
## Which items the title menu shows, in order, and what the Continue card
## says. Pure: unit-tested without a scene.
## [codeblock]
## var ids: Array[StringName] = TitleMenuModel.items(RunState.has_run(), new_story_offered, OS.has_feature("web"))
## var card: Dictionary = TitleMenuModel.continue_card("The Hedge Witch", 2, 5, 18, 24)
## [/codeblock]

const CONTINUE: StringName = &"continue"
const NEW_NIGHT: StringName = &"new_night"
const NEW_STORY: StringName = &"new_story"
const HOW_TO_PLAY: StringName = &"how_to_play"
## Replays the opening story (opening-story.md rule 2).
const PROLOGUE: StringName = &"prologue"
const SETTINGS: StringName = &"settings"
const CREDITS: StringName = &"credits"
const QUIT: StringName = &"quit"


## The menu's items top to bottom: Continue only with a saved run, "Begin a
## new story" only while it is offered, Prologue (the opening story's
## replay) when [param prologue], Quit never on the web.
static func items(has_run: bool, new_story: bool, web: bool, prologue: bool = true) -> Array[StringName]:
	var out: Array[StringName] = []
	if has_run:
		out.append(CONTINUE)
	out.append(NEW_NIGHT)
	if new_story:
		out.append(NEW_STORY)
	out.append(HOW_TO_PLAY)
	if prologue:
		out.append(PROLOGUE)
	out.append_array([SETTINGS, CREDITS])
	if not web:
		out.append(QUIT)
	return out


## The item focused first: Continue when there is a run, else New night.
static func first_focus(has_run: bool) -> StringName:
	return CONTINUE if has_run else NEW_NIGHT


## The Continue card: [code]{"who": class name, "where": "Act 2, row 5",
## "hp": "18/24", "hp_share": 0.75, "has_hp": bool}[/code]. A save without
## health (max 0) has no health line; an unnamed class is left out.
static func continue_card(class_title: String, act: int, row: int, hp: int, max_hp: int) -> Dictionary:
	var has_hp: bool = max_hp > 0
	return {
		"who": class_title.strip_edges(),
		"where": UiFormat.act_row(maxi(act, 1), row),
		"hp": UiFormat.fraction(clampi(hp, 0, max_hp), max_hp) if has_hp else "",
		"hp_share": clampf(float(hp) / float(max_hp), 0.0, 1.0) if has_hp else 0.0,
		"has_hp": has_hp,
	}


## The version label: the project's version when set, else [param fallback]
## (balance.ui.title.version.text), with [param prefix]; "" when neither.
static func version_text(project_version: String, fallback: String, prefix: String = "v") -> String:
	var v: String = project_version.strip_edges()
	if v.is_empty():
		v = fallback.strip_edges()
	if v.is_empty():
		return ""
	return v if not v[0].is_valid_int() else prefix + v
