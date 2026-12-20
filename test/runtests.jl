using CASTSims
using Test
using Aqua
using ExplicitImports
using JET

@testset "CASTSims.jl" begin
    @testset "Code quality" begin
        Aqua.test_all(CASTSims)
        @test check_no_stale_explicit_imports(CASTSims) === nothing
        @test check_no_self_qualified_accesses(CASTSims) === nothing
        if JET.JET_AVAILABLE
            JET.test_package(CASTSims; target_modules=(CASTSims,))
        end
    end

    # Write your tests here.
end
