#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

set -euxo pipefail

# --openssldir
#       override the default /usr/local/ssl
./Configure --prefix="$PREFIX" --openssldir="$PREFIX/ssl"
make -j"$CPU_COUNT"

# HARNESS_JOBS
#       run the tests in parallel
make test HARNESS_JOBS="$CPU_COUNT"

# install_sw install_ssldirs
#       "make install" without the docs
make install_sw install_ssldirs

# OpenSSL has no option to skip the static libraries, so we remove
# them to force dynamic linking.
rm "$PREFIX/lib/libcrypto.a" "$PREFIX/lib/libssl.a"
