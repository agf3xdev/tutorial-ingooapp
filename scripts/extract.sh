#!/bin/bash
# Extrai áudio 16 kHz mono + screenshots (1/10s) dos MKVs originais.
# Uso: ./scripts/extract.sh /path/to/Parte\ 1.mkv /path/to/Parte\ 2.mkv ...
set -e
OUT=${OUT:-./out}
mkdir -p "$OUT/audio" "$OUT/frames"
for f in "$@"; do
  base=$(basename "$f" .mkv | tr ' ' '_')
  echo "==> $base"
  ffmpeg -y -loglevel error -i "$f" -ac 1 -ar 16000 -vn "$OUT/audio/$base.wav"
  mkdir -p "$OUT/frames/$base"
  ffmpeg -y -loglevel error -i "$f" -vf fps=1/10 -q:v 3 "$OUT/frames/$base/frame_%04d.jpg"
done
echo "Audio em $OUT/audio  |  Frames em $OUT/frames"
