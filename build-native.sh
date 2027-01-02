#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright the Vortex contributors
# Cargo.lock pins the stream crates used by this Vortex revision.
set -euo pipefail
base=${VORTEX_GIT_BASE:-https://github.com/DarrylGamroth}
revision=852d2940ec1465b312431f581228db62074c3e52
mkdir -- "${1:?usage: ./build-native.sh NEW_DIRECTORY}"
cd -- "$1"
git init -q -b build vortex
cd vortex
git fetch --depth=1 "$base/vortex" "$revision"
git checkout -q --detach "$revision"
test "$(git rev-parse HEAD)" = "$revision"
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
cargo build --locked --release -p vortex-ffi --features stream
