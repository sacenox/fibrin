#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p web/audio
cd tools/sfx_gen
blood run --release sfx_gen.main -- ../../web/audio
cd ../..
chmod 644 web/audio/*.wav
ls -lh web/audio/*.wav
