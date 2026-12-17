// Host test of the picture scaling choice (CLAUDE.md 5.1/5.2): pure function, no SDL.
#include <cstdio>
#include "sdl2/pandory_scale.h"

static int fails = 0;
static void expect(int W, int H, int w, int h, const char* force, int want, const char* label)
{
    int got = pandory_scale_choice(W, H, w, h, force);
    if (got != want) { printf("FAIL: %s: %dx%d screen, game %dx%d, force=%s: got %d, expected %d\n", label, W, H, w, h, force ? force : "-", got, want); fails++; }
}
int main()
{
    // 640x480 (the device): 320 wide is integer 2x (640x448); 426 wide would be a small 1x: fit.
    expect(640, 480, 320, 224, 0, 2, "640x480 4:3 game");
    expect(640, 480, 426, 224, 0, 0, "640x480 widescreen game -> fit");
    // 1280x720 (second supported size)
    expect(1280, 720, 320, 224, 0, 3, "1280x720 4:3 game: 960x672");
    expect(1280, 720, 426, 224, 0, 3, "1280x720 widescreen game: 1278x672");
    // Bonus sizes
    expect(1024, 600, 320, 224, 0, 2, "1024x600");
    expect(384, 224, 320, 224, 0, 1, "384x224: 1x is the whole screen height");
    expect(336, 240, 320, 224, 0, 1, "336x240: 1x is 93% of the height");
    // Switch
    expect(1280, 720, 320, 224, "fit", 0, "PANDORY_SCALE=fit");
    expect(640, 480, 426, 224, "integer", 1, "PANDORY_SCALE=integer, n=1");
    expect(300, 200, 320, 224, "integer", 0, "integer but the game does not fit: fit");
    if (fails) { printf("SCALE: %d FAILURES\n", fails); return 1; }
    printf("SCALE: OK\n");
    return 0;
}
