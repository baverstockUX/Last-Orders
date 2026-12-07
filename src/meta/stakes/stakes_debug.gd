class_name StakesDebug
extends RefCounted
## Screenshot staging for the House Stakes board (debug builds; the tavern's
## demo profile only, never the real one). Tavern user args after
## [code]--[/code]:
## [br][code]--tavern-demo=stakes[/code] opens the board panel;
## [code]--tavern-demo=stakes_reveal[/code] shows the one-time card.
## [br][code]--tavern-stakes=id:rank,id:rank[/code] chalks those wagers
## (also opens the board on the demo profile).
## [br][code]--tavern-stakes-prizes=4,8[/code] marks those prizes won;
## [code]--tavern-stakes-best=<n>[/code] the best night won.
## [br][code]--tavern-stakes-focus=<wager id>[/code] focuses that row.
## [br][code]--tavern-stakes-veteran[/code] the profile saw the old Veteran
## Nights card (the reveal's second text).


## Seeds the demo profile [param p] from the tavern's demo args [param demo].
static func seed(p: ProfileData, db: GameDb, demo: Dictionary) -> void:
	var wants: bool = demo.has("stakes") or str(demo.get("demo", "")).begins_with("stakes")
	if not wants:
		return
	if int(p.get_flag("runs_started", 0)) < db.balance_int("veteran", "runs_required", 5):
		p.set_flag("runs_started", db.balance_int("veteran", "runs_required", 5) + 1)
	if demo.has("stakes"):
		p.tavern[StakesBoard.TAVERN_KEY] = Stakes.parse_arg(db, str(demo["stakes"]))
	var leg: Dictionary = {}
	if demo.has("stakes-prizes"):
		var claimed: Array = []
		for part: String in str(demo["stakes-prizes"]).split(",", false):
			claimed.append(part.to_int())
		leg["claimed"] = claimed
	if demo.has("stakes-best"):
		leg["best"] = {"newcomer": str(demo["stakes-best"]).to_int()}
	if not leg.is_empty():
		p.legacy[StakesBoard.LEGACY_KEY] = leg
	if demo.has("stakes-veteran"):
		p.legacy["veteran_seen"] = true


## Stages [param what] in [param tavern] (a TavernView): the panel or the card.
static func stage(tavern: Node, what: String) -> void:
	var player: Node2D = tavern.get("_player")
	if player != null:
		player.position.x = float(tavern.call("_station_x", "stakes_board")) - 30.0
	var db: GameDb = tavern.get("db")
	var profile: ProfileData = tavern.get("profile")
	var demo: Dictionary = tavern.get("_demo")
	if what == "stakes_reveal":
		var card: RevealCard = StakesBoard.reveal_card(db, profile)
		if card != null:
			tavern.call("_show_card", card)
		return
	var panel: Variant = tavern.call("_open_panel", "stakes")
	if panel is StakesPanel and demo.has("stakes-focus"):
		var sp := panel as StakesPanel
		var id: String = str(demo["stakes-focus"])
		tavern.get_tree().create_timer(0.3).timeout.connect(func() -> void:
			var rows: Dictionary = sp.get("_rows")
			if rows.has(id):
				(rows[id]["button"] as Control).grab_focus())
