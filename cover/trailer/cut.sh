#!/bin/bash
# Cuts the preview video. cut.sh <folder with raw/*.mp4 and music.wav> <out.mp4>. The takes are Studio recordings of the game (not in git: 450 MB).
# Every cut is on a beat of music.py (0.4 s). take, from, seconds, look: full | wide (an arrival without its black bars) | white (comes out of a flash)
FF="${FFMPEG:-$LOCALAPPDATA/Medal/recorder-2641.2933.1/ffmpeg7.exe}"
here="$(cd "$(dirname "$0")" && pwd)"; cover="$(cygpath -w "$here/../icon.png")"; out="$(cygpath -w "$2")"; cd "$1" || exit 1
SHOTS="lobby 2.2 4.8 full
village 0.2 3.2 full
john 2.2 1.6 wide,white
john 4.95 0.8 full
john 9.0 1.6 full
rose 2.2 0.8 wide
rose 4.95 0.8 full
rose 11.65 1.6 full
dave 3.2 0.8 wide
dave 5.95 0.8 full
dave 8.9 1.6 full
jade 2.2 0.8 wide
jade 4.95 0.8 full
jade 7.9 1.6 full
karkat 2.2 0.8 wide
karkat 5.2 0.8 full
karkat 8.5 0.8 full
terezi 2.2 0.8 wide
terezi 5.2 0.8 full
terezi 7.5 0.8 full
vriska 2.2 0.8 wide
vriska 5.3 0.8 full
vriska 8.1 0.8 full
jadegt 2.2 1.6 wide
rosegt 2.2 1.6 wide
johngt 0.3 1.6 wide
johngt 3.5 2.4 wide
king 2.2 0.8 wide,white
king 11.65 1.6 full
king 13.2 2.4 full
rosegt 7.3 0.8 full
rosegt 10.4 0.8 full
jadegt 10.65 0.8 full
vriska 11.35 0.8 full
davegt 14.88 2.4 full
jadegt 15.2 0.8 full
king 20.58 0.8 full"
in=(); f=""; j=""; n=0
while read -r take from secs look; do
  in+=(-ss "$from" -t "$(awk "BEGIN{print $secs+0.3}")" -i "raw/$take.mp4")
  v="[$n:v:0]setpts=PTS-STARTPTS"
  case $look in wide*) v="$v,crop=1512:850:84:111";; esac
  v="$v,scale=1920:1080:flags=lanczos,setsar=1,fps=30,tpad=stop_mode=clone:stop_duration=0.5,trim=end_frame=$(awk "BEGIN{print int($secs*30+0.5)}"),setpts=PTS-STARTPTS"
  case $look in *white) v="$v,fade=t=in:st=0:d=0.3:color=white";; esac
  f="$f$v,format=yuv420p[v$n];"; j="$j[v$n]"; n=$((n+1))
done <<< "$SHOTS"
# the owner's cover to end on, over itself out of focus
in+=(-loop 1 -framerate 30 -t 4.8 -i "$cover"); c=$n; n=$((n+1))
f="$f[$c:v]split[a][b];[a]scale=1920:1920,crop=1920:1080,gblur=sigma=40,eq=brightness=-0.18[bg];[b]scale=1080:1080:flags=lanczos[fg];[bg][fg]overlay=420:0,scale=w='2*trunc(1920*(1.07-0.07*min(t/4.8\,1))/2)':h=-2:eval=frame:flags=bicubic,crop=1920:1080,setsar=1,trim=end_frame=144,setpts=PTS-STARTPTS,fade=t=in:st=0:d=0.35:color=white,fade=t=out:st=4.3:d=0.5,format=yuv420p[end];"
in+=(-i music.wav)
"$FF" -hide_banner -v error -y "${in[@]}" -filter_complex "$f$j[end]concat=n=$n:v=1[v];[$n:a]volume=-2.5dB[a]" -map "[v]" -map "[a]" -c:v libx264 -preset medium -b:v 13M -maxrate 15M -bufsize 26M -profile:v high -pix_fmt yuv420p -r 30 -c:a aac -b:a 192k -movflags +faststart "$out"
