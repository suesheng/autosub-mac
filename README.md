# Autosub for macOS

🚀 Скрипт для автоматического создания субтитров (.srt) из видео/аудио в папке `~/sub` на macOS.  
Работает через [ffmpeg](https://ffmpeg.org/) + [whisper-cli](https://github.com/ggerganov/whisper.cpp).  

## 📂 Как пользоваться
1. Положите видеофайлы (`.mp4`, `.mov`, `.mkv`, `.mp3` и др.) в папку:
2. Дважды кликните по `Autosub.command`.  
3. Для каждого файла создастся `.srt` с таймкодами (иврит).  
4. Временные `.wav` и `autosub.log` игнорируются git’ом и не попадают в репозиторий.  

## ⚙️ Требования
- macOS 13+  
- Установленные:
- `ffmpeg`  
 ```bash
 brew install ffmpeg
 ```
- `whisper-cli` (идёт вместе с пакетом `whisper-cpp`):  
 ```bash
 brew install whisper-cpp
 ```
- модель Whisper (пример для medium):  
 ```bash
 mkdir -p ~/whisper/models
 curl -L -o ~/whisper/models/ggml-medium.bin \
 https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-medium.bin
 ```

## 📝 Примечания
- Если `.srt` уже существует, файл пропускается.  
- Поддерживаемые расширения: mp4, mov, mkv, m4v, mp3, wav, aac, mpeg, mpg.  
EOF
