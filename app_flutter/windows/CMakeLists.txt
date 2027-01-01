# Project-level configuration.
cmake_minimum_required(VERSION 3.14)
project(upgradeall LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "upgradeall")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(VERSION 3.14...3.25)

# Define build configuration option.
get_property(IS_MULTICONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(IS_MULTICONFIG)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release"
    CACHE STRING "" FORCE)
else()
  if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Debug" CACHE
      STRING "Flutter build mode" FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
      "Debug" "Profile" "Release")
  endif()
endif()
# Define settings for the Profile build mode.
set(CMAKE_EXE_LINKER_FLAGS_PROFILE "${CMAKE_EXE_LINKER_FLAGS_RELEASE}")
set(CMAKE_SHARED_LINKER_FLAGS_PROFILE "${CMAKE_SHARED_LINKER_FLAGS_RELEASE}")
set(CMAKE_C_FLAGS_PROFILE "${CMAKE_C_FLAGS_RELEASE}")
set(CMAKE_CXX_FLAGS_PROFILE "${CMAKE_CXX_FLAGS_RELEASE}")

# Use Unicode for all projects.
add_definitions(-DUNICODE -D_UNICODE)

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_17)
  target_compile_options(${TARGET} PRIVATE /W4 /WX /wd4100)
  target_compile_options(${TARGET} PRIVATE /EHsc)
  target_compile_definitions(${TARGET} PRIVATE "_HAS_EXCEPTIONS=0")
  target_compile_definitions(${TARGET} PRIVATE "$<$<CONFIG:Debug>:_DEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")

# Cargo tracks the getter submodule and its transitive Rust inputs.
find_program(CARGO cargo REQUIRED)
set(PROXY_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../core-getter/src/main/rust/api_proxy")
set(PROXY_TARGET "${CMAKE_BINARY_DIR}/cargo")
if(DEFINED ENV{UPA_RUST_TARGET} AND NOT "$ENV{UPA_RUST_TARGET}" STREQUAL "")
  set(PROXY_RUST_TARGET "$ENV{UPA_RUST_TARGET}")
elseif(CMAKE_GENERATOR_PLATFORM MATCHES "ARM64|arm64" OR CMAKE_SYSTEM_PROCESSOR MATCHES "ARM64|arm64|aarch64")
  set(PROXY_RUST_TARGET "aarch64-pc-windows-msvc")
else()
  set(PROXY_RUST_TARGET "x86_64-pc-windows-msvc")
endif()
# LuaJIT's msvcbuild.bat only selects the ARM64 VM when VSCMD_ARG_TGT_ARCH is
# "arm64". Plain shells and CMake builds do not run vcvars, so set it from the
# Rust target instead of inheriting whatever the parent process had.
if(PROXY_RUST_TARGET MATCHES "^aarch64-")
  set(PROXY_VSCMD_ARCH arm64)
else()
  set(PROXY_VSCMD_ARCH x64)
endif()
add_custom_target(getter_bridge
  COMMAND "${CMAKE_COMMAND}" -E env "VSCMD_ARG_TGT_ARCH=${PROXY_VSCMD_ARCH}"
    "${CARGO}" build --locked --target "${PROXY_RUST_TARGET}" --target-dir "${PROXY_TARGET}" $<$<NOT:$<CONFIG:Debug>>:--release>
  WORKING_DIRECTORY "${PROXY_DIR}"
  VERBATIM)
add_dependencies(${BINARY_NAME} getter_bridge)

# The desktop app talks to the per-device getter daemon and starts it with the
# bundled getter-cli.exe (getter daemon --detach) when daemon.auto_start allows it.
set(GETTER_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../../core-getter/src/main/rust/getter")
add_custom_target(getter_cli
  COMMAND "${CMAKE_COMMAND}" -E env "VSCMD_ARG_TGT_ARCH=${PROXY_VSCMD_ARCH}"
    "${CARGO}" build --locked --target "${PROXY_RUST_TARGET}" --target-dir "${PROXY_TARGET}" $<$<NOT:$<CONFIG:Debug>>:--release> -p getter-cli --bin getter-cli
  WORKING_DIRECTORY "${GETTER_DIR}"
  VERBATIM)
add_dependencies(${BINARY_NAME} getter_cli)



# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)


# === Installation ===
# Support files are copied into place next to the executable, so that it can
# run in place. This is done instead of making a separate bundle (as on Linux)
# so that building and running from within Visual Studio will work.
set(BUILD_BUNDLE_DIR "$<TARGET_FILE_DIR:${BINARY_NAME}>")
# Make the "install" step default, as it's required to run.
set(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" "${PROXY_TARGET}/${PROXY_RUST_TARGET}/$<IF:$<CONFIG:Debug>,debug,release>/api_proxy.dll"
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

install(PROGRAMS "${PROXY_TARGET}/${PROXY_RUST_TARGET}/$<IF:$<CONFIG:Debug>,debug,release>/getter-cli.exe"
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

if(PLUGIN_BUNDLED_LIBRARIES)
  install(FILES "${PLUGIN_BUNDLED_LIBRARIES}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()

# Copy the native assets provided by the hook/build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/windows/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)
