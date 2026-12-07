#!/usr/bin/env bash
set -euxo pipefail

# TODO: _lzma, _ssl, _tkinter

# disable pipe2 and dup3 to fix building with Xcode 27
# https://github.com/python/cpython/issues/153711
./configure --prefix="$PREFIX" \
  ac_cv_func_pipe2=no \
  ac_cv_func_dup3=no \
  --with-ensurepip=install \
  --with-readline=editline \
  --disable-test-modules \
  --without-static-libpython
make -j"$CPU_COUNT"
make install

ln -s python3 "$PREFIX/bin/python"
