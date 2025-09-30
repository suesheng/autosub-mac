#!/bin/zsh
# Auto-sub generator for macOS (double-clickable)
# Folder with videos
FOLDER="/Users/denisvilensky/sub"
MODEL_DIR="/Users/denisvilensky/whisper/models"
MODEL_FILE="${MODEL_DIR}/ggml-medium.bin"     # можно заменить на ggml-small.bin для скорости
LOG="${FOLDER}/autosub.log"

# Ensure Terminal opens in a readable way when double-clicked
echo "=== $(date) — Autosub started ===" | tee -a "$LOG"

# --- sanity checks ---
if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "[ERR] ffmpeg не найден. Установи через Homebrew: brew install ffmpeg" | tee -a "$LOG"
  osascript -e 'display notification "ffmpeg не найден" with title "Autosub" subtitle "brew install ffmpeg"'
  exit 1
fi

if ! command -v whisper-cli >/dev/null 2>&1; then
  echo "[ERR] whisper-cli не найден. В Homebrew whisper-cpp заменён на whisper-cli." | tee -a "$LOG"
  echo "Установи: brew install whisper-cpp  # создаст утилиту whisper-cli" | tee -a "$LOG"
  osascript -e 'display notification "whisper-cli не найден" with title "Autosub" subtitle "brew install whisper-cpp"'
  exit 1
fi

# Model check (скачивание не делаем, только подскажем)
if [ ! -f "$MODEL_FILE" ]; then
  echo "[ERR] Модель не найдена: $MODEL_FILE" | tee -a "$LOG"
  echo "Скачай модель (пример medium):
mkdir -p \"$MODEL_DIR\"
curl -L -o \"$MODEL_FILE\" https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-medium.bin" | tee -a "$LOG"
  osascript -e 'display notification "Нет модели ggml-*.bin" with title "Autosub" subtitle "см. autosub.log"'
  exit 1
fi

# Allowed video extensions
typeset -a EXT=(mp4 mov mkv m4v mp3 wav aac mpeg mpg)
found_any=0

for ext in "${EXT[@]}"; do
  for f in "$FOLDER"/*.$ext(N); do
    # (N) — nullglob: пропускает, если нет совпадений
    found_any=1
    base="${f%.*}"
    name="$(basename "$base")"
    wav="${base}.wav"
    srt="${base}.srt"

    if [ -f "$srt" ]; then
      echo "[SKIP] Уже есть SRT: $srt" | tee -a "$LOG"
      continue
    fi

    echo "[WAV ] $name → PCM 16 kHz mono" | tee -a "$LOG"
    if ! ffmpeg -y -i "$f" -ar 16000 -ac 1 -c:a pcm_s16le "$wav" >>"$LOG" 2>&1; then
      echo "[ERR ] Ошибка ffmpeg для: $f" | tee -a "$LOG"
      continue
    fi

    echo "[SRT ] Распознаю (ivrit) → $srt" | tee -a "$LOG"
    if ! whisper-cli -m "$MODEL_FILE" -f "$wav" -l he --output-srt -of "$base" >>"$LOG" 2>&1; then
      echo "[ERR ] Ошибка whisper-cli для: $wav" | tee -a "$LOG"
      continue
    fi

    # Опционально удалим WAV после успеха
    rm -f "$wav"
    echo "[DONE] Готово: $srt" | tee -a "$LOG"
  done
done

if [ $found_any -eq 0 ]; then
  echo "[INFO] В папке нет поддерживаемых файлов (${EXT[*]})." | tee -a "$LOG"
  osascript -e 'display notification "Нет видео в папке" with title "Autosub" subtitle "Добавь mp4/mov/mkv..."'
else
  echo "=== $(date) — Autosub finished ===" | tee -a "$LOG"
  osascript -e 'display notification "Готово" with title "Autosub" subtitle "SRT созданы рядом с видео"'
fi

# Держим окно Terminal открытым при двойном клике
read -k "?:Нажми любую клавишу, чтобы закрыть…"

