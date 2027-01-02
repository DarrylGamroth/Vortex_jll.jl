# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright the Vortex contributors

using Pkg.Artifacts
using Base.BinaryPlatforms: HostPlatform, Platform, libc, triplet
using Libdl

function package(library, header, destination)
    Sys.islinux() || error("the local CPU artifact recipe requires Linux")
    file = abspath(library)
    dlopen(file) do handle
        version = @ccall $(dlsym(handle, :vx_abi_version))()::UInt32
        stream = @ccall $(dlsym(handle, :vx_stream_abi_version))()::UInt32
        version == 1 && stream == 1 || error("expected the combined v1 CPU and stream ABI")
        for symbol in (:vx_dataset_clock, :vx_has_duckdb, :vx_dataset_table, :vx_time_query,
                       :vx_timeline_source, :vx_time_index_source, :vx_window_plan_open,
                       :vx_window_plan_start, :vx_window_plan_next, :vx_window_plan_free,
                       :vx_observation_open, :vx_observation_tail, :vx_observation_rows,
                       :vx_observation_window, :vx_observation_verify,
                       :vx_observation_get_stats, :vx_observation_release, :vx_observation_free,
                       :vx_history_open, :vx_history_follow, :vx_history_export,
                       :vx_history_project, :vx_history_bounds, :vx_history_read,
                       :vx_history_release, :vx_history_reader_free, :vx_history_free)
            dlsym(handle, symbol)
        end
        ccall(dlsym(handle, :vx_has_duckdb), Bool, ()) &&
            error("the CPU recipe does not bundle DuckDB dependencies")
        dlsym_e(handle, :vx_cuda_session_new_on_device) == C_NULL ||
            error("use a CPU library for this artifact")
    end
    platform = Platform(string(Sys.ARCH), "linux"; libc = libc(HostPlatform()))
    hash = create_artifact() do root
        mkpath(joinpath(root, "lib"))
        cp(file, joinpath(root, "lib", "libvortex_ffi.so"))
        include_dir = joinpath(root, "include")
        mkpath(include_dir)
        cp(header, joinpath(include_dir, "vortex.h"))
        cp(joinpath(@__DIR__, "LICENSE"), joinpath(root, "LICENSE"))
    end
    dir = mkpath(abspath(destination))
    archive = joinpath(dir, "Vortex-$(triplet(platform))-$hash.tar.gz")
    digest = archive_artifact(hash, archive)
    tag = "Vortex-v0.1.3%2B0"
    url = "https://github.com/DarrylGamroth/Vortex_jll.jl/releases/download/$tag/$(basename(archive))"
    bind_artifact!(joinpath(@__DIR__, "Artifacts.toml"), "Vortex", hash;
                   platform, download_info = [(url, digest)], force = true)
    println("$(archive)  sha256=$(digest)")
end

length(ARGS) == 3 || error("usage: julia pack.jl LIBRARY HEADER OUTPUT_DIRECTORY")
package(ARGS...)
