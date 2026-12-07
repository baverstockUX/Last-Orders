class_name DialogueBlips
extends RefCounted
## Which blip a speaker's revealed text plays (pure rules, unit tested). Each
## patron has their own [code]blip_<speaker id>[/code] cue in data/audio.json
## (synthesised by tools/audio/blips.py); a speaker with none falls back to
## the plain [code]blip[/code] through [method SfxPicker.resolve]. Old Tobin
## whispers until he has won a hand back, then his blip gains pitch
## (dialogue-and-story.md, Portraits). The "Dialogue blips" setting turns
## them all off.
## [codeblock]
## var cue := DialogueBlips.cue_for("tobin", flags.get_int("hands_won"), profile.effective_settings())
## if cue != &"":
##     AudioDirector.play_sfx(cue)
## [/codeblock]

## Settings key of the on/off toggle (on when the profile has no value).
const SETTING: String = "dialogue_blips"
## Every blip cue starts with this; alone it is the fallback cue.
const PREFIX: String = "blip"
## The speaker whose blip changes, the suffix it gains and the Hands it takes.
const TOBIN: String = "tobin"
const VOICED_SUFFIX: String = "_voiced"
const VOICED_MIN_HANDS: int = 1


## True unless [param settings] switches dialogue blips off.
static func enabled(settings: Dictionary) -> bool:
	var v: Variant = settings.get(SETTING, true)
	return bool(v) if v is bool else true


## The cue to play for [param speaker] (a dialogue speaker id such as
## "mara" or "tobin_tales"), given [param hands_won] and the player's
## [param settings]; [code]&""[/code] when blips are off. An empty speaker
## gets the plain blip.
static func cue_for(speaker: String, hands_won: int, settings: Dictionary = {}) -> StringName:
	if not enabled(settings):
		return &""
	if speaker.is_empty():
		return StringName(PREFIX)
	if (speaker == TOBIN or speaker.begins_with(TOBIN + "_")) and hands_won >= VOICED_MIN_HANDS:
		return StringName("%s_%s%s" % [PREFIX, TOBIN, VOICED_SUFFIX])
	return StringName("%s_%s" % [PREFIX, speaker])


## True when [param shown] revealed characters have passed the next blip
## mark: at least [param every] characters since [param last] (the count at
## the previous blip). [param every] below 1 counts as 1.
static func due(shown: int, last: int, every: int) -> bool:
	return shown - last >= maxi(1, every)
