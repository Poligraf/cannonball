# -----------------------------------------------------------------------------
# CannonBall Pandory DX (Linaro GCC 6.3.1, the device's own SDL 2.0.7, Mali GLES2)
#
# Configure with:
#   cmake -S cmake -B build/pandory -G Ninja -DTARGET=pandory.cmake \
#         -DCMAKE_TOOLCHAIN_FILE=../ports/pandory/linaro_armhf.cmake \
#         -DPANDORY_SDK=/path/to/pandorydx-toolchain -DPANDORY_BOOST_DIR=/usr/include
# -----------------------------------------------------------------------------

set(PANDORY_SDK "/opt/pandorydx" CACHE PATH "Pandory DX toolchain checkout")
set(PANDORY_BOOST_DIR "/usr/include" CACHE PATH "Boost headers (header-only use, build time only)")

# Boost is used header-only (CRC, property tree, string predicates): nothing to link.
set(boost_dir "${PANDORY_BOOST_DIR}")

# SDL 2.0.7 headers and the device's own libSDL2 (see ports/pandory/sdl2-shim).
set(sdl2_dir "${CMAKE_CURRENT_LIST_DIR}/../ports/pandory/sdl2-shim")
set(PANDORY_SDL_INCLUDE "${PANDORY_SDK}/ports/.cache/sdl207/include")
set(PANDORY_SDL_LIB "${PANDORY_SDK}/libraries_from_pandoradx/libSDL2-2.0.so.0")

# The device has Mali GLES2 only.
set(OPENGLES 1)

set(PANDORY_GLES_LIB "${PANDORY_SDK}/libraries_from_pandoradx/libGLESv2.so.2")
set(platform_link_libs "${PANDORY_GLES_LIB}" m pthread dl)
set(platform_link_dirs "")

add_definitions(-DPANDORY)

# The device libraries were built against a newer glibc than the sysroot: allow their own cross references.
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} -Wl,-rpath-link,${PANDORY_SDK}/libraries_from_pandoradx -Wl,--allow-shlib-undefined")

# GLES2 headers: the Linaro sysroot has none. Use the Khronos headers SDL 2.0.7 ships.
include_directories("${PANDORY_SDK}/ports/.cache/sdl207/src/video/khronos")
