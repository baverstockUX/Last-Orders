#!/bin/bash
# Art round 6 (lane combat): every dice tray capture. usage: tray_all.sh <outdir> [names...]
# Each bench run writes <name>_0.png (+ _0_close.png); this renames them to <name>.png.
cd /home/user/last-orders
OUT=$1; shift
D=$(dirname "$0")
declare -A A
A[tray_normal_13]="--tray=13"
A[tray_crit_glint]="--tray=20 --at=3.325"  # round 8: caught at shot 21 of a 1.5 to 1.775 and 3.1 to 3.375 s sweep (0.025 s steps); glint every 1.6 s for 0.1 s, phase varies by run
A[tray_loaded_20]="--tray=20 --loaded"
A[tray_loaded_die_two]="--tray=2 --loaded"
A[tray_after_one_used]="--tray=1 --use --at=0.25"  # renamed from tray_one_glance (round 7): the die after a spent 1, not the natural-1 evidence
A[tray_natural_one]="--tray=1 --at=0.6"
A[tray_two_dice]="--dice=2 --tray=13,7"
A[tray_luck_reroll_frame]="--tray=4 --push --at=0.12"
A[tray_luck_reroll_ring]="--tray=4 --push --at=0.3"
A[tray_luck_reroll_reduced]="--tray=4 --push --on=reduce_motion --at=0.2"
A[tray_hud150_crowded]="--tray=13 --hud-scale=150 --dice=2"
A[tray_colourblind_text150_pad]="--tray=20 --on=colourblind_palette --text=150 --pad"
A[tray_spent_one_in_play]="--tray=1 --use --at=1.2"
NAMES="$@"; [ -z "$NAMES" ] && NAMES="${!A[@]}"
for n in $NAMES; do
  bash $D/tray.sh $OUT $n ${A[$n]} --crop
  mv -f $OUT/${n}_0.png $OUT/$n.png 2>/dev/null; mv -f $OUT/${n}_0_close.png $OUT/${n}_close.png 2>/dev/null
done
