#!/bin/bash
# Re-captures the title evidence in this folder (polish pass 5, revision 2).
# Run from the repo root after `godot --headless --path . --import`:
#   GODOT=/path/to/godot production/qa/evidence/polish-a/p5-title/capture.sh [out-dir]
# Needs xvfb-run and python3 with Pillow (for the strip and the comparisons).
# Every shot uses a throwaway profile (XDG_DATA_HOME) and the debug arguments
# documented in src/ui/title/title_screen.gd and title_cellar_layer.gd.
set -u
G=${GODOT:-godot}
HERE=production/qa/evidence/polish-a/p5-title
OUT=${1:-$HERE}
mkdir -p "$OUT"

shot() {  # shot <name> <delay s> [title args...]
	local name=$1 delay=$2
	shift 2
	XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" "$G" --path . --rendering-driver opengl3 \
		--resolution 1280x720 -- --no-tips --route=title --shot="$OUT/$name.png" --shot-delay="$delay" "$@" 2>&1 | grep "UiShot"
}

shot menu 3 --title-threat=calm
shot calm 3 --title-threat=calm --title-threat-hold
shot build 3 --title-threat=build --title-threat-hold
shot eyes 3 --title-threat=eyes --title-threat-hold
shot big-beat 3 --title-threat=big --title-threat-hold
shot idle 4 --title-state=idle
shot prompt 6 --title-state=prompt
shot reveal 3 --title-state=reveal
shot credits 3 --title-credits
shot menu-text150 3 --title-threat=calm --text=150
shot menu-continue-card 3 --title-threat=calm --title-fake-run
shot menu-continue-card-text150 3 --title-threat=calm --title-fake-run --text=150
shot reduced-calm 3 --reduce-motion --title-threat=calm --title-threat-hold
# Reduce flashing: the big beat is never held; the slow glimpse is whole
# from about 4.1 s to 5.5 s (forced at 1.0 s, strike 1.9 s later, 1.2 s rise).
shot reduced-peak 4.8 --reduce-motion --reduce-flashing --title-threat=big

# The big beat as it plays: 8 frames 0.12 s apart from 2.0 s, the beat forced
# at 0.5 s so its strike (1.9 s in) lands on the fourth frame.
TMP=$(mktemp -d)
XDG_DATA_HOME=$(mktemp -d) xvfb-run -a -s "-screen 0 1280x720x24" "$G" --path . --rendering-driver opengl3 \
	--resolution 1280x720 -- --no-tips --route=title --title-shot="$TMP/f" --title-shot-frames=8 \
	--title-threat=big --title-threat-at=0.5 2>&1 | grep -c "title shot saved"
python3 - "$TMP" "$OUT" <<'PY'
import sys
from PIL import Image
tmp, out = sys.argv[1], sys.argv[2]
strip = Image.new("RGB", (2560, 720))
for i in range(8):
    f = Image.open("%s/f_%02d.png" % (tmp, i)).convert("RGB").resize((640, 360), Image.NEAREST)
    strip.paste(f, ((i % 4) * 640, (i // 4) * 360))
strip.save(out + "/strip-big-beat.png")
# The old painting, untouched: assets/art/backgrounds/title/far.png at 2x
# (nearest), nothing drawn over it. And old beside new (the paintings alone).
far = Image.open("assets/art/backgrounds/title/far.png").convert("RGB")
new = Image.open("assets/art/title/threat.png").convert("RGB")
big = lambda im: im.resize((1280, 720), Image.NEAREST)
big(far).save(out + "/calm-background-old.png")
side = Image.new("RGB", (2568, 720))
side.paste(big(far), (0, 0))
side.paste(big(new), (1288, 0))
side.save(out + "/side-by-side.png")
PY
