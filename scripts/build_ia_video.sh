#!/bin/bash
# Gera 1 vídeo IA (slideshow + TTS) para um capítulo/idioma.
# Uso: ./scripts/build_ia_video.sh <part> <cap> <lang> <out_dir> <frames_dir>
set -e
PART=$1
CAP=$2
LANG=$3
OUT=$4
FRAMES=$5

audio=$OUT/${LANG}-cap${CAP}.mp3
[ -f "$audio" ] || { echo "missing $audio"; exit 1; }
dur=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$audio")
tmp=$(mktemp -d)
frames=( $(ls "$FRAMES/Parte_${PART}"/*.jpg | sort) )
nframes=${#frames[@]}
target=$(echo "$dur / 8" | bc)
[ "$target" -lt 6 ] && target=6
[ "$target" -gt "$nframes" ] && target=$nframes
pick=$(echo "scale=4; $dur / $target" | bc)
: > "$tmp/list.txt"
for i in $(seq 0 $((target-1))); do
  idx=$(echo "scale=0; $i * $nframes / $target" | bc)
  fp=${frames[$idx]}
  ffmpeg -y -loglevel error -i "$fp" -vf "scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:(ow-iw)/2:(oh-ih)/2:color=#0A0A0A" "$tmp/f${i}.png"
  echo "file '$tmp/f${i}.png'" >> "$tmp/list.txt"
  echo "duration $pick" >> "$tmp/list.txt"
done
echo "file '$tmp/f$((target-1)).png'" >> "$tmp/list.txt"
ffmpeg -y -loglevel error -f concat -safe 0 -i "$tmp/list.txt" -i "$audio" \
  -c:v libx264 -preset veryfast -crf 23 -pix_fmt yuv420p \
  -c:a aac -b:a 128k -shortest -movflags +faststart \
  -vf "fps=24,format=yuv420p" \
  "$OUT/${LANG}-ia-cap${CAP}.mp4"
rm -rf "$tmp"
echo "✓ ${LANG}-ia-cap${CAP}.mp4"
