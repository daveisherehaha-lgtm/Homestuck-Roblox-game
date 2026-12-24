#!/bin/bash
# Cuts the preview video. cut.sh <folder with raw/, raw2/ and score.wav> <out.mp4>. The takes are Studio recordings of the game, not in git (HANDOFF.md says where).
# Each shot lies on the timeline of music.py: at (s), take, from (s in the take), speed, zoom from>to, where the zoom looks (x,y: 0..1), effect.
# Effects: - none, flash (out of white), punch (a jolt inwards on the hit), fade (to black at its end), black (nothing at all). The last line is the end.
# No strobing: fast cuts and ultimates flash. Run flashes.py on the result: nothing may be over the limit (3 flashes a second on a quarter of the picture).
FF="${FFMPEG:-$LOCALAPPDATA/Medal/recorder-2641.2933.1/ffmpeg7.exe}"
out="$(cygpath -w "$2")"; cd "$1" || exit 1; rm -rf parts; mkdir parts
SHOTS="0 raw2/intro 1.9 1 1.55>1.7 .13,.96 -
2.5 raw2/intro 4.62 1 1.1>1.16 .5,.5 punch
3.0 raw2/intro 5.42 1 1.1>1.16 .5,.5 punch
3.5 raw2/intro 6.12 1 1.1>1.16 .6,.5 punch
4.0 raw2/intro 7.02 1 1.1>1.16 .5,.5 punch
4.5 raw2/intro 7.65 1.05 1.9>2.1 .59,.59 -
6.0 raw2/intro 9.5 1.6 1>1.05 .5,.5 flash
8.0 raw2/vistas 0.2 1.6 1>1 .5,.5 -
10.0 raw2/vistas 11.95 1.6 1>1 .5,.5 -
12.0 raw2/vistas 24.6 1.5 1>1 .5,.5 -
14.0 raw2/vjade 0.15 1.6 1>1 .5,.5 -
16.0 raw2/fpros 6.0 1 1.02>1.08 .5,.4 -
17.0 raw2/fderse2 0.9 1.3 1>1.08 .5,.5 -
18.0 raw2/bosses2 0.7 1.1 1.03>1.03 .5,.5 punch
19.3 raw2/bosses2 2.7 1 1.03>1.1 .5,.5 punch
20.0 raw2/bosses 15.9 1.1 1.03>1.08 .5,.5 punch
21.0 raw2/bosses3 6.5 1.1 1.03>1.08 .5,.5 punch
22.0 raw2/bosses3 2.1 1.1 1.03>1.08 .5,.5 punch
23.0 raw2/bosses3 10.7 1.1 1.03>1.08 .5,.5 punch
24.5 raw2/bosses 1.5 1.1 1.03>1.1 .5,.5 punch
26.0 raw2/typh 1.4 1.25 1>1 .5,.5 -
29.0 raw2/typh 9.7 1 1>1.1 .5,.5 flash
31.0 raw2/yald 4.0 1 1>1.06 .5,.5 -
32.0 raw2/yald 7.4 1 1>1.1 .5,.5 -
33.0 raw2/wjohn 3.6 1.1 1.03>1.1 .5,.5 punch
33.75 raw2/wdave 3.78 1.1 1.03>1.1 .5,.5 punch
34.5 raw2/wrose 3.5 1.1 1.03>1.1 .5,.5 punch
35.25 raw2/wjade 4.75 1.1 1.03>1.1 .5,.5 punch
36.0 raw2/johnking 2.7 1 1>1.05 .5,.5 flash
37.0 raw2/davejack 2.5 0.85 1>1.05 .5,.5 punch
38.0 raw2/rosecond 3.5 1.1 1>1.05 .5,.5 punch
39.0 raw2/johnking 3.4 1.2 1>1.05 .5,.5 punch
40.0 raw2/davejack 3.2 0.9 1>1.06 .5,.5 punch
41.0 raw2/johnking 4.0 1 1>1.05 .5,.5 punch
41.5 raw2/fderse 5.2 1.2 1>1.05 .5,.5 -
42.0 raw2/rosecond 6.7 0.8 1.04>1.12 .5,.5 -
43.0 raw2/typh 8.2 1.1 1>1.05 .5,.5 -
43.5 raw/jadegt 10.75 0.8 1.04>1.1 .5,.5 punch
44.0 raw2/johnking 7.55 0.9 1.04>1.1 .5,.5 punch
44.5 raw2/fpros 1.2 1.2 1>1.05 .5,.5 -
45.0 raw2/johnking 9.4 0.9 1.04>1.1 .5,.5 punch
45.5 raw2/typh 12.5 1.2 1>1.08 .5,.5 -
46.0 raw/davegt 16.35 0.9 1.04>1.12 .5,.5 punch
47.0 raw2/rosecond 8.0 1.2 1>1.05 .5,.5 -
47.5 raw2/fderse 6.0 1.1 1>1.05 .5,.5 -
48.0 raw/king 13.1 0.9 1.04>1.1 .5,.5 punch
48.5 raw2/yald 19.1 1 1>1.05 .5,.5 -
49.0 raw2/rosecond 10.9 0.9 1.04>1.08 .5,.5 punch
49.5 raw2/johnking 11.5 1.1 1.04>1.08 .5,.5 -
50.0 raw2/fpros 0.6 1.3 1>1.04 .5,.5 punch
50.25 raw2/typh 7.6 1.3 1>1.04 .5,.5 -
50.5 raw2/davejack 3.0 1.2 1>1.04 .5,.5 -
50.75 raw2/johnking 3.6 1 1.04>1.1 .5,.5 -
51.0 raw2/rosecond 6.9 1 1.04>1.1 .5,.5 punch
51.25 raw2/johnking 9.6 1 1.04>1.1 .5,.5 -
51.5 raw2/davejack 5.2 1.2 1.04>1.1 .5,.5 -
51.75 raw2/typh 14.0 1 1.1>1.3 .5,.5 -
52.0 raw2/intro 0 1 1>1 .5,.5 black
52.7 raw2/intro 21.066 0.68 1.6>1.7 .5,.42 -
54.8 raw2/intro 22.5 0.85 1.7>1.9 .5,.42 fade
57.0 raw2/lord 0.5 1 1.05>1.15 .5,.3 -
58.0 raw2/lord 9.6 1.6 1>1.12 .5,.4 punch
59.25 raw2/intro 0 1 1>1 .5,.5 black
59.4"
frame() { awk "BEGIN{print int($1*30+0.5)}"; }
shot() { # number, next shot's time, then the line above
  local n=$1 to=$2 at=$3 take=$4 from=$5 speed=$6 z=$7 at2=$8 fx=$9 k secs v e=""
  k=$(( $(frame $to) - $(frame $at) )); secs=$(awk "BEGIN{print $k/30*$speed+0.4}")
  local z0=${z%>*} z1=${z#*>} x=${at2%,*} y=${at2#*,}
  [ "$fx" = punch ] && e="+0.14*exp(-n/2.2)"
  # the zoom: made bigger frame by frame, then cut back to the picture's size
  v="setpts=(PTS-STARTPTS)/$speed,fps=30,scale=w='2*trunc(960*($z0+($z1-$z0)*n/$k$e))':h='2*trunc(540*($z0+($z1-$z0)*n/$k$e))':eval=frame:flags=bicubic,crop=1920:1080:(iw-1920)*$x:(ih-1080)*$y,setsar=1,tpad=stop_mode=clone:stop_duration=1,trim=end_frame=$k,setpts=PTS-STARTPTS"
  [ "$fx" = flash ] && v="$v,fade=t=in:s=0:n=8:color=white"
  [ "$fx" = fade ] && v="$v,fade=t=out:s=$((k-14)):n=12"
  [ "$fx" = black ] && v="$v,drawbox=c=black:t=fill"
  v="$v,drawbox=y=0:h=104:c=black:t=fill,drawbox=y=976:h=104:c=black:t=fill,format=yuv420p" # the cinema's shape, as the game's own scenes have it
  "$FF" -hide_banner -nostdin -v error -y -ss $from -t $secs -i $take.mp4 -map 0:v:0 -vf "$v" -an -c:v libx264 -preset ultrafast -crf 10 -r 30 parts/$n.mp4 || echo "shot $n ($take) failed"
}
mapfile -t L <<< "$SHOTS"; : > parts/list.txt
for ((i = 0; i < ${#L[@]} - 1; i++)); do
  n=$(printf %02d $i); echo "file '$n.mp4'" >> parts/list.txt; read -r next _ <<< "${L[i+1]}"
  shot $n $next ${L[i]} & while [ "$(jobs -rp | wc -l)" -ge 4 ]; do wait -n; done
done; wait
"$FF" -hide_banner -v error -y -f concat -i parts/list.txt -i score.wav -map 0:v -map 1:a -af "volume=-4.8dB" -c:v libx264 -preset medium -b:v 12M -maxrate 15M -bufsize 26M -profile:v high -pix_fmt yuv420p -r 30 -c:a aac -b:a 192k -shortest -movflags +faststart "$out"
