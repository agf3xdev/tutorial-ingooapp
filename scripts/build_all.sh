#!/bin/bash
# Pipeline completo: TTS + 9 vídeos IA (PT/EN/ZH x 3 capítulos)
# Pré-req: extract.sh + remove_webcam.py já rodados
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${OUT:-$ROOT/videos-ia}
FRAMES=${FRAMES:-$ROOT/out/frames-clean}
SCRIPTS=$ROOT/ia-scripts
WHISPER_ENV=${WHISPER_ENV:-/root/whisper-env}

mkdir -p "$OUT"

# 1. TTS dos 9 áudios em paralelo
declare -A VOICE=( [pt]=pt-BR-AntonioNeural [en]=en-US-AndrewNeural [zh]=zh-CN-YunxiNeural )
echo "=== TTS ==="
for lang in pt en zh; do
  for i in 1 2 3; do
    "$WHISPER_ENV/bin/edge-tts" --voice "${VOICE[$lang]}" --rate=-5% \
      --file "$SCRIPTS/${lang}-cap${i}.txt" \
      --write-media "$OUT/${lang}-cap${i}.mp3" &
  done
done
wait

# 2. Slideshow + áudio (9 vídeos)
echo "=== Slideshows ==="
for lang in pt en zh; do
  for i in 1 2 3; do
    "$ROOT/scripts/build_ia_video.sh" "$i" "$i" "$lang" "$OUT" "$FRAMES" &
  done
done
wait
ls -lh "$OUT"/*.mp4
