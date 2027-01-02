# Vortex_jll.jl

[![CI](https://github.com/DarrylGamroth/Vortex_jll.jl/actions/workflows/ci.yml/badge.svg)](https://github.com/DarrylGamroth/Vortex_jll.jl/actions/workflows/ci.yml)
[![Coverage](https://codecov.io/gh/DarrylGamroth/Vortex_jll.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/DarrylGamroth/Vortex_jll.jl)


The native library for [Vortex.jl](https://github.com/DarrylGamroth/Vortex.jl)
and [VortexStreams.jl](https://github.com/DarrylGamroth/VortexStreams.jl).
Version 0.1.3+0 ships the core and stream v1 ABIs in one CPU library for
x86-64 Linux with glibc 2.39 or newer. CUDA and DuckDB are optional APIs
and are absent from this build. Planned file recording needs Linux
io_uring. [Heap and memfd feeds](https://github.com/DarrylGamroth/VortexStreams.jl#volatile-streams-and-early-checkpoints)
use bounded host memory without file rotation or io_uring.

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

[build-native.sh](build-native.sh) checks out the pinned Vortex commit
in a new directory, verifies the revision and builds `vortex-ffi` with
`--locked --features stream`.

The v1 stream ABI adds nine history functions for bounded heap and memfd
recordings and early file queries. It also includes window reductions and
all eight bounded observation functions.
Both JLL recipes use [Vortex at `3c6addce3`](https://github.com/DarrylGamroth/vortex/commit/3c6addce390c8615369d75407cc0854079a9d776)
and [vortex-stream at `eb49616`](https://github.com/DarrylGamroth/vortex-stream/commit/eb4961674b980771328d459a855d1cb3cf75e71c).
The fork pins the stream crates in Cargo.toml and Cargo.lock. Both
providers should use the same fork revision for core and stream ABI parity.

The shipped 0.1.0+0 artifact and its checksums are unchanged. To reproduce
that historical build, use the recipe at
[`3339714`](https://github.com/DarrylGamroth/Vortex_jll.jl/blob/3339714101eff3cf0f8e3ac761f1081ee4a50325/build-native.sh).
The current recipe builds 0.1.3+0 and needs no release patch.

Run from this repository on Linux with Rust stable (tested with 1.101.0),
GCC, CMake, Clang, pkg-config, Git and Julia. The default Git base is
`https://github.com/DarrylGamroth`. For a local mirror, set `VORTEX_GIT_BASE` to a parent URL
containing `vortex`. Cargo fetches the pinned stream sources independently.

```sh
build=$(mktemp -d)
./build-native.sh "$build/src"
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
