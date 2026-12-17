#!/bin/sh
# Builds the WHOLE game natively on the PC (host SDL2, Mesa GLES2) with -DPANDORY -DPANDORY_SCALING_TEST
# into <out>/cannonball_host. Test builds only: never packaged, never for the device.
# Usage: sh ports/pandory/tests/host_build.sh <out dir>
set -e
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../../.." && pwd)
OUT=${1:?usage: host_build.sh <out dir>}; mkdir -p "$OUT/obj"
SDLFLAGS=$(sdl2-config --cflags); SDLLIBS=$(sdl2-config --libs)
SRCS=$(find "$ROOT/src/main" -name '*.cpp' ! -name rendergl.cpp ! -name rendersurface.cpp)
echo "$SRCS" | xargs -P "$(nproc)" -I{} sh -c '
    o="$1/obj/$(echo {} | md5sum | cut -c1-12).o"
    g++ -std=gnu++14 -O1 -w -DPANDORY -DWITH_OPENGLES -DPANDORY_SCALING_TEST '"$SDLFLAGS"' -I"$2/src/main" -c {} -o "$o"' _ "$OUT" "$ROOT"
g++ "$OUT"/obj/*.o -o "$OUT/cannonball_host" $SDLLIBS -lGLESv2
echo "Done: $OUT/cannonball_host"
