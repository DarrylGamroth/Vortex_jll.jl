# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright the Vortex contributors

module Vortex_jll

using Artifacts
using Libdl
import JLLWrappers

export libvortex_ffi

JLLWrappers.@generate_main_file_header("Vortex")
JLLWrappers.@declare_library_product(libvortex_ffi, "libvortex_ffi.so")
const LIBPATH_list = String[]

function __init__()
    # Select one provider before creating any handles. A CUDA build includes
    # the CPU API and owns every object in the process, including errors.
    global libvortex_ffi_path, artifact_dir
    artifact_dir = ""
    if haskey(ENV, "VORTEX_LIBRARY")
        libvortex_ffi_path = abspath(ENV["VORTEX_LIBRARY"])
    else
        manifest = joinpath(@__DIR__, "..", "Artifacts.toml")
        hash = artifact_hash("Vortex", manifest)
        isnothing(hash) && error("No Vortex CPU artifact for this platform. Set VORTEX_LIBRARY.")
        artifact_exists(hash) || error("Missing Vortex artifact. Run Pkg.instantiate().")
        artifact_dir = artifact_path(hash)
    end
    JLLWrappers.@init_library_product(libvortex_ffi, "lib/libvortex_ffi.so", RTLD_LAZY | RTLD_LOCAL)
end

is_available() = !isempty(libvortex_ffi)

end
