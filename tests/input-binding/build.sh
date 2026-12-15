#!/bin/bash
# build.sh -- build harness (Linux, gcc + SDL2 dev files) against the patched tc2/ folder: TC2_DIR=/path/to/namco22-decompile/tc2
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
T=${TC2_DIR:?set TC2_DIR to the patched tc2/ folder}
gcc -std=gnu11 -w -I"$T/src" -I"$T/src/eng" -I"$T/include" $(pkg-config --cflags sdl2) "$HERE/harness.c" "$HERE/stubs.c" \
    "$T/src/eng/ss22_input.c" "$T/src/tc2_input.c" "$T/src/eng/eng_cfg.c" "$T/src/eng/eng_rawptr.c" $(pkg-config --libs sdl2) -lm -o "$HERE/harness"
echo "built $HERE/harness -- run: $HERE/harness /tmp/gun.fifo"
