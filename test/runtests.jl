using Libdl
using Test
import Aqua
using Vortex_jll

@testset "Vortex CPU and stream provider" begin
    @test Vortex_jll.is_available()
    dlopen(libvortex_ffi) do handle
        @test @ccall($(dlsym(handle, :vx_abi_version))()::UInt32) == 1
        @test @ccall($(dlsym(handle, :vx_stream_abi_version))()::UInt32) == 1
        @test dlsym(handle, :vx_window_plan_open) != C_NULL
    end
end

@testset "Package quality" begin
    Aqua.test_all(Vortex_jll)
end
