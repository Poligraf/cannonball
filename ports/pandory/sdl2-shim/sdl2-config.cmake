# Shim so find_package(SDL2) uses the device's SDL 2.0.7 (see cmake/pandory.cmake).
set(SDL2_FOUND TRUE)
set(SDL2_INCLUDE_DIRS "${PANDORY_SDL_INCLUDE}")
set(SDL2_LIBRARIES "${PANDORY_SDL_LIB}")
set(SDL2_VERSION "2.0.7")
