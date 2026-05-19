#!/bin/bash
# Transcodifica MKVs originais para MP4 web (H.264 720p + AAC) com webcam coberta.
# Uso: ./scripts/transcode_original.sh /path/Parte\ 1.mkv /path/Parte\ 2.mkv /path/Parte\ 3.mkv
set -e
OUT=${OUT:-./videos}
mkdir -p "$OUT"
for f in "$@"; do
  name=$(basename "$f" .mkv | sed 's/ /-/g' | tr '[:upper:]' '[:lower:]')
  ffmpeg -y -i "$f" \
    -vf "scale=-2:720,drawbox=x=0:y=480:w=255:h=240:color=white@1:t=fill" \
    -c:v libx264 -preset veryfast -crf 23 \
    -c:a aac -b:a 128k \
    -movflags +faststart \
    "$OUT/$name.mp4"
done
ls -lh "$OUT"
