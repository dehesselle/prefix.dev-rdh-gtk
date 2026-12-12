# shellcheck shell=bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Sourced by rattler-build in builds and by pixi/conda on activation.

# In a rattler-build build, PREFIX is the host environment, otherwise
# use the activated environment.
_cmake_prefix="${PREFIX:-${CONDA_PREFIX}}"

# -DCMAKE_INSTALL_PREFIX
#       CMake's default is /usr/local
# -DCMAKE_PREFIX_PATH
#       search the environment before the SDK, otherwise CMake prefers
#       SDK libraries, even private ones without headers (liblzma)
# -DCMAKE_IGNORE_PREFIX_PATH=/opt/homebrew
#       CMake always searches Homebrew on macOS (Platform/Darwin.cmake),
#       even if it's not on PATH
export CMAKE_ARGS="-DCMAKE_INSTALL_PREFIX=${_cmake_prefix} -DCMAKE_PREFIX_PATH=${_cmake_prefix} -DCMAKE_IGNORE_PREFIX_PATH=/opt/homebrew"

unset _cmake_prefix
