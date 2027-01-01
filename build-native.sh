#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright the Vortex contributors
# Build the CPU provider from two sibling checkouts in a fresh directory.
set -euo pipefail
# Allow unpublished commits to be tested from sibling local Git repositories.
base=${VORTEX_GIT_BASE:-https://github.com/DarrylGamroth}
mkdir -- "${1:?usage: ./build-native.sh NEW_DIRECTORY}"
cd -- "$1"
fetch() {
    git init -q -b build "$1"
    git -C "$1" fetch --depth=1 "$base/$1" "$2"
    git -C "$1" checkout -q --detach "$2"
    test "$(git -C "$1" rev-parse HEAD)" = "$2"
}
fetch vortex de1b23455f4e16aa57b0de37eca5a076a7999b65
fetch vortex-stream 8c3bfe1279bfe74e9d1d3fe220eed572d46b185f
cd vortex
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
cargo build --locked --release -p vortex-ffi --features stream
