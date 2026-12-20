# Setup of the doctests, included by docs/make.jl and by the doctests in CI, so that both run with the same setup.
using Documenter: DocMeta
using CASTSims

# The doctests read the boxes from mock data in a temporary Magneticum directory and cache directory.
include(joinpath(@__DIR__, "..", "test", "mockdata.jl"))
let dir = realpath(mktempdir())
    for reldir in (
        "Box0/mr_bao",
        "Box1a/mr_bao",
        "Box1a/mr_0.272_0.0456_0.809_0.704",
        "Box2/hr_bao",
        "Box2b/hr_bao",
        "Box3/hr_bao",
        "Box3/uhr_lisa",
        "Box4/uhr_bao",
        "Box4/uhr_test",
        "Box4/uhr_dm",
    )
        write_mock_snapshot(joinpath(dir, "Magneticum", reldir))
    end
    ENV["MAGNETICUM_DIR"] = joinpath(dir, "Magneticum")
    ENV["MAGNETICUM_CACHE_DIR"] = mkpath(joinpath(dir, "cache"))
end

DocMeta.setdocmeta!(
    CASTSims,
    :DocTestSetup,
    :(using CASTSims; using GadgetReader: GadgetSimulation);
    recursive=true,
)
