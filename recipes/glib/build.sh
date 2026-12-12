#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

set -euxo pipefail

# glib's introspection data (.gir, .typelib) needs g-ir-scanner from
# gobject-introspection, which in turn needs glib. To break the cycle:
#   1. build glib without introspection into a temporary prefix
#   2. build gobject-introspection against it, into the same prefix
#   3. build the real glib with introspection, using that g-ir-scanner
# Only stage 3 goes into $PREFIX; the temporary prefix is never packaged.

STAGE="$SRC_DIR/_stage"

#---------------------------------------------------- stage 1: temporary glib

# -Wl,-rpath,$STAGE/lib
#       this lets stage 2 find this stage's libraries
# -Dtests=false
#       we only run tests in stage 3
# -Dglib_debug=disabled
#       meson.options says distros typically want it disabled in production
# shellcheck disable=SC2086  # we want MESON_ARGS word-splitted
LDFLAGS="$LDFLAGS -Wl,-rpath,$STAGE/lib" \
meson setup _build-stage1 $MESON_ARGS --prefix="$STAGE" \
  -Dintrospection=disabled \
  -Dtests=false \
  -Dnls=disabled \
  -Dglib_debug=disabled
meson compile -C _build-stage1
meson install -C _build-stage1

#------------------------------------- stage 2: temporary gobject-introspection

# -Dbuild_introspection_data=false
#       we only need g-ir-scanner
# shellcheck disable=SC2086  # we want MESON_ARGS word-splitted
PKG_CONFIG_PATH="$STAGE/lib/pkgconfig:$PKG_CONFIG_PATH" \
LDFLAGS="$LDFLAGS -Wl,-rpath,$STAGE/lib" \
meson setup _build-stage2 gobject-introspection $MESON_ARGS --prefix="$STAGE" \
  -Dbuild_introspection_data=false \
  -Dtests=false
meson compile -C _build-stage2
meson install -C _build-stage2

#--------------------------------------------------------- stage 3: final glib

# -Dintrospection=enabled
#       fail if g-ir-scanner isn't found instead of silently building
#       without introspection data
# -Dnls=enabled
#       fail if msgfmt/xgettext are missing instead of silently building
#       without translations
# -Dtests=true
#       the test suite runs on the glib that gets packaged
# -Dglib_debug=disabled
#       meson.options says distros typically want it disabled in production
export PATH="$STAGE/bin:$PATH"
export PKG_CONFIG_PATH="$STAGE/lib/pkgconfig:$PKG_CONFIG_PATH"
# shellcheck disable=SC2086  # MESON_ARGS holds several arguments
meson setup build $MESON_ARGS \
  -Dintrospection=enabled \
  -Dtests=true \
  -Dnls=enabled \
  -Dglib_debug=disabled
meson compile -C build

# PKG_CONFIG_LIBDIR=$PREFIX/lib/pkgconfig
#       the pkg-config tests replace PKG_CONFIG_PATH with glib's uninstalled
#       .pc files and then can't find our host dependencies (pcre2, libffi,
#       zlib)
# TMPDIR=/tmp
#       same us upstream CI: the tests' nested temporary directories below TMPDIR
#       make Unix socket paths too long (gdbus-server-auth)
TMPDIR=/tmp \
PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig" \
meson test -C build --print-errorlogs

meson install -C build

# share/glib-2.0/gdb
#       GDB helpers; GDB can't debug arm64 macOS programs
# share/gdb
#       GDB's auto-load files for those helpers, they contain the build
#       system's paths
rm -r "$PREFIX/share/glib-2.0/gdb" "$PREFIX/share/gdb"
