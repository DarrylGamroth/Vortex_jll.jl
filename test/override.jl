using Test
using Vortex_jll

@testset "Explicit native provider" begin
    @test Vortex_jll.is_available()
    @test isempty(Vortex_jll.artifact_dir)
    @test libvortex_ffi == abspath(ENV["VORTEX_LIBRARY"])
end
