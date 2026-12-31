#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
blood build fibrin_native.main --release --opt 3 --lto full -o build/fibrin-native
