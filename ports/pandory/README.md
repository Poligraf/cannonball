# CannonBall for Pandory DX

Port of https://github.com/djyt/cannonball (release v0.34) to the Pandory DX (RK3128, 32-bit ARM, Mali-400, SDL 2.0.7).
Branch `pandorydx`. The game needs the user's own OutRun Revision B ROMs at run time (`roms/`); none are in this repo.

## Build

Needs the Pandory toolchain checkout (default `/opt/pandorydx`, with `ports/.cache/sdl207` = SDL 2.0.7 source and headers),
CMake, Ninja, and the Boost headers on the PC (header-only parts: CRC, property tree, string predicates).

    sh ports/pandory/build.sh build            # builds ./build/pandory/cannonball (options: --sdk DIR --boost DIR)
    sh ports/pandory/build.sh package          # stages and zips ./dist/cannonball.zip (env DIST, BUILD override the folders)
    sh ports/pandory/tests/run_tests.sh        # host tests (PC SDL2): buttons, scaling, config, mutants

Notes: current CMake rejects the project's minimum version 3.3.2, so the script passes `-DCMAKE_POLICY_VERSION_MINIMUM=3.5`.
Boost is found through a folder holding a `boost` symlink (CMake never emits `-I/usr/include`, and the cross compiler does not
search the PC's `/usr/include`). Flags: `-mcpu=cortex-a7 -mfpu=neon-vfpv4 -mfloat-abi=hard -O3 -fsigned-char`.

## What changed from upstream (all behind `-DPANDORY`, other platforms untouched)

| File | Change |
|---|---|
| `cmake/pandory.cmake` | platform file (GLES2 renderer, device SDL 2.0.7 and GLES libraries) |
| `ports/pandory/linaro_armhf.cmake`, `sdl2-shim/` | toolchain file; `find_package(SDL2)` shim |
| `src/main/sdl2/pandory_keys.h` | cabinet key table (pure) + the extra P2 menu keys |
| `src/main/sdl2/pandory_scale.h` | integer or fit choice (pure) |
| `src/main/sdl2/input.cpp`, `frontend/config.cpp` | use the key table |
| `src/main/sdl2/rendergles.cpp` | integer/fit/stretch scaling, the `display:` log line, stretch only on 4:3 screens |
| `src/main/sdl2/renderbase.cpp` | `#include <cmath>` (GCC 6) |
| `ports/pandory/config.xml` | Pandory defaults: aspect-correct full screen (mode 1, as the earlier device build), 60 fps, original resolution, smooth, no vsync, 48000 Hz, cabinet keys |

## Controls

Arrows steer, A accelerate, B brake, C gear, D coin, E view, 1 start, I / 9 / 2 menu. See `README.txt`.

## Picture

`PANDORY_SCALE=integer|fit|stretch` overrides. Log line at start: `display: 1280x720, game 320x224, integer 3x (960x672)`.

## Tests

`ports/pandory/tests/run_tests.sh`: `buttons_test` pushes real SDL key events with cabinet scancodes through the game's `Input`
class (24 buttons, key-up clears), `scale_test` checks the integer/fit choice per screen size, a script checks `config.xml`
against the key table, and five mutants must fail.
