#!/bin/bash
# usage: shots.sh <outdir> [names...]  (names default all)
cd /home/user/last-orders
G=/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64
OUT=$1; shift
mkdir -p $OUT
declare -A A
A[act1_fight]="--route=combat_room --room=a1_fight_cask_hall --act=1 --seed=7 --room-seconds=2.0"
A[act2_fight]="--route=combat_room --room=a2_fight_colonnade --act=2 --seed=7 --room-seconds=2.0"
A[act3_fight]="--route=combat_room --room=a3_fight_card_room --act=3 --seed=7 --room-seconds=2.0"
A[act1_elite]="--route=combat_room --room=a1_elite_brute_den --act=1 --seed=7 --room-seconds=3.9"
A[act1_boss]="--route=boss_room --room=a1_boss_warden_cellar --act=1 --seed=7 --room-seconds=6"
A[act3_boss]="--route=boss_room --room=a3_boss_champion_ring --act=3 --seed=7 --room-seconds=5.2"
A[act3_boss_after_intro]="--route=boss_room --room=a3_boss_champion_ring --act=3 --seed=7 --room-seconds=4.6"
A[archer_tell]="--route=combat_room --room=a1_fight_great_cellar --act=1 --seed=7 --wave=cellar_archer --shot-on-tell=cellar_archer --room-seconds=20"
A[moth_tell]="--route=combat_room --room=a1_fight_cask_hall --act=1 --seed=7 --wave=tallow_moth --shot-on-tell=tallow_moth --room-seconds=12"
A[grunt_tell]="--route=combat_room --room=a1_fight_cask_hall --act=1 --seed=7 --wave=cellar_grunt --shot-on-tell=cellar_grunt --room-seconds=12"
A[fight_mixed]="--route=combat_room --room=a1_fight_great_cellar --act=1 --seed=3 --wave=cellar_grunt,cellar_archer,tallow_moth,keg_hound --room-seconds=3.6"
A[fight_mixed_charge]="--route=combat_room --room=a1_fight_great_cellar --act=1 --seed=3 --wave=cellar_grunt,cellar_archer,tallow_moth,keg_hound --room-seconds=5"
A[far_archer]="--route=combat_room --room=a1_fight_great_cellar --act=1 --seed=5 --wave=cellar_archer,cellar_archer --shot-on-tell=cellar_archer --room-seconds=12"
A[act2_elite]="--route=combat_room --room=a2_elite_siren_pool --act=2 --seed=7 --room-seconds=4"
A[offscreen_tell]="--route=combat_room --room=a1_fight_great_cellar --act=1 --seed=5 --wave=cellar_archer --spawn-x=660 --zoom-lock=1.5 --shot-on-tell=cellar_archer --room-seconds=12"
NAMES="$@"; [ -z "$NAMES" ] && NAMES="act1_fight act2_fight act3_fight act1_elite act1_boss act3_boss archer_tell moth_tell"
for n in $NAMES; do
  XDG_DATA_HOME=/tmp/xdg-combat9 timeout 120 xvfb-run -a -s "-screen 0 1280x720x24" $G --path . --rendering-driver opengl3 -- --no-tips ${A[$n]} $EXTRA --room-shot=$OUT/$n.png --readability=$OUT/$n.json 2>&1 | grep -E "CombatRoom|SCRIPT ERROR|Parse Error|ERROR: res" | head -8
done
