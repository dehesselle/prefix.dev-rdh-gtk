# shellcheck shell=bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Sourced by rattler-build in builds and by pixi/conda on activation.

# In a rattler-build build, PREFIX is the host environment, otherwise
# use the activated environment.
_xcode_prefix="${PREFIX:-${CONDA_PREFIX}}"

# -O2
#       Setting CFLAGS replaces autotools' default "-g -O2".
# -Werror=unguarded-availability-new
#       Safeguard against weak-linking problems due to missing checks.
#       Breaks such builds on purpose.
_xcode_flags="-O2 -Werror=unguarded-availability-new"
export CFLAGS="${_xcode_flags}"
export CXXFLAGS="${_xcode_flags}"
export OBJCFLAGS="${_xcode_flags}"
export OBJCXXFLAGS="${_xcode_flags}"

export CPPFLAGS="-I${_xcode_prefix}/include"

# -rpath
#       Libraries in the environment are built with @rpath install names,
#       but rattler-build adds no rpath. Without it, nothing linked against
#       them runs, not during build (configure run tests, make check),
#       not after installation.
# -headerpad_max_install_names
#       reserve space for rewriting install names
export LDFLAGS="-L${_xcode_prefix}/lib -Wl,-rpath,${_xcode_prefix}/lib -Wl,-headerpad_max_install_names"

# --buildtype=release
#       meson's default is debug
# --wrap-mode=nofallback
#       fail on missing dependency
export MESON_ARGS="--prefix=${_xcode_prefix} --buildtype=release --wrap-mode=nofallback"

# -DCMAKE_INSTALL_PREFIX
#       CMake's default is /usr/local
# -DCMAKE_PREFIX_PATH
#       search the environment before the SDK, otherwise CMake prefers
#       SDK libraries, even private ones without headers (liblzma)
# -DCMAKE_IGNORE_PREFIX_PATH=/opt/homebrew
#       CMake always searches Homebrew on macOS (Platform/Darwin.cmake),
#       even if it's not on PATH
export CMAKE_ARGS="-DCMAKE_INSTALL_PREFIX=${_xcode_prefix} -DCMAKE_PREFIX_PATH=${_xcode_prefix} -DCMAKE_IGNORE_PREFIX_PATH=/opt/homebrew"

unset _xcode_prefix _xcode_flags
