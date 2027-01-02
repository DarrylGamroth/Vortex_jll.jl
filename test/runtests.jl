using Libdl
using Test
import Aqua
using Vortex_jll

@testset "Vortex CPU and stream provider" begin
    @test Vortex_jll.is_available()
    dlopen(libvortex_ffi) do handle
        @test @ccall($(dlsym(handle, :vx_abi_version))()::UInt32) == 1
        @test @ccall($(dlsym(handle, :vx_stream_abi_version))()::UInt32) == 1
        for name in (:vx_window_plan_open,
                     :vx_observation_open, :vx_observation_tail, :vx_observation_rows,
                     :vx_observation_window, :vx_observation_verify,
                     :vx_observation_get_stats, :vx_observation_release, :vx_observation_free)
            @test dlsym(handle, name) != C_NULL
        end
    end
end

@testset "Package quality" begin
    Aqua.test_all(Vortex_jll)
end
