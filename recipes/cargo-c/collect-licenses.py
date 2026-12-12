# SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>
#
# SPDX-License-Identifier: GPL-2.0-or-later

"""Copy the license files of all crates built into a package.

Usage:
    python collect-licenses.py <package name> [fallback.txt]

Writes $PREFIX/share/licenses/<package>/<crate>-<version>/ with each
crate's LICENSE*, LICENCE*, COPYING* and NOTICE* files, plus crates.txt
listing every crate with its license expression from Cargo.toml and
source links.

fallback.txt maps crates that publish no license files to a folder next
to it ("<crate> <folder>" per line, `#` starts a comment); that folder's
files are used instead. Crates still without any license file are
printed at the end.
"""

import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

LICENSE_PREFIXES = ("LICENSE", "LICENCE", "COPYING", "NOTICE")

package = sys.argv[1]
target = Path(os.environ["PREFIX"]) / "share" / "licenses" / package

fallback = {}
if len(sys.argv) > 2:
    fallback_file = Path(sys.argv[2])
    for line in fallback_file.read_text().splitlines():
        line = line.split("#")[0].strip()
        if line:
            crate_name, folder = line.split()
            fallback[crate_name] = fallback_file.parent / folder

# the dependency graph for our platform, exactly as locked
metadata = json.loads(
    subprocess.run(
        [
            "cargo",
            "metadata",
            "--format-version=1",
            "--locked",
            "--offline",
            "--filter-platform=aarch64-apple-darwin",
        ],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
)

in_graph = {node["id"] for node in metadata["resolve"]["nodes"]}
own = set(metadata["workspace_members"])
crates = sorted(
    (p for p in metadata["packages"] if p["id"] in in_graph and p["id"] not in own),
    key=lambda p: (p["name"], p["version"]),
)

listing = []
missing = []
for crate in crates:
    name = f"{crate['name']}-{crate['version']}"
    listing.append(f"{name} {crate['license'] or '(no license field)'}")
    source_dir = Path(crate["manifest_path"]).parent
    files = [
        f
        for f in sorted(source_dir.iterdir())
        if f.is_file() and f.name.upper().startswith(LICENSE_PREFIXES)
    ]
    if not files and crate["name"] in fallback:
        files = sorted(f for f in fallback[crate["name"]].iterdir() if f.is_file())
    if not files:
        missing.append(listing[-1])
        continue
    (target / name).mkdir(parents=True)
    for f in files:
        shutil.copy2(f, target / name / f.name)

header = [
    f"Crates built into {package}: <crate>-<version> <license>",
    "Source code of each crate: https://crates.io/crates/<crate>/<version>",
    "",
]
(target / "crates.txt").write_text("\n".join(header + listing) + "\n")

print(f"{len(crates)} crates, {len(missing)} without license file")
for line in missing:
    print(f"  {line}")
