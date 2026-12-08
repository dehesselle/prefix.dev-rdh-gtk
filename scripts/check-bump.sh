#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# The TL;DR: make sure a version- or build-bump wasn't forgotten.
# When a recipe for a published package was changed, it must result in a
# different name-version-build combo compared to its previous version.
# Otherwise we break the promise of our package versioning.
#
# Usage:
#     pixi run build --render-only > render.json
#     pixi run check-bump <commit> render.json

set -euo pipefail

# print one "name-version-build" per package of a render (JSON on stdin)
function packages
{
  jq -r '.[].recipe | "\(.package.name)-\(.package.version)-\(.build.string)"'
}

function main
{
  local git_ref=$1
  local json_file=$2

  local building recipes recipe recipe_packages package failed=0

  building=$(packages < "$json_file")
  recipes=$(git diff --name-only "$git_ref" HEAD -- recipes | cut -d/ -f2 | sort -u)

  for recipe in $recipes; do
    if [ ! -d "recipes/$recipe" ]; then
      continue # recipe removed
    fi
    # render without channels to get all of the recipe's packages
    recipe_packages=$(
      rattler-build build --render-only --variant-config variants.yaml --recipe "recipes/$recipe" | packages
    )
    for package in $recipe_packages; do
      if ! grep -qxF "$package" <<< "$building"; then
        echo "recipes/$recipe changed, but $package is already in the channel: bump the version or build number"
        failed=1
      fi
    done
  done

  return $failed
}

main "$1" "$2"
