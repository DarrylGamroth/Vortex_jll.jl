#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright the Vortex contributors
# Cargo.lock pins the stream crates used by this Vortex revision.
set -euo pipefail
base=${VORTEX_GIT_BASE:-https://github.com/DarrylGamroth}
revision=3c6addce390c8615369d75407cc0854079a9d776
mkdir -- "${1:?usage: ./build-native.sh NEW_DIRECTORY}"
cd -- "$1"
git init -q -b build vortex
cd vortex
git fetch --depth=1 "$base/vortex" "$revision"
git checkout -q --detach "$revision"
test "$(git rev-parse HEAD)" = "$revision"
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
cargo +stable build --locked --release -p vortex-ffi --features stream
