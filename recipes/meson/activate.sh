# shellcheck shell=bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Sourced by rattler-build in builds and by pixi/conda on activation.

# In a rattler-build build, PREFIX is the host environment, otherwise
# use the activated environment.
_meson_prefix="${PREFIX:-${CONDA_PREFIX}}"

# --buildtype=release
#       meson's default is debug
# --wrap-mode=nofallback
#       fail on missing dependency
export MESON_ARGS="--prefix=${_meson_prefix} --buildtype=release --wrap-mode=nofallback"

unset _meson_prefix
