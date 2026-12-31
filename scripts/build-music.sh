#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build web/audio
cd tools/music_gen
blood run --release music_gen.main -- ../../build/soundtrack.wav
cd ../..
ffmpeg -y -hide_banner -loglevel error -i build/soundtrack.wav -codec:a libmp3lame -b:a 160k -ar 44100 -ac 2 web/audio/soundtrack.mp3
chmod 644 web/audio/soundtrack.mp3
ls -lh web/audio/soundtrack.mp3
