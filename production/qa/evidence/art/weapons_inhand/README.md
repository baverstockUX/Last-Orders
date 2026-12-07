# In-hand weapon strips: evidence

- r1 to r22: critic rounds. Each round keeps critic-A.md (art director) and critic-B.md (technical artist), both Opus subagents given the art bible and the images only. Images are kept for r8 (Rapier and Cleaver pass) and r25 (Chain Flail pass).
- Rapier passed in r8 at 8.05 and 8.3; Cleaver at 8.05 and 8.2. Both strips are frozen from r8 (r22 rebuilds them byte for byte).
- Chain Flail passed in r25 at 8.0 and 8.0 (heavy re-laid out like the Cleaver: overhead whirl as wind-up, the held frame is the strike with one smear). Their remaining notes (Candle flash on heavy frame 2, a gap between smear end and the head's top spike, stray grip pixels) are follow-ups.
- ingame/: Godot 4.7.2 screenshots. `debug_arena.tscn -- --weapon=<id> --autoplay=combo|heavy --shot_hit=<n>` for the swings; `-- --route=tavern --no-tips --tavern-demo=forge --tavern-rack=rapier` for the owned Weapon Rack row.
- Warhammer passed in n4 (8.2 and 8.0) and Spear in n5 (8.2 and 8.1); n1 to n5 are the rounds for the Warhammer, Spear and Twin Daggers (images kept for n4 and n5). Twin Daggers are still in "weapon_anims_pending".
