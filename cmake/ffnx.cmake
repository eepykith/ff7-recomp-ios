# Link the engine core's FFNx/ff7_core stack into this host, with Metal bgfx.
# Prerequisites:
#   bash tools/fetch_core.sh
#   bash tools/setup_core.sh
#   python3 tools/import_game.py / lift (generated/recomp under the core's tree)
include("${CMAKE_CURRENT_LIST_DIR}/core_root.cmake")

# The core's Apple edits to its dependencies (idempotent; tools/setup_core.sh runs it too).
execute_process(
  COMMAND bash "${FF7_ROOT}/tools/apple/apply.sh"
  RESULT_VARIABLE _ff7_apple_rc
)
if(NOT _ff7_apple_rc EQUAL 0)
  message(FATAL_ERROR "the core's tools/apple/apply.sh failed (${_ff7_apple_rc})")
endif()

set(FF7_WITH_BGFX ON CACHE BOOL "" FORCE)
set(FF7_WITH_FFNX ON CACHE BOOL "" FORCE)
include("${FF7_ROOT}/cmake/ff7core.cmake")

# Rosetta x86_64 on Apple Silicon: the core's ffnx_deps always enables libpng NEON.
if(APPLE AND CMAKE_OSX_ARCHITECTURES MATCHES "x86_64" AND TARGET ffnx_png)
  get_target_property(_ff7_png_defs ffnx_png COMPILE_DEFINITIONS)
  if(_ff7_png_defs)
    list(FILTER _ff7_png_defs EXCLUDE REGEX "^PNG_ARM_NEON_OPT=")
  else()
    set(_ff7_png_defs "")
  endif()
  list(APPEND _ff7_png_defs PNG_ARM_NEON_OPT=0)
  set_target_properties(ffnx_png PROPERTIES COMPILE_DEFINITIONS "${_ff7_png_defs}")
  get_target_property(_ff7_png_srcs ffnx_png SOURCES)
  if(_ff7_png_srcs)
    list(FILTER _ff7_png_srcs EXCLUDE REGEX "/arm/")
    set_property(TARGET ffnx_png PROPERTY SOURCES "${_ff7_png_srcs}")
  endif()
endif()
