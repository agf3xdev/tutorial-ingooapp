# Tutorial Ingoo — Landing Multilíngue (PT · EN · ZH)

Landing page hospedando vídeo-aula do back-office Ingoo: 9 vídeos com narração neural (3 capítulos × 3 idiomas) + documentação técnica em PDF (26 módulos).

**Produção:** [tutorial.ingooapp.com.br](https://tutorial.ingooapp.com.br) e [tutorial.superappingoo.com.br](https://tutorial.superappingoo.com.br)

## Estrutura

```
.
├── index.html                  landing page (i18n via JS, troca de idioma no seletor)
├── nginx.conf                  config nginx servindo videos-ia/* com mp4 streaming
├── docker-compose.yml          deploy via Coolify (traefik + Let's Encrypt)
├── brand/
│   ├── logo-ingoo.png          wordmark INGOO EVERYWHERE (hero)
│   └── logo-mark.png           só a marca (nav / favicon)
├── docs/
│   └── Ingoo-Sistema-Documentacao.pdf   26 módulos detalhados
├── ia-scripts/
│   ├── pt-cap{1,2,3}.txt       roteiros narração
│   ├── en-cap{1,2,3}.txt
│   └── zh-cap{1,2,3}.txt
├── videos-ia/                  9 vídeos MP4 (gerados pelo pipeline)
└── scripts/                    pipeline de build
    ├── extract.sh              MKV → áudio WAV + frames JPG
    ├── remove_webcam.py        cobre overlay de webcam nos frames
    ├── transcribe.py           faster-whisper para gerar transcrição
    ├── transcode_original.sh   MKV → MP4 web (caso opte por subir originais)
    ├── build_ia_video.sh       1 vídeo IA (slideshow + TTS)
    └── build_all.sh            pipeline completo: 9 vídeos PT/EN/ZH
```

## Stack

- **Front:** HTML estático, CSS custom (paleta Ingoo: `#F37228` / `#0A0A0A` / `#F5F5F0`), JS vanilla para i18n
- **Vídeos IA:** Microsoft Edge Neural TTS (voz `pt-BR-AntonioNeural`, `en-US-AndrewNeural`, `zh-CN-YunxiNeural`) + slideshow ffmpeg sincronizado ao áudio
- **Documentação:** ReportLab PDF (não incluso o gerador aqui — ver `docs/`)
- **Deploy:** docker-compose (nginx:alpine) → Coolify Traefik + Let's Encrypt

## Pipeline (gerar vídeos do zero)

Precisa ter os 3 MKVs originais (Parte 1/2/3 do tutorial gravado).

```bash
# 1. Extrai áudio + frames dos MKVs
./scripts/extract.sh "/path/Parte 1.mkv" "/path/Parte 2.mkv" "/path/Parte 3.mkv"

# 2. Remove webcam (overlay no canto inferior esquerdo)
python3 ./scripts/remove_webcam.py out/frames out/frames-clean

# 3. Gera 9 vídeos IA (TTS + slideshow) — precisa edge-tts e ffmpeg
./scripts/build_all.sh
```

## Deploy

```bash
docker compose up -d
```

DNS: A record `tutorial` → IP do host. Traefik emite certificado Let's Encrypt automaticamente para `tutorial.ingooapp.com.br` e `tutorial.superappingoo.com.br`.

## Idiomas

Seletor no canto superior direito persiste a escolha em `localStorage`. Detecção automática via `navigator.language`. Trocar idioma:
- Atualiza textos da UI
- Troca a source do `<video>` para `videos-ia/{lang}-ia-cap{n}.mp4`

## Créditos

Tutorial original apresentado por **Igor Arcanjo** (equipe Ingoo). Compilação, transcrição, geração IA e landing por **Agência F3X**.
