# Vortex_jll.jl

[![CI](https://github.com/DarrylGamroth/Vortex_jll.jl/actions/workflows/ci.yml/badge.svg)](https://github.com/DarrylGamroth/Vortex_jll.jl/actions/workflows/ci.yml)
[![Coverage](https://codecov.io/gh/DarrylGamroth/Vortex_jll.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/DarrylGamroth/Vortex_jll.jl)


The native library for [Vortex.jl](https://github.com/DarrylGamroth/Vortex.jl)
and [VortexStreams.jl](https://github.com/DarrylGamroth/VortexStreams.jl).
Version 0.1.0+0 ships the core and stream v1 ABIs in one CPU library for
x86-64 Linux with glibc 2.39 or newer. CUDA and DuckDB are optional APIs
and are absent from this build. Recording needs Linux io_uring.

## Install

In a Julia project with package registry access, run

```julia
using Pkg
# Add this registry once, alongside General.
Pkg.Registry.add(Pkg.RegistrySpec(url = "https://github.com/DarrylGamroth/PackageRegistry.git"))
Pkg.add("Vortex_jll")
using Vortex_jll
@show libvortex_ffi
```

Pkg verifies the release archive SHA-256 and the unpacked tree against
[Artifacts.toml](Artifacts.toml). To use a custom compatible provider, set
`VORTEX_LIBRARY` to the absolute path of the shared library before starting
Julia. Keep one provider for the process lifetime, including finalizers.

## Native sources and rebuild

[build-native.sh](build-native.sh) checks out two full Git commit IDs into
a new directory, verifies both checkouts and builds `vortex-ffi` with
`--locked --features stream`. The fork includes the C bindings and maps
the standalone stream dependencies to the same Vortex types. Keep the
two source directories side by side.

Both JLL recipes use [Vortex at `486877e31`](https://github.com/DarrylGamroth/vortex/commit/486877e31a3cd08e8b7561037b29ab06de79eef5)
and [vortex-stream at `8c3bfe1`](https://github.com/DarrylGamroth/vortex-stream/commit/8c3bfe1279bfe74e9d1d3fe220eed572d46b185f).
Keep the two source pins in sync so both providers expose the same core
and stream interfaces.

The shipped 0.1.0+0 artifact and its checksums are unchanged. To reproduce
that historical build, use the recipe at
[`3339714`](https://github.com/DarrylGamroth/Vortex_jll.jl/blob/3339714101eff3cf0f8e3ac761f1081ee4a50325/build-native.sh).
The current recipe targets the next CPU build and needs no release patch.

Run from this repository on Linux with Rust stable (tested with 1.101.0),
GCC, CMake, Clang, pkg-config, Git and Julia. The default Git base is
`https://github.com/DarrylGamroth`. For a local mirror, set `VORTEX_GIT_BASE` to a parent URL
containing both `vortex` and `vortex-stream`. For sibling local repositories
use `export VORTEX_GIT_BASE="file://$(dirname "$PWD")"`. Git reads the
pinned commits even when a local checkout has uncommitted changes.

```sh
build=$(mktemp -d)
RUSTUP_TOOLCHAIN=stable ./build-native.sh "$build/src"
export VORTEX_LIBRARY="$build/src/vortex/target/release/libvortex_ffi.so"
julia --startup-file=no --project=. -e 'using Pkg; Pkg.instantiate(); Pkg.test()'
julia --startup-file=no --project=. test/override.jl
```

For a new release, publish the Rust commits first and verify the recipe
with the default Git base. Update the project version and the tag in
[pack.jl](pack.jl). From a clean checkout, package the new library with
the header from the same build. This validates ABI versions and symbols,
includes the Apache license and updates `Artifacts.toml`.

```sh
julia --startup-file=no pack.jl "$VORTEX_LIBRARY" \
    "$build/src/vortex/vortex-ffi/cinclude/vortex.h" "$build/dist"
```

Upload the archive to the matching GitHub release. Verify installation
in a fresh depot with `VORTEX_LIBRARY` unset before updating dependent
packages.

## Maintenance

CI runs the package tests and Aqua on Julia LTS and stable. The stable job
reports Julia coverage to Codecov. Dependabot checks GitHub Actions weekly.
The package is distributed under [Apache-2.0](LICENSE).
