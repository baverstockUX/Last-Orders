extends RefCounted
## In-memory content for the death recap and Straight Back Down unit tests
## (no file I/O): a snapshot of data/balance/recap.json (comment dropped),
## enemies with authored attacks, healing and other consumables, and the
## room hazards' warning times. Regenerate RECAP_JSON when recap.json changes
## shape.

const RECAP_JSON: String = """{"schema_version":1,"recap":{"log":{"max_hits":8,"shown_hits":5,"off_screen_margin_px":4},"extras":{"max_lines":3},"layout":{"card":[352,12,276,202],"mara_card":[352,220,276,94],"buttons_y":322,"hint_clear_px":112,"buttons_min_x":8,"button_h":26,"button_gap":10,"tavern_w":150,"quick_w":170,"figure_w":96,"figure_h":80,"figure_scales":[1,0.75,0.5],"compact_text_pct":130},"reveal":{"advice_s":0.25,"timeline_step_s":0.06},"words":{"title":"What got you","killing":"{attack}","hp_before":"{damage} damage at {hp} HP","timeline":"Last hits","timeline_hit":"{name}: {attack}, {damage} damage","timeline_a11y":"Last hits: {list}","top_source":"Most damage: {name} ({pct}%)","top_tip":"{attack} winds up for {tell}: {kind_tip}.","advice_a11y":"Advice: {text}","states":{"swing":"Mid-swing","cast":"Casting","roll":"Rolling","air":"In the air","stagger":"Still reeling","off_screen":"Off screen"},"unknown_name":"Something in the dark","unknown_attack":"A blow","patch":"{attack} ground"},"attack_names":{"club_lunge":"Club Lunge","leap":"Leap","arrow":"Arrow","spores":"Spore Burst","swipe":"Swipe","emerge":"Ambush","orb":"Wisp Orb","suit_thrust":"Suit Thrust","die_throw":"Die Throw","bite":"Bite","bowl_over":"Bowl Over","wax_drip":"Wax Drip","pinch":"Pinch","shell_rush":"Shell Rush","peal":"Peal","stack_slam":"Stack Slam","chip_wave":"Chip Wave","ledger_jab":"Ledger Jab","repo_hook":"Repo Hook","barrel_slam":"Barrel Slam","barrel_roll":"Barrel Roll","charge":"Charge","tidal_slap":"Tidal Slap","wave":"Wave","toll":"Toll","hollow_note":"Hollow Note","echo":"Echo","ledger_slam":"Ledger Slam","chain_hook":"Chain Hook","key_sweep":"Key Sweep","keg_toss":"Keg Toss","shoulder_charge":"Shoulder Charge","lockdown":"Lockdown","tail_lash":"Tail Lash","crown_toss":"Crown Toss","rat_tide":"Rat Tide","plague_cough":"Plague Cough","baton_wave":"Baton Wave","undertow":"Undertow","crescendo_slam":"Crescendo Slam","final_verse":"Final Verse","hammer_fall":"Hammer Fall","chain_lash":"Chain Lash","banked_fire":"Banked Fire","deal":"The Deal","cut":"The Cut","roulette_floor":"Roulette Floor","die_burst":"Die Burst","card_deal":"Card Deal","wheel_sweep":"Wheel Sweep","roulette":"Roulette","last_wager":"Last Wager"},"attack_groups":{"melee":"melee","charge":"melee","line_dash":"melee","hook":"melee","emerge":"melee","blink":"melee","projectile":"ranged","lob":"ranged","die":"ranged","ground_aoe":"area","shockwave":"area","ring":"area","lanes":"area","bands":"area","segments":"area","half_arena":"area","zone_safe":"area","flood":"area","cone":"area","wager":"area"},"kind_tips":{"melee":"roll through it the moment it glints","charge":"roll through it as it sets off","line_dash":"step out of its line before it goes","hook":"roll as the hook flies, or it drags you in","emerge":"keep moving: it comes up where you stand","projectile":"roll as it lets go","lob":"step off the spot where the shadow falls","die":"step off the spot where the shadow falls","ground_aoe":"step off the marked ground before it bursts","shockwave":"jump the wave as it reaches you","ring":"keep your distance until it has rung","lanes":"stand in a dark lane before it lands","bands":"stand in a dark band before it lands","segments":"stand on a safe segment before it lands","half_arena":"cross to the safe half before it lands","zone_safe":"get into the safe circle before it lands","flood":"get up high before the water rises","cone":"get behind it before it fires","wager":"get clear before the bet settles"},"hazards":{"spikes":{"name":"The spikes","attack":"Spike trap","rule":"spikes","tip":"Spikes rise on a rhythm with a {tell} warning: wait for them to drop, then cross."},"barrel_rack":{"name":"A falling barrel","attack":"Barrel drop","rule":"barrel_rack","tip":"The rack shudders {tell} before a barrel drops: keep walking and it misses."},"mould":{"name":"The mould","attack":"Poison mould","rule":"mould","tip":"Mould poisons while you stand in it: cross it in one go, never fight on it."},"ember":{"name":"The embers","attack":"Hot embers","rule":"ember","tip":"Embers burn twice a second: never fight standing in them."},"fire":{"name":"The fire","attack":"Fire","rule":"","tip":"Fire burns while you stand in it: step out at once."},"poison":{"name":"The poison","attack":"Poison","rule":"","tip":"Poison keeps biting after the hit: back off and let it wear off."}},"enemy_tips":{"cellar_archer":"Archers stop and aim before they loose: roll when they freeze.","choir_wisp":"Wisps glow before they fire: roll as the glow peaks.","rat_swarm":"Rats come in packs: back to a wall and swing wide.","mould_caster":"Kill the caster first: its spores only stop when it does.","tallow_moth":"Moths drip from above: never stand under one.","eel_lurker":"Eels come up where you stood: keep moving in the water."},"potion_effects":["heal","heal_pct"],"advice":{"order":["hazard","potion_unused","swing_into_tell","off_screen_ranged","rushed","caught_in_air","still_reeling","one_source","big_hit","enemy_tip","attack_tip","fallback"],"rules":{"hazard":{"when":{"outcome":"death","kind_any":["hazard"]},"lines":["{hazard_tip}"]},"potion_unused":{"when":{"outcome":"death","potions_min":1},"lines":["You went down with {potion_a} on your belt. Drink it before the last hit, not after."]},"swing_into_tell":{"when":{"outcome":"death","kind_any":["enemy"],"state_any":["swing","cast"],"tell_min":0.5,"group_any":["melee","area"]},"lines":["{name_poss} {attack} winds up for {tell}. Cut your swing short and roll through it."]},"off_screen_ranged":{"when":{"outcome":"death","kind_any":["enemy"],"group_any":["ranged"],"off_screen":true},"lines":["Shot from off screen. Watch the edge arrows: {name_a} aims before it lets go."]},"rushed":{"when":{"outcome":"death","kind_any":["enemy"],"room_s_max":5},"lines":["You fell {room_s} into the room. Hang back by the door and let them come to you."]},"caught_in_air":{"when":{"outcome":"death","kind_any":["enemy"],"state_any":["air"],"group_any":["melee"]},"lines":["Caught in the air. A jump commits you: stay on the ground near {name_a} and roll instead."]},"still_reeling":{"when":{"outcome":"death","kind_any":["enemy"],"state_any":["stagger"]},"lines":["Hit again while still reeling. After a hit, back off and reset before you swing."]},"one_source":{"when":{"outcome":"death","share_min":0.5,"top_hits_min":3},"lines":["{top_name} did {top_pct}% of tonight's damage. {top_tip}"]},"big_hit":{"when":{"outcome":"death","kind_any":["enemy"],"damage_pct_min":0.3,"tell_min":0.4},"lines":["{attack} hits for {damage} and winds up for {tell}. That is one you always roll."]},"enemy_tip":{"when":{"outcome":"death","kind_any":["enemy"],"has_enemy_tip":true},"lines":["{enemy_tip}"]},"attack_tip":{"when":{"outcome":"death","kind_any":["enemy"],"has_kind_tip":true,"tell_min":0.1},"lines":["{name_poss} {attack} winds up for {tell}: {kind_tip}."]},"fallback":{"when":{"outcome":"death"},"lines":["Every attack down there glints before it lands. Roll on the glint, not the hit."]}}},"quick":{"roll_hold_s":1.6,"reduced_hold_s":0.9,"roll_spin_s":0.5,"words":{"button":"Straight back down","tavern":"Back to the tavern","waits":"New in the tavern","fortune":"Ysolde's die","result":"{plate}: {label}","tale":"Tonight's Tale: {tale}","a11y":"Straight back down: the next night starts with {tale} and a quick Fortune Roll"}},"news":{"min_line_priority":4,"speakers":["mara","tobin","ysolde","pip","brenna","hal"],"forge":true,"pinned_tales":true,"legacy_cards":true}}}"""


## balance.recap as a dictionary.
static func cfg() -> Dictionary:
	return (JSON.parse_string(RECAP_JSON) as Dictionary)["recap"]


## The data files (enemies, consumables, rooms balance, recap balance).
static func files() -> Dictionary:
	var enemies: Array = [
		DataFactory.make_enemy({"id": "cellar_grunt", "name": "Cellar Grunt", "display_name": "Cellar Grunt",
			"attacks": [{"id": "club_lunge", "kind": "melee", "damage": 15, "telegraph_s": 0.45, "cooldown_s": 1.0, "save": null}]}),
		DataFactory.make_enemy({"id": "drowned_thrall", "name": "Drowned Thrall", "display_name": "Drowned Thrall", "act": 2,
			"attacks": [{"id": "swipe", "kind": "melee", "damage": 19, "telegraph_s": 0.55, "cooldown_s": 1.0, "save": null}]}),
		DataFactory.make_enemy({"id": "cellar_archer", "name": "Cellar Archer", "display_name": "Cellar Archer",
			"attacks": [{"id": "arrow", "kind": "projectile", "damage": 10, "telegraph_s": 0.75, "cooldown_s": 1.0, "save": null}]}),
		DataFactory.make_enemy({"id": "keg_hound", "name": "Keg Hound", "display_name": "Keg Hound",
			"attacks": [{"id": "bite", "kind": "melee", "damage": 11, "telegraph_s": 0.4, "cooldown_s": 1.0, "save": null},
				{"id": "bowl_over", "kind": "charge", "damage": 14, "telegraph_s": 0.6, "cooldown_s": 1.0, "save": null}]}),
		DataFactory.make_enemy({"id": "cellar_warden", "name": "Cellar Warden", "display_name": "The Cellar Warden", "tier": "boss",
			"attacks": [{"id": "key_sweep", "kind": "melee", "damage": 18, "telegraph_s": 0.6, "cooldown_s": 1.0, "save": null},
				{"id": "keg_toss", "kind": "lob", "damage": 16, "telegraph_s": 0.7, "cooldown_s": 1.0, "save": null}]}),
	]
	var consumables: Array = [
		{"id": "healing_draught", "name": "Healing Draught", "description": "Heal.", "price": {"gold": 30}, "effects": [{"type": "heal_pct", "pct": 35}]},
		{"id": "firepot", "name": "Firepot", "description": "Boom.", "price": {"gold": 30}, "effects": [{"type": "throw", "id": "firepot", "damage": 40}]},
	]
	return {
		"enemies.json": DataFactory.envelope("enemies", enemies),
		"consumables.json": DataFactory.envelope("consumables", consumables),
		"balance/rooms.json": DataFactory.balance_file("rooms", {"hazards": {
			"spikes": {"damage": 12, "warning_s": 0.5}, "barrel_rack": {"damage": 18, "warning_s": 0.6}}}),
		"balance/recap.json": JSON.parse_string(RECAP_JSON),
	}


## A GameDb of [method files].
static func db() -> GameDb:
	var d: GameDb = DataFactory.db(files())
	if d.error_count() > 0:
		push_error("recap fixture data errors:\n" + "\n".join(d.error_lines()))
	return d


## A death result carrying [param hits] (DamageLog fields) as its recap.
static func death(hits: Array, extra_snap: Dictionary = {}, extra: Dictionary = {}) -> Dictionary:
	var made: Array = []
	var sums: Dictionary = {}
	var tally: Dictionary = {}
	for h: Dictionary in hits:
		var m: Dictionary = DamageLog.make(h)
		made.append(m)
		var k: String = DamageLog.source_key(m)
		sums[k] = int(sums.get(k, 0)) + int(m["dmg"])
		tally[k] = int(tally.get(k, 0)) + 1
	var snap: Dictionary = {"hits": made, "totals": sums, "counts": tally, "belt": [], "luck": 0, "max_hp": 100}
	snap.merge(extra_snap, true)
	var r: Dictionary = {"outcome": "death", "run_id": 7, "seed_code": "ABCD1234", "recap": snap}
	r.merge(extra, true)
	return r
