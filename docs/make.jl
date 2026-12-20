using CASTSims
using Documenter
using DocumenterInterLinks

include("doctestsetup.jl")

links = InterLinks("Julia" => "https://docs.julialang.org/en/v1/")

makedocs(;
    plugins=[links],
    modules=[CASTSims],
    authors="Lucas Valenzuela",
    sitename="CASTSims.jl",
    format=Documenter.HTML(;
        prettyurls=get(ENV, "CI", "false") == "true",
        canonical="https://lucasvalenzuela.github.io/CASTSims.jl",
        assets=String[],
    ),
    pages=[
        "Home" => "index.md",
    ],
)

deploydocs(; repo="github.com/lucasvalenzuela/CASTSims.jl", devbranch="main")
