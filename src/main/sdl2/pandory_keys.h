// -----------------------------------------------------------------------------
// Pandory DX cabinet key layout (CannonBall). Pure data: no SDL calls, so the
// host test (ports/pandory/tests) can check it on the PC.
//
// Order follows controls.keyconfig[] (see frontend/config.cpp):
//   0 up, 1 down, 2 left, 3 right, 4 accelerate, 5 brake, 6 gear1, 7 gear2,
//   8 start, 9 coin, 10 menu, 11 view point.
//
// Layout (the user's CannonBall layout, CLAUDE.md 8.1-8.2):
//   arrows steer, A accelerate, B brake, C gear (both gear keys: click = change),
//   D coin, E view point, 1 start, I (P1 Select) opens the menu.
//   P2 Select (9) and P2 Start (2) also open the menu.
// -----------------------------------------------------------------------------
#ifndef PANDORY_KEYS_H
#define PANDORY_KEYS_H

// SDL 2 keycodes: ASCII for letters and digits; the arrows are SDL_SCANCODE_TO_KEYCODE(n) = n | (1<<30).
// (The upstream code defaults 273-276 are SDL 1.2 values; the host test checks these against SDLK_*.)
#define PANDORY_KEY_UP      1073741906   // SDLK_UP
#define PANDORY_KEY_DOWN    1073741905   // SDLK_DOWN
#define PANDORY_KEY_LEFT    1073741904   // SDLK_LEFT
#define PANDORY_KEY_RIGHT   1073741903   // SDLK_RIGHT
#define PANDORY_KEY_ACCEL   'a'
#define PANDORY_KEY_BRAKE   'b'
#define PANDORY_KEY_GEAR1   'c'
#define PANDORY_KEY_GEAR2   'c'
#define PANDORY_KEY_START   '1'
#define PANDORY_KEY_COIN    'd'
#define PANDORY_KEY_MENU    'i'
#define PANDORY_KEY_VIEW    'e'

// Extra keys that open the menu (P2 Select, P2 Start).
#define PANDORY_KEY_MENU_P2_SELECT '9'
#define PANDORY_KEY_MENU_P2_START  '2'

// Default key table, in controls.keyconfig[] order.
static const int pandory_default_keyconfig[12] = {
    PANDORY_KEY_UP, PANDORY_KEY_DOWN, PANDORY_KEY_LEFT, PANDORY_KEY_RIGHT,
    PANDORY_KEY_ACCEL, PANDORY_KEY_BRAKE, PANDORY_KEY_GEAR1, PANDORY_KEY_GEAR2,
    PANDORY_KEY_START, PANDORY_KEY_COIN, PANDORY_KEY_MENU, PANDORY_KEY_VIEW
};

// True for the keys that also open the menu.
static inline bool pandory_is_extra_menu_key(int key)
{
    return key == PANDORY_KEY_MENU_P2_SELECT || key == PANDORY_KEY_MENU_P2_START;
}

#endif
