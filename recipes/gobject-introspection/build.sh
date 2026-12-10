#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

set -euxo pipefail

# -Dpython=$PREFIX/bin/python3
#       The tools' shebang gets this Python's full path, otherwise the
#       the one from the build environment is being used.
# shellcheck disable=SC2086  # we want MESON_ARGS word-splitted
meson setup build $MESON_ARGS \
  -Dpython="$PREFIX/bin/python3"
meson compile -C build
meson test -C build --print-errorlogs
meson install -C build
