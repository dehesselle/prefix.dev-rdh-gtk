#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# The TL;DR: make sure a version- or build-bump wasn't forgotten.
# When a recipe was changed, it must result in a different name-version-build combo
# compared to its previous version. Otherwise we break the promise of our package
# versioning.
#
# Usage:
#     pixi run check-bump <commit>

set -euo pipefail

# print one "name-version-build" per package of a recipe
function packages
{
  rattler-build build --render-only --variant-config variants.yaml --recipe "$1" |
    jq -r '.[].recipe | "\(.package.name)-\(.package.version)-\(.build.string)"' |
    sort
}

function main
{
  local base=$1
  local old recipe current previous failed=0

  # the recipes as they were at <commit>
  old=$(mktemp -d)
  git archive "$base" recipes | tar -x -C "$old"

  for recipe in $(git diff --name-only "$base" -- recipes | cut -d/ -f2 | sort -u); do
    # check if both current and old recipes exist
    if [ -d "recipes/$recipe" ] && [ -d "$old/recipes/$recipe" ]; then
      # check if they have the same name-version-build
      current=$(packages "recipes/$recipe")
      previous=$(packages "$old/recipes/$recipe")
      if [ "$current" = "$previous" ]; then
        echo "recipes/$recipe changed, but version and build number did not:"
        echo "$current"
        failed=1
      fi
    fi
  done

  rm -rf "$old"
  return $failed
}

main "$@"
