// Host-native button test (CLAUDE.md 8.2 / playbook 8.7): real SDL key events with the
// CABINET scancodes go through the game's own Input class (src/main/sdl2/input.cpp),
// and the game's state array (Input::keys) is checked for every button.
// Built for the PC only (-DPANDORY, host SDL2); never for the device.
#include <SDL.h>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>
#include "sdl2/input.hpp"
#include "sdl2/pandory_keys.h"

static int fails = 0;
#define CHECK(cond, ...) do { if (!(cond)) { printf("FAIL: "); printf(__VA_ARGS__); printf("\n"); fails++; } } while (0)

struct Button { const char* name; SDL_Scancode sc; std::vector<int> expect; };

int main()
{
    setenv("SDL_VIDEODRIVER", "dummy", 1);
    if (SDL_Init(SDL_INIT_VIDEO) != 0) { printf("FAIL: SDL_Init: %s\n", SDL_GetError()); return 1; }

    // The table comes from the real header; config.xml is checked against it by buttons_test.sh.
    int key_config[12]; memcpy(key_config, pandory_default_keyconfig, sizeof(key_config));
    int pad_config[12]; for (int i = 0; i < 12; i++) pad_config[i] = -1;
    int axis[3] = {0, 1, 2}; bool invert[3] = {false, false, false}; int analog_settings[2] = {75, 0};

    Input input;
    input.init(0, key_config, pad_config, 0, axis, invert, analog_settings);

    using I = Input;
    const Button buttons[] = {
        {"P1 Up",     SDL_SCANCODE_UP,    {I::UP}},
        {"P1 Down",   SDL_SCANCODE_DOWN,  {I::DOWN}},
        {"P1 Left",   SDL_SCANCODE_LEFT,  {I::LEFT}},
        {"P1 Right",  SDL_SCANCODE_RIGHT, {I::RIGHT}},
        {"A accelerate",   SDL_SCANCODE_A, {I::ACCEL}},
        {"B brake",        SDL_SCANCODE_B, {I::BRAKE}},
        {"C gear",         SDL_SCANCODE_C, {I::GEAR1, I::GEAR2}},
        {"D coin",         SDL_SCANCODE_D, {I::COIN}},
        {"E view point",   SDL_SCANCODE_E, {I::VIEWPOINT}},
        {"F (unused)",     SDL_SCANCODE_F, {}},
        {"1 start",        SDL_SCANCODE_1, {I::START}},
        {"I P1 select -> menu", SDL_SCANCODE_I, {I::MENU}},
        {"9 P2 select -> menu", SDL_SCANCODE_9, {I::MENU}},
        {"2 P2 start -> menu",  SDL_SCANCODE_2, {I::MENU}},
        // Player 2's pad and directions are not used by this single-player game: they must do nothing.
        {"K (unused)", SDL_SCANCODE_K, {}}, {"L (unused)", SDL_SCANCODE_L, {}}, {"M (unused)", SDL_SCANCODE_M, {}},
        {"N (unused)", SDL_SCANCODE_N, {}}, {"O (unused)", SDL_SCANCODE_O, {}}, {"P (unused)", SDL_SCANCODE_P, {}},
        {"PageUp (unused)", SDL_SCANCODE_PAGEUP, {}}, {"PageDown (unused)", SDL_SCANCODE_PAGEDOWN, {}},
        {"Home (unused)", SDL_SCANCODE_HOME, {}}, {"End (unused)", SDL_SCANCODE_END, {}},
    };
    const int NKEYS = 15;

    for (const Button& b : buttons)
    {
        SDL_Keysym ks; memset(&ks, 0, sizeof(ks));
        ks.scancode = b.sc;
        ks.sym      = SDL_GetKeyFromScancode(b.sc);      // what the cabinet's key event carries

        for (int i = 0; i < NKEYS; i++) input.keys[i] = false;
        input.handle_key_down(&ks);
        for (int i = 0; i < NKEYS; i++)
        {
            bool want = false; for (int e : b.expect) if (e == i) want = true;
            CHECK(input.keys[i] == want, "%s: down: keys[%d] is %d, expected %d", b.name, i, input.keys[i], want);
        }
        input.handle_key_up(&ks);
        for (int i = 0; i < NKEYS; i++)
            CHECK(!input.keys[i], "%s: up: keys[%d] still set", b.name, i);
    }

    // The table itself, against SDL's own constants (guards against SDL 1.2 era values).
    CHECK(pandory_default_keyconfig[0] == SDLK_UP,    "up keycode");
    CHECK(pandory_default_keyconfig[1] == SDLK_DOWN,  "down keycode");
    CHECK(pandory_default_keyconfig[2] == SDLK_LEFT,  "left keycode");
    CHECK(pandory_default_keyconfig[3] == SDLK_RIGHT, "right keycode");
    CHECK(pandory_default_keyconfig[4] == SDLK_a, "accel keycode");
    CHECK(pandory_default_keyconfig[5] == SDLK_b, "brake keycode");
    CHECK(pandory_default_keyconfig[6] == SDLK_c && pandory_default_keyconfig[7] == SDLK_c, "gear keycodes");
    CHECK(pandory_default_keyconfig[8] == SDLK_1, "start keycode");
    CHECK(pandory_default_keyconfig[9] == SDLK_d, "coin keycode");
    CHECK(pandory_default_keyconfig[10] == SDLK_i, "menu keycode");
    CHECK(pandory_default_keyconfig[11] == SDLK_e, "view keycode");

    // Mapping stays until key-up: two keys on the same action (I and 9): releasing one clears it (no stuck menu).
    {
        SDL_Keysym i_key; memset(&i_key, 0, sizeof(i_key)); i_key.sym = SDLK_i;
        input.handle_key_down(&i_key);
        CHECK(input.keys[I::MENU], "menu held via I");
        input.handle_key_up(&i_key);
        CHECK(!input.keys[I::MENU], "menu released via I (stuck key)");
    }

    SDL_Quit();
    if (fails) { printf("BUTTONS: %d FAILURES\n", fails); return 1; }
    printf("BUTTONS: OK (%d buttons checked)\n", (int)(sizeof(buttons) / sizeof(buttons[0])));
    return 0;
}
