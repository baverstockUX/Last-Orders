#!/bin/bash
# strip.sh src start end out : 8 frames evenly spaced
src=$1; a=$2; b=$3; out=$4
d=$(python3 -c "print(($b-$a)/8)")
ffmpeg -loglevel error -y -ss $a -t $(python3 -c "print($b-$a)") -i /tmp/cap/$src.avi -vf "fps=1/$d,scale=480:-1,drawtext=text='$src %{pts\:hms\:$a}':x=5:y=5:fontsize=20:fontcolor=yellow:box=1:boxcolor=black,tile=4x2" -frames:v 1 $out
