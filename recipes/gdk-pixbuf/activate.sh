# shellcheck shell=bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Sourced by rattler-build in builds and by pixi/conda on activation.

# In a rattler-build build, PREFIX is the host environment, otherwise
# use the activated environment.
_gdk_pixbuf_prefix="${PREFIX:-${CONDA_PREFIX}}"

# With relocatability enabled, gdk-pixbuf looks for the cache relative to
# the running program (<program>/../lib/...), which only works for programs
# in the environment's bin. The loader modules themselves are listed in
# loaders.cache.d next to this file (see patches/0003-read-loaders-cache-d.patch).
export GDK_PIXBUF_MODULE_FILE="${_gdk_pixbuf_prefix}/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache"

unset _gdk_pixbuf_prefix
