# shellcheck shell=bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Sourced by rattler-build in builds and by pixi/conda on activation.

# In a rattler-build build, PREFIX is the host environment, otherwise
# use the activated environment.
_xdg_prefix="${PREFIX:-${CONDA_PREFIX}}"

# XDG Base Directory Specification 0.8
# https://specifications.freedesktop.org/basedir-spec/latest/
#
# The environment is the system installation, so the two search lists
# point into it and replace the defaults (/usr/local/share:/usr/share and
# /etc/xdg) instead of adding to them.
#
# Not set on purpose:
#   XDG_DATA_HOME, XDG_CONFIG_HOME, XDG_STATE_HOME, XDG_CACHE_HOME
#       the user's own files; they must not disappear with an environment
#   XDG_RUNTIME_DIR
#       must be bound to the login session and removed at logout; an
#       environment folder can't do that
export XDG_DATA_DIRS="${_xdg_prefix}/share"
export XDG_CONFIG_DIRS="${_xdg_prefix}/etc/xdg"

unset _xdg_prefix
