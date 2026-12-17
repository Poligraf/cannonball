// -----------------------------------------------------------------------------
// Pandory DX picture scaling choice (CLAUDE.md 5.1). Pure: no SDL, no GL.
//
// The game draws at its native size into one texture and the GPU scales it.
// Returns n >= 1 for an integer scale (picture = n * native), or 0 for "fit"
// (the aspect-correct fractional scale).
//   integer: the largest whole n with n*w <= W and n*h <= H, if n >= 2, or n == 1
//            when the picture is at least 60% of the screen height.
//   force:   NULL/"" = automatic, "fit" = always fit, "integer" = integer whenever n >= 1.
// -----------------------------------------------------------------------------
#ifndef PANDORY_SCALE_H
#define PANDORY_SCALE_H

#include <string.h>

static inline int pandory_scale_choice(int scn_w, int scn_h, int src_w, int src_h, const char* force)
{
    if (src_w <= 0 || src_h <= 0) return 0;
    int nx = scn_w / src_w;
    int ny = scn_h / src_h;
    int n  = nx < ny ? nx : ny;
    if (force && !strcmp(force, "fit")) return 0;
    if (n < 1) return 0;
    if (force && !strcmp(force, "integer")) return n;
    if (n >= 2) return n;
    return (src_h * 10 >= scn_h * 6) ? 1 : 0;
}

#endif
