# Toolchain file: Linaro GCC 6.3.1 from the Pandory DX toolchain checkout.
set(CMAKE_SYSTEM_NAME Linux)
set(CMAKE_SYSTEM_PROCESSOR arm)

if(NOT PANDORY_SDK)
    set(PANDORY_SDK "/opt/pandorydx")
endif()

set(PANDORY_TC "${PANDORY_SDK}/existing_toolchain_gcc_6.3.1_linaro")
set(_pdx_triple "${PANDORY_TC}/bin/arm-linux-gnueabihf")

set(CMAKE_C_COMPILER   "${_pdx_triple}-gcc")
set(CMAKE_CXX_COMPILER "${_pdx_triple}-g++")
set(CMAKE_AR           "${_pdx_triple}-gcc-ar")
set(CMAKE_RANLIB       "${_pdx_triple}-gcc-ranlib")

set(CMAKE_FIND_ROOT_PATH "${PANDORY_TC}/arm-linux-gnueabihf/libc")
set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)

# The Linaro default is an A9 (VFPv3-D16): the device is a Cortex-A7 with NEON-VFPv4.
# -fsigned-char: plain char is signed on the PC this code was written on (playbook 7.3).
set(CMAKE_C_FLAGS_INIT   "-mcpu=cortex-a7 -mfpu=neon-vfpv4 -mfloat-abi=hard -fsigned-char")
set(CMAKE_CXX_FLAGS_INIT "-mcpu=cortex-a7 -mfpu=neon-vfpv4 -mfloat-abi=hard -fsigned-char")
set(CMAKE_C_FLAGS_RELEASE   "-O3 -DNDEBUG" CACHE STRING "")
set(CMAKE_CXX_FLAGS_RELEASE "-O3 -DNDEBUG" CACHE STRING "")

set(CMAKE_SKIP_RPATH ON)
