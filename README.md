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

[build-native.sh](build-native.sh) fetches the pinned Vortex fork and
vortex-stream revisions, checks the SHA-256 of the
[Apache-2.0 source patch](https://github.com/DarrylGamroth/Vortex_jll.jl/releases/download/Vortex-v0.1.0%2B0/vortex-julia.patch)
and builds the combined library. The patch contains the C bindings, tensor
operations, exact footer reads, union registration, Cargo wiring and lockfile.
It links stream and core to the same Vortex types. The fork alone lacks these
bindings. This release uses Rust 1.101.0 stable on Linux with GCC, CMake,
Clang, pkg-config, Git, curl and Julia. Run from this repository.

```sh
./build-native.sh /tmp/vortex-build
export VORTEX_LIBRARY=/tmp/vortex-build/vortex/target/release/libvortex_ffi.so
julia --project=. -e 'using Pkg; Pkg.instantiate(); Pkg.test()'
```

For a new release, update the release tag in the recipe and the project
version, then run the following from a clean checkout with the new build.
The recipe checks ABI versions and symbols, includes the header and Apache
license and writes a new artifact binding. Upload the resulting archive
and matching source patch to the named GitHub release. Verify in a fresh
depot with the override unset before updating dependent packages.

```sh
julia --startup-file=no pack.jl "$VORTEX_LIBRARY" \
    /tmp/vortex-build/vortex/vortex-ffi/cinclude/vortex.h /tmp/vortex-dist
```

## Maintenance

CI runs the package tests and Aqua on Julia LTS and stable. The stable job
reports Julia coverage to Codecov. Dependabot checks GitHub Actions weekly.
The package is distributed under [Apache-2.0](LICENSE).
