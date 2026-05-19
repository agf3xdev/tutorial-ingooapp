#!/usr/bin/env python3
"""Cobre o overlay de webcam (canto inferior esquerdo) nos frames extraídos.
   Input: out/frames/Parte_X/frame_*.jpg (1920x1080)
   Output: out/frames-clean/Parte_X/frame_*.jpg
"""
import os, sys, glob
from PIL import Image, ImageDraw

src_root = sys.argv[1] if len(sys.argv) > 1 else "out/frames"
dst_root = sys.argv[2] if len(sys.argv) > 2 else "out/frames-clean"

# webcam ocupa x:0..382, y:720..1080 num frame 1920x1080
BOX = (0, 720, 382, 1080)
FILL = (255, 255, 255)

for src in glob.glob(f"{src_root}/*/*.jpg"):
    rel = os.path.relpath(src, src_root)
    dst = os.path.join(dst_root, rel)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    im = Image.open(src).convert("RGB")
    ImageDraw.Draw(im).rectangle(BOX, fill=FILL)
    im.save(dst, quality=88)
    print("clean:", rel)
