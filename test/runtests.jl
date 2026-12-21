using CASTSims
using Test
using Aqua
using ExplicitImports
using JET
using GadgetReader: GadgetReader, GadgetSimulation

include("mockdata.jl")

get_config(sim) = GadgetReader.CosmoReaderBase.get_config(sim)

const ROOT = realpath(mktempdir())
const MAGDIR = mkpath(joinpath(ROOT, "Magneticum"))
const AUXDIR = mkpath(joinpath(ROOT, "aux"))
const BOX1_NAME = "mr_0.300_0.0478_0.800_0.700"
const BOX1_VALS = (Ωm=0.3, Ωb=0.0478, σ8=0.8, h=0.7, postfix="")

write_mock_snapshot(joinpath(MAGDIR, "Box2", "hr_dm"))
write_mock_snapshot(joinpath(MAGDIR, "Box1a", BOX1_NAME))
write_mock_snapshot(joinpath(MAGDIR, "Box1a", "mr_0.272_0.0456_0.809_0.704_x"))
# a directory that is not a version of Box1 with other parameters
mkpath(joinpath(MAGDIR, "Box1a", "hr_bao"))
mkpath(joinpath(AUXDIR, "Box2", "hr_dm"))

@testset "CASTSims.jl" begin
    @testset "Code quality" begin
        Aqua.test_all(CASTSims)
        @test check_no_stale_explicit_imports(CASTSims) === nothing
        @test check_no_self_qualified_accesses(CASTSims) === nothing
        if JET.JET_AVAILABLE
            JET.test_package(CASTSims; target_modules=(CASTSims,))
        end
    end

    @testset "get_magneticum_dir and get_aux_dir" begin
        withenv("MAGNETICUM_DIR" => MAGDIR, "MAGNETICUM_AUX_DIR" => AUXDIR) do
            @test CASTSims.get_magneticum_dir() == MAGDIR
            @test CASTSims.get_aux_dir() == AUXDIR
        end
        missingdir = joinpath(ROOT, "missing")
        withenv("MAGNETICUM_DIR" => missingdir) do
            @test_throws "MAGNETICUM_DIR is $(repr(missingdir)), which is not a directory" CASTSims.get_magneticum_dir()
            @test_throws "MAGNETICUM_DIR" get_box1_versions()
        end
        withenv("MAGNETICUM_DIR" => MAGDIR, "MAGNETICUM_AUX_DIR" => missingdir) do
            CASTSims.clear_boxes!()
            @test_throws "MAGNETICUM_AUX_DIR is $(repr(missingdir)), which is not a directory" CASTSims.get_aux_dir()
            @test_throws "MAGNETICUM_AUX_DIR" Box2(:hr, :dm)
        end
        if !any(isdir, CASTSims.aux_dirs)
            withenv("MAGNETICUM_DIR" => MAGDIR, "MAGNETICUM_AUX_DIR" => nothing) do
                @test isnothing(CASTSims.get_aux_dir())
                CASTSims.clear_boxes!()
                @test isnothing(get_config(Box2(:hr, :dm)).auxdir)
                CASTSims.clear_boxes!()
            end
        end
        if !any(isdir, CASTSims.magneticum_dirs)
            withenv("MAGNETICUM_DIR" => nothing) do
                @test_throws "MAGNETICUM_DIR" CASTSims.get_magneticum_dir()
            end
        end
    end

    @testset "box_dir" begin
        withenv("MAGNETICUM_DIR" => MAGDIR) do
            @test CASTSims.box_dir(Box0, :mr, :dm) == joinpath(MAGDIR, "Box0", "mr_dm")
            @test CASTSims.box_dir(Box1, :mr, :bao) == joinpath(MAGDIR, "Box1a", "mr_bao")
            @test CASTSims.box_dir(Box2b, :hr, :bao) == joinpath(MAGDIR, "Box2b", "hr_bao")
            @test CASTSims.box_dir(Box3, :uhr, :bao) == joinpath(MAGDIR, "Box3", "uhr_lisa")
            @test CASTSims.box_dir(Box4, :uhr, :dm) == joinpath(MAGDIR, "Box4", "uhr_dm")
            @test CASTSims.box_dir(Box3, :uhr) == joinpath(MAGDIR, "Box3", "uhr_lisa")
            @test CASTSims.box_dir(Box2) == joinpath(MAGDIR, "Box2", "hr_bao")
            @test CASTSims.box_dir(Box1, BOX1_VALS) == joinpath(MAGDIR, "Box1a", BOX1_NAME)
            @test CASTSims.box_dir(Box1, (; BOX1_VALS..., postfix="x")) ==
                  joinpath(MAGDIR, "Box1a", BOX1_NAME * "_x")
            @test_throws "the box has to be one of the functions Box0" CASTSims.box_dir(:Box4, :hr, :bao)
            @test_throws "Box3 is not available for the resolution :uhr and the type :dm" CASTSims.box_dir(
                Box3,
                :uhr,
                :dm,
            )
            @test_throws "only Box1 has versions with other parameters, not Box2" CASTSims.box_dir(
                Box2,
                BOX1_VALS,
            )
            # the parameters are read by name
            @test CASTSims.box_dir(Box1, (h=0.7, postfix="", σ8=0.8, Ωb=0.0478, Ωm=0.3)) ==
                  joinpath(MAGDIR, "Box1a", BOX1_NAME)
            @test_throws "have to be Ωm, Ωb, σ8, h, and postfix, but are Ωm, Ωb, σ8, h" CASTSims.box_dir(
                Box1,
                Base.structdiff(BOX1_VALS, (; postfix="")),
            )
            @test_throws "but are Ωm, Ωb, σ8, h, postfix, z" CASTSims.box_dir(Box1, (; BOX1_VALS..., z=0.0))
        end
    end

    @testset "box_runs" begin
        withenv("MAGNETICUM_DIR" => MAGDIR) do
            @test CASTSims.box_runs(Box0) == [(:mr, :bao), (:mr, :dm)]
            @test CASTSims.box_runs(Box3) ==
                  [(:hr, :bao), (:hr, :dm), (:hr, :lisa), (:uhr, :bao), (:uhr, :lisa)]
            @test CASTSims.box_runs(Box4) == [(:uhr, :bao), (:uhr, :dm)]
            @test_throws "the box has to be one of the functions" CASTSims.box_runs(println)
        end
    end

    @testset "Box4 at the USM and the LRZ" begin
        usmdir = realpath(mktempdir())
        mkpath(joinpath(usmdir, "Box4", "uhr_test"))
        mkpath(joinpath(usmdir, "Box4", "hr_kobayashi"))
        withenv("MAGNETICUM_DIR" => usmdir) do
            @test CASTSims.box_dir(Box4, :uhr, :bao) == joinpath(usmdir, "Box4", "uhr_test")
            @test CASTSims.box_dir(Box4, :hr, :bao) == joinpath(usmdir, "Box4", "hr_kobayashi")
        end
        withenv("MAGNETICUM_DIR" => MAGDIR) do
            @test CASTSims.box_dir(Box4, :uhr, :bao) == joinpath(MAGDIR, "Box4", "uhr_bao")
            @test_throws "Box4 is not available for the resolution :hr" CASTSims.box_dir(Box4, :hr, :bao)
        end
    end

    @testset "get_box1_versions" begin
        withenv("MAGNETICUM_DIR" => MAGDIR) do
            versions = get_box1_versions()
            @test versions == [(Ωm=0.272, Ωb=0.0456, σ8=0.809, h=0.704, postfix="x"), BOX1_VALS]
            @test eltype(versions) == typeof(BOX1_VALS)
            @test CASTSims.box_dir(Box1, versions[1]) ==
                  joinpath(MAGDIR, "Box1a", "mr_0.272_0.0456_0.809_0.704_x")
        end
    end

    @testset "Box functions" begin
        withenv("MAGNETICUM_DIR" => MAGDIR, "MAGNETICUM_AUX_DIR" => AUXDIR) do
            CASTSims.clear_boxes!()
            sim = Box2(:hr, :dm)
            @test sim isa GadgetSimulation
            @test GadgetReader.CosmoReaderBase.get_dir(sim) == joinpath(MAGDIR, "Box2", "hr_dm")
            config = get_config(sim)
            @test config.name == "Box2 (hr,dm)"
            @test config.isperiodic && config.is_cosmological && !config.centered
            @test config.auxdir == joinpath(AUXDIR, "Box2", "hr_dm")
            @test Box2(:hr, :dm) === sim

            # a box without a subdirectory in the auxiliary directory has no auxdir
            sim1 = Box1(BOX1_VALS)
            @test get_config(sim1).name == "Box1 (mr,paramtest)"
            @test isnothing(get_config(sim1).auxdir)
            @test Box1(BOX1_VALS) === sim1

            @test isnothing(CASTSims.clear_boxes!())
            @test Box2(:hr, :dm) !== sim

            @test_throws "Box2 is not available" Box2(:mr, :dm)
            # the default resolutions and types are available and are those of box_dir, but the mock data has no
            # directories for them
            for box in (Box0, Box1, Box2, Box2b, Box3, Box4)
                @test_throws "$(CASTSims.box_dir(box)), does not exist" box()
            end
        end
        CASTSims.clear_boxes!()
    end
end
