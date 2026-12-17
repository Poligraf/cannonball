#!/bin/sh
# Host tests for the Pandory DX port (run on the PC, never on the device):
#   1. buttons_test: every cabinet button through the game's own Input class (real SDL key events)
#   2. scale_test:   the integer/fit picture choice for each screen size
#   3. config.xml:   the shipped Pandory config.xml has the same keys as pandory_keys.h
#   4. mutants:      the same tests against deliberately broken copies; each must FAIL.
# Usage: sh ports/pandory/tests/run_tests.sh
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../../.." && pwd)
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
CXX=${CXX:-g++}
SDLFLAGS=$(sdl2-config --cflags 2>/dev/null || pkg-config --cflags sdl2)
SDLLIBS=$(sdl2-config --libs 2>/dev/null || pkg-config --libs sdl2)
FAIL=0

build_run() {   # $1 = source root to use (a copy or the real one), $2 = test name; prints output, returns the test's status
    $CXX -std=c++14 -DPANDORY -w $SDLFLAGS -I"$1/src/main" "$HERE/$2.cpp" \
        $( [ "$2" = buttons_test ] && echo "$1/src/main/sdl2/input.cpp" ) -o "$T/$2" $SDLLIBS 2>"$T/$2.build" \
        || { echo "BUILD FAILED ($2):"; cat "$T/$2.build"; return 2; }
    SDL_VIDEODRIVER=dummy "$T/$2"
}

echo "== buttons_test (real code)"; build_run "$ROOT" buttons_test || FAIL=1
echo "== scale_test (real code)";   build_run "$ROOT" scale_test   || FAIL=1

echo "== config.xml against pandory_keys.h"
python3 -I - "$ROOT" <<'PY' || FAIL=1
import re, sys
root = sys.argv[1]
hdr = open(root + "/src/main/sdl2/pandory_keys.h").read()
cfg = open(root + "/ports/pandory/config.xml").read()
def val(name):
    m = re.search(r"#define\s+PANDORY_KEY_%s\s+('(.)'|(\d+))" % name, hdr)
    return ord(m.group(2)) if m.group(2) else int(m.group(3))
order = [("UP","up"),("DOWN","down"),("LEFT","left"),("RIGHT","right"),("ACCEL","acc"),("BRAKE","brake"),
         ("GEAR1","gear1"),("GEAR2","gear2"),("START","start"),("COIN","coin"),("MENU","menu"),("VIEW","view")]
block = cfg[cfg.index("<keyconfig>"):cfg.index("</keyconfig>")]
bad = 0
for h, x in order:
    m = re.search(r"<%s>(\d+)</%s>" % (x, x), block)
    if not m or int(m.group(1)) != val(h):
        print("FAIL: config.xml <%s> = %s, header %s = %d" % (x, m.group(1) if m else None, h, val(h))); bad += 1
print("CONFIG: %s" % ("OK" if not bad else "%d FAILURES" % bad))
sys.exit(1 if bad else 0)
PY

# ---- mutants: each must make a test fail ----
mutant() {   # $1 = label, $2 = file (relative to src root), $3 = sed expression, $4 = test name
    rm -rf "$T/m"; mkdir -p "$T/m"; cp -r "$ROOT/src" "$T/m/src"
    sed -i "$3" "$T/m/$2"
    if cmp -s "$ROOT/$2" "$T/m/$2"; then echo "MUTANT '$1': sed changed nothing (test is broken)"; FAIL=1; return; fi
    out=$(build_run "$T/m" "$4" 2>&1); rc=$?
    if [ $rc -ne 0 ] && echo "$out" | grep -q "FAIL"; then echo "mutant '$1': caught ($(echo "$out" | grep -c FAIL) FAIL lines)"
    else echo "MUTANT '$1' SURVIVED (rc=$rc)"; FAIL=1; fi
}
echo "== mutants"
mutant "brake on the wrong key (B read as Backspace-like swap: brake=x)" src/main/sdl2/pandory_keys.h "s/#define PANDORY_KEY_BRAKE   'b'/#define PANDORY_KEY_BRAKE   'x'/" buttons_test
mutant "P2 Select no longer opens the menu" src/main/sdl2/pandory_keys.h "s/key == PANDORY_KEY_MENU_P2_SELECT || //" buttons_test
mutant "D no longer coin" src/main/sdl2/pandory_keys.h "s/#define PANDORY_KEY_COIN    'd'/#define PANDORY_KEY_COIN    'f'/" buttons_test
mutant "SDL 1.2 arrow keycode" src/main/sdl2/pandory_keys.h "s/#define PANDORY_KEY_UP      1073741906/#define PANDORY_KEY_UP      273/" buttons_test
mutant "integer scale threshold broken" src/main/sdl2/pandory_scale.h "s/if (n >= 2) return n;/if (n >= 3) return n;/" scale_test

[ $FAIL -eq 0 ] && echo "ALL TESTS OK" || echo "TESTS FAILED"
exit $FAIL
