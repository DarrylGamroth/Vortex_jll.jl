#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright the Vortex contributors
# Cargo.lock pins the stream crates used by this Vortex revision.
set -euo pipefail
base=${VORTEX_GIT_BASE:-https://github.com/DarrylGamroth}
revision=51f6dec2d43bdddda091290a9f53c3e887e976d4
mkdir -- "${1:?usage: ./build-native.sh NEW_DIRECTORY}"
cd -- "$1"
git init -q -b build vortex
cd vortex
git fetch --depth=1 "$base/vortex" "$revision"
git checkout -q --detach "$revision"
test "$(git rev-parse HEAD)" = "$revision"
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
cargo build --locked --release -p vortex-ffi --features stream
