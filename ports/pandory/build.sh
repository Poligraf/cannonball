#!/bin/sh
# Pandory DX build + package for CannonBall. Usage: sh ports/pandory/build.sh build|package [--sdk DIR] [--boost DIR]
set -e
HERE=$(cd "$(dirname "$0")" && pwd); ROOT=$(cd "$HERE/../.." && pwd)
SDK=/opt/pandorydx; BOOST=""; CMD=${1:-build}; shift || true
while [ $# -gt 0 ]; do case "$1" in --sdk) SDK=$2; shift 2;; --boost) BOOST=$2; shift 2;; *) echo "unknown option $1"; exit 2;; esac; done
[ -d "$SDK/existing_toolchain_gcc_6.3.1_linaro" ] || { echo "ERROR: $SDK is not the Pandory toolchain"; exit 1; }
if [ -z "$BOOST" ]; then   # a folder with a 'boost' link (see README.md)
    BOOST="$SDK/ports/.cache/boost-inc"; mkdir -p "$BOOST"
    [ -e "$BOOST/boost" ] || ln -s /usr/include/boost "$BOOST/boost"
fi
B="${BUILD:-$ROOT/build/pandory}"
if [ "$CMD" = build ]; then
    cmake -S "$ROOT/cmake" -B "$B" -G Ninja -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -DTARGET=pandory.cmake \
        -DCMAKE_TOOLCHAIN_FILE="$ROOT/ports/pandory/linaro_armhf.cmake" -DPANDORY_SDK="$SDK" -DPANDORY_BOOST_DIR="$BOOST" \
        -DCMAKE_BUILD_TYPE=Release $(command -v ccache >/dev/null && echo -DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache)
    cmake --build "$B"
    echo "Done: $B/cannonball"
elif [ "$CMD" = package ]; then
    OUT="${DIST:-$ROOT/dist}"; S=$(mktemp -d)/cannonball; G=$S/pandory/cannonball
    mkdir -p "$G/res" "$G/roms" "$S/roms_pandory/scripts" "$OUT"
    [ -x "$B/cannonball" ] || { echo "build first"; exit 1; }
    cp "$B/cannonball" "$G/"; "$SDK/existing_toolchain_gcc_6.3.1_linaro/bin/arm-linux-gnueabihf-strip" "$G/cannonball"
    cp "$ROOT/ports/pandory/config.xml" "$G/config.xml"
    cp "$ROOT/res/tilemap.bin" "$ROOT/res/tilepatch.bin" "$ROOT/res/gamecontrollerdb.txt" "$G/res/"
    cp "$ROOT/roms/roms.txt" "$G/roms/"
    cp "$ROOT/ports/pandory/README.txt" "$G/"; cp "$ROOT/docs/license.txt" "$G/LICENSE.txt"
    mkdir -p "$G/licenses"; cp "$ROOT/ports/pandory/licenses/"* "$G/licenses/"
    cp "$ROOT/ports/pandory/cannonball.sh" "$S/roms_pandory/scripts/"
    chmod 755 "$G/cannonball" "$S/roms_pandory/scripts/cannonball.sh"
    rm -f "$OUT/cannonball.zip"; (cd "$(dirname "$S")" && zip -q -r -X "$OUT/cannonball.zip" cannonball)
    echo "Done: $OUT/cannonball.zip"
else echo "usage: $0 build|package"; exit 2; fi
