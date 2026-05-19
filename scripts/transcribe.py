#!/usr/bin/env python3
"""Transcreve um WAV PT-BR em segmentos com timestamps usando faster-whisper."""
import sys, json, os
from faster_whisper import WhisperModel

audio_path = sys.argv[1]
out_dir = sys.argv[2]
base = os.path.splitext(os.path.basename(audio_path))[0]

print(f"Loading model for {base}...", flush=True)
model = WhisperModel("medium", device="cpu", compute_type="int8", cpu_threads=8)

print(f"Transcribing {base}...", flush=True)
segments, info = model.transcribe(
    audio_path,
    language="pt",
    beam_size=5,
    vad_filter=True,
    vad_parameters=dict(min_silence_duration_ms=500),
)

segs = []
with open(f"{out_dir}/{base}.txt", "w") as txt, open(f"{out_dir}/{base}.json", "w") as jf:
    for s in segments:
        line = f"[{s.start:.1f}-{s.end:.1f}] {s.text.strip()}"
        print(line, flush=True)
        txt.write(line + "\n")
        segs.append({"start": s.start, "end": s.end, "text": s.text.strip()})
    json.dump({"duration": info.duration, "segments": segs}, jf, ensure_ascii=False, indent=2)

print(f"DONE {base}", flush=True)
