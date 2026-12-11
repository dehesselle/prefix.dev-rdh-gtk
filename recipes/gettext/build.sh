#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

set -euxo pipefail

# am_cv_func_iconv_works=yes
#       Since macOS 14.4, Apple's iconv replaces characters the target charset
#       can't hold (e.g. "ł" -> "l") instead of failing with EILSEQ. Because of
#       that, `configure` calls iconv "not working" and builds without it.
# gl_cv_onwards_func_pipe2="future OS version"
# gl_cv_onwards_func_strchrnul="future OS version"
#       gnulib has guards in place, but its check fails because it doesn't expect
#       that already have `-Werror=unguarded-availability-new` in our CFLAGS.
./configure --prefix="$PREFIX" \
  --disable-static \
  --disable-java \
  am_cv_func_iconv_works=yes \
  gl_cv_onwards_func_pipe2="future OS version" \
  gl_cv_onwards_func_strchrnul="future OS version"
make -j"$CPU_COUNT"
make check -j"$CPU_COUNT"
make install
