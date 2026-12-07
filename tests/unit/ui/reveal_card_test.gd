extends GdUnitTestSuite
## RevealCard (veterans-and-classes.md rules 2 and 8): plays its cue when it
## shows, and its button, cancel and close all close it once.


func _card(cues: Array) -> RevealCard:
	var card := RevealCard.make("Word travels below", "Text.", "Let them come", &"unlock_veteran")
	card.play_cue = func(cue: StringName) -> void: cues.append(cue)
	return card


func test_the_cue_plays_when_the_card_shows() -> void:
	var cues: Array = []
	var card := _card(cues)
	assert_array(cues).is_empty()
	add_child(card)
	assert_array(cues).contains_exactly([&"unlock_veteran"])
	card.close()


func test_the_button_closes_it_once() -> void:
	var cues: Array = []
	var card := _card(cues)
	add_child(card)
	var closes: Array = [0]
	card.closed.connect(func() -> void: closes[0] += 1)
	card.button().pressed.emit()
	card.close()
	assert_int(closes[0]).is_equal(1)
	assert_str(card.button().text).is_equal("Let them come")
