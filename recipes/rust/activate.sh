# shellcheck shell=bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Sourced by rattler-build in builds and by pixi/conda on activation.

# keep cargo's download cache and `cargo install` target inside
# the build environment
export CARGO_HOME="${BUILD_PREFIX:-${CONDA_PREFIX}}/.cargo"

# In a rattler-build build, PREFIX is the host environment, otherwise
# use the activated environment.
_rust_prefix="${PREFIX:-${CONDA_PREFIX}}"

# -rpath
#       Libraries in the environment are built with @rpath install names.
#       Without it, nothing linked against them runs.
# -headerpad_max_install_names
#       reserve space for rewriting install names
export CARGO_BUILD_RUSTFLAGS="-C link-arg=-Wl,-rpath,${_rust_prefix}/lib -C link-arg=-Wl,-headerpad_max_install_names"

unset _rust_prefix
