#!/usr/bin/env bash

# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

# Print channels, version numbers, link paths, weakly linked symbols.
#
# Usage:
#     bash scripts/inspect.sh output/*/*.conda

set -euo pipefail

RPATH_AWK=$(cat <<'EOF'
/LC_RPATH/ { r = 1 }                  # an rpath block starts
r && / path / {                       # its "path" line
  if ($2 !~ /^@loader_path/)          # doesn't use @loader_path
    print "  rpath: " $2
  r = 0                               # block done
}
EOF
)

BUILD_VERSION_AWK=$(cat <<'EOF'
/LC_BUILD_VERSION/ { b = 1 }          # build-version block starts
b && /minos|sdk/ {                    # its "minos" or "sdk" line
  printf "  %s %s", $1, $2
}
b && /sdk/ {                          # "sdk" is the last line we need
  print ""                            # linebreak
  b = 0                               # block done
}
EOF
)

function main
{
  local pkg tmp arch archs
  for pkg in "$@"; do
    pkg=$(cd "$(dirname "$pkg")" && pwd)/$(basename "$pkg")
    tmp=$(mktemp -d)
    (
      cd "$tmp"
      unzip -q "$pkg"
      for tarball in *.tar.zst; do
        tar -xf "$tarball"
      done

      echo "=== $(basename "$pkg")"
      echo "--- info/index.json"
      cat info/index.json
      echo
      echo "--- channels"
      sed -n '/^ *channels:/,/^ *[a-z_]*:$/p' info/recipe/rendered_recipe.yaml | grep -- '- '

      # the package's architecture, there's only ever one value here
      arch=$(jq -r .arch info/index.json)

      find . -type f ! -path './info/*' -print0 | sort -z |
        while IFS= read -r -d '' file; do
          if [[ $(file -b "$file") != Mach-O* ]]; then
            continue
          fi
          echo "--- ${file#./}"
          archs=$(lipo -archs "$file")
          # are there more architectures in the binary?
          if [ "$archs" != "$arch" ]; then
            echo "  archs: $archs"
          fi
          # linkage outside the system and the package itself
          otool -arch "$arch" -L "$file" | tail -n +2 |
            grep -vE '^[[:space:]]*(/usr/lib/|/System/Library/|@rpath/|@loader_path/)' |
            sed 's/^[[:space:]]*/  link: /' || true
          # rpaths not using @loader_path
          otool -arch "$arch" -l "$file" | awk "$RPATH_AWK"
          # minos and sdk versions
          otool -arch "$arch" -l "$file" | awk "$BUILD_VERSION_AWK"
          # weakly imported symbols
          nm -arch "$arch" -m "$file" | grep '(undefined) weak external' | grep -v __availability_version_check |
            sed 's/^ *(undefined) weak external /  weak: /' || true
        done
    )
    rm -rf "$tmp"
  done
}

main "$@"
