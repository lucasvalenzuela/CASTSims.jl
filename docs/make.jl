using CASTSims
using Documenter

DocMeta.setdocmeta!(CASTSims, :DocTestSetup, :(using CASTSims); recursive=true)

makedocs(;
    modules=[CASTSims],
    authors="Lucas Valenzuela",
    repo="https://gitlab.lrz.de/juliacosmosims/CASTSims.jl/blob/{commit}{path}#{line}",
    sitename="CASTSims.jl",
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", "false") == "true",
        canonical="https://juliacosmosims.gitlab.io/CASTSims.jl",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)
