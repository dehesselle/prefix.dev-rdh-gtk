<!--
SPDX-FileCopyrightText: 2026 René de Hesselle <dehesselle@web.de>

SPDX-License-Identifier: GPL-2.0-or-later
-->

# design decisions

## repository

- The `master` branch is the source of truth.
- Only the `master` branch publishes to the channel.
- While the `develop` branch is a public permanent branch, it is treated like a short-lived feature branch: frequent rebases and experiments will happen here.
- Use a lockfile for GitHub actions.

## channel

- Only CI is ever allowed to publish, starting from the very first package.
- Full attestation.

## package

A package has the shape of a release build with all testing/debugging disabled.

## recipe

- There is no exact rule when to inline the build steps and when to source them into `build.sh`. It mostly depends on lines of code and commentary ("complexity").

- It appears that it's most common to always inline the test steps. Since that is a list, every step runs in its own clean environment, which is an advantage.

- Simple adjustments to a build like setting options or environment variables can be done within the recipe. Anything more complicated is likely to be sourced into dedicated patches for better visibility.

### build step

- build the package
- build tests where applicable
- run tests where applicable
- remove test files if they would leak into the package (this is rare)

Packages where we don't run their test suites:

| package | why not |
| --- | --- |
| cairo | The tests compare rendering against reference images and fail on current macOS, even when run the way upstream does. |
| cmake | Takes about 10 extra minutes, and many tests fail because our build environment (deployment target, compiler and linker flags) reaches the test projects. |
| meson | The wheel has no tests. The suite is in the sdist; it tests the source tree, not the installed wheel, and covers many languages and frameworks we don't have. |
| ninja | Its unit tests need googletest as an extra source. |
| python | Built with `--disable-test-modules`; many tests import the missing C test modules (e.g. `_testcapi`) directly instead of skipping. Building them would change the package. |
| setuptools | The wheel has no tests. Running them from the sdist needs pytest and about 20 more packages that this channel doesn't have. |
| ca-certificates, libffi, libxml2, zlib | No upstream code to test: a PEM file and wrappers around the macOS SDK's libraries. |
| macos-target, xcode-toolchain | Our own meta packages; no upstream code. |

### test step

- run a (likely self-written) "hello world"-style test program against the package created in the build step

## CI

- Run the build step on the newest available OS.
- Run the test step on the oldest available OS. This increases the chance of catching backward compatibility problems.
- Run `inspect.sh`: print link paths, SDK, minos, weak-linking checks
